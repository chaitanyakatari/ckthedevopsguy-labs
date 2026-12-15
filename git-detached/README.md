# Git detached HEAD: practice files

For the video [Git detached HEAD explained: how you got there, and how to get your commits back](https://youtu.be/eOPRkDH6SRc) (Git, zero to hero, video 8). Before it: [Git SSH keys for beginners](https://youtu.be/-5xqrNS_WJc) ([lab](../git-ssh/)). Next: [git push rejected (non-fast-forward)?](https://youtu.be/wERxdqBJtF0) ([lab](../git-pushrefs/)).

The video detaches HEAD on purpose (`git switch` refuses, `git checkout` doesn't ask), makes a commit there, leaves it behind ("Warning: you are leaving 1 commit behind"), gets it back with `git reflog`, and then shows the easy way: `git switch -c` before you leave. Recorded on a Mac with Git 2.54.0.

Works the same on a Mac (Terminal), on Linux, and on Windows in **Git Bash**. In PowerShell, put quotes around `'HEAD@{1}'`.

## Setup: detached-site, three commits on main

No files to download: paste this. Put your own name and email in the first two lines (skip them if you already ran `git config` on this computer). If a `detached-site` folder already exists here, delete it first with `rm -rf detached-site`.

```bash
git config --global user.name "Your Name"
git config --global user.email "you@example.com"
mkdir detached-site && cd detached-site
echo "# My site" > README.md && echo "<h1>My site</h1>" > index.html && echo "h1 { color: tomato; }" > style.css
git init -b main && git add . && git commit -m "First commit" && echo "Made with Git." >> README.md && git commit -am "Add a line to the README"
echo "footer { color: gray; }" >> style.css && git commit -am "Grey footer"
git log --oneline
```

The last line prints three commits: `Grey footer` on top, `First commit` at the bottom. **Your IDs will differ from mine** (mine: `7c0ddb7` First commit, `f9d3323` Grey footer). Wherever you see `ID` below, use the ID of *your* `First commit`.

`git init -b main` needs Git 2.28 or newer. On older Git, use plain `git init`, then `git branch -M main` after the first commit.

The video opens with a commit already left behind. Watch the first minute, and start typing at "How you get a detached HEAD".

## Follow along, in this order

```
git log --oneline                # three commits; copy the ID of First commit
git switch ID                    # fatal: a branch is expected, got commit 'ID'  (hint: try again with the --detach option)
git checkout ID                  # You are in 'detached HEAD' state. ... HEAD is now at ID First commit
git status                       # HEAD detached at ID
cat README.md                    # # My site   (one line: we're on the first commit)
git switch main                  # Previous HEAD position was ID First commit / Switched to branch 'main'
git switch --detach ID           # HEAD is now at ID First commit
echo "<h1>Try a new title</h1>" > index.html && git commit -qam "Try a new title"
git status                       # HEAD detached from ID   (from, not at: you committed since)
git switch main                  # Warning: you are leaving 1 commit behind, not connected to any of your branches
git reflog                       # HEAD@{1}: commit: Try a new title
git branch rescue HEAD@{1}       # PowerShell: git branch rescue 'HEAD@{1}'
git log --oneline --graph --all  # (rescue) Try a new title, growing from First commit
git merge rescue --no-edit       # Merge made by the 'ort' strategy.
cat index.html                   # <h1>Try a new title</h1>
git switch --detach HEAD~1       # HEAD is now at ... Grey footer
echo "Experiment." >> README.md && git commit -qam "Experiment"
git switch -c experiment         # Switched to a new branch 'experiment'
git branch                       # * experiment / main / rescue
```

## Cheat sheet

```
git status                       # where am I? (HEAD detached at ...)
git switch --detach ID           # visit an old commit (git checkout ID does the same, without asking)
git switch main                  # back to normal: looking around changes nothing
git switch -c name               # made commits while detached? keep them, before you leave
git reflog                       # already left? find the commit, then:
git branch name HEAD@{n}         # put a branch on it (or use its ID)
```

## The errors from the video

| You see | Why | Fix |
|---|---|---|
| `fatal: a branch is expected, got commit 'ID'` | `git switch` only goes to branches, on purpose | `git switch --detach ID`, or `git switch -c name ID` to start a branch there |
| `You are in 'detached HEAD' state.` | you checked out something that isn't a local branch: a commit ID, a tag, `origin/main` | look around safely; `git switch main` to go back |
| `Warning: you are leaving 1 commit behind` | you committed while detached, then switched away | run the `git branch <new-branch-name> <id>` line it prints, right away |
| the warning scrolled away | | `git reflog`, then `git branch rescue HEAD@{1}` (or the ID) |
| `fatal: a branch named 'rescue' already exists` | that name is taken | pick another name |

A rebase also detaches HEAD while it works, and CI pipelines usually check out one commit: both are normal. The reflog lives only on your own computer, and commits that no branch points at are cleaned up after about 30 days by default, so rescue them soon.

## Clean up

From the folder that contains `detached-site`:

```bash
rm -rf detached-site
```
