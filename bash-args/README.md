# Bash script arguments and exit codes: the commands

For the video [Bash script arguments and exit codes: $1, $@, $? and set -e](https://youtu.be/J7w47TVNr6E) (Bash scripting, zero to hero, video 5). Blog post with the real screens: [ckthedevopsguy.com/blog/shargs/](https://ckthedevopsguy.com/blog/shargs/)

**Script says it worked, but it didn't?** Bash carries on after a failed command, and a script exits with the code of its last command. Put `set -euo pipefail` on line 2. Names with spaces split in two: `"$@"`, with the quotes. `unbound variable`: a misspelt or empty variable caught by `set -u`.

Files:

- [`greet.sh`](greet.sh): says hello to `$1` (step 3).
- [`backup.sh`](backup.sh): the finished backup script, with the usage check, `set -euo pipefail` and `"$@"` (step 6).

Where to type along: Linux, or WSL on Windows (not PowerShell). On a Mac, type `bash` first so you are in bash (differences in step 8). The video uses GNU bash 5.2 on Debian 13.

## 1. Practice files

```bash
cd ~/scripts
echo "buy milk" > notes.txt
echo "call the bank" > "my notes.txt"
mkdir backups
```

## 2. Exit codes and $?

```bash
cat notes.txt;  echo $?      # buy milk, 0
cat nope.txt;   echo $?      # No such file or directory, 1
echo $?                      # 0: this reports the echo before it
grep milk notes.txt;  echo $?   # buy milk, 0
grep bread notes.txt; echo $?   # nothing printed, 1
```

| Code | Usual meaning |
|---|---|
| 0 | it worked |
| 1 | general failure: missing file, grep found nothing |
| 2 | used wrong, like an unknown option (`grep --nope`) |
| 126 | permission denied (no `chmod +x`) |
| 127 | command not found |
| 130 | stopped with Ctrl+C |

## 3. $1: input for a script

```bash
#!/bin/bash
echo "Hello, $1"
```

```bash
chmod +x greet.sh
./greet.sh Sam          # Hello, Sam
./greet.sh              # Hello,       (no error: $1 is just empty)
./greet.sh Sam Lee      # Hello, Sam   (two arguments)
./greet.sh "Sam Lee"    # Hello, Sam Lee
```

## 4. $0, $#, "$@"

| | |
|---|---|
| `$0` | the script's name, usually as typed |
| `$1`, `$2` | first, second argument |
| `$#` | how many arguments |
| `"$@"` | all of them, each kept whole |

## 5. The first backup script, and the mistakes

```bash
#!/bin/bash
if [ $# -eq 0 ]; then
  echo "Usage: $0 file..."
  exit 1
fi
for f in $@; do        # no quotes: the mistake
  cp "$f" backups/
done
echo "Backup done!"
```

```bash
./backup.sh; echo $?                 # Usage: ./backup.sh file...  1
./backup.sh notes.txt                # Backup done!
./backup.sh "my notes.txt"           # cp: cannot stat 'my' ... Backup done!
./backup.sh nope.txt notes.txt; echo $?   # cp: cannot stat 'nope.txt' ... Backup done!  0
```

## 6. set -u, pipefail, and the fixed script

```bash
dest=backups
ls "$dset/"            # typo: lists / , the top of the system
set -u
ls "$dset/"            # bash: dset: unbound variable

cat nope.txt | wc -l; echo $?    # 0
set -o pipefail
cat nope.txt | wc -l; echo $?    # 1
```

Don't type `set -e` at the prompt: the next failing command closes your terminal. Turn the others off again with `set +u` and `set +o pipefail`, or open a new terminal.

The fixed script is [`backup.sh`](backup.sh): `set -euo pipefail` on line 2, and `"$@"` in quotes.

```bash
./backup.sh "my notes.txt"; ls backups     # Backup done!  'my notes.txt'  notes.txt
./backup.sh nope.txt notes.txt; echo $?    # only the cp error, then 1
```

## 7. When set -e doesn't stop

- `grep` finding nothing does stop the script. Use `if grep -q ...` when no match is fine.
- A command in an `if` or `while` test, or before `&&` or `||`, doesn't stop it.
- Let one failure through on purpose: `cp nope.txt backups/ || true`.

## 8. On a Mac, and in PowerShell

| Mac Terminal | |
|---|---|
| `$?`, `$1`, `"$@"`, `set -euo pipefail` | the same |
| cp errors | `cp: notes.txt: No such file or directory` |
| `set -u` in zsh | `zsh: dset: parameter not set` |
| `wc -l` | pads the number with spaces |
| scripts with `#!/bin/bash` | work as in the video |

PowerShell (from Microsoft's docs, not recorded): `$args[0]` is the first argument, `$LASTEXITCODE` the last program's exit code, and `$ErrorActionPreference = "Stop"` is the closest thing to `set -e` for PowerShell's own commands. Or use WSL.

## Clean up

```bash
cd ~/scripts
rm notes.txt "my notes.txt" greet.sh backup.sh
rm -r backups
```

Going on to the cron video? Skip the clean up: it makes its own notes file and backup script.
