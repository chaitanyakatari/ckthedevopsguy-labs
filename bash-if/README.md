# Bash if statements: the commands

For the video [Bash if statements for beginners: check if a file exists, compare text and numbers](https://youtu.be/KyYVJb_AfS0) (Bash scripting, zero to hero, video 3). Blog post with the real screens: [ckthedevopsguy.com/blog/shif/](https://ckthedevopsguy.com/blog/shif/)

**if not working?** `[-f: command not found` or ``missing `]'``: a space after `[` and before `]`. `unary operator expected`: quote the variable. `unexpected end of file`: an `if` without its `fi`. A number test that is always true, and a file called `5`: use `-gt`, not `>`.

Files:

- [`check.sh`](check.sh): the if/else script from the video (step 4).
- [`nofi.sh`](nofi.sh): the same script without its last line, `fi`, to see `syntax error: unexpected end of file` (step 5).

Where to type along: Linux, or WSL on Windows (not PowerShell). On a Mac, Terminal works; zsh's differences are in step 9. The video uses GNU bash 5.2 on Debian 13.

## 1. Practice files

In your `scripts` folder from [video 1](../bash-first/):

```bash
cd scripts
mkdir backups
echo "buy milk" > notes.txt
```

## 2. Files and folders

```bash
if [ -f notes.txt ]; then echo "found it"; fi           # found it
if [ -f nope.txt ]; then echo "found it"; fi            # nothing: false, no error
if [ -d backups ]; then echo "backups is a folder"; fi  # backups is a folder
if [ -f backups ]; then echo "found it"; fi             # nothing: -f is for files
if [ ! -d logs ]; then mkdir logs; fi                   # makes logs only if it's missing
```

| Test | True when |
|---|---|
| `[ -f name ]` | a file |
| `[ -d name ]` | a folder |
| `[ -e name ]` | either |
| `[ ! ... ]` | the opposite |

## 3. The spaces

```bash
if [-f notes.txt]; then echo "found it"; fi    # bash: [-f: command not found
if [ -f notes.txt]; then echo "found it"; fi   # bash: [: missing `]'
type [                                          # [ is a shell builtin
```

`[` is a command: a space after it, a space before `]`.

## 4. if and else in a script

Write [`check.sh`](check.sh) in nano (or save the downloaded one into `~/scripts`):

```bash
#!/bin/bash
if [ -f notes.txt ]; then
  echo "notes.txt is here"
else
  echo "notes.txt is missing"
fi
```

```bash
chmod +x check.sh
./check.sh             # notes.txt is here
mv notes.txt old.txt
./check.sh             # notes.txt is missing
```

`mv old.txt notes.txt` puts it back.

## 5. A missing fi

```bash
chmod +x nofi.sh
./nofi.sh      # ./nofi.sh: line 6: syntax error: unexpected end of file
```

At the prompt, a missing `fi` shows a `>` and waits: type `fi` and Enter, or Ctrl+C.

## 6. Compare text

```bash
name=ck
if [ "$name" = "ck" ]; then echo "hi ck"; fi   # hi ck
if [$name = ck]; then echo "hi ck"; fi         # bash: [ck: command not found
answer=""
if [ $answer = yes ]; then echo "ok"; fi       # bash: [: =: unary operator expected
if [ "$answer" = yes ]; then echo "ok"; fi     # nothing: false, no error
```

One `=` with spaces around it. `==` works in bash, `=` works in every shell.

## 7. Compare numbers

| | |
|---|---|
| `-eq` `-ne` | equal, not equal |
| `-gt` `-lt` | greater than, less than |
| `-ge` `-le` | greater or equal, less or equal |
| `>` | not a comparison: it writes a file |

```bash
n=3
if [ $n > 5 ]; then echo "big"; fi     # big (wrong!)
ls                                      # a new, empty file called 5
rm 5
if [ "$n" -gt 5 ]; then echo "big"; else echo "small"; fi   # small
if [ abc -gt 5 ]; then echo "big"; fi  # bash: [: abc: integer expression expected
```

## 8. Contains, and elif

```bash
msg="hello world"
if [[ $msg == *world* ]]; then echo "it contains world"; fi    # it contains world
if [ "$msg" = *world* ]; then echo "it contains world"; fi     # nothing
```

```bash
x=7
if [ "$x" -lt 5 ]; then
  echo small
elif [ "$x" -lt 10 ]; then
  echo medium
else
  echo large
fi
# medium
```

| | `[ ]` | `[[ ]]` |
|---|---|---|
| works in | every shell | bash and zsh |
| patterns like `*world*` | no | yes |
| empty variable, no quotes | error | fine |

## 9. On a Mac, and in PowerShell

| Mac Terminal (zsh), typed by hand | |
|---|---|
| `[ $a == apple ]` | `zsh: = not found`: use one `=`, or `[[ ]]` |
| `[ "$x" = *world* ]` | `zsh: no matches found`: use `[[ ]]` |
| scripts with `#!/bin/bash` | work as in the video |

PowerShell (from Microsoft's docs, not recorded): `if (Test-Path notes.txt) { "found it" }`, and `-gt`, `-lt`, `-eq` for numbers. Or use WSL.

## Clean up

```bash
cd ~/scripts
rm check.sh old.txt
rmdir backups logs
```

`rmdir` only removes empty folders. Remove `nofi.sh` too if you downloaded it.
