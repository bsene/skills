(* Lists Claude Code and Pi sessions, redacted, and renders a status board.
   Agent stores are only ever read; output goes to ~/.local/share/session-triage. *)
open Yojson.Safe.Util

let home = Sys.getenv "HOME"
let ( / ) = Filename.concat
let out = home / ".local/share/session-triage"
let stores = [ "claude", ".claude/projects"; "pi", ".pi/agent/sessions" ]

let secret =
  Re.Pcre.re
    {|-----BEGIN [A-Z ]*PRIVATE KEY-----[\s\S]*|(sk-|ghp_|gho_|github_pat_|xox[abprs]-|AKIA|AIza)[A-Za-z0-9_\-]{8,}|eyJ[A-Za-z0-9_\-]+\.[A-Za-z0-9_\-]+\.[A-Za-z0-9_\-]+|[Bb]earer +[A-Za-z0-9._\-]{8,}|([Pp]assword|PASSWORD|[Ss]ecret|SECRET|[Tt]oken|TOKEN|[Aa]pi_?[Kk]ey|API_KEY)["']? *[:=] *[^ \n]+|[A-Za-z0-9._+\-]+@[A-Za-z0-9\-]+\.[A-Za-z.]{2,}|://[^/ \n:]+:[^@ \n]+@|}
  |> Re.compile

let redact = Re.replace_string secret ~by:"[redacted]"

(* Redact before cutting, so a secret cannot be split by the cut. UTF-8 safe. *)
let clip ?(tail = false) n s =
  let s = redact (String.trim s) in
  let len = String.length s in
  if len <= n then s
  else
    let cont i = i < len && Char.code s.[i] land 0xC0 = 0x80 in
    let rec fix i = if cont i then fix (i + 1) else i in
    if tail then let i = fix (len - n) in String.sub s i (len - i)
    else String.sub s 0 (fix n)

let text_of = function
  | `String s -> s
  | `List l ->
      List.filter_map
        (fun b -> if member "type" b = `String "text" then Some (to_string (member "text" b)) else None)
        l
      |> String.concat "\n"
  | _ -> ""

(* Harness-injected user turns (reminders, slash-command wrappers) start with '<'. *)
let real_prompt s = String.trim s <> "" && (String.trim s).[0] <> '<'

let parse lines =
  let cwd = ref "" and first = ref "" and last_user = ref "" and last_agent = ref "" and ok = ref 0 in
  Seq.iter
    (fun line ->
      try
        let j = Yojson.Safe.from_string line in
        incr ok;
        (match member "cwd" j with `String c -> cwd := c | _ -> ());
        let m = member "message" j in
        if m <> `Null && member "isMeta" j <> `Bool true then
          let t = text_of (member "content" m) in
          match member "role" m with
          | `String "user" when real_prompt t ->
              if !first = "" then first := t;
              last_user := t
          | `String "assistant" when String.trim t <> "" -> last_agent := t
          | _ -> ()
      with Yojson.Json_error _ | Type_error _ -> ())
    lines;
  if !ok = 0 then None
  else
    Some
      [ "project", `String !cwd;
        "first_prompt", `String (clip 300 !first);
        "last_prompt", `String (clip 300 !last_user);
        "last_reply", `String (clip ~tail:true 600 !last_agent) ]

let ls d = if Sys.file_exists d && Sys.is_directory d then Array.to_list (Sys.readdir d) else []

(* Depth is exactly <store>/<project>/<file>.jsonl: deeper files are sub-agent runs. *)
let files root =
  ls root
  |> List.concat_map (fun p ->
         ls (root / p)
         |> List.filter_map (fun f ->
                if Filename.check_suffix f ".jsonl" then Some (root / p / f) else None))

let read_jsonl path =
  if not (Sys.file_exists path) then []
  else
    In_channel.with_open_bin path In_channel.input_all
    |> String.split_on_char '\n'
    |> List.filter_map (fun l ->
           try Some (Yojson.Safe.from_string l) with Yojson.Json_error _ -> None)

let str k j = match member k j with `String s -> s | _ -> ""
let num k j = match member k j with `Float f -> f | `Int i -> float i | _ -> 0.

let table key rows =
  let h = Hashtbl.create 512 in
  List.iter (fun j -> Hashtbl.replace h (str key j) j) rows;
  h

let index () = read_jsonl (out / "index.jsonl")
let labels () = table "id" (read_jsonl (out / "labels.jsonl"))

let labelled ls r =
  match Hashtbl.find_opt ls (str "id" r) with
  | Some l when num "mtime" l = num "mtime" r -> Some l
  | _ -> None

let scan days =
  let since = Unix.time () -. (float days *. 86400.) in
  let old = table "id" (index ()) and ls = labels () and todo = ref [] in
  List.iter
    (fun (agent, dir) ->
      if not (Sys.file_exists (home / dir)) then Printf.eprintf "%s: not found\n" agent
      else
        List.iter
          (fun path ->
            try
              let mtime = Float.round (Unix.stat path).st_mtime in
              let id = agent ^ ":" ^ Filename.chop_suffix (Filename.basename path) ".jsonl" in
              let cached = Hashtbl.find_opt old id in
              if mtime >= since && Option.map (num "mtime") cached <> Some mtime then
                In_channel.with_open_bin path (fun ic ->
                    let rec lines () =
                      match In_channel.input_line ic with
                      | Some l -> Seq.Cons (l, lines)
                      | None -> Seq.Nil
                    in
                    match parse lines with
                    | Some fields ->
                        Hashtbl.replace old id
                          (`Assoc (("id", `String id) :: ("mtime", `Float mtime) :: fields))
                    | None -> Printf.eprintf "skipped (unreadable): %s\n" path);
              match Hashtbl.find_opt old id with
              | Some r when mtime >= since && str "first_prompt" r <> "" && labelled ls r = None ->
                  todo := r :: !todo
              | _ -> ()
            with Sys_error e | Unix.Unix_error (_, e, _) -> Printf.eprintf "skipped: %s %s\n" path e)
          (files (home / dir)))
    stores;
  List.iter
    (fun d -> if not (Sys.file_exists d) then Unix.mkdir d 0o700)
    [ home / ".local"; home / ".local/share"; out ];
  Out_channel.with_open_gen [ Open_wronly; Open_creat; Open_trunc ] 0o600 (out / "index.jsonl")
    (fun oc -> Hashtbl.iter (fun _ r -> output_string oc (Yojson.Safe.to_string r ^ "\n")) old);
  List.sort (fun a b -> compare (num "mtime" b) (num "mtime" a)) !todo
  |> List.iter (fun r -> print_endline (Yojson.Safe.to_string r));
  Printf.eprintf "%d to classify\n" (List.length !todo)

