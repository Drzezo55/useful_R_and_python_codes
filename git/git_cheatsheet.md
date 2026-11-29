# Git cheat sheet

The Git commands I use most, with a short note on what each one does.

## How Git thinks

```
working directory  --git add-->  staging area  --git commit-->  local repo  --git push-->  GitHub
                   <--git restore--            <--git reset--               <--git pull--
```

- **Working directory**: the files you edit.
- **Staging area (index)**: the changes you picked for the next commit.
- **Commit**: a saved snapshot with a message and a unique ID (hash).
- **Branch**: a movable pointer to a line of commits. `main` is the default.
- **Remote**: the copy on GitHub, usually called `origin`.

---

## 1. Setup (once per computer)

```bash
git config --global user.name "Your Name"
git config --global user.email "you@example.com"
git config --global init.defaultBranch main
git config --global core.editor "code --wait"   # use VS Code for commit messages
git config --list                               # check your settings
```

## 2. Start a repository

```bash
git init                                        # turn the current folder into a repo
git clone https://github.com/user/repo.git      # download an existing repo
git clone https://github.com/user/repo.git my-folder   # into a folder with a different name
```

## 3. The daily cycle

```bash
git status                     # what changed? (run this all the time)
git diff                       # changes not staged yet
git diff --staged              # changes staged for the next commit
git add file.R                 # stage one file
git add .                      # stage everything in this folder
git add -p                     # pick changes piece by piece
git commit -m "Add dplyr notes"    # save a snapshot
git commit -am "Fix typo"          # stage tracked files AND commit (no new files)
git push                       # upload commits to GitHub
git pull                       # download and merge new commits from GitHub
```

Good commit messages: short, present tense, say *what* and *why*:
`Add SQL window function examples`, not `stuff` or `update`.

## 4. Looking at history

```bash
git log                        # full history
git log --oneline --graph --all    # compact history with branches drawn
git log -p file.R              # every change made to one file
git log --author="Name"
git show abc1234               # details of one commit
git blame file.R               # who last changed each line
```

## 5. Branches

Work on a branch so `main` always stays working.

```bash
git branch                     # list local branches (* = current)
git branch -a                  # include remote branches
git switch -c new-feature      # create a branch and switch to it
git switch main                # switch back   (older syntax: git checkout main)
git merge new-feature          # merge new-feature INTO the current branch
git branch -d new-feature      # delete a merged branch
git push -u origin new-feature # push a new branch and track it (-u only the first time)
git push origin --delete new-feature   # delete the branch on GitHub
```

## 6. Undoing things

| Situation | Command |
|---|---|
| Discard changes in a file (not staged) | `git restore file.R` |
| Unstage a file (keep the changes) | `git restore --staged file.R` |
| Fix the last commit message / add a forgotten file | `git add forgotten.R` then `git commit --amend` |
| Undo the last commit, keep the changes | `git reset --soft HEAD~1` |
| Undo a commit that is already pushed (safe) | `git revert abc1234` (creates a new "undo" commit) |
| Throw away ALL local changes (dangerous) | `git reset --hard HEAD` |
| Get back a file from an older commit | `git restore --source abc1234 file.R` |
| Find a "lost" commit after a reset | `git reflog` |

> Rule: never use `reset --hard`, `--amend` or `push --force` on commits other people already pulled. Use `git revert` instead.

## 7. Stash: put changes aside for a moment

```bash
git stash                      # save uncommitted changes and clean the folder
git stash list
git stash pop                  # bring the latest stash back
git stash drop                 # delete the latest stash
```

## 8. Remotes and syncing

```bash
git remote -v                          # show remotes
git remote add origin https://github.com/user/repo.git
git fetch                              # download changes WITHOUT merging
git pull --rebase                      # pull and put your commits on top (cleaner history)
git push --force-with-lease            # safer force push (only after rebasing YOUR branch)
```

**Fork workflow (contributing to someone else's repo):**

```bash
git remote add upstream https://github.com/original/repo.git
git fetch upstream
git merge upstream/main               # keep your fork up to date
```

## 9. Merge conflicts

When two branches change the same lines, Git marks the file:

```
<<<<<<< HEAD
your version
=======
their version
>>>>>>> other-branch
```

1. Edit the file: keep what you want and delete the `<<<<<<<`, `=======`, `>>>>>>>` lines.
2. `git add file.R`
3. `git commit` (or `git rebase --continue` during a rebase)
4. Changed your mind? `git merge --abort`

## 10. Rebase (optional, cleaner history)

```bash
git switch my-branch
git rebase main                # replay my-branch commits on top of the latest main
git rebase -i HEAD~3           # edit / squash / reorder the last 3 commits
```

## 11. `.gitignore`: files Git should not track

Create a file called `.gitignore` in the repo root:

```gitignore
# R
.Rhistory
.RData
.Rproj.user/

# Python
__pycache__/
.venv/
.ipynb_checkpoints/

# Data and secrets
*.csv
data/raw/
.env

# OS
.DS_Store
```

Already tracked a file by mistake? `git rm --cached file.csv` (keeps it on disk, stops tracking).

## 12. Tags and releases

```bash
git tag v1.0                   # mark a version
git push origin v1.0
git tag                        # list tags
```

## 13. Typical GitHub pull request flow

1. `git switch -c fix-readme`
2. Edit files, then `git add .` and `git commit -m "Clarify README"`
3. `git push -u origin fix-readme`
4. On GitHub, open a **Pull Request**, get a review, then **Merge**.
5. `git switch main` and `git pull`, then `git branch -d fix-readme`

## 14. Handy aliases

```bash
git config --global alias.st status
git config --global alias.lg "log --oneline --graph --all"
# now: git st, git lg
```
