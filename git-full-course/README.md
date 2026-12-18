# Git and GitHub, the full course

For the video [Git and GitHub full course for beginners: 4 hours, first commit to pull requests, all run live](https://youtu.be/mGFCq0g_Ltk) (4:08:18), part of **Git, zero to hero** ([playlist](https://www.youtube.com/playlist?list=PLPDVHHwVvUO8)).

**The cheat sheet:** [`gtfull-cheatsheet.pdf`](gtfull-cheatsheet.pdf) (2 pages: the key commands from all 13 parts).

You build Lunchbox, a small project, with a teammate. Every command runs for real (git 2.54.0), mistakes and fixes included. Type along on Mac (Terminal), Windows (Git Bash) or Linux; the video shows the differences where they matter. Each part ends with a checkpoint (quiz and your-turn tasks) and a recap.

## Level 1: Foundations

| Part | Starts at | What it covers | Shorter lesson |
|---|---|---|---|
| 1. Start Lunchbox | [1:55](https://youtu.be/mGFCq0g_Ltk?t=115) | install Git on Mac, Windows and Linux, `git init`, add and commit, who you are, `git log`, `git show`, the four-step method when Git says no | [`git-first-commit/`](../git-first-commit/) |
| 2. Everyday changes | [13:52](https://youtu.be/mGFCq0g_Ltk?t=832) | `git diff`, good commit messages, `.gitignore`, `git restore`, old versions of a file, searching the history, `git clean` | [`git-ignore/`](../git-ignore/) |
| 3. Branches | [29:40](https://youtu.be/mGFCq0g_Ltk?t=1780) | `git switch -c`, fast-forward and merge commits, switching with unsaved changes, renaming a branch | [`git-branches/`](../git-branches/) |
| 4. Share it | [39:30](https://youtu.be/mGFCq0g_Ltk?t=2370) | `git remote add` and the first push, `git clone`, fetch and pull, "failed to push some refs", branches on the server, HTTPS or SSH | [`git-remote/`](../git-remote/), [`git-ssh/`](../git-ssh/) |

## Level 2: How it really works

| Part | Starts at | What it covers | Shorter lesson |
|---|---|---|---|
| 5. Inside .git | [50:32](https://youtu.be/mGFCq0g_Ltk?t=3032) | commit, tree and blob objects, the index, config and logs, why commit IDs change, file modes, two dots and three dots, refs | |
| 6. Merge vs rebase | [1:08:59](https://youtu.be/mGFCq0g_Ltk?t=4139) | a merge conflict read and fixed, interactive rebase, the golden rule, squash merge, `rebase --onto`, ours and theirs swapping in a rebase | [`git-merge/`](../git-merge/), [`git-rebase/`](../git-rebase/) |
| 7. Undo anything | [1:33:49](https://youtu.be/mGFCq0g_Ltk?t=5629) | `git reset --soft/--mixed/--hard`, `git reflog`, `git revert`, `git stash`, bringing back a deleted file | [`git-undo/`](../git-undo/), [`git-detached/`](../git-detached/) |
| 8. Remotes and tags | [1:51:44](https://youtu.be/mGFCq0g_Ltk?t=6704) | what `origin/main` is, `--force-with-lease`, a pull that stops with a conflict, ahead and behind, refspecs, which branches you can delete, tags | [`git-pushrefs/`](../git-pushrefs/) |

## Level 3: On the job

| Part | Starts at | What it covers |
|---|---|---|
| 9. The pull-request flow | [2:15:44](https://youtu.be/mGFCq0g_Ltk?t=8144) | what a pull request is, a review with changes requested, Conventional Commits, approve and merge, a protected main, Co-authored-by |
| 10. Find the bug | [2:37:36](https://youtu.be/mGFCq0g_Ltk?t=9456) | `git log -L`, `git log --follow`, `git bisect`, cherry-picking the fix, `git cherry` |
| 11. Make Git work for you | [2:55:05](https://youtu.be/mGFCq0g_Ltk?t=10505) | aliases, hooks shared with the team, `.gitattributes` and `git archive`, two identities, signing commits with an SSH key, a committed secret |
| 12. The error gauntlet | [3:18:47](https://youtu.be/mGFCq0g_Ltk?t=11927) | 30 real Git errors, each read and fixed with the same method |
| 13. Interview corner | [3:46:12](https://youtu.be/mGFCq0g_Ltk?t=13572) | one ticket from start to finish, interview questions, six habits from real teams |

## The method when Git says no

1. Read the word that matters in the message.
2. `git status`
3. `git log --oneline --graph --all`
4. Make the smallest fix, then check again.

## Links from the video

- Git for Windows: https://git-scm.com
- Newest Git on Ubuntu: https://launchpad.net/~git-core/+archive/ubuntu/ppa
- GitHub tokens: https://github.com/settings/tokens
- GitHub CLI: https://cli.github.com
- SSH keys for GitHub: [the video](https://youtu.be/-5xqrNS_WJc), lab [`git-ssh/`](../git-ssh/)
- Line endings, "LF will be replaced by CRLF": [the video](https://youtu.be/oqDzv7zIpJQ), lab [`git-line-endings/`](../git-line-endings/)
