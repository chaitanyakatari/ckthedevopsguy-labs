# Search and replace in Vim: the commands

For the video [Vim search and replace for beginners: /, n and :%s](https://youtu.be/9wxVi0W3cs4) (Vim for beginners, video 4). Blog post with the real screens: [ckthedevopsguy.com/blog/vmsearch/](https://ckthedevopsguy.com/blog/vmsearch/)

New to Vim? Start with video 1, [How to exit Vim](https://youtu.be/mi4LfFqZNe0) ([`vim-exit/`](../vim-exit/)), then video 2, [Vim modes and moving around](https://youtu.be/3_LiMOqLUCY) ([`vim-modes/`](../vim-modes/)), and video 3, [copy, paste and undo](https://youtu.be/xJe38klrkU0) ([`vim-edit/`](../vim-edit/)).

**Replaced too much?** Press Esc, then `u` once. A whole `:%s` is one change, so one `u` undoes all of it.

File: [`app.conf`](app.conf), the same 37-line settings file as videos 2 and 3, with six sections (`[server]`, `[database]`, `[logging]`, `[cache]`, `[email]`, `[features]`). Any long text file works too.

The Vim keys are the same everywhere:

- **Mac**: Terminal. Vim is built in. It doesn't highlight matches while you type (it still jumps when you press Enter) and hides the line and column: type `:set ruler` and Enter to see them.
- **Windows**: Git Bash (it comes with Git for Windows and includes Vim), or WSL.
- **Linux and WSL**: a terminal. `vim: command not found`? `sudo apt install vim` on Ubuntu or Debian.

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

## 2. Rename everywhere in one line

| Keys | What happens | Bottom line |
|---|---|---|
| `:%s/notes/memo/g` Enter | every `notes` is `memo`, even inside other words (`/var/log/memo/app.log`, `memo@example.com`, `max_memo`) | `6 substitutions on 6 lines` |
| `u` | all six are back | `6 changes; before #1` |
| `:q!` Enter | leaves without saving | |

## 3. Search with / and jump with n

| Keys | Where the cursor goes | Bottom line |
|---|---|---|
| `/port` | (still typing) the first match is highlighted | `/port` |
| Enter | line 5, `port = 8080` | `5,1` |
| `n` | line 11, the database port | |
| `n` | line 25, the cache port | |
| `n` | line 31, the email port (the last one) | |
| `n` | back to line 5 | `search hit BOTTOM, continuing at TOP` |
| `N` | back to line 31 | `search hit TOP, continuing at BOTTOM` |
| `:q` Enter | leaves (nothing changed) | |

Esc cancels a search you're still typing. The `search hit` messages are notices, not errors.

## 4. Not found? E486, capitals, ? and *

| Keys | What happens | Bottom line |
|---|---|---|
| `/redis` Enter | nothing moves | `E486: Pattern not found: redis` |
| `/Port` Enter | nothing moves: every port in the file is lower case | `E486: Pattern not found: Port` |
| `/Port\c` Enter | line 5: `\c` ignores capitals for this search | `5,1` |
| `?host` Enter | line 4: `?` searches up the file | `4,1` |
| `:24` Enter, `ww` | the cursor is on `cache` in `host = cache` | |
| `*` (Shift+8) | `[cache]` on line 22: `*` searches for the whole word under the cursor | `search hit BOTTOM, continuing at TOP` |
| `:q` Enter | leaves | |

After a `?` search, `n` keeps going up and `N` goes down. The backslash for `\c` is above Enter on US keyboards and next to the left Shift on UK ones.

## 5. How :%s/old/new/g works

| Part | Meaning |
|---|---|
| `:` | starts a command, like `:wq` |
| `%` | every line in the file. Without it, only the cursor's line. A number instead (`:1s`) means that line |
| `s` | substitute |
| `/old/new/` | the text to find, and the text to put instead |
| `g` | every match on each line. Without it, only the first match on each line |
| `c` | confirm: ask before each change |
| `n` | count only (leave the new text empty) |

## 6. :s on one line, and the g flag

| Keys | Line | Bottom line |
|---|---|---|
| `:5` Enter | `port = 8080` | |
| `:s/8080/9090/` Enter | `port = 9090` (no `%`, so only this line) | |
| `:1s/app/APP/` Enter | `# APP.conf: settings for the notes app`: only the first `app` changed | |
| `u` | `# app.conf: settings for the notes app` | |
| `:1s/app/APP/g` Enter | `# APP.conf: settings for the notes APP`: both changed | |
| `:q!` Enter | leaves without saving | |

## 7. Count first, then replace everywhere

| Keys | What happens | Bottom line |
|---|---|---|
| `:%s/port//gn` Enter | nothing changes | `4 matches on 4 lines` |
| `:%s/notes/memo/g` Enter | every `notes` is `memo`; the cursor is on the last line changed | `6 substitutions on 6 lines` |
| `:1` Enter | `# app.conf: settings for the memo app` | |
| `:q!` Enter | leaves without saving | |

Only whole words: `:%s/\<notes\>/memo/g` leaves `notes_app` and `max_notes` alone.

## 8. Replace with confirm: the c flag

```
:%s/true/false/gc
```

Vim highlights each match and asks `replace with false (y/n/a/q/l/^E/^Y)?`

| Key | Does |
|---|---|
| `y` | replace this one |
| `n` | skip this one |
| `a` | replace this and all the rest |
| `q` | stop |

In the video: `y` for the cache (line 23), `n` for `dark_mode` (line 35), `y` for `signup` (line 36). After the last match Vim stops asking. `:q!` Enter to leave without saving.

## 9. Mistake: E488 with slashes in a path

| Keys | What happens | Bottom line |
|---|---|---|
| `:%s//var/log//srv/log/g` Enter | the slashes in the path get mixed up with the separators | `E488: Trailing characters: og//srv/log/g` |
| `:%s#/var/log#/srv/log#g` Enter | `#` is the separator, so the slashes are just text: line 18 is `file = /srv/log/notes/app.log` | (no message: Vim only reports three or more changed lines) |
| `:q!` Enter | leaves without saving | |

## Cheat sheet

| Keys | Meaning |
|---|---|
| `/word` Enter | search down |
| `?word` Enter | search up |
| `n` `N` | next, previous match |
| `*` | search for the word under the cursor |
| `\c` | ignore capitals (`/Port\c`) |
| `:s/old/new/` | first match on this line |
| `:s/old/new/g` | every match on this line |
| `:%s/old/new/g` | every match in the file |
| `:%s/old//gn` | count only |
| `:%s/old/new/gc` | ask each time: `y` `n` `a` `q` |
| `:%s#/a/b#/c/d#g` | paths with slashes: use `#` |
| `u` | undo the whole replace |

## Clean up

```bash
cd ~
rm -r practice
ls practice
```

`rm -r` deletes for good, with no bin to restore from. `ls practice` says `No such file or directory` when it's gone.
