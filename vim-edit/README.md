# Delete, copy, paste and undo in Vim: the keys

For the video [Vim copy and paste for beginners: yy, dd, p, and undo with u](https://youtu.be/xJe38klrkU0) (Vim for beginners, video 3). Blog post with the real screens: [ckthedevopsguy.com/blog/vmedit/](https://ckthedevopsguy.com/blog/vmedit/)

New to Vim? Start with video 1, [How to exit Vim](https://youtu.be/mi4LfFqZNe0) ([`vim-exit/`](../vim-exit/)), then video 2, [Vim modes and moving around](https://youtu.be/3_LiMOqLUCY) ([`vim-modes/`](../vim-modes/)).

**Deleted something by accident?** Press Esc, then `u`. Press `u` again to go further back, Ctrl+R to redo.

File: [`app.conf`](app.conf), the same 37-line settings file as video 2, with six sections (`[server]`, `[database]`, `[logging]`, `[cache]`, `[email]`, `[features]`). Any long text file works too.

The Vim keys are the same everywhere:

- **Mac**: Terminal. Vim is built in. Type `:set ruler` and Enter to see the line and column, and `:set showcmd` and Enter to see counts such as `5yy` as you type them.
- **Windows**: Git Bash (it comes with Git for Windows and includes Vim), or WSL.
- **Linux and WSL**: a terminal. `vim: command not found`? `sudo apt install vim` on Ubuntu or Debian. Type `vim`, not `vi`: on some systems `vi` is a small Vim where a second `u` redoes.

The video uses Vim 9.1. Anything from 8.1 up behaves the same for everything here.

## 1. A practice folder with app.conf

```bash
mkdir ~/practice
cd ~/practice
```

Save the downloaded [`app.conf`](app.conf) into `~/practice`. Every step below starts with:

```bash
vim app.conf
```

## 2. Vim's words

| You know it as | Vim calls it | Key |
|---|---|---|
| cut | delete | `d` |
| copy | yank | `y` |
| paste | put | `p` below, `P` above |
| undo, redo | undo, redo | `u`, Ctrl+R (Control on a Mac too, not Command) |

Doubled (`dd`, `yy`) they work on the whole line. All of them are normal mode keys: press Esc first.

## 3. Delete six lines, bring them back

| Keys | What happens | Bottom line |
|---|---|---|
| `:28` Enter | line 28, `[email]` | |
| `6dd` | the email section and the blank line after it are gone | `6 fewer lines` |
| `u` | all six are back | `6 more lines` |
| `:q!` Enter | leaves without saving | |

## 4. x, u and Ctrl+R

| Keys | Line 5 | Bottom line |
|---|---|---|
| `:5` Enter | `port = 8080`, cursor on the `p` | |
| `x` | `ort = 8080` | |
| `u` | `port = 8080` | `1 change; before #1` |
| Ctrl+R | `ort = 8080` (redo) | `1 change; after #1` |
| `u` | `port = 8080` | |
| `:q` Enter | leaves (nothing changed) | |

`u` keeps going back through every change since you opened the file, even after `:w`. At the start it says `Already at oldest change`.

## 5. Move a line: dd, then p

| Keys | What happens |
|---|---|
| `:4` Enter | line 4, `host = 0.0.0.0` |
| `dd` | the line is deleted, and kept; the cursor is on `port = 8080` |
| `p` | `host = 0.0.0.0` is put under `port = 8080` |
| `P` | another copy, above the cursor's line |
| `:q!` Enter | leaves without saving |

Put soon after you delete: `p` puts the last thing you deleted or copied, and even an `x` replaces it.

## 6. Copy lines: yy, 5yy and p

| Keys | What happens | Bottom line |
|---|---|---|
| `:4` Enter | the host line | |
| `yy` | copied, nothing changes on screen | |
| `p` | a second `host = 0.0.0.0` under it | |
| `u` | the copy is gone | `1 line less` |
| `:3` Enter | `[server]` | |
| `5yy` | five lines copied | `5 lines yanked` |
| `G` | the last line | |
| `p` | the server section is copied to the end of the file | `5 more lines` |
| `:q!` Enter | leaves without saving | |

## 7. cw, dw and the dot

| Keys | What happens |
|---|---|
| `:5` Enter, `ww` | the cursor is on the `8` of `8080` |
| `cw` | `8080` is gone and the bottom line says `-- INSERT --` |
| type `9090`, Esc | `port = 9090` |
| `:11` Enter, `ww` | the database port, `5432` |
| `.` | `port = 9090` here too: the dot repeats the whole last change |
| `:18` Enter, `dw` | `file` and the space after it are gone: the line starts with `=` |
| `:q!` Enter | leaves without saving |

## 8. Visual mode: select, then d or y

| Keys | What happens | Bottom line |
|---|---|---|
| `:34` Enter | `[features]` | |
| `Vjj` | three whole lines selected | `-- VISUAL LINE --` and `3` |
| `d` | the three lines are deleted | `3 fewer lines` |
| `:q!` Enter | leaves without saving | |

`y` instead of `d` copies the selection, and `p` puts it anywhere.

## 9. Mistake: u in insert mode

| Keys | What happens |
|---|---|
| `:6` Enter, `A` | `-- INSERT --` at the end of `workers = 4` |
| `u` | the line is now `workers = 4u`: in insert mode, u is just a letter |
| Esc, `u` | `workers = 4` again (`1 change`): everything typed in that insert is undone |
| `:q` Enter | leaves |

## 10. Copy to your computer's clipboard

`yy` only copies inside Vim. Check whether your Vim can reach the system clipboard:

```bash
vim --version | grep clipboard
```

Look at `clipboard`, not `xterm_clipboard`.

| You see | Copy a line out of Vim |
|---|---|
| `+clipboard` (the built-in Vim on a Mac) | `"+yy`: double quote, plus, `yy`. Then paste anywhere. |
| `-clipboard` | hold Shift and drag with the mouse to select in the terminal, then the terminal's copy: Cmd+C on a Mac, Ctrl+Shift+C in most Linux terminals, Ctrl+C in Windows Terminal. In Git Bash's own window, selecting copies. |

`W24: Clipboard register not available` after `"+yy` means your Vim is `-clipboard`. On Ubuntu or Debian with a desktop:

```bash
sudo apt install vim-gtk3
vim --version | grep clipboard
```

## Cheat sheet

| Keys | Meaning |
|---|---|
| `x` | delete the character under the cursor |
| `dd`, `6dd` | delete (cut) the line, six lines |
| `yy`, `5yy` | copy (yank) the line, five lines |
| `p` `P` | put below, above the cursor's line |
| `dw` `cw` | delete a word, change a word |
| `.` | repeat the last change |
| `u` | undo |
| Ctrl+R | redo |
| `V` then `j` | select whole lines, for `d` or `y` |
| Esc | back to normal mode, before any of these |

## Clean up

```bash
cd ~
rm -r practice
ls practice
```

`rm -r` deletes for good, with no bin to restore from. `ls practice` says `No such file or directory` when it's gone.
