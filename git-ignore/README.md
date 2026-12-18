# .gitignore not working: practice files

For the video [.gitignore not working? The file is already tracked: git rm --cached](https://youtu.be/mmYQy-HwNac) (Git, zero to hero, video 10). Before it: [git push rejected (non-fast-forward)? 5 causes, fixed live](https://youtu.be/wERxdqBJtF0) ([lab](../git-pushrefs/)).

`.gitignore` only skips files Git isn't tracking yet. The video makes a project that already tracks `.env` and a log file, shows `.gitignore` "not working", proves why with `git ls-files` and `git check-ignore -v` (and `--no-index`), fixes it with `git rm --cached` (the file stays on your disk), then shows the `logs/` plus `!logs/keep.log` trap. Recorded on a Mac with Git 2.54.0.

Works the same on a Mac (Terminal), on Linux, and on Windows in **Git Bash**.

## Setup: ignore-site

No files to download: paste this. It is the practice project from the video: one commit that tracks `README.md`, `index.html`, `.env` and `logs/app.log`, and no `.gitignore`. The key in `.env` is fake on purpose (`not-a-real-key`): never practise with a real one.

Put your own name and email in the first two lines (skip them if you already ran `git config` on this computer). If an `ignore-site` folder already exists here, delete it first with `rm -rf ignore-site`.

```bash
git config --global user.name "Your Name"
git config --global user.email "you@example.com"
mkdir -p ignore-site/logs && cd ignore-site
echo "# My site" > README.md && echo "<h1>My site</h1>" > index.html
echo "API_KEY=not-a-real-key" > .env && echo "site started" > logs/app.log
git init -b main && git add . && git commit -m "First commit"
git ls-files
```

The last line lists four files: `.env`, `README.md`, `index.html`, `logs/app.log`. `git init -b main` needs Git 2.28 or newer (on older Git, use plain `git init`).

The video opens with the `.gitignore` already made. Watch the first minute, and start typing at "See it: git ls-files, check-ignore".

## Follow along, in this order

```
git ls-files                               # .env and logs/app.log are tracked
echo ".env" > .gitignore && echo "logs/" >> .gitignore
echo "API_KEY=my-new-key" > .env
git status                                 # modified: .env   and  Untracked files: .gitignore
git check-ignore -v .env                   # prints nothing: .env is tracked
git check-ignore -v --no-index .env        # .gitignore:1:.env	.env   (the rule itself is fine)
git rm --cached .env                       # rm '.env'
git rm -r --cached logs                    # rm 'logs/app.log'
git status                                 # Changes to be committed: deleted: .env, deleted: logs/app.log
git status --short --ignored               # D  .env / D  logs/app.log / ?? .gitignore / !! .env / !! logs/
git add .gitignore && git commit -qm "Stop tracking .env and logs"
cat .env                                   # API_KEY=my-new-key   (still on disk)
echo "API_KEY=another-key" > .env && git status --short    # prints nothing: ignored now
git check-ignore -v .env                   # .gitignore:1:.env	.env
git log --oneline -- .env                  # Stop tracking .env and logs / First commit   (the old key is still in history)
echo "keep" > logs/keep.log
echo '!logs/keep.log' >> .gitignore        # single quotes, so the shell leaves the ! alone
git status --short                         #  M .gitignore   (keep.log is still hidden)
git check-ignore -v logs/keep.log          # .gitignore:2:logs/	logs/keep.log
printf '.env\nlogs/*\n!logs/keep.log\n' > .gitignore
git check-ignore -v logs/keep.log          # .gitignore:3:!logs/keep.log	logs/keep.log
git status --short -uall                   #  M .gitignore / ?? logs/keep.log   (app.log still ignored)
```

Changed your mind before committing the `git rm --cached`? `git restore --staged .env` puts it back.

## Cheat sheet

```
git ls-files                               # what does Git track?
git check-ignore -v file                   # which rule matches? (nothing = no rule, or the file is tracked)
git check-ignore -v --no-index file        # test the rules alone
git rm --cached file                       # stop tracking, keep the file (-r for a folder)
git add .gitignore && git commit -m "..."  # commit the removal together with .gitignore
folder/*  then  !folder/file               # keep one file from an ignored folder
```

## The traps from the video

| You see | Why | Fix |
|---|---|---|
| `modified: .env` although `.env` is in `.gitignore` | the file was committed before: `.gitignore` only skips untracked files | `git rm --cached .env`, then commit with the `.gitignore` |
| `git check-ignore -v .env` prints nothing | the file is tracked | add `--no-index` to test the rule alone |
| `!logs/keep.log` does nothing | `logs/` ignores the whole folder, and Git never looks inside an ignored folder | ignore `logs/*` instead, then `!logs/keep.log` |
| the old key is still in `git log -- .env` | removing a file doesn't remove it from old commits | if a real key was ever pushed, change the key |
| it still looks broken | the file is called `gitignore.txt` (Windows Notepad), it's in the wrong folder, or someone used `git add -f` | name it exactly `.gitignore`, in the top folder of the project (patterns are relative to where it is) |

**Before you push the fix:** when teammates pull your commit, Git deletes their `.env` and `logs/app.log`, because your commit removed them from Git. Tell them to copy `.env` somewhere safe first. A common habit: commit a `.env.example` with the key names and no real values.

## Clean up

From the folder that contains `ignore-site`:

```bash
rm -rf ignore-site
```

This deletes the practice files and their whole history (`.git` included). The `.env` in it only ever held fake keys.

Next: [warning: LF will be replaced by CRLF (Git line endings)](../git-line-endings/).
