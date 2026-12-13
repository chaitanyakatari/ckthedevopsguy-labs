# Your first vimrc: the commands

For the video [vimrc for beginners: line numbers, colours and search highlight in Vim, every time](https://youtu.be/Y6_rPLrj3Z4) (Vim for beginners, video 6, the last). Blog post with the real screens: [ckthedevopsguy.com/blog/vmrc/](https://ckthedevopsguy.com/blog/vmrc/)

New to Vim? Start with video 1, [How to exit Vim](https://youtu.be/mi4LfFqZNe0) ([`vim-exit/`](../vim-exit/)), then video 2, [Vim modes and moving around](https://youtu.be/3_LiMOqLUCY) ([`vim-modes/`](../vim-modes/)), video 3, [copy, paste and undo](https://youtu.be/xJe38klrkU0) ([`vim-edit/`](../vim-edit/)), video 4, [search and replace](https://youtu.be/9wxVi0W3cs4) ([`vim-search/`](../vim-search/)), and video 5, [swap files and E325](https://youtu.be/X-NbG3je1Gc) ([`vim-swap/`](../vim-swap/)).

**Colours gone since you made a vimrc?** Put `unlet! skip_defaults_vim` and `source $VIMRUNTIME/defaults.vim` at the top of it.

Files:

- [`vimrc`](vimrc): the five-line vimrc from the video. Copy it to `~/.vimrc` (with the dot): `cp vimrc ~/.vimrc`. For Vim or gVim installed on Windows itself (not Git Bash or WSL), the file is `%USERPROFILE%\_vimrc` (underscore) instead, as in the video description.
- [`app.conf`](app.conf): the same 37-line settings file as videos 2 to 5, to see the line numbers, colours and search highlight on.

Already have a `~/.vimrc`? Back it up before the steps below: `cp ~/.vimrc ~/vimrc-backup`.

Where the vimrc lives:

- **Mac**: `~/.vimrc`. The built-in Vim skips Vim's defaults even with no vimrc (no colours, no line and column numbers, no search-as-you-type). The first two lines of this vimrc turn them on.
- **Linux and WSL**: `~/.vimrc` in your Linux home. On WSL that's not your Windows user folder. `vim: command not found`? `sudo apt install vim` on Ubuntu or Debian.
- **Git Bash on Windows**: `~/.vimrc`, where `~` is your Windows user folder (`C:\Users\you`).
- **Vim or gVim installed on Windows**: `_vimrc` in your user folder. The same lines work there.

The video uses Vim 9.1. Anything from 8.0 up has `defaults.vim`.

## The whole vimrc

```vim
unlet! skip_defaults_vim
source $VIMRUNTIME/defaults.vim
set number
set hlsearch
set ignorecase
```

| Line | What it does |
|---|---|
| `unlet! skip_defaults_vim` | don't skip the defaults (the Mac's built-in Vim sets this) |
| `source $VIMRUNTIME/defaults.vim` | load Vim's friendly defaults: colours, search as you type, the cursor where you left off. `$VIMRUNTIME` is Vim's own folder: type it exactly like that |
| `set number` | line numbers |
| `set hlsearch` | highlight every match of a search. `:noh` clears it |
| `set ignorecase` | searches ignore capitals: `/PORT` finds `port` |

Each line is a colon command without the colon. A line starting with `"` is a comment: Vim skips it.

## 1. A practice folder with app.conf

```bash
mkdir ~/practice
cd ~/practice
```

Save the downloaded [`app.conf`](app.conf) into `~/practice`.

## 2. Settings typed with a colon don't last

| Keys | What happens |
|---|---|
| `vim app.conf` | no line numbers |
| `:set number` Enter | line numbers |
| `:q` Enter, `vim app.conf` | gone again: colon settings last until you quit |
| `:q` Enter | leaves |

## 3. Mistake: one line, and the colours vanish

```bash
vim ~/.vimrc
```

The bottom line says `"~/.vimrc" [New]`: it doesn't exist yet.

| Keys | What happens |
|---|---|
| `i` | insert mode |
| `set number` | the one line |
| Esc, `:wq` Enter | saved |

```bash
vim app.conf
```

| Keys | What happens | Bottom line |
|---|---|---|
| (nothing) | line numbers, but line 1 (the comment) is plain white, not coloured | |
| `:syntax` Enter | Vim has no colours loaded | `No Syntax items defined for this buffer` |
| `:q` Enter | leaves | |

Why: with no vimrc, Vim loads `defaults.vim`. As soon as a vimrc exists, Vim skips it, so the colours, the search that jumps as you type, and reopening a file where you left off are gone.

## 4. The fix: load the defaults first

```bash
vim ~/.vimrc
```

| Keys | What happens |
|---|---|
| `O` (capital letter O) | a new line above `set number`, at the top |
| `unlet! skip_defaults_vim` Enter | line 1 |
| `source $VIMRUNTIME/defaults.vim` | line 2 |
| Esc | normal mode |
| `G` then `o` | a new line at the end |
| `set hlsearch` Enter | line 4 |
| `set ignorecase` | line 5 |
| Esc, `:wq` Enter | saved |

```bash
cat ~/.vimrc
```

Five lines, the same as [`vimrc`](vimrc).

## 5. Test it

```bash
vim app.conf
```

| Keys | What happens | Bottom line |
|---|---|---|
| (nothing) | numbers, and the comment on line 1 is coloured again | |
| `/PORT` Enter | line 5 `port = 8080` (ignorecase), and every `port` on screen is highlighted (hlsearch) | `5,1` |
| `:noh` Enter | the highlight is cleared until the next search | |
| `:q` Enter | leaves | |

## 6. Practise: vimtutor

```bash
vimtutor
```

`Welcome to the VIM Tutor`: Vim's own lesson, about 30 minutes, in a copy of the lesson file, so you can't break anything. `:q!` Enter leaves.

## Cheat sheet: the whole course

| Keys | Meaning |
|---|---|
| Esc, `:wq` / `:q!` | get out: save / don't save ([`vim-exit/`](../vim-exit/)) |
| `i` `a` `o` `A`, then Esc | type ([`vim-modes/`](../vim-modes/)) |
| `h j k l`, `w b e`, `0 $`, `gg G`, `:25` | move ([`vim-modes/`](../vim-modes/)) |
| `dd` `yy` `p` `u` Ctrl+R `.` `cw` | delete, copy, paste, undo, redo, repeat, change ([`vim-edit/`](../vim-edit/)) |
| `/word` `n` `:%s/old/new/g` | search and replace ([`vim-search/`](../vim-search/)) |
| E325: `q` / `R` / `D` | the swap file screen ([`vim-swap/`](../vim-swap/)) |
| `~/.vimrc` | your settings, with the defaults first |

## Clean up

Keep your own vimrc. To remove the practice files:

```bash
cd ~
rm -r practice
ls -a
```

If you only made the vimrc to try it: `rm ~/.vimrc` (and `cp ~/vimrc-backup ~/.vimrc` puts an old one back). `rm` deletes for good, with no bin to restore from.
