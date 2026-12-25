# Git Commands Cheatsheet

Source: https://comprendre-git.com/fr/glossaire/

---

## Table of Contents

1. [Setup & config](#setup--config)
2. [Creating & cloning](#creating--cloning)
3. [Staging & committing](#staging--committing)
4. [Branching](#branching)
5. [Merging & rebasing](#merging--rebasing)
6. [Remote operations](#remote-operations) — incl. [force push](#force-push--when-why-and-how-safely)
7. [Undoing things](#undoing-things)
8. [Inspection & history](#inspection--history)
9. [Advanced commands](#advanced-commands)

---

## Setup & config

```bash
git config --global user.name "Your Name"
git config --global user.email "you@example.com"
git config --global core.editor "code --wait"
git config --global pull.rebase true         # pull = fetch + rebase
git config --global push.default current    # push current branch
git config --global push.autoSetupRemote true  # auto-track on first push
git config --global init.defaultBranch main
git config --global core.ignoreCase true    # case-change handling on case-insensitive filesystems (macOS/Windows)
git config --global alias.lg "log --oneline --graph --all"
git config --list --show-origin              # see all config
```

---

## Creating & cloning

```bash
git init                          # init new repo
git init --bare                   # bare repo (server-side)
git clone <url>                   # clone remote
git clone --depth=1 <url>         # shallow clone (last commit only)
git clone --depth=<n> <url>       # shallow clone, last n commits only
git clone --shallow-since=<date> <url>  # shallow clone from a given date
git clone --branch <tag> <url>    # clone specific branch/tag
scalar clone <url>                # optimized clone for very large/heavy repos (built-in Git tooling)
git fetch --unshallow              # convert a shallow clone back to full history
```

---

## Staging & committing

```bash
git status                        # current state of working dir + stage
git status -u                     # include untracked files (and their contents in untracked dirs)
git add <file>                    # stage a file
git add .                         # stage all changes
git add -p                        # interactive staging by hunk
                                   #   s = split hunk further, y = stage this hunk, n = skip it
git diff                          # unstaged changes
git diff --staged                 # staged changes (vs last commit)
git commit -m "message"           # commit staged changes
git commit -am "message"          # stage tracked files + commit
git commit --amend                # amend last commit (message or content)
git commit --amend --no-edit      # amend without changing message
git commit --author "Name <email>"  # set author on the fly (e.g. committing on someone's behalf)
```

---

## Branching

```bash
git branch                        # list local branches
git branch -a                     # list all branches (incl. remote)
git branch -r                     # list remote-tracking branches only
git branch -avv [glob]            # local + remote branches, upstream tracking info, optional name filter
git branch <name> [<start-point>] # create branch (defaults to HEAD)
git branch -d <name>              # delete merged branch
git branch -D <name>              # force delete branch
git branch -m old new             # rename branch
git branch --merged               # branches already merged into current
git branch --no-merged            # branches NOT yet merged into current
git switch <name>                 # switch to branch
git switch -c <name>              # create + switch
git switch -c <name> <start-point> # create + switch, based off a specific ref
git checkout <name>               # switch (older syntax)
git checkout -b <name>            # create + switch (older syntax)
git checkout <sha>                # detach HEAD at a specific commit
```

---

## Merging & rebasing

```bash
git merge <branch>                # merge branch into current
git merge --no-ff <branch>        # always create merge commit
git merge --ff-only <branch>      # fast-forward only (fail if not possible)
git merge --abort                 # abort in-progress merge
git merge --continue              # continue after conflict resolution
git merge --squash <branch>       # apply all of a branch's changes as uncommitted work, without a merge commit and without closing the branch (still needs a `git commit` after)

git rebase <branch>               # rebase current branch onto <branch>
git rebase -i HEAD~3              # interactive rebase (last 3 commits)
git rebase --onto main feature bugfix  # advanced: graft subtree
git rebase -r <new-base> [<branch>]    # move a whole branch (incl. merges it received) onto a new base
git rebase -r -i <ref>             # combined: clean up local history (reword/squash/fixup/drop) while preserving any merges, from <ref> onward
git rebase --onto <target> <start-exclusive> [<branch>]  # move everything after <start> onto <target>
git rebase --abort                # abort in-progress rebase
git rebase --continue             # continue after resolving conflict

git cherry-pick <sha>             # apply a single commit
git cherry-pick -x <sha>          # same, but appends "(cherry picked from commit <sha>)" to the message — keeps traceability back to the source commit
git cherry-pick <sha1>..<sha2>    # apply a range (exclusive sha1)
git cherry-pick --abort
git cherry-pick --continue
```

---

## Remote operations

```bash
git remote -v                     # list remotes
git remote add <name> <url>       # add remote
git remote remove <name>          # remove remote
git remote rename <old> <new>     # rename remote
git remote set-url origin <url>   # update remote URL

git fetch                         # fetch all remotes
git fetch origin                  # fetch specific remote
git fetch --prune                 # fetch + remove stale tracking branches

git pull                          # fetch + merge
git pull --rebase                 # fetch + rebase (cleaner history)
git pull --rebase=merges          # fetch + rebase, but preserve any local merge commits instead of flattening them

git push origin <branch>          # push branch
git push -u origin <branch>       # push + set upstream tracking
git push --all                    # push all local branches at once
git push --force-with-lease --force-if-includes  # safest force push ⚠️
git push --force-with-lease       # safer: fails if remote changed since last fetch ⚠️
git push --force                  # overwrite remote unconditionally ⚠️⚠️
git push origin --delete <branch> # delete remote branch
git push origin <tag>             # push a tag
git push origin --tags            # push all tags
```

### Force push — when, why, and how safely

Use force push after **rebase** or **history rewriting** where the remote and local branches have intentionally diverged.

| Option                                   | What it checks before overwriting                | Recommended?                |
| ---------------------------------------- | ------------------------------------------------ | --------------------------- |
| `--force` / `-f`                         | Nothing — overwrites unconditionally             | ❌ Never on shared branches |
| `--force-with-lease`                     | Remote ref matches your last-fetched state       | ✅ Yes                      |
| `--force-with-lease --force-if-includes` | Above + local branch includes all remote commits | ✅✅ Safest                 |

```bash
# ── Recommended: double protection ────────────────────────────
git push --force-with-lease --force-if-includes origin <branch>

# ── Alias to avoid typing it every time ───────────────────────
git config --global alias.pushf "push --force-with-lease --force-if-includes"
git pushf origin <branch>

# ── Auto-setup remote tracking on first push ──────────────────
git config --global push.autoSetupRemote true
# → lets you run `git push` without specifying remote/branch
```

> ⚠️ `--force-with-lease` only checks the **remote tracking ref** in your local repo. If a background fetch ran (e.g. IDE auto-fetch), the ref updates and the lease passes even if a teammate pushed — that's what `--force-if-includes` guards against.

**Recovering commits after an accidental `--force`** (look in the victim's local repo):

```bash
git reflog                        # find the overwritten commit SHA
git reset --keep <commit_hash>    # restore branch to that state ⚠️
```

---

## Undoing things

```bash
# ── Unstaged changes ──────────────────────────────────────────
git restore <file>                # discard changes in working dir
git restore .                     # discard ALL unstaged changes ⚠️
git clean -fd                     # remove untracked files/dirs ⚠️

# ── Staged changes ────────────────────────────────────────────
git restore --staged <file>       # unstage (keep in working dir)
git restore --staged --worktree <paths>  # unstage AND discard working dir changes for those paths ⚠️

# ── Commits (local, not pushed) ───────────────────────────────
git commit --amend                # edit last commit
git reset --soft HEAD~1           # undo last commit, keep staged
git reset --mixed HEAD~1          # undo last commit, keep in WD (default)
git reset --hard HEAD~1           # undo last commit, discard changes ⚠️
git reset --keep HEAD~1           # undo last commit, but keep uncommitted WD changes safe (fails if they'd conflict)
git reset --keep <branch>@{1}     # safer undo after a successful merge/rebase/cherry-pick — preserves uncommitted work

# ── Commits (already pushed) ──────────────────────────────────
git revert <sha>                  # create an inverse commit (safe)
git revert HEAD                   # revert last commit

# ── Undo a pull ───────────────────────────────────────────────
git reset --keep <branch>@{1}     # go back to before the pull (refuses to overwrite uncommitted work)

# ── Undo a merge ──────────────────────────────────────────────
git reset --keep <branch>@{1}     # if merge just happened
git revert -m 1 <merge-sha>       # revert a specific merge commit

# ── Undo a rebase ─────────────────────────────────────────────
git reset --keep <branch>@{1}     # if rebase just finished
git reflog                        # find the pre-rebase commit
git reset --keep HEAD@{5}         # go back to it

# ── Recover "lost" commits ────────────────────────────────────
git reflog
git checkout <sha>                # inspect orphan commit
git branch rescue <sha>           # rescue into a branch
```

> ⚠️ Commands marked with ⚠️ are destructive and cannot be undone easily.

---

## Inspection & history

```bash
git log                           # full log
git log --oneline --graph --all   # visual branch graph
git log --author="Name"           # filter by author
git log --grep -i -E "<pattern>"  # search commit messages (-i case-insensitive, -E extended regex)
git log --since="2 weeks ago"     # filter by date
git log -S "searchterm"           # find commits that add/remove string (pickaxe: content added/removed)
git log -G "regex"                # find commits where a matching line was added/removed (regex diff search)
git log -L <start>,<end>:<file>   # trace how a specific line range / function evolved over time
git log --follow <file>           # file history including renames
git log main..feature             # commits in feature not in main
git shortlog -n                   # commits grouped by author, sorted by count

git show <sha>                    # show a commit + its diff
git diff <sha1>..<sha2>           # diff between two commits
git diff main..feature            # diff between branches
git blame <file>                  # show who wrote each line
git bisect start/good/bad/reset   # binary search for bug
git bisect skip                   # can't test this commit (e.g. doesn't build) — Git picks a different one
git bisect run <script>           # fully automate bisection with a pass/fail script (exit 0 = good)
git bisect log > file             # save the current bisect session
git bisect replay file            # replay a saved bisect session

git reflog                        # history of HEAD positions

git status                        # working dir + stage state
git status --short                # compact status

git stash list                    # list stash entries
git stash show stash@{0}          # show stash content
```

---

## Advanced commands

```bash
# ── Stash ─────────────────────────────────────────────────────
git stash
git stash push -m "wip: feature X"
git stash pop                     # restore top, remove from stash
git stash apply stash@{2}         # restore without removing
git stash drop stash@{0}
git stash branch <new-branch>     # restore stash into new branch
git stash clear                   # delete all stashes ⚠️

# ── Tags ──────────────────────────────────────────────────────
git tag                           # list tags
git tag v1.0.0                    # lightweight tag
git tag -a v1.0.0 -m "message"    # annotated tag
git tag -d v1.0.0                 # delete local tag
git push origin --delete v1.0.0   # delete remote tag

# ── Worktree ──────────────────────────────────────────────────
git worktree add ../hotfix hotfix-branch
git worktree list
git worktree remove ../hotfix

# ── Sparse checkout ───────────────────────────────────────────
git sparse-checkout init --cone
git sparse-checkout set apps/api

# ── Submodules ────────────────────────────────────────────────
git submodule add <url> path/
git submodule update --init --recursive
git submodule foreach git pull

# ── Filter / rewrite history ──────────────────────────────────
git filter-repo --path sensitive-file --invert-paths  # remove a file from all history

# ── Config aliases (examples) ─────────────────────────────────
git config --global alias.st status
git config --global alias.co checkout
git config --global alias.br branch
git config --global alias.lg "log --oneline --graph --all --decorate"
git config --global alias.undo "reset --soft HEAD~1"

# ── Bisect ────────────────────────────────────────────────────
git bisect start
git bisect bad
git bisect good v1.0.0
# test → git bisect good / git bisect bad
git bisect reset

# ── Archive ───────────────────────────────────────────────────
git archive --format=zip HEAD > project.zip

# ── Rerere (reuse recorded resolution) ───────────────────────
git config rerere.enabled true   # auto-record conflict resolutions
```
