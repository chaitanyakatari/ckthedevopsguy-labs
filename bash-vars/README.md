# Bash variables and quotes: the commands

For the video [Bash variables and quotes for beginners: why name = ck says command not found](https://youtu.be/MXNtsHahCFM) (Bash scripting, zero to hero, video 2). Blog post with the real screens: [ckthedevopsguy.com/blog/shvars/](https://ckthedevopsguy.com/blog/shvars/)

**Variable not working?** `name: command not found` or `ck: command not found`: no spaces around the `=`, as in `name=ck`. `world: command not found`: quote a value with a space, `greeting="Hello world"`. `cat: my: No such file or directory`: quote the variable, `cat "$file"`.

Files:

- [`greet.sh`](greet.sh): the script written in the video (step 7). Better: type it yourself in nano.

Where to type along:

- **Linux**: any terminal.
- **Windows**: WSL, the Ubuntu app. Not PowerShell: its variable rules are different (step 8).
- **Mac**: Terminal. Typed by hand, zsh behaves a little differently (step 8); scripts with `#!/bin/bash` run in bash.

Work in your `scripts` folder from [video 1](../bash-first/): `cd scripts` (or `mkdir scripts` first). The video uses GNU bash 5.2 on Debian 13.

## 1. Set and use a variable

```bash
name=ck
echo $name      # ck
echo name       # name: just the word
echo $Name      # an empty line: Name is a different, unset variable. No error.
```

Names: letters, numbers and `_`. `my_name` works, `my-name` doesn't.

## 2. Spaces around =

```bash
name = ck       # bash: name: command not found
name= ck        # bash: ck: command not found
name=ck         # works
```

Bash splits a line into words at the spaces; the first word is the command to run.

## 3. A value with a space

```bash
greeting=Hello world      # bash: world: command not found
greeting="Hello world"
echo $greeting            # Hello world
```

## 4. Double vs single quotes

```bash
name=ck
echo "Hello, $name"   # Hello, ck
echo 'Hello, $name'   # Hello, $name
echo "$HOME"          # your home folder
echo '$HOME'          # $HOME
```

| You want | Write |
|---|---|
| a variable inside text | `"Hello, $name"` |
| text exactly as typed | `'Hello, $name'` |
| an apostrophe | `"It's $name"` |
| a dollar sign | `'costs $5'` (in double quotes `$5` is empty) |

Stuck at a `>` prompt? A quote is missing: type it and press Enter, or press Ctrl+C.

## 5. A file name with a space

```bash
file="my notes.txt"
echo hi > "$file"     # > writes into the file, replacing what was there
ls                    # 'my notes.txt'
cat $file             # cat: my: No such file or directory
                      # cat: notes.txt: No such file or directory
cat "$file"           # hi
```

Always put double quotes around a variable.

## 6. A command's output, ${}, and printf

```bash
date +%A                   # the day of the week
today=$(date +%A)
echo "Today is $today"

fruit=apple
echo "I have 3 $fruits"    # I have 3   ($fruits is empty)
echo "I have 3 ${fruit}s"  # I have 3 apples

echo "one\ntwo"            # one\ntwo
printf "one\ntwo\n"        # two lines
```

## 7. Variables in a script

```bash
nano greet.sh
```

```bash
#!/bin/bash
name="CK"
day=$(date +%A)
echo "Hello, $name. Today is $day."
```

Ctrl+O, Enter, Ctrl+X. Then:

```bash
chmod +x greet.sh
./greet.sh          # Hello, CK. Today is <your day>.
echo "$day"         # empty: the script's variables are gone when it ends
```

## 8. On a Mac, and in PowerShell

| Mac Terminal (zsh), typed by hand | |
|---|---|
| `name = ck` | `zsh: command not found: name` (same mistake) |
| `cat $file` | works: zsh doesn't split variables. Quote anyway |
| `echo "one\ntwo"` | two lines: zsh's echo is different |
| scripts with `#!/bin/bash` | bash rules, as in the video |

PowerShell (from Microsoft's docs, not recorded): `$name = "ck"` (the `$` and spaces are fine there), and `$name` and `$Name` are the same variable. Or use WSL.

## Clean up

Keep `~/scripts` if you are going on to the next video. Otherwise remove today's files:

```bash
cd ~/scripts
rm greet.sh "my notes.txt"
```
