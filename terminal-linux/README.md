# Terminal for beginners (Linux): every word on that screen

Lab for the video: https://youtu.be/FKP6yKgg7t8
On a Mac? The Mac version: https://youtu.be/ShkhzqjFFII

Recorded on an Ubuntu 24.04.4 LTS server over ssh, with bash 5.2.21. The prompt in the video is set up for the channel (ckthedevopsguy, the folder, an arrow); a brand-new Ubuntu terminal shows something like you@your-PC:~$ instead.
Works the same on any Linux with bash: a desktop, a server over ssh, WSL, or a container.

## Open a terminal
- Ubuntu and many other desktops: Ctrl+Alt+T, or search the app menu for Terminal.
- A server: log in or `ssh` in, and you're already at the prompt.
- No Linux? Try Ubuntu in Docker: `docker run -it --rm ubuntu bash` (you'll be root, so the prompt ends in `#`; it's a minimal image, so `man` pages aren't installed).

## Make the practice folder
Paste this into the terminal (it goes in your home folder):
```
mkdir -p ~/practice/Notes ~/practice/"My Projects"/website ~/practice/photos
echo 'Welcome. This folder is for practising in the terminal.' > ~/practice/readme.txt
printf 'learn pwd\nlearn ls\nlearn cd\n' > ~/practice/Notes/todo.txt
touch ~/practice/"My Projects"/website/index.html
```
Then follow along:
```
cd ~
pwd
ls
cd practice
pwd
ls
cd Notes
cd ..
cd ~
cd ~/practice
```

## The day-one mistakes from the video
| You typed | You see | Way out / fix |
|---|---|---|
| `echo Let's go` | `>` | Ctrl+C, then `echo "Let's go"` |
| `echo "hello` | `>` | Ctrl+C, then close the quote |
| `man ls`, then Ctrl+C | still in the manual | press `q` |
| `pwdd` | `Command 'pwdd' not found, did you mean: ...` (on systems without command-not-found: `bash: pwdd: command not found`) | fix the spelling (up arrow, Backspace, Enter) |
| `ls Note` | `ls: cannot access 'Note': No such file or directory` | fix the name, or use Tab |
| `cd notes` | `bash: cd: notes: No such file or directory` | match the case: `cd Notes` (Tab gets it right) |
| `CD Notes` | `CD: command not found` | type commands in lower case |
| `cd My Projects` | `bash: cd: too many arguments` | `cd "My Projects"`, or `cd My` + Tab |

## Mac vs Linux
| | Mac | Linux |
|---|---|---|
| shell | zsh | usually bash |
| prompt | `you@your-Mac ~ %` | `you@your-PC:~$` |
| home | `/Users/you` | `/home/you` |
| `cd notes` for `Notes` | works (case-insensitive by default) | fails (case-sensitive) |
| open quote | `quote>` | `>` |

Clean up when you're done: `rm -r ~/practice` (this deletes the folder for real, no Trash).
