# Terminal commands for beginners: the 12 you'll type every single day

Lab for the video: https://youtu.be/sgIIpN-QHHo
New to the terminal? Day one first: [Mac](https://youtu.be/ShkhzqjFFII) · [Linux](https://youtu.be/FKP6yKgg7t8)

Recorded on a Mac (macOS 27.2.1, zsh 5.9). All 12 work the same in bash on Linux and in WSL on Windows; a few error messages are worded differently there.

## Make the practice folder
Mac (paste into Terminal):
```
mkdir -p /Users/Shared/practice/Notes "/Users/Shared/practice/My Projects/website" /Users/Shared/practice/photos
echo 'Welcome. This folder is for practising in the terminal.' > /Users/Shared/practice/readme.txt
printf 'learn pwd\nlearn ls\nlearn cd\n' > /Users/Shared/practice/Notes/todo.txt
cd /Users/Shared/practice
```
Linux / WSL: the same lines with `~/practice` instead of `/Users/Shared/practice`.

## Follow along, in this order
```
mkdir My Stuff          # surprise: two folders, My and Stuff
ls
pwd
cd Notes
cd ..
clear
mkdir backups
mkdir backups           # mkdir: backups: File exists
mkdir "My Stuff"        # quotes: one folder
touch notes.txt
echo hello
echo "buy milk" > notes.txt
echo "call mum" > notes.txt
cat notes.txt           # only "call mum": one > replaces the file
echo "buy milk" >> notes.txt
cat notes.txt           # two lines: >> adds
cat Notes               # cat: Notes: Is a directory
cat Notes/todo.txt
cp notes.txt backups/notes.txt
ls backups
cp Notes Notes-backup   # cp: Notes is a directory (not copied).
cp -r Notes Notes-backup
ls Notes-backup
cp readme.txt notes.txt # replaces notes.txt without asking
cat notes.txt
mv backups/notes.txt .  # get the backup back (also replaces without asking)
cat notes.txt
mv notes.txt shopping.txt   # rename
ls
mv shoping.txt notes.txt    # typo: No such file or directory
grep learn Notes/todo.txt
grep milk shopping.txt
grep Learn Notes/todo.txt   # nothing: grep cares about capitals
grep -i Learn Notes/todo.txt
history
```

## Common mistakes
| You see | Why | Fix |
|---|---|---|
| `mkdir My Stuff` made `My` and `Stuff` | the shell splits at spaces | `mkdir "My Stuff"` |
| `mkdir: backups: File exists` | it's already there | nothing to fix: it left the old one alone |
| a file holds only the last line | one `>` replaces the file | `>>` adds a line |
| `cat: Notes: Is a directory` | cat reads files | `ls Notes`, or `cat Notes/todo.txt` |
| `cp: Notes is a directory (not copied).` | plain cp copies files only | `cp -r` |
| a file changed after cp or mv | they replace without asking | check the target name; `cp -i` / `mv -i` ask first |
| grep prints nothing | capitals don't match | `grep -i` |

## Windows PowerShell
pwd, ls, cd, clear, cat, cp, mv, echo, mkdir and history work. No `touch`: use `ni notes.txt` (New-Item). No `grep`: use `sls` (Select-String, already ignores capitals). Re-run a command: `r 5`, not `!5`.

## Next
[Files and folders, and `rm`: the command that deletes for real](https://youtu.be/qNCd5v0gkqg) ([lab](../terminal-files/)).
