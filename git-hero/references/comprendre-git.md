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

## history (Git 2.54+, experimental)

`git history` does the common `rebase -i` jobs in one command, and moves the other local
branches that contain the rewritten commit (as `rebase --update-refs` does):

```bash
git history reword <sha>   # change an old message
git history fixup <sha>    # fold the staged changes into an old commit
git history split <sha>    # cut one commit in two, hunk by hunk
```

- It refuses to run if the range contains a merge or if the rewrite would conflict. Fall
  back to `git commit --fixup` and `git rebase -i -r --autosquash`.
- Subcommands vary by version, so check `git history -h` first. On older Git, use the
  recipes in [scenarios.md](scenarios.md).
- `--dry-run` only prints the ref updates, not a readable preview.

Source: <https://comprendre-git.com/fr/commandes/git-history/>.

## Revision Syntaxes

| Syntax              | Meaning                                                        |
| ------------------- | -------------------------------------------------------------- |
| `-` or `@{-1}`      | Previous branch: `git switch -`, `git merge -`, `git rebase -` |
| `@{push}..`         | Commits you are about to push                                  |
| `..@{u}`            | Commits you are about to integrate (run `git fetch` first)     |
| `<a>~1..<b>`        | Range that includes `<a>`                                      |
| `<rev>:<path>`      | File content at a revision: `git show dev:README.md`           |
| `:/regex`           | Newest commit, on any ref, whose message matches               |
| `<branch>^{/regex}` | Same, but only commits reachable from `<branch>`               |
| `<merge>^2`         | Second parent of a merge (tip of the merged branch)            |

To copy a file from another branch, use `git restore --source=dev -- <path>`. The article's
`git checkout dev:<path>` form fails.

Source: <https://comprendre-git.com/fr/glossaire/git-revisions-syntaxes/>.

## Corrupt Repository: "object file … is empty"

This usually follows a crash or power loss. Copy the whole project directory first, then:

```bash
find .git/objects -type f -empty -delete   # remove only the empty objects
git fetch --refetch                        # download all objects again (Git 2.36+)
git fsck --full                            # dangling objects are fine, broken links are not
```

- The article uses `git fetch -p`. That is not enough when the refs are already up to
  date, because Git thinks it has the objects and downloads nothing.
- **Never-pushed commits cannot be fetched.** If the branch tip is lost, find the last good
  SHA in `.git/logs/HEAD` and run `git update-ref refs/heads/<branch> <sha>`. The files on
  disk stay as they are, so commit them again.
- **Last resort:** re-clone next to the copy and bring your files over. This loses unpushed
  commits, stashes and local config.

Source: <https://comprendre-git.com/fr/astuces/error-object-file-is-empty/>.

## Large Repositories

First ask why the repository is large. Remove files that don't belong in it, or move
binaries to Git LFS. Then choose by need:

| Need                              | Tool                                                                    |
| --------------------------------- | ----------------------------------------------------------------------- |
| Throwaway CI checkout             | `git clone --depth 1`                                                   |
| Full history, file contents later | `git clone --filter=blob:none` (downloads blobs on demand)              |
| Only some directories             | `git clone --filter=blob:none --sparse`, then `git sparse-checkout set` |
| Large binaries                    | `git lfs install`, `git lfs track "*.psd"`, commit `.gitattributes`     |

- **Shallow gotcha:** `blame` and `log` still run in a shallow clone, but they credit older
  lines to the oldest commit you have. Use `git fetch --deepen=<n>` or `--unshallow`.
- `--depth` fetches a single branch. Add `--no-single-branch` to get the tip of each one.
- `git lfs track` affects new commits only. Files already in history stay there.

Sources: <https://comprendre-git.com/fr/optimisation/shallow-clone/>,
<https://comprendre-git.com/fr/optimisation/git-sparse-checkout/>,
<https://comprendre-git.com/fr/config/git-lfs/>.

## Move Commits Between Repositories

```bash
git format-patch -k -o ../patches <sha1>..<sha2>   # one file per commit, <sha1> excluded
git am -k --3way ../patches/*                      # in the other repo: recreate the commits
```

- Write patches outside the repository so that you don't commit them.
- `--3way` leaves conflicts in the files to resolve, then `git am --continue`. Without it,
  the patch is just rejected. `am.threeWay = true` makes it the default.
