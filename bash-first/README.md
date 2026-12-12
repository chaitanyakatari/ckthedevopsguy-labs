# Your first Bash script: the commands

For the video [Your first Bash script: write it, run it, fix it (Permission denied, command not found)](https://youtu.be/CyiKBypHf1U) (Bash scripting, zero to hero, video 1). Blog post with the real screens: [ckthedevopsguy.com/blog/shfirst/](https://ckthedevopsguy.com/blog/shfirst/)

**Script won't run?** `Permission denied`: `chmod +x hello.sh`. `command not found`: type `./hello.sh`, not `hello.sh`. `cannot execute: required file not found`: Windows line endings, fixed with `sed -i 's/\r$//' hello.sh`.

Files:

- [`hello.sh`](hello.sh): the script as it is first written in the video (four lines). Better: write it yourself in nano (step 2), that's the point of the video.
- [`hello-win.sh`](hello-win.sh): the same script plus `echo "Bye!"`, saved with Windows (CRLF) line endings, to see the Windows error for yourself (step 7).

Where to type along:

- **Linux**: the Terminal app (Ubuntu: Ctrl+Alt+T).
- **Windows**: WSL, the Ubuntu app. Not PowerShell or Command Prompt: they aren't bash. Keep your scripts in your Linux home folder (`~`), not under `/mnt/c`: there `chmod` has no effect.
- **Mac**: Terminal. Its shell is zsh, but `/bin/bash` (3.2) is there and the `#!/bin/bash` line makes the script use it. Differences are in step 8.

The video uses GNU bash 5.2 and nano 8.4 on Debian 13. Check yours with `bash --version`.

## 1. A folder for your scripts

```bash
cd
mkdir scripts
cd scripts
```

Try the three commands the script will run: `echo Hello`, `date`, `pwd`.

## 2. Write hello.sh

```bash
nano hello.sh
```

Type these four lines (or save the downloaded [`hello.sh`](hello.sh) into `~/scripts`):

```bash
#!/bin/bash
echo "Hello from my first script!"
date
pwd
```

Ctrl+O, Enter (saves: `[ Wrote 4 lines ]`), Ctrl+X (quits). `^` in nano's menu means Control, on a Mac too.

## 3. command not found

```bash
hello.sh
```

`bash: hello.sh: command not found`. A bare name is only looked up in the folders on your `PATH`. `./` means "this folder".

## 4. Permission denied, and the fix

```bash
./hello.sh          # bash: ./hello.sh: Permission denied
ls -l hello.sh      # -rw-r--r-- ... no x
bash hello.sh       # runs: bash only reads the file
chmod +x hello.sh
ls -l hello.sh      # -rwxr-xr-x
./hello.sh
```

Output:

```text
Hello from my first script!
Sat Dec 12 12:03:52 UTC 2026
/home/ckthedevopsguy/scripts
```

Your date, time zone and user name will be your own. `chmod -x hello.sh` takes the x away again.

| Command | Needs chmod +x? | Runs with |
|---|---|---|
| `./hello.sh` | yes, once | the program on the `#!` line |
| `bash hello.sh` | no | bash, always |
| `sh hello.sh` | no | on Ubuntu and Debian `sh` is dash, not bash: avoid |

## 5. Edit it, run it again

`nano hello.sh`, arrow down to the empty last line, type `echo "Bye!"`, then Ctrl+O, Enter (`[ Wrote 5 lines ]`), Ctrl+X. `./hello.sh` now ends with `Bye!`. No new chmod: the x stays.

## 6. From another folder

```bash
cd
./hello.sh            # bash: ./hello.sh: No such file or directory
scripts/hello.sh      # runs; pwd prints your home folder
```

`pwd` shows where you ran the script from, not where the script is saved.

## 7. A script saved on Windows

Save the downloaded [`hello-win.sh`](hello-win.sh) into `~/scripts` (download it, don't copy and paste it: pasting turns the line endings back into Linux ones). Then:

```bash
cd ~/scripts
chmod +x hello-win.sh
cat hello-win.sh               # looks normal
./hello-win.sh                 # bash: ./hello-win.sh: cannot execute: required file not found
cat -A hello-win.sh            # every line ends in ^M$
sed -i 's/\r$//' hello-win.sh  # removes the carriage returns
cat -A hello-win.sh            # plain $ endings
./hello-win.sh                 # runs
```

To avoid it: save scripts with LF line endings. In VS Code, click `CRLF` at the bottom right and pick `LF`.

## 8. On a Mac

| Linux / WSL | Mac Terminal (zsh) |
|---|---|
| `bash: ./hello.sh: Permission denied` | `zsh: permission denied: ./hello.sh` |
| `bash: hello.sh: command not found` | `zsh: command not found: hello.sh` |
| `cannot execute: required file not found` | `bad interpreter: /bin/bash^M: no such file or directory` |
| `cat -A hello-win.sh` | `cat -e hello-win.sh` |
| `sed -i 's/\r$//' hello-win.sh` | `sed -i.bak 's/\r$//' hello-win.sh` (keeps a .bak copy; works on Linux too) |

`nano` on a Mac opens pico: same keys.

## Clean up

Keep `~/scripts` if you are going on to the next video. Otherwise:

```bash
cd
rm -r scripts
```

`rm -r` deletes for good: there is no trash.
