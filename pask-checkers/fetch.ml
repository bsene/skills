(* Download Richard Pask's free publications from the official index into a
   local cache and convert the PDFs to text. Never commit the output: the
   author's terms forbid redistribution.
   Usage: ocaml -I +unix unix.cma fetch.ml [dir]   (needs curl, unzip, pdftotext) *)

let index = "https://www.bobnewell.net/checkers/paskpdf.html"

let dir =
  if Array.length Sys.argv > 1 then Sys.argv.(1)
  else Filename.concat (Sys.getenv "HOME") ".cache/pask-checkers"

let run prog args = Sys.command (Filename.quote_command prog args) = 0

let read prog args =
  let ic = Unix.open_process_args_in prog (Array.of_list (prog :: args)) in
  let s = In_channel.input_all ic in
  match Unix.close_process_in ic with
  | Unix.WEXITED 0 -> s
  | _ -> failwith (prog ^ " failed")

(* Every href on the index that points to a .pdf or .zip. *)
let links html =
  String.split_on_char '"' html
  |> List.filter (fun s ->
       String.starts_with ~prefix:"https://www.bobnewell.net/" s
       && (Filename.check_suffix s ".pdf" || Filename.check_suffix s ".zip"))
  |> List.sort_uniq compare

let rec pdfs path =
  if Sys.is_directory path then
    Sys.readdir path |> Array.to_list
    |> List.concat_map (fun f -> pdfs (Filename.concat path f))
  else if Filename.check_suffix (String.lowercase_ascii path) ".pdf" then [ path ]
  else []

let fetch url =
  let file = Filename.concat dir (Filename.basename url) in
  let ok =
    Sys.file_exists file
    || (run "curl" [ "-fsSL"; "-m"; "300"; "-o"; file ^ ".part"; url ]
        && (Sys.rename (file ^ ".part") file; true))
  in
  let ok =
    ok
    && (not (Filename.check_suffix file ".zip")
        || run "unzip" [ "-qn"; file; "-d"; Filename.chop_suffix file ".zip" ])
  in
  Printf.printf "%s %s\n%!" (if ok then "ok  " else "FAIL") url;
  ok

let () =
  if not (run "mkdir" [ "-p"; dir ]) then failwith ("cannot create " ^ dir);
  let urls = links (read "curl" [ "-fsSL"; "-m"; "60"; index ]) in
  if urls = [] then failwith "no publication found: the index page changed";
  let failed = List.length (List.filter (fun u -> not (fetch u)) urls) in
  pdfs dir
  |> List.iter (fun pdf ->
       let txt = Filename.remove_extension pdf ^ ".txt" in
       if not (Sys.file_exists txt) then
         ignore (run "pdftotext" [ "-layout"; pdf; txt ]));
  Printf.printf "%d publications, %d failed, in %s\n" (List.length urls) failed dir;
  exit (if failed = 0 then 0 else 1)
