(* Compare two versions of the skills with `claude plugin eval`.

   usage, from the repo root:
     ocaml .benchmarks/evals.ml <case-glob> [old-ref] [new-ref] [runs] [ablation]
     (defaults: main HEAD 3 with-without)
   e.g. ocaml .benchmarks/evals.ml "oop-*"
        ocaml .benchmarks/evals.ml "trigger-*" main HEAD 3 none

   Each ref is exported to .benchmarks/runs/evals/{old,new} as a plugin holding
   every top-level skill, so skills compete to trigger as they do in real use.
   Both versions get the cases from the working tree. *)

let sh fmt = Printf.ksprintf (fun c ->
  match Sys.command c with 0 -> () | n -> Printf.eprintf "exit %d: %s\n" n c; exit 1) fmt

let judge = "claude-sonnet-5-6"  (* never a model under test; those are set per case *)
let root = ".benchmarks/runs/evals"
let q = Filename.quote

let export name ref_ =
  let dir = Filename.concat root name in
  sh "git rev-parse --verify --quiet %s >/dev/null" (q (ref_ ^ "^{commit}"));
  sh "rm -rf %s %s.json && mkdir -p %s/skills %s/.claude-plugin" dir dir dir dir;
  sh "git archive %s | tar x -C %s/skills" (q ref_) dir;
  sh "cd %s/skills && for f in * .[!.]*; do [ -f \"$f/SKILL.md\" ] || rm -rf \"$f\"; done" dir;
  sh "cp -R .benchmarks/evals %s/evals" dir;
  sh "echo '{\"name\":\"bench\",\"version\":\"0.0.0\"}' > %s/.claude-plugin/plugin.json" dir

let eval name glob runs ablation jobs =
  Printf.sprintf
    "claude plugin eval %s/%s --case %s --runs %s --ablation %s --judge-model %s \
     --no-publish --trust-plugin --max-cost-usd 5 -j %d --json %s/%s.json --allow-tools Write \
     </dev/null >%s/%s.log 2>&1"
    root name (q glob) (q runs) ablation judge jobs root name root name

let () =
  let arg i d = if Array.length Sys.argv > i then Sys.argv.(i) else d in
  if Array.length Sys.argv < 2 then (prerr_endline "usage: evals.ml <case-glob> [old] [new] [runs] [ablation]"; exit 2);
  let glob = Sys.argv.(1) and runs = arg 4 "3" in
  export "old" (arg 2 "main");
  export "new" (arg 3 "HEAD");
  (* A non-zero exit only means a case missed the threshold; missing JSON is the real failure. *)
  ignore (Sys.command (Printf.sprintf "%s & %s & wait"
    (eval "old" glob runs "none" 2) (eval "new" glob runs (arg 5 "with-without") 6)));
  List.iter (fun n ->
    if not (Sys.file_exists (Printf.sprintf "%s/%s.json" root n)) then begin
      Printf.eprintf "no result for %s, see %s/%s.log\n" n root n; exit 1 end) ["old"; "new"];
  sh "jq -e '.cases | length > 0' %s/new.json >/dev/null || { echo \"no case matched the glob\" >&2; false; }" root;
  sh "jq -rn --slurpfile o %s/old.json --slurpfile n %s/new.json -f .benchmarks/evals.jq | column -t" root root
