# Vim swap files, E325, E45 and E212: the commands

For the video [Vim swap file E325 ATTENTION explained (and E45 readonly, E212 can't open file for writing)](https://youtu.be/X-NbG3je1Gc) (Vim for beginners, video 5). Blog post with the real screens: [ckthedevopsguy.com/blog/vmswap/](https://ckthedevopsguy.com/blog/vmswap/)

New to Vim? Start with video 1, [How to exit Vim](https://youtu.be/mi4LfFqZNe0) ([`vim-exit/`](../vim-exit/)), then video 2, [Vim modes and moving around](https://youtu.be/3_LiMOqLUCY) ([`vim-modes/`](../vim-modes/)), video 3, [copy, paste and undo](https://youtu.be/xJe38klrkU0) ([`vim-edit/`](../vim-edit/)), and video 4, [search and replace](https://youtu.be/9wxVi0W3cs4) ([`vim-search/`](../vim-search/)).

**E325 ATTENTION?** Your file is fine: nothing on disk changes until you save. `(STILL RUNNING)`: press `q`, then `fg`. A crash with `modified: YES`: press `R`, check, `:wq`, then delete the `.swp` file.

File: [`app.conf`](app.conf), the same 37-line settings file as videos 2 to 4, with six sections (`[server]`, `[database]`, `[logging]`, `[cache]`, `[email]`, `[features]`).

The screens and keys are the same everywhere:

- **Mac**: Terminal. Vim is built in. `sudo` asks for your login password.
- **Windows**: WSL, or Git Bash (it comes with Git for Windows and includes Vim). Git Bash has no `sudo`: for protected files, open Git Bash with Run as administrator.
- **Linux and WSL**: a terminal. `vim: command not found`? `sudo apt install vim` on Ubuntu or Debian. In WSL, the `sudo` password is the one you made for your Linux user.

When `sudo` asks for a password, you may see nothing as you type. That's normal: type it and press Enter.

The video uses Vim 9.1. Anything from 8.1 up shows the same screens.

## 1. A practice folder with app.conf

```bash
mkdir ~/practice
cd ~/practice
```

Save the downloaded [`app.conf`](app.conf) into `~/practice`. The steps below run from that folder.

## 2. What a swap file is

While you edit `app.conf`, Vim keeps your unsaved changes in `.app.conf.swp`, in the same folder. The dot hides it: `ls` doesn't show it, `ls -a` does. Leaving Vim normally (`:wq`, `:q` or `:q!`) deletes it. When Vim finds one, either another Vim has the file open, or a Vim was killed before it could clean up (a closed terminal, a dropped connection, a crash).

## 3. Case 1: STILL RUNNING, press q

| Keys | What happens | On screen |
|---|---|---|
| `vim app.conf` | Vim opens the file | |
| Ctrl+Z | Vim is paused, not closed | `[1]+  Stopped                 vim app.conf` |
| `ls -a` | the paused Vim's swap file is there | `.  ..  .app.conf.swp  app.conf` |
| `vim app.conf` | E325 | `modified: no`, `process ID: 289 (STILL RUNNING)` (your number differs), `-- More --` |
| Space | the question (no `(D)elete it` while the other Vim runs) | `[O]pen Read-Only, (E)dit anyway, (R)ecover, (Q)uit, (A)bort:` |
| `q` | back at the prompt, nothing changed | |
| `fg` | the paused Vim comes back | |
| `:q` Enter | it closes properly | |
| `ls -a` | the swap file is gone | `.  ..  app.conf` |

With two terminal windows it's the same: find the window where Vim is open and quit it there. Here `A` (abort) does the same as `q`.

## 4. Make a crash swap file

To practise cases 2 and 3 you need a swap file from a Vim that died with an unsaved change. Line 5 goes from 8080 to 9090, the swap file is written, and that Vim is killed:

```bash
vim app.conf
```

| Keys | What happens |
|---|---|
| `:5s/8080/9090/` Enter | line 5 is now `port = 9090` (not saved) |
| `:preserve` Enter | Vim writes everything to the swap file now |
| Ctrl+Z | Vim is paused |

```bash
kill -9 %1
```

`kill -9` stops the paused Vim without letting it clean up (`[1]+  Killed  vim app.conf`). Closing the terminal window while Vim is open does the same. Check:

```bash
grep -n port app.conf
ls -a
```

`5:port = 8080` (the change never reached the file) and `.app.conf.swp` is there.

## 5. Case 2: a crash, recover with R

| Keys | What happens | On screen |
|---|---|---|
| `vim app.conf` | E325, and no STILL RUNNING: that Vim is gone | `modified: YES`, and `process ID:` with no `(STILL RUNNING)` |
| Space | a new choice: delete it | `[O]pen Read-Only, (E)dit anyway, (R)ecover, (D)elete it, (Q)uit, (A)bort:` |
| `R` | Vim reads the changes back from the swap file | `Recovery completed. You should check if everything is OK.` ... `You may want to delete the .swp file now.` `Press ENTER or type command to continue` |
| Enter | line 5 is `port = 9090`: the lost change is back | |
| `:wq` Enter | saved | |

```bash
ls -a
rm .app.conf.swp
grep -n port app.conf
```

Recovering doesn't delete the swap file: `ls -a` still shows `.app.conf.swp`, and without the `rm` you'd get E325 again next time. `grep` then shows `5:port = 9090`.

## 6. Case 3: don't want it? D deletes

Make a new crash swap file first (step 4: `app.conf` now says 9090, so use `:5s/9090/1234/`, or save a fresh [`app.conf`](app.conf)).

| Keys | What happens | On screen |
|---|---|---|
| `vim app.conf` | E325 | `modified: YES` |
| Space | the question | `... (R)ecover, (D)elete it, (Q)uit, (A)bort:` |
| `D` | the swap file is deleted and the file opens as it is on disk | `"app.conf" 37L, 463B` |
| `:q` Enter | leaves | |

`ls -a` shows no swap file. `D` only deletes the swap file, never `app.conf` itself.

## 7. Which letter do I press?

| The screen says | Press |
|---|---|
| `(STILL RUNNING)` | `q`, then find that Vim (`fg` or its own window) and quit it there |
| `modified: YES`, you want the changes | `R`, check the file, `:wq`, then `rm` the `.swp` file |
| `modified: YES`, you don't want them | `D` |
| `modified: no`, not running | nothing to save. Vim 9 usually deletes that swap file by itself. If it still asks: `D` |
| you only want to read the file | `O` opens it read-only |
| anything | avoid `E` (edit anyway): you'd have two different copies of the same file |

`-- More --` at the bottom? Press Space first.

## 8. A copy in /etc for E45 and E212

`/etc` holds the system's settings, and its files belong to root. This makes a root-owned copy of `app.conf` in `/etc/notes` (run it in `~/practice`):

```bash
sudo install -D -o root -g root -m 644 app.conf /etc/notes/app.conf
ls -l /etc/notes/app.conf
```

`-D` creates `/etc/notes` too, `-o root -g root` makes root the owner, and `-m 644` lets everyone read it but only root write it: `-rw-r--r-- 1 root root 463 ... /etc/notes/app.conf`. Step 10 deletes it again.

## 9. E45 readonly and E212: use sudo

| Keys | What happens | On screen |
|---|---|---|
| `vim /etc/notes/app.conf` | it opens, but readonly | `"/etc/notes/app.conf" [readonly] 37L, 463B` |
| `:5` Enter, `A` | Vim lets you type, with a warning | `-- INSERT -- W10: Warning: Changing a readonly file` |
| `0`, Esc | line 5 is `port = 80800` | |
| `:w` Enter | refused | `E45: 'readonly' option is set (add ! to override)` |
| `:w!` Enter | the ! can't beat the file's permissions | `"/etc/notes/app.conf" E212: Can't open file for writing` |
| Enter, `:q!` Enter | leaves without saving | |

```bash
ls -l /etc/notes/app.conf
sudo vim /etc/notes/app.conf
```

`root root`: only root can write it. `sudo` runs one command as root (it asks for your password first).

| Keys | What happens |
|---|---|
| `:5` Enter | line 5 |
| `:s/8080/9090/` Enter | `port = 9090`, no warnings |
| `:wq` Enter | saved |

```bash
grep -n 9090 /etc/notes/app.conf
```

`5:port = 9090`. Rule of thumb: readonly or E212 on a system file? Quit with `:q!` and open it again with `sudo vim`.

## Cheat sheet

| Screen | Meaning and fix |
|---|---|
| `E325: ATTENTION` | a swap file exists. `ls -a` shows it |
| `(STILL RUNNING)` | `q`, then `fg` or find that window, and quit it |
| `modified: YES` | a crash. Want the changes: `R`, check, `:wq`, `rm .app.conf.swp`. Don't: `D` |
| `W10` / `E45` | the file is readonly |
| `E212` | `:q!`, then `sudo vim` the file |

## Clean up

```bash
sudo rm -r /etc/notes
cd ~
rm -r practice
ls practice
```

Only run the first line if you made `/etc/notes` (step 8). `rm -r` deletes for good, with no bin to restore from. `ls practice` says `No such file or directory` when it's gone.
