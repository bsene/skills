(* Filter the raw corpus down to human-authored comments on merged PRs.
   Reads: merged_prs.json, review_comments.json, pr_conversations.json (same dir)
   Writes: corpus.jsonl — one {kind, pr, author, file, line, created_at, body} per line *)

let dir =
  match Sys.getenv_opt "CORPUS_DIR", Sys.getenv_opt "REPO" with
  | Some d, _ -> d
  | None, Some r when String.contains r '/' ->
    Filename.concat (Sys.getenv "HOME")
      (".cache/pr-corpus/" ^ String.map (fun c -> if c = '/' then '-' else c) r)
  | _ -> prerr_endline "REPO=owner/name or CORPUS_DIR is required"; exit 2

(* extra repo-specific bot logins, comma-separated: BOTS=golangci,my-ci *)
let extra_bots =
  Option.value (Sys.getenv_opt "BOTS") ~default:""
  |> String.split_on_char ',' |> List.map String.(fun s -> lowercase_ascii (trim s))
  |> List.filter (( <> ) "")

let read_json name =
  Yojson.Safe.from_string
    (let ic = open_in (Filename.concat dir name) in
     let n = in_channel_length ic in
     let s = really_input_string ic n in
     close_in ic; s)

let merged_numbers : unit -> int array = fun () ->
  let merged = read_json "merged_prs.json" in
  match merged with
  | `List xs -> Array.of_list
      (List.filter_map (fun x ->
         match Yojson.Safe.(Util.member "number" x) with
         | `Int n -> Some n | _ -> None) xs)
  | _ -> failwith "merged_prs.json: expected array"

(* GitHub marks App accounts as type "Bot"; name rules catch bot-like user accounts. *)
let is_bot (login, typ) =
  let l = String.lowercase_ascii login in
  typ = "Bot"
  || List.mem l extra_bots
  || String.ends_with ~suffix:"bot" l || String.ends_with ~suffix:"-ci" l
  || String.ends_with ~suffix:"[bot]" l
  || List.mem l [ "bors"; "codecov"; "github-actions"; "golangci"; "coveralls" ]

(* deleted accounts come back as null: keep them as "ghost", they were human *)
let author_of field c =
  let open Yojson.Safe.Util in
  match member field c with
  | `Assoc _ as a ->
    ( (try a |> member "login" |> to_string with _ -> "ghost"),
      (try a |> member "type" |> to_string with _ ->
         try a |> member "__typename" |> to_string with _ -> "") )
  | _ -> ("ghost", "")

(* Pure acknowledgements / CI noise carry no review signal. *)
let is_noise body =
  String.length (String.trim body) < 15

let () =
  let merged = merged_numbers () in
  let is_merged n = Array.mem n merged in
  let oc = open_out (Filename.concat dir "corpus.jsonl") in
  let n_total = ref 0 and n_kept = ref 0 in
  let emit kind pr (author, typ) file line created body =
    incr n_total;
    if is_merged pr && not (is_bot (author, typ)) && String.trim body <> "" && not (is_noise body) then begin
      incr n_kept;
      let json = `Assoc [
        "kind", `String kind; "pr", `Int pr; "author", `String author;
        "file", (match file with Some f -> `String f | None -> `Null);
        "line", (match line with Some l -> `Int l | None -> `Null);
        "created_at", `String created; "body", `String body ] in
      output_string oc (Yojson.Safe.to_string json); output_char oc '\n'
    end
  in
  (* 1. inline review comments *)
  (match read_json "review_comments.json" with
   | `List xs ->
     List.iter (fun c ->
       let open Yojson.Safe.Util in
       let pr_url = c |> member "pull_request_url" |> to_string in
       let pr = int_of_string (Filename.basename pr_url) in
       let file = try Some (c |> member "path" |> to_string) with _ -> None in
       let line = try Some (c |> member "line" |> to_int) with _ -> None in
       let author = author_of "user" c in
       let created = c |> member "created_at" |> to_string in
       let body = try c |> member "body" |> to_string with _ -> "" in
       emit "review_comment" pr author file line created body) xs
   | _ -> failwith "review_comments.json: expected array");
  (* 2. conversation comments + review bodies *)
  (match read_json "pr_conversations.json" with
   | `Assoc entries ->
     List.iter (fun (num, node) ->
       let open Yojson.Safe.Util in
       let pr = int_of_string num in
       let comments = member "comments" node |> member "nodes" in
       (match comments with
        | `List cs ->
          List.iter (fun c ->
            let author = author_of "author" c in
            let created = try c |> member "createdAt" |> to_string with _ -> "" in
            let body = try c |> member "body" |> to_string with _ -> "" in
            emit "conversation" pr author None None created body) cs
        | _ -> ());
       let reviews = member "reviews" node |> member "nodes" in
       (match reviews with
        | `List rs ->
          List.iter (fun r ->
            let author = author_of "author" r in
            let created = try r |> member "submittedAt" |> to_string with _ -> "" in
            let body = try r |> member "body" |> to_string with _ -> "" in
            emit "review_body" pr author None None created body) rs
        | _ -> ())) entries
   | _ -> failwith "pr_conversations.json: expected assoc");
  close_out oc;
  Printf.printf "total comments: %d, kept: %d\n" !n_total !n_kept