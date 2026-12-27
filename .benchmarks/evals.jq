# Passes per grader and arm: no skill, old skill, new skill. Runs that errored are left out and counted.
def ok($a): [$a[]? | select(.error == null and (.skippedPaidGraders | not))];
def tally($a; $g): ok($a) as $r
  | [$r[].graders[] | select(.name == $g)] as $x
  | "\([$x[] | select(.passed)] | length)/\($x | length)";
($o[0].cases | map({(.name): .arms.with}) | add) as $old
| (["CASE", "GRADER", "NONE", "OLD", "NEW"] | @tsv),
  ($n[0].cases[] | . as $c | .arms.with[0].graders[]
    | [$c.name, .name,
       (if (.withOnly or ok($c.arms.without) == []) then "-" else tally($c.arms.without; .name) end),
       tally($old[$c.name]; .name), tally($c.arms.with; .name)] | @tsv),
  "",
  "cost_usd \(($o[0].costUsd + $n[0].costUsd) * 100 | round / 100) errors \([$o[0].cases[], $n[0].cases[] | .arms[]?[]? | select(.error != null)] | length) partial \($o[0].partial or $n[0].partial)"
