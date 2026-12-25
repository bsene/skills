(* Core of the video-transcripts skill. Source-agnostic: it only knows the two
   ports adapters emit (references/port.md) and reads them from any saved tool
   output — a session .jsonl, a persisted tool-result .json, or plain text. *)

let usage =
  {|transcripts ids FILE...            print the video ids of the longest VIDEO-LIST found
transcripts save OUT_DIR [--ids IDS] FILE...
                                   write one Markdown file per TRANSCRIPT-CAPTURE, never overwriting;
                                   with IDS, only captures whose id is listed (other runs share the logs)
transcripts audit OUT_DIR [IDS]    flag suspicious files; with IDS, list the ids still missing
transcripts selftest               run the built-in checks|}

(* --- reading ports out of arbitrary files --- *)

let rec strings acc = function
  | `String s -> s :: acc
  | `List l -> List.fold_left strings acc l
  | `Assoc kv -> List.fold_left (fun a (_, v) -> strings a v) acc kv
  | _ -> acc

(* each string is searched on its own, so a capture never bleeds into the next *)
let texts_of_file path =
  let s = In_channel.with_open_bin path In_channel.input_all in
  match Yojson.Safe.from_string s with
  | j -> strings [] j
  | exception Yojson.Json_error _ ->
    let docs =
      String.split_on_char '\n' s
      |> List.filter_map (fun l -> try Some (Yojson.Safe.from_string l) with Yojson.Json_error _ -> None)
    in
    if docs = [] then [ s ] else List.fold_left strings [] docs

(* a port is "<MARKER>\n<one-line JSON>"; malformed payloads (e.g. the adapter's
   own source quoted in a transcript) are skipped *)
let payloads marker files =
  let re = Str.regexp_string (marker ^ "\n") in
  let rec scan s from acc =
    match Str.search_forward re s from with
    | exception Not_found -> acc
    | i ->
      let start = i + String.length marker + 1 in
      let stop = Option.value (String.index_from_opt s start '\n') ~default:(String.length s) in
      let line = String.sub s start (stop - start) in
      let acc =
        (* the marker also appears in adapter source and docs; only {"port" lines are payloads *)
        if not (String.starts_with ~prefix:{|{"port"|} line) then acc
        else match Yojson.Safe.from_string line with
        | j -> j :: acc
        | exception Yojson.Json_error _ ->
          prerr_endline ("skipped malformed " ^ marker ^ " payload (truncated? re-read the page with a larger max_chars)");
          acc
      in
      scan s stop acc
  in
  List.concat_map (fun f -> List.concat_map (fun s -> scan s 0 []) (texts_of_file f)) files

(* --- domain --- *)

type item = Chapter of string | Segment of int * string

type capture = {
  source : string; id : string; url : string; title : string; channel : string;
  upload_date : string; duration_s : int; language : string; generated : bool;
  items : item list;
}

let capture_of_json j =
  let open Yojson.Safe.Util in
  let str k = member k j |> to_string in
  let item it =
    match member "chapter" it with
    | `String c -> Chapter c
    | _ -> Segment (member "t" it |> to_int, member "text" it |> to_string)
  in
  if member "port" j <> `String "transcript-capture/1" then None
  else
    try
      Some { source = str "source"; id = str "id"; url = str "url"; title = str "title";
             channel = str "channel"; upload_date = str "upload_date";
             duration_s = member "duration_s" j |> to_int; language = str "language";
             generated = member "generated" j |> to_bool;
             items = member "items" j |> to_list |> List.map item }
    with Type_error _ -> None

let segments c = List.length (List.filter (function Segment _ -> true | Chapter _ -> false) c.items)

let clock s =
  if s >= 3600 then Printf.sprintf "%d:%02d:%02d" (s / 3600) (s / 60 mod 60) (s mod 60)
  else Printf.sprintf "%d:%02d" (s / 60) (s mod 60)

let seconds_of_clock t =
  String.split_on_char ':' t |> List.fold_left (fun a n -> (a * 60) + int_of_string (String.trim n)) 0

(* ASCII-fold the UTF-8 Latin-1 letters (C3 xx: French accents and friends);
   every other non-alphanumeric run becomes one '-' *)
let fold_c3 b =
  match Char.code b with
  | c when (c >= 0x80 && c <= 0x85) || (c >= 0xa0 && c <= 0xa5) -> "a"
  | 0x87 | 0xa7 -> "c"
  | c when (c >= 0x88 && c <= 0x8b) || (c >= 0xa8 && c <= 0xab) -> "e"
  | c when (c >= 0x8c && c <= 0x8f) || (c >= 0xac && c <= 0xaf) -> "i"
  | 0x91 | 0xb1 -> "n"
  | c when (c >= 0x92 && c <= 0x96) || (c >= 0xb2 && c <= 0xb6) -> "o"
  | c when (c >= 0x99 && c <= 0x9c) || (c >= 0xb9 && c <= 0xbc) -> "u"
  | 0x9d | 0xbd | 0xbf -> "y"
  | _ -> "-"

let slug title =
  let b = Buffer.create (String.length title) in
  let n = String.length title in
  let rec go i =
    if i < n then
      match title.[i] with
      | ('a' .. 'z' | '0' .. '9') as c -> Buffer.add_char b c; go (i + 1)
      | 'A' .. 'Z' as c -> Buffer.add_char b (Char.lowercase_ascii c); go (i + 1)
      | '\xc3' when i + 1 < n -> Buffer.add_string b (fold_c3 title.[i + 1]); go (i + 2)
      (* combining accents U+0300–U+036F (decomposed titles: e + U+0301): drop them *)
      | '\xcc' when i + 1 < n -> go (i + 2)
      | '\xcd' when i + 1 < n && title.[i + 1] <= '\xaf' -> go (i + 2)
      | _ -> Buffer.add_char b '-'; go (i + 1)
  in
  go 0;
  let parts = String.split_on_char '-' (Buffer.contents b) |> List.filter (( <> ) "") in
  let s = String.concat "-" parts in
  if String.length s > 100 then String.sub s 0 100 else s

let file_name c = c.upload_date ^ "-" ^ slug c.title ^ ".md"

let quote s =
  let b = Buffer.create (String.length s) in
  String.iter (function '"' | '\\' as ch -> Buffer.add_char b '\\'; Buffer.add_char b ch | ch -> Buffer.add_char b ch) s;
  "\"" ^ Buffer.contents b ^ "\""

let today () =
  let t = Unix.localtime (Unix.time ()) in
  Printf.sprintf "%04d-%02d-%02d" (t.tm_year + 1900) (t.tm_mon + 1) t.tm_mday

let render ~extracted c =
  let language =
    if c.generated then Printf.sprintf "%s (%s transcript, auto-generated — contains ASR errors)" c.language c.source
    else Printf.sprintf "%s (%s transcript)" c.language c.source
  in
  let header =
    [ "---"; "title: " ^ quote c.title; "channel: " ^ quote c.channel; "upload_date: " ^ c.upload_date;
      "duration: " ^ quote (clock c.duration_s); "url: " ^ c.url;
      "segments: " ^ string_of_int (segments c); "extracted: " ^ extracted; "language: " ^ language;
      "---"; ""; "# " ^ c.title; "" ]
  in
  let body =
    List.map (function
        | Chapter t -> "\n## " ^ t ^ "\n"
        | Segment (t, text) -> "[" ^ clock t ^ "] " ^ text) c.items
  in
  String.concat "\n" (header @ body) ^ "\n"

(* --- existing files: identity is the url header, not the file name --- *)

let md_files dir =
  Sys.readdir dir |> Array.to_list |> List.filter (fun f -> Filename.check_suffix f ".md")
  |> List.sort compare |> List.map (Filename.concat dir)

let header_value lines key =
  let p = key ^ ": " in
  List.find_map (fun l ->
      if String.starts_with ~prefix:p l then
        let v = String.sub l (String.length p) (String.length l - String.length p) in
        Some (if String.length v >= 2 && v.[0] = '"' then String.sub v 1 (String.length v - 2) else v)
      else None) lines

let file_lines f = In_channel.with_open_bin f In_channel.input_all |> String.split_on_char '\n'

let existing_urls dir =
  List.filter_map (fun f -> header_value (file_lines f) "url") (md_files dir)

let url_has_id url id =
  let suffix = "v=" ^ id in
  String.ends_with ~suffix url || String.ends_with ~suffix:("/" ^ id) url

(* --- commands --- *)

let ids files =
  let lists =
    payloads "VIDEO-LIST v1" files
    |> List.filter_map (fun j ->
        let open Yojson.Safe.Util in
        try Some (member "channel" j |> to_string, member "ids" j |> to_list |> List.map to_string)
        with Type_error _ -> None)
  in
  match List.sort (fun (_, a) (_, b) -> compare (List.length b) (List.length a)) lists with
  | [] -> prerr_endline "no VIDEO-LIST v1 found"; exit 1
  | (channel, l) :: _ ->
    Printf.eprintf "%d ids from %s\n" (List.length l) channel;
    List.iter print_endline l

let save ?only out files =
  if not (Sys.file_exists out) then (Printf.eprintf "missing output dir %s\n" out; exit 1);
  let best = Hashtbl.create 97 in
  payloads "TRANSCRIPT-CAPTURE v1" files |> List.filter_map capture_of_json
  |> List.filter (fun c -> Option.fold ~none:true ~some:(List.mem c.id) only)
  |> List.iter (fun c ->
      match Hashtbl.find_opt best c.id with
      | Some b when segments b >= segments c -> ()
      | _ -> Hashtbl.replace best c.id c);
  let urls = existing_urls out and extracted = today () in
  let saved = ref 0 and present = ref 0 and none = ref 0 in
  Hashtbl.iter (fun _ c ->
      if List.exists (fun u -> url_has_id u c.id) urls then incr present
      else if segments c = 0 then (incr none; Printf.printf "no-transcript %s %s\n" c.id c.url)
      else begin
        let path = Filename.concat out (file_name c) in
        if Sys.file_exists path then (incr present; Printf.printf "name-clash %s %s\n" c.id path)
        else begin
          Out_channel.with_open_bin path (fun oc -> output_string oc (render ~extracted c));
          incr saved; Printf.printf "saved %s (%d segments)\n" (file_name c) (segments c)
        end
      end) best;
  Printf.printf "saved=%d already-present=%d no-transcript=%d\n" !saved !present !none

(* a file is suspicious when it is tiny, disagrees with its own segments header,
   or stops long before the video ends (cut-off capture, or a silent outro) *)
let audit out ids_file =
  let files = md_files out in
  let flagged = ref 0 in
  List.iter (fun f ->
      let lines = file_lines f in
      let segs = List.filter (fun l -> String.starts_with ~prefix:"[" l) lines in
      let n = List.length segs in
      let last =
        match List.rev segs with
        | l :: _ -> (try seconds_of_clock (String.sub l 1 (String.index l ']' - 1)) with _ -> 0)
        | [] -> 0
      in
      let dur = Option.fold ~none:0 ~some:(fun d -> try seconds_of_clock d with _ -> 0) (header_value lines "duration") in
      let declared = Option.bind (header_value lines "segments") int_of_string_opt in
      let why =
        (if n < 20 then [ Printf.sprintf "only %d segments" n ] else [])
        @ (match declared with Some d when d <> n -> [ Printf.sprintf "header says %d segments, file has %d" d n ] | _ -> [])
        @ (if dur - last > 90 then [ Printf.sprintf "ends %ds before the video" (dur - last) ] else [])
        @ (if List.exists (fun l -> List.exists (fun prefix -> String.starts_with ~prefix l) [ "[navigate]"; "[javascript_tool"; "[output truncated" ]) lines
           then [ "contains tool output" ] else [])
      in
      if why <> [] then (incr flagged; Printf.printf "CHECK %s: %s\n" (Filename.basename f) (String.concat "; " why)))
    files;
  let missing =
    match ids_file with
    | None -> []
    | Some p ->
      let urls = existing_urls out in
      file_lines p |> List.map String.trim |> List.filter (( <> ) "")
      |> List.filter (fun id -> not (List.exists (fun u -> url_has_id u id) urls))
  in
  Printf.printf "files=%d flagged=%d missing=%d\n" (List.length files) !flagged (List.length missing);
  if missing <> [] then print_endline ("missing: " ^ String.concat " " missing)

(* --- self-check: `dune test` runs it --- *)

let selftest () =
  assert (slug "Personne n'est prêt pour le monde qu’Elon Musk a montré" = "personne-n-est-pret-pour-le-monde-qu-elon-musk-a-montre");
  assert (slug "2026 : Être 'moyen' est dangereux" = "2026-etre-moyen-est-dangereux");
  assert (slug "Il cre\xcc\x81e la premie\xcc\x80re banque" = "il-cree-la-premiere-banque");
  assert (clock 0 = "0:00" && clock 1593 = "26:33" && clock 3723 = "1:02:03");
  assert (seconds_of_clock "1:02:03" = 3723 && seconds_of_clock "26:33" = 1593);
  let capture =
    {|{"port":"transcript-capture/1","source":"YouTube","id":"abc","url":"https://www.youtube.com/watch?v=abc","title":"Say \"hi\"","channel":"C","upload_date":"2026-01-02","duration_s":75,"language":"fr","generated":true,"items":[{"chapter":"Intro"},{"t":0,"text":"a"},{"t":61,"text":"b"}]}|}
  in
  (* as a get_page_text result persisted by the agent: JSON-escaped inside a JSON array *)
  let wrapped = `List [ `Assoc [ "text", `String ("[get_page_text] Source element: <body>\n---\nTRANSCRIPT-CAPTURE v1\n" ^ capture ^ "\n\nTab Context:") ] ] in
  let tmp = Filename.temp_file "transcripts" ".json" in
  Yojson.Safe.to_file tmp wrapped;
  let cs = payloads "TRANSCRIPT-CAPTURE v1" [ tmp ] |> List.filter_map capture_of_json in
  Sys.remove tmp;
  (match cs with
   | [ c ] ->
     assert (segments c = 2 && file_name c = "2026-01-02-say-hi.md");
     let md = render ~extracted:"2026-11-22" c in
     assert (String.starts_with ~prefix:"---\ntitle: \"Say \\\"hi\\\"\"\n" md);
     assert (String.ends_with ~suffix:"\n## Intro\n\n[0:00] a\n[1:01] b\n" md)
   | _ -> assert false);
  assert (url_has_id "https://www.youtube.com/watch?v=abc" "abc");
  assert (not (url_has_id "https://www.youtube.com/watch?v=xabc" "abc"));
  print_endline "selftest ok"

let () =
  match Array.to_list Sys.argv |> List.tl with
  | "ids" :: (_ :: _ as files) -> ids files
  | "save" :: out :: "--ids" :: ids_file :: (_ :: _ as files) ->
    save ~only:(file_lines ids_file |> List.map String.trim) out files
  | "save" :: out :: (_ :: _ as files) -> save out files
  | [ "audit"; out ] -> audit out None
  | [ "audit"; out; ids_file ] -> audit out (Some ids_file)
  | [ "selftest" ] -> selftest ()
  | _ -> prerr_endline usage; exit 2
