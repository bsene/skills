#!/bin/sh
# Self-test for pre-push and pre-commit: sh .githooks/pre-push.test.sh
# Every false alarm or missed secret becomes a new sample below.
set -eu

hooks=$(cd "$(dirname "$0")" && pwd)
repo=$(mktemp -d)
trap 'rm -rf "$repo"' EXIT
cd "$repo"
git init -q
zero=0000000000000000000000000000000000000000
failed=0

# expect block|allow <line>: run both real hooks on the line, staged then committed
expect_at() {
  path=$2
  mkdir -p "$(dirname "$path")"
  printf '%s\n' "$3" >"$path"
  git add "$path"
  tree=$(git write-tree)
  sha=$(git -c user.name=test -c user.email=test@example.com commit-tree "$tree" -m sample)
  for stage in pre-commit pre-push; do
    if echo "refs/heads/main $sha refs/heads/main $zero" | sh "$hooks/$stage" >/dev/null 2>&1; then
      got=allow
    else
      got=block
    fi
    [ "$got" = "$1" ] && continue
    echo "FAIL $stage: expected $1, got $got: $3 ($path)" >&2
    failed=1
  done
}

expect() {
  expect_at "$1" sample.txt "$2"
}

a36=aaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaa
expect block "ghp_$a36"
expect block "gho_$a36"
expect block "ghs_$a36"
expect block "ghs_123456_""eyJhbGciOiJSUzI1NiJ9.e30.sig"
expect block "ghu_$a36"
expect block "ghr_$a36$a36"
expect block "AKIA""ABCDEFGHIJKLMNOP"
expect block "someone@""private-domain.fr"
expect block "/Users/""someone/file"
expect allow "ghp_abcdef1234567890abcd"
expect allow "noreply@shop.com"
expect allow "your@email.com"
expect allow "plain text"
# the redaction patterns in .pi/session-scan are data, not secrets
expect_at allow .pi/session-scan/session_scan.ml 'let secret = "-----BEGIN [A-Z ]*PRIVATE KEY-----|ghp_|github_pat_"'

# private-terms must also apply inside a linked worktree
echo "secret-client" >.git/info/private-terms
expect block "met secret-client today"
git worktree add -q --detach wt "$sha"
cd wt
expect block "call secret-client today"
expect allow "plain text in a worktree"

[ "$failed" -eq 0 ] && echo "pre-push, pre-commit: all samples ok"
exit "$failed"
