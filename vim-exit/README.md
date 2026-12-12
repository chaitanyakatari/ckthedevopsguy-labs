# How to exit Vim: the commands

For the video [How to exit Vim (for beginners): get OUT, then make your first edit](https://youtu.be/mi4LfFqZNe0) (Vim for beginners, video 1). Blog post with the real screens: [ckthedevopsguy.com/blog/vmexit/](https://ckthedevopsguy.com/blog/vmexit/)

**Stuck right now?** Press Esc, then type `:q!` and press Enter (quits, throws changes away), or `:wq` and Enter (saves and quits).

Files: [`hello.txt`](hello.txt) (one line, `Hello from Vim`) and [`notes.txt`](notes.txt) (a three-line shopping list: `shopping list`, `milk`, `bread`). In the video `hello.txt` is made from scratch in Vim, so you only need to download `notes.txt`. Or make it in the terminal (step 1).

The Vim keys are the same everywhere:

- **Mac**: Terminal. Vim is built in. Its line and column numbers are hidden: type `:set ruler` and Enter to see them.
- **Windows**: Git Bash (it comes with Git for Windows and includes Vim), or WSL.
- **Linux and WSL**: a terminal. `vim: command not found`? `sudo apt install vim` on Ubuntu or Debian.

Check with `vim --version`: 8.1 or newer behaves the same for everything here (the video uses 9.1).

## 1. A safe practice folder

```bash
mkdir ~/practice
cd ~/practice
printf 'shopping list\nmilk\nbread\n' > notes.txt
```

The `printf` line makes `notes.txt` (or save the downloaded one into `~/practice`).

## 2. Open a file and leave

```bash
vim hello.txt
```

Bottom left: `"hello.txt" [New]`. The tildes (`~`) are empty rows, not part of the file. Nothing changed, so `:q` and Enter leaves.

## 3. Your first edit

```bash
vim hello.txt
```

| Keys | What happens |
|---|---|
| `i` | insert mode, `-- INSERT --` at the bottom |
| type `Hello from Vim` | the text goes into the file |
| Esc | back to normal mode (no Esc key? Ctrl+[ ) |
| `:w` Enter | saves: `"hello.txt" [New] 1L, 15B written` |
| `:q` Enter | quits |

```bash
cat hello.txt
vim hello.txt
```

Now press `A` (capital: type at the end of the line), Enter, type `my first edit`, Esc, then `:wq` and Enter. `cat hello.txt` shows two lines.

Don't press Ctrl+S to save: in a terminal it can freeze the screen. Ctrl+Q unfreezes it.

## 4. E37: No write since last change

```bash
vim notes.txt
```

In normal mode type `e`, `x`, `i`, `t` (the word exit). "shopping" becomes "shoppint". Press Esc, then `:q` and Enter:

```
E37: No write since last change (add ! to override)
```

Three ways out:

- `u` (twice here) undoes the changes, then `:q` works
- `:q!` quits and throws the changes away (`cat notes.txt` shows the file unchanged)
- `:wq` keeps them

`:Wq` gives `E492: Not an editor command: Wq`. Commands are lowercase; check Caps Lock.

## 5. Ctrl+C and Ctrl+Z

```bash
vim notes.txt
```

Ctrl+C (Control, also on a Mac) shows `Type  :qa  and press <Enter> to exit Vim`. Do that.

```bash
vim notes.txt
```

Ctrl+Z prints `[1]+  Stopped  vim notes.txt`: Vim is paused, not closed. Bring it back with:

```bash
fg
```

Then `:q` and Enter. Opened the file again while Vim was stopped and got `E325: ATTENTION`? Press `q`, then `fg`.

## 6. A git commit message in Vim (optional)

Needs Git. In the video `~/practice` is a repo with `notes.txt` committed and one new line staged:

```bash
git init
git add notes.txt
git commit -m "First notes"
echo eggs >> notes.txt
git add notes.txt
git commit
```

Git opens Vim. Lines starting with `#` are ignored. Press `i`, type `Add eggs`, Esc, `:wq` and Enter. Then:

```bash
git log --oneline
```

Quitting with `:q!` instead leaves the message empty: `Aborting commit due to empty commit message.`

Not a Vim fan?

```bash
git commit -m "Add eggs"                        # no editor at all
git config --global core.editor nano            # nano from now on
git config --global core.editor "code --wait"   # VS Code
```

## Cheat sheet

| Keys | Meaning |
|---|---|
| `i`, `A` | start typing |
| Esc (or Ctrl+[) | stop typing, back to normal mode |
| `:w` | save |
| `:q` | quit (nothing changed) |
| `:wq` | save and quit |
| `:q!` | quit, throw changes away |
| `:qa` | quit all |
| `u` | undo |
| `fg` | back into a Vim stopped by Ctrl+Z |

Practise more with `vimtutor` (about 30 minutes, comes with Vim).

## Clean up

```bash
cd ~
rm -r practice
```

`rm -r` deletes for good, with no bin to restore from.
