# Terminal for beginners (Mac): every word on that screen

Lab for the video: https://youtu.be/ShkhzqjFFII (part of [Terminal, zero to hero](https://www.youtube.com/playlist?list=PLRy-DYMkM9BQ))

Recorded on macOS 27.2.1 with zsh 5.9, the default shell for new Mac accounts.

## Make the practice folder
Paste this into Terminal:
```
mkdir -p /Users/Shared/practice/Notes "/Users/Shared/practice/My Projects/website" /Users/Shared/practice/photos
echo 'Welcome. This folder is for practising in the terminal.' | tee /Users/Shared/practice/readme.txt
printf 'learn pwd\nlearn ls\nlearn cd\n' | tee /Users/Shared/practice/Notes/todo.txt
touch "/Users/Shared/practice/My Projects/website/index.html"
```
Then follow along:
```
cd /Users/Shared
pwd
cd practice
pwd
ls
cd Notes
cd ..
cd ~
cd /Users/Shared/practice
```

## The day-one mistakes from the video
| You typed | You see | Way out / fix |
|---|---|---|
| `echo Let's go` | `quote>` | Ctrl+C, then `echo "Let's go"` |
| `echo "hello` | `dquote>` | Ctrl+C, then close the quote |
| `man ls`, then Ctrl+C | still in the manual | press `q` |
| `pwdd` | `zsh: command not found: pwdd` | fix the spelling (up arrow, Backspace, Enter) |
| `ls Note` | `ls: Note: No such file or directory` | fix the name, or use Tab |
| `CD Notes` | no error, you didn't move | type commands in lower case |
| `cd My Projects` | `cd: string not in pwd: My` | `cd "My Projects"`, or `cd My` + Tab |

Clean up when you're done: `rm -r /Users/Shared/practice` (this deletes the folder for real, no Trash).
