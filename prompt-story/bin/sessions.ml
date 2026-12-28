(* Reads the sessions coding agents save on this machine and writes a compact,
   redacted, chronological digest of what the user asked. Read-only towards the
   stores; everything it writes stays under OUT. *)

let usage =
  {|sessions digest OUT [--since YYYY-MM-DD] [--until YYYY-MM-DD] [--project TEXT]
                          write OUT/parts/*.md and print the coverage
                          runs started by a program (claude -p, codex exec, Pi subagents) are marked "scripted"
sessions pending OUT      list the parts whose OUT/notes/<part>.md is missing or older than the part
sessions selftest         run the built-in checks|}

module J = Yojson.Safe

type who = User | Assistant
type turn = { at : float; who : who; text : string }

type session = {
  tool : string;
  id : string;
  cwd : string;
  title : string;
  auto : bool; (* started by a program, not typed by the user *)
  turns : turn list;
}

(* --- small helpers --- *)

let mem k = function `Assoc kv -> Option.value (List.assoc_opt k kv) ~default:`Null | _ -> `Null
let path ks j = List.fold_left (fun j k -> mem k j) j ks
let str = function `String s -> s | _ -> ""
let num = function `Float f -> f | `Int i -> float_of_int i | _ -> 0.
let items = function `List l -> l | _ -> []
let either a b = if a <> "" then a else b

let has sub s =
  match Str.search_forward (Str.regexp_string sub) s 0 with _ -> true | exception Not_found -> false

let warn fmt = Printf.ksprintf (fun s -> prerr_endline ("warning: " ^ s)) fmt

(* days since 1970-01-01 of a proleptic Gregorian date *)
let days y m d =
  let y = if m <= 2 then y - 1 else y in
  let era = y / 400 in
  let yoe = y - (era * 400) in
  let doy = (((153 * (m + if m > 2 then -3 else 9)) + 2) / 5) + d - 1 in
  (era * 146097) + (yoe * 365) + (yoe / 4) - (yoe / 100) + doy - 719468

(* every store writes ISO timestamps in UTC *)
let utc s =
  try
    Scanf.sscanf s "%4d-%2d-%2dT%2d:%2d:%f" (fun y m d h mi sec ->
        float_of_int ((days y m d * 86400) + (h * 3600) + (mi * 60)) +. sec)
  with Scanf.Scan_failure _ | Failure _ | End_of_file -> 0.

let local t = Unix.localtime t
let day t = let x = local t in Printf.sprintf "%04d-%02d-%02d" (x.tm_year + 1900) (x.tm_mon + 1) x.tm_mday
let clock t = let x = local t in Printf.sprintf "%02d:%02d" x.tm_hour x.tm_min

let rec walk dir =
  match Sys.readdir dir with
  | exception Sys_error _ -> []
  | names ->
    Array.to_list names |> List.sort compare
    |> List.concat_map (fun n ->
           let p = Filename.concat dir n in
           match Unix.lstat p with
           | { st_kind = S_DIR; _ } -> walk p
           | { st_kind = S_REG; _ } -> [ p ]
           | _ -> []
           | exception Unix.Unix_error _ -> [])

let env_or name default = match Sys.getenv_opt name with Some v when v <> "" -> v | _ -> default

(* --- cleaning text --- *)

let secrets =
  let least n cls = String.concat "" (List.init n (fun _ -> cls)) ^ cls ^ "*" in
  let w = "[A-Za-z0-9_-]" in
  List.map
    (fun (re, by) -> (Str.regexp_case_fold re, by))
    [
      ("-----BEGIN [A-Z ]*PRIVATE KEY-----\\([^-]\\|\n\\)*\\(-----END [A-Z ]*-----\\)?", "[redacted]");
      ("\\b\\(sk\\|pk\\|rk\\|ghp\\|gho\\|ghu\\|ghs\\|ghr\\|github_pat\\|glpat\\|xox[a-z]\\|npm\\|hf\\)[-_]" ^ least 16 w, "[redacted]");
      ("\\b\\(AKIA\\|ASIA\\|AIza\\)" ^ least 16 w, "[redacted]");
      ("\\beyJ" ^ least 10 w ^ "\\.[A-Za-z0-9_.-]+", "[redacted]");
      ("\\bbearer +" ^ least 12 "[A-Za-z0-9_.=-]", "bearer [redacted]");
      ("://[^/ :@\n]+:[^/ @\n]+@", "://[redacted]@");
      ( "\\(password\\|passwd\\|secret\\|token\\|api[-_]?key\\|mot de passe\\)\\(\"?[ ]*[:=][ ]*\"?\\)" ^ least 6 "[^ \n\"',;]",
        "\\1\\2[redacted]" );
    ]

let redact s = List.fold_left (fun s (re, by) -> Str.global_replace re by s) s secrets

(* text the harness injects under the user's name *)
let injected =
  [ "<task-notification"; "<local-command"; "<bash-stdout"; "<bash-stderr"; "<environment_context"; "<user_instructions";
    "# AGENTS.md instructions"; "<artifact-content"; "<turn_aborted"; "<skill"; "<subagent_notification";
    "<external_"; "<codex_internal_context"; "<user_action"; "<permissions"; "[Request interrupted"; "Caveat: The messages below";
    "This session is being continued from a previous conversation" ]

let tag name s =
  let re = Str.regexp (Printf.sprintf "<%s>\\([^<]*\\)</%s>" name name) in
  match Str.search_forward re s 0 with _ -> Str.matched_group 1 s | exception Not_found -> ""

let rec drop_block name s =
  let o = Str.regexp_string ("<" ^ name ^ ">") and c = "</" ^ name ^ ">" in
  match Str.search_forward o s 0 with
  | exception Not_found -> s
  | i -> (
    match Str.search_forward (Str.regexp_string c) s i with
    | exception Not_found -> String.sub s 0 i
    | k ->
      let e = k + String.length c in
      drop_block name (String.sub s 0 i ^ String.sub s e (String.length s - e)))

(* what the user really typed, or "" *)
let typed s =
  let s = String.trim (drop_block "system-reminder" s) in
  if List.exists (fun prefix -> String.starts_with ~prefix s) injected then ""
  else if String.starts_with ~prefix:"<command-" s then
    String.trim (tag "command-name" s ^ " " ^ tag "command-args" s)
  else s

let squash s = String.trim (Str.global_replace (Str.regexp "[ \t\r\n]+") " " s)

(* cut on a UTF-8 boundary: step back over continuation bytes *)
let rec boundary s i = if i > 0 && i < String.length s && Char.code s.[i] land 0xC0 = 0x80 then boundary s (i - 1) else i

(* long prompts are usually a paste with the request at one end, so keep both *)
let clip ~head ~tail s =
  let s = squash (redact s) in
  let n = String.length s in
  if n <= head + tail + 20 then s
  else
    let a = boundary s head and b = boundary s (n - tail) in
    Printf.sprintf "%s […%d chars…] %s" (String.sub s 0 a) (b - a) (String.sub s b (n - b))

(* --- reading --- *)

let json_lines file f =
  let zst = Filename.check_suffix file ".zst" in
  let ic = if zst then Unix.open_process_args_in "zstd" [| "zstd"; "-dcq"; file |] else open_in_bin file in
  let bad = ref 0 in
  let rec go () =
    match In_channel.input_line ic with
    | None -> ()
    | Some l ->
      (match J.from_string l with j -> f j | exception Yojson.Json_error _ -> if l <> "" then incr bad);
      go ()
  in
  go ();
  (if zst then match Unix.close_process_in ic with WEXITED 0 -> () | _ -> warn "zstd failed on %s" file else close_in ic);
  (* a session still being written may end on half a line *)
  if !bad > 1 then warn "%d unreadable lines in %s" !bad file

(* text blocks of a message whose content is a string or a list of blocks *)
let blocks content =
  match content with
  | `String s -> [ s ]
  | l ->
    items l
    |> List.filter_map (fun b ->
           match str (mem "type" b) with "text" | "input_text" | "output_text" -> Some (str (mem "text" b)) | _ -> None)

let turn at who content =
  let clean = match who with User -> typed | Assistant -> String.trim in
  match List.filter (( <> ) "") (List.map clean (blocks content)) with
  | [] -> None
  | l -> Some { at; who; text = String.concat "\n" l }

let read_file tool file step =
  let s = ref { tool; id = Filename.(remove_extension (basename file)); cwd = ""; title = ""; auto = false; turns = [] } in
  match json_lines file (fun j -> s := step !s j) with
  | () -> Some { !s with turns = List.rev !s.turns }
  | exception (Sys_error e | Unix.Unix_error (_, _, e)) -> warn "cannot read %s: %s" file e; None

let push s = function Some t -> { s with turns = t :: s.turns } | None -> s
let jsonl dir = List.filter (fun f -> Filename.check_suffix f ".jsonl" || Filename.check_suffix f ".jsonl.zst") (walk dir)

let claude_step s j =
  let flag k = mem k j = `Bool true in
  let msg who = push s (turn (utc (str (mem "timestamp" j))) who (path [ "message"; "content" ] j)) in
  match str (mem "type" j) with
  | "ai-title" when s.title = "" || not (String.starts_with ~prefix:"=" s.title) -> { s with title = str (mem "aiTitle" j) }
  | "custom-title" -> { s with title = "=" ^ str (mem "customTitle" j) }
  | "user" when not (flag "isMeta" || flag "isSidechain" || flag "isCompactSummary") && str (mem "promptSource" j) <> "system" ->
    let s = msg User in
    { s with cwd = either s.cwd (str (mem "cwd" j)); auto = s.auto || str (mem "entrypoint" j) = "sdk-cli" }
  | "assistant" when not (flag "isSidechain") -> msg Assistant
  | _ -> s

let claude home =
  let read tool files =
    files
    |> List.filter (fun f -> has "/projects/" f && not (has "/subagents/" f))
    |> List.filter_map (fun f -> read_file tool f claude_step)
    (* "=" marks a title the user chose, so a generated one never replaces it *)
    |> List.map (fun s ->
           if String.starts_with ~prefix:"=" s.title then { s with title = String.sub s.title 1 (String.length s.title - 1) } else s)
  in
  read "claude" (jsonl (Filename.concat (env_or "CLAUDE_CONFIG_DIR" (home ^ "/.claude")) "projects"))
  @ read "claude-desktop" (jsonl (home ^ "/Library/Application Support/Claude/local-agent-mode-sessions"))

let codex home =
  let root = env_or "CODEX_HOME" (home ^ "/.codex") in
  let names = Hashtbl.create 64 in
  let index = root ^ "/session_index.jsonl" in
  if Sys.file_exists index then
    json_lines index (fun j -> Hashtbl.replace names (str (mem "id" j)) (str (mem "thread_name" j)));
  let sub = ref false in
  let step s j =
    let p = mem "payload" j in
    match (str (mem "type" j), str (mem "type" p), str (mem "role" p)) with
    | "session_meta", _, _ ->
      (match mem "source" p with `Assoc _ -> sub := true | _ -> ());
      let id = either (str (mem "id" p)) s.id in
      { s with id; cwd = str (mem "cwd" p); auto = str (mem "source" p) = "exec";
        title = Option.value (Hashtbl.find_opt names id) ~default:"" }
    | "response_item", "message", (("user" | "assistant") as r) ->
      push s (turn (utc (str (mem "timestamp" j))) (if r = "user" then User else Assistant) (mem "content" p))
    | _ -> s
  in
  jsonl (root ^ "/sessions") @ jsonl (root ^ "/archived_sessions")
  |> List.filter_map (fun f ->
         sub := false;
         let s = read_file "codex" f step in
         if !sub then None else s)

(* Pi names a subagent run "<agent>#<8 hex digits>" *)
let subagent = Str.regexp (".*#" ^ String.concat "" (List.init 8 (fun _ -> "[0-9a-f]")) ^ "$")

let pi home =
  let root = env_or "PI_CODING_AGENT_DIR" (home ^ "/.pi/agent") ^ "/sessions" in
  let depth f = List.length (String.split_on_char '/' f) in
  let step s j =
    match (str (mem "type" j), str (path [ "message"; "role" ] j)) with
    | "session", _ -> { s with id = either (str (mem "id" j)) s.id; cwd = str (mem "cwd" j) }
    | "session_info", _ ->
      let title = str (mem "name" j) in
      { s with title; auto = Str.string_match subagent title 0 }
    | "message", (("user" | "assistant") as r) ->
      push s
        (turn (utc (str (mem "timestamp" j))) (if r = "user" then User else Assistant) (path [ "message"; "content" ] j))
    | _ -> s
  in
  jsonl root
  |> List.filter_map (fun f ->
         read_file "pi" f step
         (* sessions/<project>/<file>; anything nested deeper belongs to a subagent *)
         |> Option.map (fun s -> { s with auto = s.auto || depth f > depth root + 2 }))

let sqlite db sql =
  if not (Sys.file_exists db) then []
  else
    let ic = Unix.open_process_args_in "sqlite3" [| "sqlite3"; "-readonly"; "-json"; db; sql |] in
    let out = In_channel.input_all ic in
    match (Unix.close_process_in ic, String.trim out) with
    | WEXITED 0, "" -> []
    | WEXITED 0, s -> items (J.from_string s)
    | _ -> warn "sqlite3 could not read %s" db; []

(* rows: id, cwd, title, role, at (seconds), text; ordered by session then time *)
let from_rows tool rows =
  let order = ref [] and tbl = Hashtbl.create 64 in
  List.iter
    (fun r ->
      let id = str (mem "id" r) in
      let s =
        match Hashtbl.find_opt tbl id with
        | Some s -> s
        | None ->
          order := id :: !order;
          { tool; id; cwd = str (mem "cwd" r); title = str (mem "title" r); auto = false; turns = [] }
      in
      let who = if str (mem "role" r) = "user" then User else Assistant in
      Hashtbl.replace tbl id (push s (turn (num (mem "at" r)) who (mem "text" r))))
    rows;
  List.rev_map (fun id -> let s = Hashtbl.find tbl id in { s with turns = List.rev s.turns }) !order

let opencode home =
  sqlite (env_or "XDG_DATA_HOME" (home ^ "/.local/share") ^ "/opencode/opencode.db")
    {|select s.id, s.directory cwd, s.title, json_extract(m.data,'$.role') role,
             p.time_created/1000.0 at, json_extract(p.data,'$.text') text
      from part p join message m on m.id = p.message_id join session s on s.id = p.session_id
      where s.parent_id is null and json_extract(p.data,'$.type') = 'text'
        and coalesce(json_extract(p.data,'$.synthetic'),0) = 0
      order by s.id, p.time_created, p.id|}
  |> from_rows "opencode"

(* each Hermes profile has its own state.db. A parent_session_id is kept: it
   links a compressed session to its continuation *)
let hermes home =
  let root = env_or "HERMES_HOME" (home ^ "/.hermes") in
  let profiles = root ^ "/profiles" in
  let dirs = try Array.to_list (Sys.readdir profiles) |> List.sort compare with Sys_error _ -> [] in
  root :: List.map (Filename.concat profiles) dirs
  |> List.concat_map (fun d ->
         sqlite (d ^ "/state.db")
           {|select s.id, coalesce(s.cwd,'') cwd, coalesce(s.title,'') title, m.role, m.timestamp at, m.content text
             from messages m join sessions s on s.id = m.session_id
             where m.role in ('user','assistant') and m.content is not null
               and s.source not in ('subagent','cron','kanban')
             order by s.id, m.timestamp, m.id|}
         |> from_rows "hermes")

(* one JSON file per session; messages carry no time, so they all get the
   session's creation date, a millisecond apart to keep their order *)
let continue_dev home =
  let dir = env_or "CONTINUE_GLOBAL_DIR" (home ^ "/.continue") ^ "/sessions" in
  let load f =
    try J.from_file f with Sys_error e | Yojson.Json_error e -> warn "cannot read %s: %s" f e; `Null
  in
  let index = dir ^ "/sessions.json" in
  if not (Sys.file_exists index) then []
  else
    items (load index)
    |> List.map (fun e ->
           let id = str (mem "sessionId" e) in
           let j = load (Filename.concat dir (id ^ ".json")) in
           let date = match mem "dateCreated" e with `String d -> Option.value (float_of_string_opt d) ~default:0. | n -> num n in
           let turns =
             items (mem "history" j)
             |> List.mapi (fun i h ->
                    let at = (date +. float_of_int i) /. 1000. and content = path [ "message"; "content" ] h in
                    match str (path [ "message"; "role" ] h) with
                    | "user" -> turn at User content
                    | "assistant" -> turn at Assistant content
                    | _ -> None)
             |> List.filter_map Fun.id
           in
           { tool = "continue"; id; cwd = str (mem "workspaceDirectory" e); title = str (mem "title" e); auto = false; turns })

let readers = [ ("claude", claude); ("codex", codex); ("opencode", opencode); ("pi", pi); ("hermes", hermes); ("continue", continue_dev) ]

(* stores we know about but cannot read, so the story can admit the gap *)
let unread home =
  List.filter
    (fun p -> Sys.file_exists (home ^ "/" ^ p))
    [ ".gemini/tmp"; ".copilot/session-state"; ".cline/data/tasks"; ".local/share/goose/sessions";
      ".local/share/amp"; ".openclaw"; "Library/Application Support/Cursor/User/globalStorage/state.vscdb" ]

(* --- digest --- *)

let prompts s = List.filter (fun t -> t.who = User) s.turns
let started s = match prompts s with t :: _ -> t.at | [] -> 0.

(* resumed and forked sessions copy the history of the original: keep each prompt once *)
let dedupe sessions =
  let seen = Hashtbl.create 4096 in
  sessions
  |> List.map (fun s ->
         { s with
           turns =
             List.filter
               (fun t ->
                 let k = (s.tool, t.at, t.text) in
                 if Hashtbl.mem seen k then false else (Hashtbl.add seen k (); true))
               s.turns })
  |> List.filter (fun s -> prompts s <> [])

let render home s =
  let b = Buffer.create 1024 in
  let ps = prompts s in
  let t0 = started s in
  let cwd =
    if String.starts_with ~prefix:home s.cwd then "~" ^ String.sub s.cwd (String.length home) (String.length s.cwd - String.length home)
    else either s.cwd "(no folder)"
  in
  Printf.bprintf b "### %s %s · %s%s · %s · %s\nid %s · %d prompts\n" (day t0) (clock t0) s.tool (if s.auto then " · scripted" else "") cwd
    (either (clip ~head:100 ~tail:0 s.title) "untitled") s.id (List.length ps);
  (* "yes", "ok", "1": they carry no story, only the opening prompt is kept whatever its length *)
  let shown, short = List.partition (fun t -> t.at = t0 || String.length t.text > 12) ps in
  List.iter
    (fun t ->
      let d = if day t.at = day t0 then "" else day t.at ^ " " in
      Printf.bprintf b "- %s%s > %s\n" d (clock t.at) (if s.auto then clip ~head:120 ~tail:80 t.text else clip ~head:280 ~tail:120 t.text))
    shown;
  if short <> [] then Printf.bprintf b "(+%d short replies)\n" (List.length short);
  (match List.rev s.turns |> List.find_opt (fun t -> t.who = Assistant) with
  | Some t -> Printf.bprintf b "= last answer: %s\n" (if s.auto then clip ~head:120 ~tail:80 t.text else clip ~head:200 ~tail:150 t.text)
  | None -> ());
  Buffer.add_char b '\n';
  Buffer.contents b

(* small enough for one Read call *)
let part_bytes = 45_000

let parts home sessions =
  let flush month n buf acc = if Buffer.length buf = 0 then acc else (Printf.sprintf "%s-%02d.md" month n, Buffer.contents buf) :: acc in
  let buf = Buffer.create part_bytes in
  let month, n, acc =
    List.fold_left
      (fun (month, n, acc) s ->
        let m = String.sub (day (started s)) 0 7 and txt = render home s in
        let month, n, acc =
          if m <> month then (let acc = flush month n buf acc in Buffer.clear buf; (m, 1, acc))
          else if Buffer.length buf > 0 && Buffer.length buf + String.length txt > part_bytes then (
            let acc = flush month n buf acc in Buffer.clear buf; (month, n + 1, acc))
          else (month, n, acc)
        in
        Buffer.add_string buf txt;
        (month, n, acc))
      ("", 1, []) sessions
  in
  List.rev (flush month n buf acc)

let rec mkdir_p d =
  if not (Sys.file_exists d) then (mkdir_p (Filename.dirname d); Unix.mkdir d 0o700)

let read_all f = In_channel.with_open_bin f In_channel.input_all

(* unchanged parts keep their mtime, so their notes stay valid *)
let save out ps =
  let dir = out ^ "/parts" in
  mkdir_p dir; mkdir_p (out ^ "/notes");
  Array.iter (fun f -> if not (List.mem_assoc f ps) then Sys.remove (Filename.concat dir f)) (Sys.readdir dir);
  List.iter
    (fun (f, txt) ->
      let p = Filename.concat dir f in
      if not (Sys.file_exists p && read_all p = txt) then
        Out_channel.with_open_gen [ Open_wronly; Open_creat; Open_trunc; Open_binary ] 0o600 p (fun oc -> output_string oc txt))
    ps

let pending out =
  let dir = out ^ "/parts" in
  let mtime f = (Unix.stat f).st_mtime in
  Sys.readdir dir |> Array.to_list |> List.sort compare
  |> List.filter (fun f ->
         let n = out ^ "/notes/" ^ f in
         (not (Sys.file_exists n)) || mtime n < mtime (Filename.concat dir f))

type opts = { since : string; until : string; project : string }

let collect home o =
  let all =
    List.concat_map (fun (_, read) -> read home) readers
    |> List.filter (fun s -> prompts s <> [])
    |> List.stable_sort (fun a b -> compare (started a) (started b))
    |> dedupe
  in
  let within t = let d = day t.at in (o.since = "" || d >= o.since) && (o.until = "" || d <= o.until) in
  all
    |> List.filter (fun s -> has (String.lowercase_ascii o.project) (String.lowercase_ascii s.cwd))
    |> List.map (fun s -> { s with turns = List.filter within s.turns })
    |> List.filter (fun s -> prompts s <> [])
    |> List.stable_sort (fun a b -> compare (started a) (started b))

let digest home out o =
  let kept = collect home o in
  let ps = parts home kept in
  save out ps;
  print_endline "tool            sessions  scripted  prompts  first       last";
  List.iter
    (fun tool ->
      match List.filter (fun s -> s.tool = tool) kept with
      | [] -> Printf.printf "%-15s none found\n" tool
      | l ->
        let ats = List.concat_map (fun s -> List.map (fun t -> t.at) (prompts s)) l in
        Printf.printf "%-15s %8d %9d %8d  %s  %s\n" tool (List.length l) (List.length (List.filter (fun s -> s.auto) l)) (List.length ats)
          (day (List.fold_left min infinity ats)) (day (List.fold_left max 0. ats)))
    [ "claude"; "claude-desktop"; "codex"; "opencode"; "pi"; "hermes"; "continue" ];
  (match unread home with [] -> () | l -> Printf.printf "found but not supported: %s\n" (String.concat ", " l));
  Printf.printf "parts: %d (%d KB) in %s/parts, %d without up-to-date notes\n" (List.length ps)
    (List.fold_left (fun n (_, t) -> n + String.length t) 0 ps / 1024) out (List.length (pending out))

(* --- selftest: one tiny store per tool --- *)

let selftest () =
  let check name b = if not b then (prerr_endline ("FAIL " ^ name); exit 1) in
  check "utc" (utc "2026-03-01T00:00:01.500Z" = 1772323201.5);
  check "redact" (not (has "abcdef123456" (redact "token=abcdef1234567890 ghp_abcdef1234567890abcd")));
  check "redact keeps prose" (redact "count the tokens: fast" = "count the tokens: fast");
  check "clip is valid utf-8" (String.is_valid_utf_8 (clip ~head:3 ~tail:3 (String.concat "" (List.init 60 (fun _ -> "é")))));
  check "reminder" (typed "<system-reminder>x</system-reminder>hello" = "hello");
  check "command" (typed "<command-message>a</command-message><command-name>/loop</command-name><command-args>5m</command-args>" = "/loop 5m");
  let home = Filename.temp_dir "prompt-story" "" in
  List.iter (fun v -> Unix.putenv v "") [ "CLAUDE_CONFIG_DIR"; "CODEX_HOME"; "PI_CODING_AGENT_DIR"; "XDG_DATA_HOME"; "HERMES_HOME"; "CONTINUE_GLOBAL_DIR" ];
  let write rel lines =
    let p = Filename.concat home rel in
    mkdir_p (Filename.dirname p);
    Out_channel.with_open_bin p (fun oc -> List.iter (fun l -> output_string oc (l ^ "\n")) lines)
  in
  let user d txt = Printf.sprintf {|{"type":"user","timestamp":"2026-01-%02dT12:00:00Z","cwd":"/w/a","message":{"content":"%s"}}|} d txt in
  write ".claude/projects/a/1.jsonl"
    [ user 1 "claude one"; {|{"type":"user","isMeta":true,"timestamp":"2026-01-01T12:00:00Z","message":{"content":"meta"}}|};
      {|{"type":"assistant","timestamp":"2026-01-01T12:01:00Z","message":{"content":[{"type":"text","text":"done"}]}}|}; "{half" ];
  write ".claude/projects/a/2.jsonl" [ user 1 "claude one"; user 2 "claude two" ];
  write ".claude/projects/a/1/subagents/x.jsonl" [ user 1 "subagent" ];
  write ".claude/projects/a/3.jsonl"
    [ {|{"type":"user","entrypoint":"sdk-cli","timestamp":"2026-01-01T12:00:00Z","message":{"content":"scripted"}}|} ];
  let codex id source txt =
    write (Printf.sprintf ".codex/sessions/2026/%s.jsonl" id)
      [ Printf.sprintf {|{"type":"session_meta","payload":{"id":"%s","cwd":"/w/b","source":%s}}|} id source;
        {|{"type":"response_item","timestamp":"2026-01-03T12:00:00Z","payload":{"type":"message","role":"user","content":[{"type":"input_text","text":"<environment_context>x"}]}}|};
        Printf.sprintf {|{"type":"response_item","timestamp":"2026-01-03T12:00:00Z","payload":{"type":"message","role":"user","content":[{"type":"input_text","text":"%s"}]}}|} txt ]
  in
  codex "c1" {|"cli"|} "codex one"; codex "c2" {|{"subagent":"x"}|} "codex sub";
  check "zstd" (Sys.command (Filename.quote_command "zstd" [ "-q"; "--rm"; home ^ "/.codex/sessions/2026/c1.jsonl" ]) = 0);
  let pi_msg = {|{"type":"message","timestamp":"2026-01-04T12:00:00Z","message":{"role":"user","content":[{"type":"text","text":"pi one"}]}}|} in
  write ".pi/agent/sessions/p/1.jsonl" [ {|{"type":"session","id":"p1","cwd":"/w/c"}|}; pi_msg ];
  write ".pi/agent/sessions/p/p1/2.jsonl" [ {|{"type":"session","id":"p2","cwd":"/w/c"}|}; pi_msg; {|{"type":"message","timestamp":"2026-01-04T14:00:00Z","message":{"role":"user","content":"nested"}}|} ];
  write ".pi/agent/sessions/p/3.jsonl"
    [ {|{"type":"session","id":"p3","cwd":"/w/c"}|}; {|{"type":"session_info","name":"general-purpose#1d32ca1f"}|};
      {|{"type":"message","timestamp":"2026-01-04T13:00:00Z","message":{"role":"user","content":"brief"}}|} ];
  let db rel sql =
    mkdir_p (Filename.dirname (home ^ "/" ^ rel));
    check rel (Sys.command (Filename.quote_command "sqlite3" [ home ^ "/" ^ rel; sql ]) = 0)
  in
  db ".local/share/opencode/opencode.db"
    {|create table session(id,parent_id,directory,title); create table message(id,data); create table part(id,message_id,session_id,time_created,data);
      insert into session values('o1',null,'/w/d','t'),('o2','o1','/w/d','t'); insert into message values('m','{"role":"user"}');
      insert into part values('1','m','o1',1767614400000,'{"type":"text","text":"opencode one"}'),('2','m','o1',1767614400000,'{"type":"text","text":"syn","synthetic":true}'),('3','m','o2',1767614400000,'{"type":"text","text":"sub"}');|};
  let hermes p src txt =
    db p (Printf.sprintf {|create table sessions(id,source,cwd,title); create table messages(id integer primary key,session_id,role,content,timestamp);
      insert into sessions values('h1','%s',null,null); insert into messages values(1,'h1','user','%s',1767700800.5);|} src txt)
  in
  hermes ".hermes/state.db" "telegram" "hermes one"; hermes ".hermes/profiles/work/state.db" "cron" "hermes cron";
  let none = { since = ""; until = ""; project = "" } in
  let texts kept = List.concat_map (fun s -> List.map (fun t -> t.text) (prompts s)) kept in
  let expect name got want = check (Printf.sprintf "%s: got [%s]" name (String.concat "; " got)) (got = want) in
  write ".continue/sessions/sessions.json" [ {|[{"sessionId":"k1","title":"t","dateCreated":"1767787200000","workspaceDirectory":"/w/e"}]|} ];
  write ".continue/sessions/k1.json"
    [ {|{"history":[{"message":{"role":"user","content":[{"type":"text","text":"continue one"}]}},{"message":{"role":"assistant","content":"ok"}}]}|} ];
  expect "collect" (texts (collect home none)) [ "claude one"; "scripted"; "claude two"; "codex one"; "pi one"; "brief"; "nested"; "opencode one"; "hermes one"; "continue one" ];
  check "auto" (List.length (List.filter (fun s -> s.auto) (collect home none)) = 3);
  expect "filters" (texts (collect home { since = "2026-01-02"; until = "2026-01-04"; project = "/W/" })) [ "claude two"; "codex one"; "pi one"; "brief"; "nested" ];
  let out = home ^ "/out" in
  let ps = parts home (collect home none) in
  save out ps;
  expect "pending" (pending out) [ "2026-01-01.md" ];
  Unix.sleepf 0.02;
  write "out/notes/2026-01-01.md" [ "n" ];
  save out ps;
  expect "notes stay valid" (pending out) [];
  ignore (Sys.command (Filename.quote_command "rm" [ "-rf"; home ]));
  print_endline "selftest ok"

let () =
  let fail () = prerr_endline usage; exit 2 in
  let date d = if Str.string_match (Str.regexp "^[0-9][0-9][0-9][0-9]-[0-9][0-9]-[0-9][0-9]$") d 0 then d else fail () in
  let rec opts o = function
    | [] -> o
    | "--since" :: d :: r -> opts { o with since = date d } r
    | "--until" :: d :: r -> opts { o with until = date d } r
    | "--project" :: p :: r -> opts { o with project = p } r
    | _ -> fail ()
  in
  match List.tl (Array.to_list Sys.argv) with
  | "digest" :: out :: r when not (String.starts_with ~prefix:"-" out) ->
    digest (Sys.getenv "HOME") out (opts { since = ""; until = ""; project = "" } r)
  | [ "pending"; out ] -> List.iter print_endline (pending out)
  | [ "selftest" ] -> selftest ()
  | _ -> fail ()
