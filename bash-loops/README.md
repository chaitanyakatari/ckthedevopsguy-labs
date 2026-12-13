# Bash for and while loops: the commands

For the video [Bash for and while loops for beginners: loop over files and read a file line by line](https://youtu.be/DjHxv89NDPM) (Bash scripting, zero to hero, video 4). Blog post with the real screens: [ckthedevopsguy.com/blog/shloops/](https://ckthedevopsguy.com/blog/shloops/)

**Loop misbehaving?** `syntax error near unexpected token`: a missing `do`. Names split in two: `for f in *.txt`, not `$(ls)`, and `"$f"` in quotes. `{1..$n}` printed as text: `$(seq 1 $n)`. Last line missing: the file has no new line at the end, `echo >> file` adds one.

Files:

- [`todo`](todo): the three-line to-do list, saved without a new line after the last line, exactly like the `printf` in step 3. Download it (don't copy and paste: pasting usually adds the missing new line).
- [`todo.sh`](todo.sh): the numbered to-do list script (step 8).

Where to type along: Linux, or WSL on Windows (not PowerShell). On a Mac, type `bash` first so you are in bash (differences in step 9). The video uses GNU bash 5.2 on Debian 13.

## 1. for over a list, and numbers

```bash
for fruit in apple banana cherry; do echo "I like $fruit"; done
for i in {1..5}; do echo "Number $i"; done
```

## 2. A missing do

```bash
for i in 1 2 3; echo $i; done   # bash: syntax error near unexpected token `echo'
```

A missing `done` shows a `>` and waits: type `done` and Enter, or Ctrl+C.

## 3. Practice files

```bash
cd ~/scripts
echo apple > a.txt
echo banana > b.txt
echo "call the bank" > "my notes.txt"
printf "buy milk\ncall mum\nfix bike" > todo   # no \n after the last line
ls
```

## 4. Loop over files

```bash
for f in $(ls); do echo "file: $f"; done    # "my notes.txt" becomes my + notes.txt
for f in *.txt; do echo "file: $f"; done    # three files, names whole
for f in *.txt; do cat $f; done             # cat: my: No such file or directory ...
for f in *.txt; do cat "$f"; done           # apple, banana, call the bank
for f in *.log; do echo "file: $f"; done    # file: *.log  (nothing matched)
```

## 5. Back up every file

```bash
mkdir backups
for f in *.txt; do echo cp "$f" "backups/$f.bak"; done   # dry run: prints the commands
for f in *.txt; do cp "$f" "backups/$f.bak"; done        # the real thing
ls backups
```

## 6. Counting

```bash
n=3
for i in {1..$n}; do echo "Number $i"; done       # Number {1..3}
for i in $(seq 1 $n); do echo "Number $i"; done   # 1, 2, 3
for ((i=1; i<=n; i++)); do echo "Number $i"; done # bash's own counting loop

c=1
while [ $c -le 3 ]; do echo "count $c"; c=$((c+1)); done
```

An endless loop (the counter never changes): Ctrl+C stops it.

```bash
for i in {1..5}; do if [ $i -eq 4 ]; then break; fi; echo "$i"; done     # 1 2 3
for i in {1..5}; do if [ $i -eq 2 ]; then continue; fi; echo "$i"; done  # 1 3 4 5
```

## 7. Read a file line by line, and the lost line

```bash
while read -r line; do echo "todo: $line"; done < todo   # only two lines
wc -l todo                                               # 2 todo
echo >> todo                                             # add the missing new line (>> adds, > wipes)
while read -r line; do echo "todo: $line"; done < todo   # all three
```

Can't change the file? `while read -r line || [ -n "$line" ]; do ...; done < todo`

## 8. A numbered to-do list script

```bash
#!/bin/bash
n=1
while read -r line; do
  echo "$n. $line"
  n=$((n+1))
done < todo
```

```bash
chmod +x todo.sh
./todo.sh      # 1. buy milk  2. call mum  3. fix bike
```

## 9. On a Mac, and in PowerShell

| Mac Terminal (zsh), typed by hand | |
|---|---|
| `for f in *.log` (no match) | `zsh: no matches found` |
| `{1..$n}` | counts in zsh, not in bash: use `seq` |
| `cat $f` | not split in zsh; quote it anyway |
| scripts with `#!/bin/bash` | work as in the video |

PowerShell (from Microsoft's docs, not recorded): `foreach ($f in Get-ChildItem *.txt) { $f.Name }` and `Get-Content todo | ForEach-Object { "todo: $_" }`. Or use WSL.

## Clean up

```bash
cd ~/scripts
rm a.txt b.txt "my notes.txt" todo todo.sh
rm -r backups
```

`rm -r` deletes for good: there is no trash.
