# Files and folders from the terminal: mkdir, rmdir, and the rm mistake that deletes for real

Lab for the video: https://youtu.be/qNCd5v0gkqg
Before this: [the 12 everyday terminal commands](https://youtu.be/sgIIpN-QHHo) ([lab](../terminal-commands/))

Recorded on a Mac (macOS 27.2.1, zsh 5.9). Everything works the same in bash on Linux and in WSL on Windows; a few error messages are worded differently there.

`rm` doesn't use the Trash, and there is no undo. Practise only in this folder.

## Make the practice folder
Mac (paste into Terminal):
```
mkdir -p /Users/Shared/practice && cd /Users/Shared/practice
touch readme.txt shopping.txt
mkdir My Stuff "My Stuff" Notes-backup
touch Notes-backup/todo.txt
```
Linux / WSL: the same lines with `~/practice` instead of `/Users/Shared/practice`.
(My, Stuff and "My Stuff" are the folders from the last video.)

## Follow along, in this order
```
ls
ls *.txt                # what rm *.txt would delete: readme.txt too, not only shopping.txt
touch a.txt b.txt
echo rm *.txt           # prints rm a.txt b.txt readme.txt shopping.txt: the shell swaps the star for the names
rm -i *.txt             # asks before every file: y deletes, n (or just Enter) keeps; say y only to a.txt
ls *.txt
cat a.txt               # No such file or directory, if you said y to a.txt
rm My                   # rm: My: is a directory
rmdir My Stuff          # no quotes: two names, removes My and Stuff
ls -F                   # folders get a /; My Stuff/ is still here
rmdir "My Stuff"        # quotes: one name
ls -F
ls Notes-backup         # todo.txt
rmdir Notes-backup      # Directory not empty: rmdir only removes empty folders
pwd                     # check where you are before a big delete
rm -r Notes-backup      # the folder and everything inside: no question, no Trash
ls Notes-backup         # No such file or directory
touch .secret.txt
ls                      # not listed: names starting with a dot are hidden
ls -a                   # . .. .secret.txt
rm .secret.txt          # the star skips hidden files: name them to delete them
ls -a
mkdir projects/app      # mkdir: projects: No such file or directory
mkdir -p projects/app   # makes every missing folder
ls projects             # app
```
Done practising: `cd ..`, check with `pwd` that you're one level up, then `rm -r practice`.

## Before you press Enter on rm
1. No undo: `rm` skips the Trash.
2. Look first: `ls *.txt`, then `rm *.txt`.
3. `rm -i` asks before every file.
4. `rmdir` for empty folders; `rm -r` only when you mean everything inside.
5. `rm -rf`: f is force. It never asks, and stays quiet when something is missing. Read the names twice.

Permission denied? Don't add `sudo`: stop and check what you're deleting.

## Common mistakes
| You see | Why | Fix |
|---|---|---|
| `rm *.txt` deleted more than you meant | the star matched every name ending in .txt | run `ls *.txt` (or `echo rm *.txt`) first |
| `rm: My: is a directory` | plain rm only deletes files | `rmdir` (empty folder) or `rm -r` |
| `rmdir My Stuff` removed two folders | the space splits names | `rmdir "My Stuff"` |
| `Directory not empty` | rmdir only removes empty folders | look inside with `ls -a`; `rm -r` if you mean everything |
| rmdir says not empty, but ls shows nothing | a hidden file, often `.DS_Store` on a Mac | `ls -a`, then `rm .DS_Store` |
| `mkdir: projects: No such file or directory` | the parent folder doesn't exist | `mkdir -p projects/app` |

## Windows PowerShell
Not run in the video, from Microsoft's documentation. `rm` (Remove-Item) skips the Recycle Bin too. `-i`, `-rf` and `-F` don't exist: use `-Confirm`, or `-Recurse -Force`. `rm *.txt -WhatIf` previews what would go. A folder with files in it asks first. `ls -Force` shows hidden files. WSL works exactly as shown.

## Next
[command not found? PATH explained](https://youtu.be/A-Y2Ai6UHtI) ([lab](../terminal-path/)).
