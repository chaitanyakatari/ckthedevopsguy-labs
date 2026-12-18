# Git line endings (LF will be replaced by CRLF): practice files

For the video [warning: LF will be replaced by CRLF: what it means, and how to fix it for good (Git line endings)](https://youtu.be/oqDzv7zIpJQ) (6:30, Git, zero to hero, video 11). Before it: [.gitignore not working? The file is already tracked: git rm --cached](https://youtu.be/mmYQy-HwNac) ([lab](../git-ignore/)).

"LF will be replaced by CRLF" is a warning, not an error. The video explains LF and CRLF, finds the setting behind the warning (`core.autocrlf`) with `git config --show-origin`, shows the script it can break (`bad interpreter: /bin/bash^M`), and fixes it for the whole team with one `.gitattributes` line and `git add --renormalize`. Recorded on a Mac with Git 2.54.0.

Works the same on a Mac (Terminal), on Linux, and on Windows in **Git Bash** (where you'll see this warning most).

## Setup: crlf-site

No files to download: paste these 6 lines. They make the practice project from the video: one commit with `README.md`, `index.html` and `run.sh`, where `run.sh` is saved with Windows line endings on purpose. The project sets `core.autocrlf` in its own config only, so your global settings aren't touched.

If you've never used Git on this computer, first run `git config --global user.name "Your Name"` and `git config --global user.email "you@example.com"`. If a `crlf-site` folder already exists here, delete it first with `rm -rf crlf-site`.

```bash
mkdir crlf-site && cd crlf-site
echo "# My site" > README.md && echo "<h1>My site</h1>" > index.html
printf '#!/bin/bash\r\necho "Site is up"\r\n' > run.sh && chmod +x run.sh
git init -b main && git config core.autocrlf false && git add . && git commit -m "First commit"
git config core.autocrlf true
echo "<p>Hello</p>" >> index.html
```

`git config core.autocrlf true` copies what Git for Windows sets for you, and the last line is the "one changed line" from the start of the video. `git init -b main` needs Git 2.28 or newer.

## The warning

```
$ git add .
warning: in the working copy of 'README.md', LF will be replaced by CRLF the next time Git touches it
warning: in the working copy of 'index.html', LF will be replaced by CRLF the next time Git touches it
```

Nothing broke. README.md gets the same warning because Git read that file again, and it has LF endings too.

## Where the warning comes from: core.autocrlf

```
$ git config --show-origin core.autocrlf
file:.git/config        true
$ git config core.autocrlf input
$ git add .
$ git status --short
M  index.html
$ git commit -qm "Add a hello line"
```

`true` here comes from the project's own `.git/config`. On your computer it may print nothing (not set), or on Windows point to Git's own settings file. `true` is right on Windows; on Mac and Linux use `input`: keep LF, and turn any CRLF into LF when you add a file. Add `--global` (`git config --global core.autocrlf input`) to set it for every project.

## bad interpreter: /bin/bash^M

```
$ ./run.sh
zsh: ./run.sh: bad interpreter: /bin/bash^M: no such file or directory
$ cat -e run.sh
#!/bin/bash^M$
echo "Site is up"^M$
$ git ls-files --eol
i/lf    w/lf    attr/                   README.md
i/lf    w/lf    attr/                   index.html
i/crlf  w/crlf  attr/                   run.sh
```

`^M` is the carriage return glued to the end of each line, so the system looks for a program called `bash` plus an invisible character. `cat -e` puts a `$` where each line ends: `^M$` means CRLF. In `git ls-files --eol`, `i/` is what's stored inside Git and `w/` is the copy in your folder. On Linux, bash words the error as `/bin/bash^M: bad interpreter: No such file or directory`.

## .gitattributes: one rule for the whole team

```
$ echo '* text=auto eol=lf' > .gitattributes
$ git add .gitattributes
$ git add --renormalize .
$ git status --short
A  .gitattributes
M  run.sh
$ git commit -qm "Store line endings as LF"
$ cat -e run.sh
#!/bin/bash^M$
echo "Site is up"^M$
$ rm run.sh && git restore run.sh
$ cat -e run.sh && ./run.sh
#!/bin/bash$
echo "Site is up"$
Site is up
```

`*` = every file, `text=auto` lets Git tell text from binary files, `eol=lf` = always LF. `.gitattributes` is committed, so it wins over each teammate's own `core.autocrlf`. `--renormalize` applies the rule to files already in the project. The commit fixes what Git stores, not the copy in your folder: delete it and `git restore` it to get a fresh LF copy.

## Other line-ending messages

| You see | Means |
|---|---|
| CRLF will be replaced by LF | the good direction: Git is fixing it |
| a diff where every line changed but looks the same | often line endings: `.gitattributes` stops it |
| Windows `.bat` and `.cmd` files | they need CRLF: add `*.bat eol=crlf` to `.gitattributes` |
| which endings does this file have? | VS Code shows LF or CRLF in the bottom-right corner; click to switch |

## Cheat sheet

| Do this | Command |
|---|---|
| where is it set | `git config --show-origin core.autocrlf` |
| Mac, Linux | `git config --global core.autocrlf input` |
| Windows | `core.autocrlf true` (Git for Windows sets it) |
| team | `.gitattributes`: `* text=auto eol=lf` |
| existing files | `git add --renormalize .` |
| see the endings | `cat -e file`, `git ls-files --eol` |

Next: [the Git full course](https://youtu.be/mGFCq0g_Ltk), first commit to pull requests in one video ([lab](../git-full-course/)).

## Clean up

From the folder that contains `crlf-site`:

```bash
rm -rf crlf-site
```

This deletes the practice files and their whole history (`.git` included).