- `git apply --3way` applies the changes without committing.
- Alternative: add the other repository as a remote, fetch it, and `cherry-pick -x`.

Source: <https://comprendre-git.com/fr/commandes/git-patch/>.

## Conflicts

- **rerere is local.** `.git/rr-cache` is never pushed. Git still stops for you to commit,
  so check the reused resolution with `git diff` (or `git diff --staged` with
  `rerere.autoupdate`).
- **Trial merge:** with rerere on, merge main into a long branch, resolve, commit, then
  `git reset --keep HEAD~1`. The graph stays clean and the resolution is kept for later.
- `git mergetool` opens each conflicted file in turn and stages it when you finish. It
  works after a merge, rebase, or stash pop.
- `git merge --abort` keeps local changes made before the merge. `reset --hard` loses them.
- **Keep our version of a file:** `git config merge.ours.driver true` and
  `config.json merge=ours` in `.gitattributes`. **Gotcha:** the driver runs only when both
  sides changed the file. If only the other branch changed it, their version wins. Each
  clone also needs the config, so prefer environment variables for per-environment settings.

Sources: <https://comprendre-git.com/fr/commandes/git-rerere/>,
<https://comprendre-git.com/fr/astuces/git-mergetool/>,
<https://comprendre-git.com/fr/astuces/preserver-certains-fichiers-au-merge/>.

## Stash and Worktrees

- `git stash push -u -m "<message>"` is a better default than a bare `git stash`, which
  leaves out untracked files and gives a vague name.
- `git stash push --staged` (2.35+) stashes only what is staged. `stash.index = true`
  (2.52+) makes `pop` and `apply` restore the stage without `--index`.
- Prefer a worktree to a stash when the stage took work to build, or when switching
  branches means rebuilding or reinstalling dependencies.
- If you deleted a worktree directory by hand, run `git worktree prune`. If you moved it,
  run `git worktree repair` from its new location.
- Lock a worktree on a removable or network drive, or Git may prune it:
  `git worktree lock --reason "USB drive" <path>`.

Sources: <https://comprendre-git.com/fr/commandes/git-stash/>,
<https://comprendre-git.com/fr/commandes/git-worktree/>.

## bisect run

- Exit codes: `0` is good, `125` means skip, any other code from `1` to `127` is bad, and
  `128` or more aborts the bisect.
- Keep the test script outside the working tree, because each checkout can change it.
- Limit the search to suspect paths: `git bisect start <bad> <good> -- src/`.

Source: <https://comprendre-git.com/fr/commandes/git-bisect/>.

## Smaller Gotchas

- **pull:** the authors recommend `pull.rebase = merges` for the whole team. Plain `true`
  flattens local merges, and mixed settings give a messy graph.
- **revert:** `git revert --no-commit <a> <b>` then `git commit` undoes several commits in
  one. Revert suits a shared trunk, and works best when each commit is atomic.
- **.gitignore** has no effect on tracked files. Run `git rm --cached <file>` too. For a
  leaked secret, rotate it first, because rewriting history does not undo the leak.
- **Tags:** moving a pushed tag does not update teammates' copies. Publish a new tag.
- **Branch names:** `feat/ux` and `feat/ux/a11y` cannot both exist.
- **clean:** preview with `git clean -nd`, or choose files with `git clean -i`. Git cannot
  recover what it deletes.
- **diff:** `-w` hides whitespace changes, `--color-words=.` shows changes by character, and
  `-I'<regex>'` hides hunks where every changed line matches.

Sources: <https://comprendre-git.com/fr/config/git-pull-rebase/>,
<https://comprendre-git.com/fr/commandes/git-revert/>,
<https://comprendre-git.com/fr/config/git-ignore/>,
<https://comprendre-git.com/fr/commandes/git-tags/>,
<https://comprendre-git.com/fr/workflows/git-workflows-conventions/>,
<https://comprendre-git.com/fr/astuces/30-options-git-qui-gagnent-a-etre-connues/>.

## Further Reading (French)

All articles: <https://comprendre-git.com/fr/articles/>. For French-speaking users who want
to go deeper: `/fr/automatisation/git-hooks-et-commitlint/`,
`/fr/workflows/git-workflows-generality/`, `/fr/optimisation/git-subtrees/`, and the
"undo" series at `/fr/annuler-defaire-corriger/`. The site recommends a package manager or
subtrees over submodules. Many articles date from 2014 to 2022, so check commands against
the installed Git version.
