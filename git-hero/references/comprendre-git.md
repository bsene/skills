# Comprendre Git: Mental Models and Gotchas

Ideas from [Comprendre Git](https://comprendre-git.com/fr/) (French; English at
`/en/`), by Maxime Bréhin and Christophe Porteneuve. These notes summarize the site in
our own words. Its content is all rights reserved, so link French-speaking users to the
article instead of quoting it. Commands that are already in
[commands.md](commands.md) and [scenarios.md](scenarios.md) are not repeated here.

## Learning Path

Teach concepts before commands. Start with the zones and file states, what belongs in
a commit, and branches as isolation. Then teach the core commands:

| Goal             | Commands                    |
| ---------------- | --------------------------- |
| Build commits    | `add`, `commit`, `restore`  |
| Inspect          | `status`, `diff`, `log`     |
| Work on branches | `branch`, `switch`, `merge` |
| Rewrite history  | `reset`, `rebase`           |

Git keeps its old defaults, so new behavior stays off until you configure it (see
[config-recipes.md](config-recipes.md)). Guide:
<https://comprendre-git.com/fr/guides/apprendre-git/>.

## Zones and File States

- **Five zones:** working directory, stage (index), local repository, remote, stash.
- **Four states:** untracked, modified, staged, unmodified.
- **"Schrödinger file":** a file can be staged and modified at the same time, if you
  edit it after `git add` or stage only some hunks with `git add -p`. The stage holds
  the blob snapshot taken at `add` time, and each new `add` makes a new blob.
- **Gotcha:** `git commit -a` works like `git add -u`. It picks up changes and deletions
  in tracked files and leaves new untracked files out.
- `git stash pop --index` also brings back what was staged. Without `--index`,
  everything comes back unstaged.

Source: <https://comprendre-git.com/fr/glossaire/git-zones/>.

## reset

- **"Reset is time travel, switch is space travel."** `switch` points HEAD at another
  branch. `reset` moves the current branch, and HEAD moves with it.
- Porcelain commands never delete commits. A rewrite creates new commits, and the old
  ones stay reachable through the reflog until `gc` prunes them (at least 90 days by
  default for reflog entries).
- Prefer `--keep` to `--hard`. `--keep` refuses to run when it would overwrite
  uncommitted work. If conflicts block `--keep`, `--merge` works, but it drops staged
  work without asking.
- **Reflog loop trap:** `git reset --keep HEAD@{1}` writes a new reflog entry, so every
  number shifts by one. Running the same command again just undoes the first one. Read
  `git reflog -7` before each step, or use `<branch>@{1}`.
- **Remove a file from the last commit:** run
  `git restore --source=HEAD~1 <file>` (this changes the working copy only), then
  `git add <file>` and `git commit --amend --no-edit`. To keep a secret file on disk,
  run `git rm --cached <file>` instead, then add it to `.gitignore` and amend.
- **Move the last N commits to a new branch:** run `git branch feat/x`, then
  `git reset --keep HEAD~N`, then `git switch feat/x`. A branch is only a label.
  (`--soft` also works but leaves the changes staged on the current branch.)

Source: <https://comprendre-git.com/fr/commandes/git-reset/>.

## log

- `git config --global log.follow true` keeps the history of renamed files when you
  log a single file.
- **Range gotcha:** `git log dev` also shows main's older history. Use `main..dev` to
  see only the commits on dev that are not on main.
- `--branches='*demo*'` lists matching local branches. `--all` adds remotes, tags and
  the stash.
- `--author` matches part of the name, so it can match several people.
  `git shortlog -sn` counts commits per author.
- **Gotcha:** with `-p`, the `-S` and `-G` options choose which commits to show. Each
  matching commit still prints its whole diff, so pipe the output to `grep` to find the
  lines.
- `-L 5,11:file` uses line numbers from the newest version, and Git follows those lines
  back through older versions.
- Use `--diff-filter=AD` for added or deleted files only, and `--word-diff` for prose.
- `blame` shows only the last commit that touched each line. Use `log -L` or
  `log -S` to follow the real history, not to find someone to blame.

Source: <https://comprendre-git.com/fr/commandes/git-log/>.

## merge vs rebase Rule

Use a merge only for the final integration of a branch that is a real unit of work
(a ticket or a story). Keep that merge visible with `--no-ff`. Everything else is a
form of rebase: classic, interactive, or cherry-pick.

- If the branch is temporary and local, rebase it and fast-forward.
- `merge.ff = false` always creates a merge commit. `merge.ff = only` refuses any
  merge that is not a fast-forward.
- Tidy up before you push with an alias:
  `git config --global alias.tidy "rebase -i @{upstream}"`.
- **Split a commit:** mark it `edit` in `rebase -i`. When the rebase stops, run
  `git reset HEAD^`, then `git add -p` and commit once for each piece. Finish with
  `git rebase --continue`.
- An error like "rejected (fetch first)" means the remote has commits you don't have.
  Rebase onto the updated remote branch, don't force-push.

Source (2014, so check its version-specific advice):
<https://comprendre-git.com/fr/commandes/bien-utiliser-git-merge-et-rebase/>.

## Hooks

- Hooks live in `.git/hooks` and must be executable. A hook that exits with a code
  other than 0 blocks the action.
- Client hooks help developers but cannot enforce anything: `--no-verify` skips them.
  Enforce rules on the server (`pre-receive`) or in CI.
- Share hooks with `core.hooksPath=<dir>` (Git 2.9+) or `git init --template=<dir>`.
- In a `pre-commit` hook, read the staged version of a file with `git show :0:<file>`,
  not the copy in the working directory. List the files to check with
  `git diff --staged --name-only --diff-filter=ACM`.

Source: <https://comprendre-git.com/fr/automatisation/git-hooks/>.

## Further Reading (French)

When French-speaking users want to go deeper, point them to these articles:
`/fr/commandes/git-bisect/`, `/fr/commandes/git-rerere/`,
`/fr/commandes/git-stash/`, `/fr/automatisation/git-hooks-et-commitlint/`,
`/fr/workflows/git-workflows-generality/`, `/fr/optimisation/git-subtrees/`. The site
recommends subtrees or a package manager over submodules.
