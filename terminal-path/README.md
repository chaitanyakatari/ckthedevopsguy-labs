# PATH explained for beginners: why "command not found" happens, and the fix

Lab for the video: https://youtu.be/A-Y2Ai6UHtI
Before this: [files, folders and rm](https://youtu.be/qNCd5v0gkqg) ([lab](../terminal-files/))

Recorded on a Mac (macOS 27.2.1, zsh 5.9). Linux (bash) and WSL work the same, except the start-up file is `~/.bashrc`. To keep the screen readable, PATH in the video was set to the Mac's standard list from `/etc/paths`; yours will have more folders in it. That's normal.

## Make the practice files
Mac (paste into Terminal):
```
mkdir -p /Users/Shared/practice/bin && cd /Users/Shared/practice
printf '#!/bin/zsh\necho "Hello from my first command!"\n' > bin/hello
```
Linux / WSL: use `~/practice` instead of `/Users/Shared/practice`, and `#!/bin/bash` instead of `#!/bin/zsh`.
hello starts out not executable, on purpose: you'll hit the same `permission denied` as in the video.

## Follow along, in this order
```
ls bin                  # hello
hello                   # command not found: hello  (it's not in a PATH folder)
echo $PATH              # the folders the shell searches, separated by colons; first match wins
which ls                # /bin/ls
which hello             # hello not found  (bash on Linux may print nothing, or "no hello in ...")
cat bin/hello           # a two-line script: #!/bin/zsh, then an echo
bin/hello               # permission denied: found (a slash skips PATH), but not executable yet
chmod +x bin/hello      # silent = it worked
bin/hello               # Hello from my first command!
cd bin
hello                   # still command not found: a plain name always searches PATH
./hello                 # works: ./ means "the one in this folder"
cd ..
export PATH="$PATH:/Users/Shared/practice/bin"   # Linux: "$PATH:$HOME/practice/bin"
hello                   # works from just the name
which hello             # /Users/Shared/practice/bin/hello
```
For your own folder: `cd` into it and run `pwd` to get its full path for the export line.

`export` only lasts in this window. A new window forgets it: that's what `~/.zshrc` is for (below).

## brew: command not found, right after installing Homebrew
Only if you have Homebrew installed on an Apple-chip Mac (no Homebrew yet? just read along: the next video installs it):
```
brew --version                                # command not found: brew
/opt/homebrew/bin/brew --version              # works: it was there all along
eval "$(/opt/homebrew/bin/brew shellenv zsh)" # the line from Homebrew's "Next steps"
brew --version                                # found
echo $PATH | tr ':' '\n'                      # one folder per line: /opt/homebrew/bin and /opt/homebrew/sbin at the top
```

## Make it permanent: ~/.zshrc
```
nano ~/.zshrc           # Linux / WSL (bash): nano ~/.bashrc
```
1. If the file already has lines, go to the end.
2. Type or paste the export line: `export PATH="$PATH:/Users/Shared/practice/bin"`, then Enter.
3. Ctrl+O, then Enter, saves. Ctrl+X quits. (On a Mac, nano is really pico, so the top says UW PICO. Same keys.)

Check it:
```
zsh -i -c 'which hello'  # a brand-new shell, like a new window: /Users/Shared/practice/bin/hello
source ~/.zshrc          # load it into the window you already have open
```

### The brew line: only for Homebrew on an Apple-chip Mac
No Homebrew, or an Intel Mac? Skip this. Open a new window first: if `brew` already works there (some installs add the line for you), skip it too.
```
echo 'eval "$(/opt/homebrew/bin/brew shellenv zsh)"' >> ~/.zprofile   # >> adds to the end; one > would replace the file
cat ~/.zprofile
```

## Broke it? Recovery
- **Forgot `$PATH` in export, and now even `ls` is command not found:** close the window and open a new one. `export` only changed that window.
- **A bad line in `~/.zshrc` (or `~/.zprofile`), and even `nano` is command not found:** use the full path:
  ```
  /usr/bin/nano ~/.zshrc
  ```
  Fix or delete the bad line, Ctrl+O, Enter, Ctrl+X, then open a new window.
- **A typo** won't break your Mac: the terminal still opens and tells you the line number. Open the file again and fix that line.

## Common mistakes
| You see | Why | Fix |
|---|---|---|
| `command not found: hello`, but `ls` shows it | its folder isn't in PATH | `./hello`, the full path, or add the folder with `export` |
| `permission denied: bin/hello` | found, but not executable | `chmod +x bin/hello` |
| `hello` still not found inside its own folder | a plain name only searches PATH | `./hello` |
| everything is command not found after an export | `$PATH` left out, so the list was replaced | new window; keep `"$PATH:..."` |
| works now, gone in a new window | `export` only lasts in this window | put the line in `~/.zshrc` (bash: `~/.bashrc`) |
| `brew: command not found` after installing | /opt/homebrew/bin isn't in PATH | the `eval "$(/opt/homebrew/bin/brew shellenv zsh)"` line, kept in `~/.zprofile` |

## Windows PowerShell
Not run in the video, from Microsoft's documentation. The variable is `Path`: `$env:Path` shows it, with semicolons between folders. command not found reads `... is not recognized as the name of a cmdlet`. `.\hello` runs the one in this folder.
To change Path for good: Start, search **Edit environment variables for your account**, under User variables pick Path, Edit, New, paste the folder, OK, OK. Then close and reopen the terminal.
WSL is a real Linux: everything works as shown, with `~/.bashrc`.

## Cleaning up
Remove the line you added to `~/.zshrc` (nano, delete the line, save) if you don't want the practice folder in PATH. Then `cd /Users/Shared` and `rm -r practice`.

## Next
[Homebrew: install anything from the terminal](https://youtu.be/BpJbM5E08BI) ([lab](../terminal-homebrew/)).
