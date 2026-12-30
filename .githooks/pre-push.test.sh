#!/bin/sh
# Self-test for pre-push: sh .githooks/pre-push.test.sh
# Every false alarm or missed secret becomes a new sample below.
set -eu

hook="$(cd "$(dirname "$0")" && pwd)/pre-push"
repo=$(mktemp -d)
trap 'rm -rf "$repo"' EXIT
cd "$repo"
git init -q
zero=0000000000000000000000000000000000000000
failed=0

# expect block|allow <line>: commit the line alone, then run the real hook on it
expect() {
  printf '%s\n' "$2" >sample.txt
  git add sample.txt
  tree=$(git write-tree)
  sha=$(git -c user.name=test -c user.email=test@example.com commit-tree "$tree" -m sample)
  if echo "refs/heads/main $sha refs/heads/main $zero" | sh "$hook" >/dev/null 2>&1; then
    got=allow
  else
    got=block
  fi
  [ "$got" = "$1" ] && return
  echo "FAIL: expected $1, got $got: $2" >&2
  failed=1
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

[ "$failed" -eq 0 ] && echo "pre-push: all samples ok"
exit "$failed"
