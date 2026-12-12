# Vim modes and moving around: the keys

For the video [Vim modes for beginners: normal, insert and visual, and moving around (h j k l)](https://youtu.be/3_LiMOqLUCY) (Vim for beginners, video 2). Blog post with the real screens: [ckthedevopsguy.com/blog/vmmodes/](https://ckthedevopsguy.com/blog/vmmodes/)

New to Vim? Start with video 1, [How to exit Vim](https://youtu.be/mi4LfFqZNe0) ([`vim-exit/`](../vim-exit/)).

**Typed letters went into your file?** Look at the bottom line. If it says `-- INSERT --`, press Esc, then `u` to undo.

File: [`app.conf`](app.conf), a 37-line settings file with six sections (`[server]`, `[database]`, `[logging]`, `[cache]`, `[email]`, `[features]`). Any long text file works too.

The Vim keys are the same everywhere:

- **Mac**: Terminal. Vim is built in. Its line and column numbers are hidden: type `:set ruler` and Enter to see them, and `:set showcmd` and Enter for the key and line counts (`5j`, the visual count).
- **Windows**: Git Bash (it comes with Git for Windows and includes Vim), or WSL.
- **Linux and WSL**: a terminal. `vim: command not found`? `sudo apt install vim` on Ubuntu or Debian.

The video uses Vim 9.1. Anything from 8.1 up behaves the same for everything here.

## 1. A practice folder with app.conf

```bash
mkdir ~/practice
cd ~/practice
```

Save the downloaded [`app.conf`](app.conf) into `~/practice`. Then:

```bash
vim app.conf
```

Bottom left: `"app.conf" 37L, 463B`. Bottom right: `1,1` (line, column) and `Top`.

## 2. Change line 25 without scrolling

| Keys | What happens |
|---|---|
| `:25` Enter | jumps to line 25, `port = 6379` |
| `A` | insert mode at the end of the line |
| Backspace twice, type `80` | the line is now `port = 6380` |
| Esc, `:wq` Enter | saves and quits |

```bash
grep -n 6380 app.conf
```

```
25:port = 6380
```

`grep -n` prints the line number in front of each match.

## 3. The three modes

| Mode | Bottom line | Keys |
|---|---|---|
| normal | no mode word (Vim starts here) | move the cursor, give commands |
| insert | `-- INSERT --` | type text |
| visual | `-- VISUAL --` or `-- VISUAL LINE --` | select text |

Esc goes back to normal mode from any of them. Not sure? Press it twice. No Esc key? Ctrl+[ does the same on a US or UK keyboard.

## 4. Move: arrows, h j k l, and counts

```bash
vim app.conf
```

| Keys | Moves | Bottom right |
|---|---|---|
| Down arrow | down one line | `2,0-1` (line 2 is empty) |
| `j` | down | `3,1` |
| `k` | up | `2,0-1` |
| `h`, `l` | left, right | |
| `5j` | five lines down, to `timeout = 30` | `7,1` |
| `3l` | three to the right | `7,4` |

Arrow keys are fine. h j k l keep your hands on the keyboard. `:q` and Enter to leave.

## 5. Jump: w b e, 0 $, gg G, :24

```bash
vim app.conf
```

| Keys | Jumps to | Bottom right |
|---|---|---|
| `G` | the last line | `37,1`, `Bot` |
| `gg` | the first line | `1,1`, `Top` |
| `:set number` Enter | line numbers on the left (on screen only, not in the file) | |
| `:24` Enter | line 24, `host = cache` | `24,1` |
| `w` | the next word: the `=` (punctuation counts as a word) | `24,6` |
| `$` (Shift+4 on US/UK keyboards) | the end of the line | `24,12` |
| `0` | the start of the line | `24,1` |
| `e` | the end of the word | `24,4` |
| `b` | back to the start of the word | `24,1` |
| `:set nonumber` Enter | line numbers off (`nonumber` is one word) | |

The percentage next to the position is how far down the file the screen is, so yours depends on your window size. `:q` and Enter to leave.

## 6. Six ways into insert mode

| Key | Starts typing |
|---|---|
| `i` | before the cursor |
| `a` | after the cursor |
| `I` | at the start of the line |
| `A` | at the end of the line |
| `o` | on a new line below |
| `O` | on a new line above |

Small and capital letters are different commands.

## 7. o and O: add a line

```bash
vim app.conf
```

`:5` Enter (`port = 8080`), `o`, type `debug = false`, Esc. Then `O`, type `# added today`, Esc, `:wq` and Enter.

```bash
grep -n debug app.conf
```

```
7:debug = false
```

The comment on line 6 pushed it down to line 7.

## 8. Mistake: jjj typed into your file

```bash
vim app.conf
```

`:6` Enter, `A`, then `jjj`: line 6 becomes `workers = 4jjj`, because insert mode types every key. Press Esc, then `u`: the line is back to `workers = 4` and the bottom line says `1 change`. `:q!` and Enter to leave without saving.

## 9. Mistake: Caps Lock joins your lines

```bash
vim app.conf
```

`:24` Enter, then `J` (capital): line 25 is joined onto line 24, `host = cache port = 6379`. `u` brings it back (`1 more line`). Turn Caps Lock off. `:q!` and Enter.

## 10. Visual mode: v and V

```bash
vim app.conf
```

| Keys | What happens |
|---|---|
| `:22` Enter | line 22, `[cache]` |
| `v` | `-- VISUAL --`: selecting starts at the cursor |
| `jjj` | three lines selected, up to the cursor at the start of line 25 |
| Esc | cancels, nothing changed |
| `V` | `-- VISUAL LINE --`: the whole line |
| `j` | two whole lines |
| Esc, `:q` Enter | leaves |

Deleting, copying and moving a selection is the next video.

## Cheat sheet

| Keys | Meaning |
|---|---|
| `h` `j` `k` `l` or arrows | one step left, down, up, right |
| `5j`, `3l` | a number repeats the move |
| `w` `b` `e` | next word, back a word, end of word |
| `0` `$` | start, end of the line |
| `gg` `G` | first line, last line |
| `:24` | line 24 |
| `i` `a` | insert before, after the cursor |
| `I` `A` | insert at the start, end of the line |
| `o` `O` | new line below, above |
| `v` `V` | select from the cursor, select whole lines |
| Esc (or Ctrl+[) | back to normal mode |
| `u` | undo |

## Clean up

```bash
cd ~
rm -r practice
ls practice
```

`rm -r` deletes for good, with no bin to restore from. `ls practice` says `No such file or directory` when it's gone.