let cell s = String.map (function '|' | '\n' | '\r' -> ' ' | c -> c) (redact s)

let board days =
  let now = Unix.time () and ls = labels () in
  let rows =
    index ()
    |> List.filter (fun r -> str "first_prompt" r <> "" && num "mtime" r >= now -. (float days *. 86400.))
    |> List.map (fun r ->
           match labelled ls r with
           | Some l -> (str "status" l, str "topic" l, str "reason" l, r)
           | None -> ("unclassified", "", "", r))
    |> List.filter (fun (s, _, _, _) -> s <> "noise")
    |> List.sort (fun (_, a, _, x) (_, b, _, y) -> compare (a, num "mtime" y) (b, num "mtime" x))
  in
  print_endline "# Session board";
  List.iter
    (fun status ->
      match List.filter (fun (s, _, _, _) -> s = status) rows with
      | [] -> ()
      | group ->
          Printf.printf "\n## %s (%d)\n\n| Topic | Project | Last activity | Why | Session |\n|---|---|---|---|---|\n"
            status (List.length group);
          List.iter
            (fun (_, topic, reason, r) ->
              let t = Unix.localtime (num "mtime" r) in
              let stale = if status <> "done" && now -. num "mtime" r > 30. *. 86400. then " (stale)" else "" in
              Printf.printf "| %s | %s | %04d-%02d-%02d%s | %s | `%s` |\n" (cell topic)
                (cell (Filename.basename (str "project" r)))
                (t.tm_year + 1900) (t.tm_mon + 1) t.tm_mday stale (cell reason) (str "id" r))
            group)
    [ "pending"; "in progress"; "todo"; "done"; "unclassified" ]

let selftest () =
  let fake = "sk-" ^ String.make 20 'a' in
  assert (redact ("k " ^ fake) = "k [redacted]");
  assert (redact ("me" ^ "@example.org") = "[redacted]");
  assert (clip 2 "aé" = "aé" || String.is_valid_utf_8 (clip 2 "aé"));
  let msg role t = Printf.sprintf {|{"cwd":"/x","message":{"role":"%s","content":"%s"}}|} role t in
  let r = `Assoc (Option.get (parse (List.to_seq [ "broken"; msg "user" "<reminder>"; msg "user" "fix it"; msg "assistant" "Push?" ]))) in
  assert (str "first_prompt" r = "fix it" && str "last_reply" r = "Push?");
  assert (parse (List.to_seq [ "broken" ]) = None);
  print_endline "ok"

let () =
  let days d = match Sys.argv with [| _; _; n |] -> int_of_string n | _ -> d in
  match if Array.length Sys.argv > 1 then Sys.argv.(1) else "" with
  | "scan" -> scan (days 14)
  | "board" -> board (days 14)
  | "selftest" -> selftest ()
  | _ -> prerr_endline "usage: session_scan scan|board [days] | selftest"; exit 2
