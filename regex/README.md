# Regex, zero to hero: the practice files, and every command from the videos with the real outputs

For the course **Regex, zero to hero** ([playlist](https://www.youtube.com/playlist?list=PLVvmFBEuIeyE)):

1. [Regex for beginners: find anything in any file with grep](https://youtu.be/awL9LntMaY0): [steps](#video-1-your-first-regex-with-grep)
2. [grep -E for beginners: extract emails, dates, phone numbers and IP addresses with regex](https://youtu.be/0PuxGEpoNxk): [steps](#video-2-extract-data-with-grep--e)
3. [grep OR, groups and NOT: match this or that, whole words, and lines that don't contain a word](https://youtu.be/Hye93cxhUpA): [steps](#video-3-or-groups-and-not)
4. [sed for beginners: find and replace, delete lines, and capture groups (sed s///g, -n p, \1, -i)](https://youtu.be/H-n8BMIabGc): [steps](#video-4-find-and-replace-with-sed)
5. [sed -i "invalid command code" and grep -P "invalid option -- P" on a Mac: Mac vs Linux regex, fixed](https://youtu.be/25QOo9y0cRQ): [steps](#video-5-mac-vs-linux-regex-errors)
6. [Greedy vs lazy regex: why .* matches too much and how to stop at the first match (\K, lookahead)](https://youtu.be/8YTE5pTGtPI): [steps](#video-6-greedy-vs-lazy)

Files, all made up (a small plant shop's data, nobody real):

| File | Used in | What's in it |
|---|---|---|
| [`orders.log`](orders.log) | videos 1 to 6 | 22 lines of a shop's order log: date, time, level, order, user, total, status |
| [`customers.txt`](customers.txt) | videos 2, 4 and 5 | 8 customers: name, email, phone number, join date, in messy shapes on purpose |
| [`visits.log`](visits.log) | videos 2, 3 and 4 | 10 lines of a web server's access log. The IP addresses come from the ranges kept for documentation (192.0.2.x, 198.51.100.x, 203.0.113.x), so they belong to nobody |
| [`stock.txt`](stock.txt) | video 3 | 8 products: sku, item, quantity, price. Some names are inside others (moss, mossy; cat, catnip) and two have round brackets, on purpose |

Recorded in a throwaway Ubuntu 24.04 container with GNU grep 3.11 and GNU sed 4.9, the tools you get on Linux and in WSL. Video 5 was recorded half on a Mac, with the Mac's own BSD grep and sed. Every output below is copied from the video's own run on these exact files. The Mac lines were checked with the Mac's own grep; the PowerShell notes come from Microsoft's documentation and were not run.

## Get the files

Put all four files in one folder and run every command from inside that folder.

**Linux, WSL, Git Bash or a Mac:**

```bash
mkdir regex-practice
cd regex-practice
curl -O https://raw.githubusercontent.com/chaitanyakatari/ckthedevopsguy-labs/main/regex/orders.log
curl -O https://raw.githubusercontent.com/chaitanyakatari/ckthedevopsguy-labs/main/regex/customers.txt
curl -O https://raw.githubusercontent.com/chaitanyakatari/ckthedevopsguy-labs/main/regex/visits.log
curl -O https://raw.githubusercontent.com/chaitanyakatari/ckthedevopsguy-labs/main/regex/stock.txt
ls
```

Or copy them from the video descriptions: in your terminal run `nano orders.log`, paste, then Ctrl+O, Enter, Ctrl+X. Do the same for the others.

**Windows:** make the files inside WSL or Git Bash, not in Notepad. A file saved in Windows Notepad has Windows line endings, and then `grep 'failed$' orders.log` finds nothing.

## Video 1: your first regex with grep

[Regex for beginners: find anything in any file with grep](https://youtu.be/awL9LntMaY0) (7:40). I searched the log for 12.50 and grep also found order 12350: in a regex, a dot means any one character. The video teaches `^` and `$`, the dot, `[ ]`, `[^ ]`, the star and `.*`, and why you always put the pattern in single quotes.

### Why 12.50 found the wrong lines

```bash
grep '12.50' orders.log
```

```
2026-12-01 09:31:07 WARN order=12303 user=cara total=12.50 status=retry
2026-12-01 11:47:30 INFO order=12350 user=amy total=19.99 status=paid
2026-12-01 14:10:44 INFO order=12450 user=ben total=12.50 status=paid
2026-12-02 09:12:48 ERROR order=12455 user=jon total=12.50 status=failed
```

Four lines, and the second one is order 12350 with a total of 19.99. The dot matched the 3. A backslash makes it a real dot:

```bash
grep '12\.50' orders.log
```

```
2026-12-01 09:31:07 WARN order=12303 user=cara total=12.50 status=retry
2026-12-01 14:10:44 INFO order=12450 user=ben total=12.50 status=paid
2026-12-02 09:12:48 ERROR order=12455 user=jon total=12.50 status=failed
```

### Plain words first

```bash
head -5 orders.log
```

```
2026-12-01 09:02:11 INFO order=12301 user=amy total=8.00 status=paid
2026-12-01 09:15:42 INFO order=12302 user=ben total=24.90 status=paid
2026-12-01 09:31:07 WARN order=12303 user=cara total=12.50 status=retry
2026-12-01 10:04:55 INFO order=12304 user=dev total=3.20 status=paid
2026-12-01 10:22:19 ERROR order=12305 user=eli total=56.00 status=failed
```

```bash
grep ERROR orders.log
```

```
2026-12-01 10:22:19 ERROR order=12305 user=eli total=56.00 status=failed
2026-12-01 13:38:02 ERROR order=12352 user=gus total=105.00 status=failed
2026-12-02 09:12:48 ERROR order=12455 user=jon total=12.50 status=failed
2026-12-02 14:05:52 ERROR order=12460 user=moe total=17.80 status=failed
```

grep prints every line that contains the pattern, anywhere in the line.

```bash
grep error orders.log
```

No output, just the prompt again. That means no line matched: grep is case sensitive.

```bash
grep -ic error orders.log
```

```
4
```

- `-i` ignores case.
- `-c` counts the matching lines instead of printing them.
- Both letters can go after one dash.

```bash
grep -c paid orders.log
```

```
13
```

### ^ and $: start and end of the line

```bash
grep '^2026-12-02 09' orders.log
```

```
2026-12-02 09:12:48 ERROR order=12455 user=jon total=12.50 status=failed
2026-12-02 09:58:27 INFO order=12456 user=kim total=64.20 status=paid
```

`^` at the start of a pattern means the line starts here. Every order on 2 December between 9 and 10.

```bash
grep '^ERROR' orders.log
```

No output. The error lines start with a date, not with the word ERROR.

```bash
grep 'failed$' orders.log
```

```
2026-12-01 10:22:19 ERROR order=12305 user=eli total=56.00 status=failed
2026-12-01 13:38:02 ERROR order=12352 user=gus total=105.00 status=failed
2026-12-02 09:12:48 ERROR order=12455 user=jon total=12.50 status=failed
2026-12-02 14:05:52 ERROR order=12460 user=moe total=17.80 status=failed
```

`$` means the line ends here. `^` and `$` don't match any characters: they pin the pattern to a place.

### The dot: any one character

`-o` prints only the part that matched, not the whole line:

```bash
grep -o '12.50' orders.log
```

```
12.50
12350
12450
12.50
12.50
```

Five matches: the three 12.50 totals, plus 12350 and 12450 inside order numbers, where the dot matched a 3 and a 4.

```bash
grep -o '12\.50' orders.log
```

```
12.50
12.50
12.50
```

### [ ]: one character from a set

```bash
grep 'order=1245[0-3]' orders.log
```

```
2026-12-01 14:10:44 INFO order=12450 user=ben total=12.50 status=paid
2026-12-01 15:26:58 WARN order=12451 user=hana total=42.00 status=retry
2026-12-01 16:51:21 INFO order=12452 user=ivo total=9.90 status=paid
2026-12-01 18:09:36 INFO order=12453 user=cara total=31.00 status=paid
```

`[0-3]` is one digit from 0 to 3.

```bash
grep 'total=[0-9][0-9][0-9]' orders.log
```

```
2026-12-01 13:38:02 ERROR order=12352 user=gus total=105.00 status=failed
```

A total that starts with three digits: a hundred or more. Each pair of brackets is exactly one character.

```bash
grep -c 'total=[^1]' orders.log
```

```
14
```

A `^` just inside `[` means "not": totals that don't start with a 1. 22 lines, minus the 8 totals that start with 1.

### The star: zero or more

```bash
grep 'ERROR.*12\.50' orders.log
```

```
2026-12-02 09:12:48 ERROR order=12455 user=jon total=12.50 status=failed
```

`*` means the thing before it, zero or more times. `.*` is anything at all, so it fills the gap between ERROR and 12.50.

```bash
grep -o 'user=[a-z]*' orders.log | head -5
```

```
user=amy
user=ben
user=cara
user=dev
user=eli
```

`[a-z]*` is any run of small letters. The bar `|` is a pipe: it sends grep's output into the next command. `head -5` shows the first five.

```bash
grep -o 'user=[a-z]*' orders.log | sort | uniq -c | sort -rn | head -3
```

```
      4 user=amy
      3 user=ben
      2 user=fay
```

- `sort` puts the same names next to each other.
- `uniq -c` counts each one. It only merges lines that are next to each other, which is why `sort` comes first.
- `sort -rn` puts the biggest number first.
- `head -3` keeps the top three. dev and cara also have 2 orders each; fay comes third only because of how sort breaks the tie.

### Always use single quotes

| | |
|---|---|
| why | your shell reads `*` `[ ]` `?` `$` `\` and spaces first, and may change them before grep runs |
| safe | `grep 'total=1.*' orders.log` |
| risky | `grep total=1.* orders.log` |
| Mac zsh | `zsh: no matches found: total=1.*` |

Without quotes, `12\.50` reaches grep as `12.50` (the shell eats the backslash), and you're back to the four wrong lines with no warning. If a file name in the folder happens to match an unquoted pattern, the shell swaps your pattern for that file name and grep quietly finds nothing.

### Cheat sheet: your first regex

| Symbol | Means |
|---|---|
| `^`  `$` | start of the line, end of the line |
| `.` | any one character |
| `\.` | a real dot |
| `[0-9]`  `[^1]` | one character from the set, one not in it |
| `*`  `.*` | zero or more of the thing before; anything |
| `-o`  `-c`  `-i` | only the match, count lines, ignore case |

### Beginner mistakes (video 1)

| You see | Why | Fix |
|---|---|---|
| `12.50` also finds `12350` | a dot is any one character | `12\.50` |
| no output at all | nothing matched (not an error), or the case is different | check the spelling, or add `-i` |
| `grep '^ERROR'` finds nothing | `^` means the very start of the line, and these lines start with a date | drop the `^`, or match what really starts the line |
| `[10-20]` doesn't mean 10 to 20 | brackets are one character: a 1, a 0 to 2, or a 0 | match the digits one at a time |
| a `^` that means "not" | only right after `[` | at the start of a pattern it means start of line |
| `zsh: no matches found` (Mac) | the pattern isn't in quotes, so zsh tried it as a file name | put the pattern in single quotes |
| `failed$` finds nothing on Windows | the file has Windows line endings (saved in Notepad) | make the file in WSL or Git Bash |
| `-c` gives 4 but `-o` prints 5 | `-c` counts lines, `-o` prints every match | expected |

## Video 2: extract data with grep -E

[grep -E for beginners: extract emails, dates, phone numbers and IP addresses with regex](https://youtu.be/0PuxGEpoNxk) (5:58). One grep command pulls every email out of a messy customer list. The video teaches `+`, `?`, `{4}` and `{1,3}`, `grep -E` and `grep -o`, then the patterns for dates, phone numbers, IP addresses and emails, and why `\d` isn't a digit in grep. It uses all three files.

### Every email, one command

```bash
cat customers.txt
```

```
amy    amy.lowe@example.com       555-0142   joined 2025-03-14
ben    ben_ortiz@example.org      555 0199   joined 2025-07-02
cara   cara@mail.example.com      5550173    joined 2026-01-20
dev    dev.patel@example          555-0110   joined 2026-02-09
eli    eli@example.co.uk          555-0186   joined 2026-04-30
fay    FAY.GREEN@EXAMPLE.COM      555-0124   joined 2026-06-11
gus    no email                   555-01     joined 2026-08-05
hana   hana+shop@example.com      555-0157   joined 2026-11-23
```

```bash
grep -oiE '[a-z0-9._+-]+@[a-z0-9.-]+\.[a-z]+' customers.txt
```

```
amy.lowe@example.com
ben_ortiz@example.org
cara@mail.example.com
eli@example.co.uk
FAY.GREEN@EXAMPLE.COM
hana+shop@example.com
```

Six emails and nothing else. `-oiE` is three options after one dash: `-o`, `-i` and `-E`.

### + and grep -E

```bash
grep -o '[0-9]+' orders.log
```

No output. Plain grep reads `+` as a real plus sign, and there's no plus in the file.

```bash
grep -oE '[0-9]+' orders.log | head -4
```

```
2026
12
01
09
```

`-E` switches on extended patterns: now `+`, `?` and `{ }` are symbols. `+` means one or more, so every run of digits comes out on its own line.

```bash
grep -oE 'total=[0-9]+\.[0-9]+' orders.log | head -3
```

```
total=8.00
total=24.90
total=12.50
```

### ? means maybe

```bash
grep -o '555.....' customers.txt
```

```
555-0142
555 0199
5550173 
555-0110
555-0186
555-0124
555-01  
555-0157
```

Close, but a dot takes any character, spaces too. `5550173` has a space after it, and gus's broken `555-01` has two. You can't see them, but they're there.

```bash
grep -oE '555[ -]?[0-9][0-9][0-9][0-9]' customers.txt
```

```
555-0142
555 0199
5550173
555-0110
555-0186
555-0124
555-0157
```

- `?` means the thing before it, once or not at all. Here the thing is the whole `[ -]`: a space or a dash, maybe.
- A dash at the end of square brackets is a real dash, not a range.
- Seven good numbers in all three styles. gus's `555-01` is too short, so it's left out.

### {n}: exactly how many

```bash
grep -oE '555[ -]?[0-9]{4}' customers.txt
```

```
555-0142
555 0199
5550173
555-0110
555-0186
555-0124
555-0157
```

`{4}` is exactly four of the thing before. Same seven, shorter pattern.

```bash
grep -oE '[0-9]{4}-[0-9]{2}-[0-9]{2}' customers.txt
```

```
2025-03-14
2025-07-02
2026-01-20
2026-02-09
2026-04-30
2026-06-11
2026-08-05
2026-11-23
```

Every join date.

```bash
grep -oE '^[0-9]{1,3}\.[0-9]{1,3}\.[0-9]{1,3}\.[0-9]{1,3}' visits.log | sort | uniq -c | sort -rn
```

```
      4 203.0.113.7
      3 192.0.2.140
      2 198.51.100.23
      1 198.51.100.250
```

- `{1,3}` is one to three. An IP address is four numbers of one to three digits, with real dots between.
- `^` keeps it to the start of the line, where the visitor's address is.
- `sort | uniq -c | sort -rn` counts them, as in video 1. One address made four visits.
- The pattern checks the shape only: it can't tell you an address is valid.

### Read the email pattern

| Piece | Means |
|---|---|
| `[a-z0-9._+-]+` | the name: letters, digits, `.` `_` `+` `-` |
| `@` | a real at sign |
| `[a-z0-9.-]+` | the domain: letters, digits, dots, dashes |
| `\.[a-z]+` | a real dot, then letters: com, org, uk |
| `-i` | an option, outside the quotes: capitals too |

Inside square brackets, a dot and a plus are plain characters, so they need no backslash. The dash goes last, so it's a real dash.

### What the pattern skipped, and why

```bash
grep -cE '[a-z0-9._+-]+@[a-z0-9.-]+\.[a-z]+' customers.txt
```

```
5
```

Without `-i`: five. Fay's email is in capitals, and the brackets only list small letters.

```bash
grep dev customers.txt
```

```
dev    dev.patel@example          555-0110   joined 2026-02-09
```

Dev's email has no dot after the at sign, so it never matched. A pattern checks the shape; it can't tell you an email really exists.

### Mistake: \d isn't a digit here

```bash
grep -oE '\d+' customers.txt | head -3
```

```
d
d
d
```

In grep on Linux, `\d` is just the letter d (these come from "joined"). `\d` comes from other regex styles, like Python's.

```bash
grep -oE '[0-9]+' customers.txt | head -3
```

```
555
0142
2025
```

Use `[0-9]`. It works in every grep.

### Cheat sheet: extract data

| What | Pattern |
|---|---|
| `grep -oE` | extended patterns, only the matches |
| `+`  `?` | one or more; once or not at all |
| `{4}`  `{1,3}` | exactly four; one to three |
| date | `[0-9]{4}-[0-9]{2}-[0-9]{2}` |
| phone (this file) | `555[ -]?[0-9]{4}` |
| IP address | `[0-9]{1,3}\.[0-9]{1,3}\.[0-9]{1,3}\.[0-9]{1,3}` |
| email | `[a-z0-9._+-]+@[a-z0-9.-]+\.[a-z]+` with `-i` |
| digit | `[0-9]`, not `\d` |

### Beginner mistakes (video 2)

| You see | Why | Fix |
|---|---|---|
| `grep -o '[0-9]+'` prints nothing | plain grep reads `+` as a real plus sign | add `-E` |
| `\d+` prints `d` | in GNU grep `\d` is the letter d | `[0-9]` |
| a dot grabbed a space | `.` is any character, spaces too | say exactly what you mean: `[ -]?` |
| an email in capitals is missing | `[a-z]` is small letters only | add `-i` |
| an email without a dot after `@` is missing | the pattern needs a real dot before the ending | expected: a pattern checks the shape |
| `egrep` in an old guide | the old name for `grep -E`; some Linux systems now print a warning | type `grep -E` |

## Video 3: OR, groups and NOT

[grep OR, groups and NOT: match this or that, whole words, and lines that don't contain a word](https://youtu.be/Hye93cxhUpA) (5:35). One grep command finds every order that failed or went to retry. The video teaches the bar `|` (this or that), round brackets `( )` (groups), `grep -v` (the lines that don't match), whole words with `-w` and `\b`, and the error `grep: Unmatched ( or \(`. It uses `orders.log`, `visits.log` and the new `stock.txt`.

### | means or

```bash
grep -E 'failed|retry' orders.log
```

```
2026-12-01 09:31:07 WARN order=12303 user=cara total=12.50 status=retry
2026-12-01 10:22:19 ERROR order=12305 user=eli total=56.00 status=failed
2026-12-01 13:38:02 ERROR order=12352 user=gus total=105.00 status=failed
2026-12-01 15:26:58 WARN order=12451 user=hana total=42.00 status=retry
2026-12-02 09:12:48 ERROR order=12455 user=jon total=12.50 status=failed
2026-12-02 11:20:40 WARN order=12458 user=lea total=88.00 status=retry
2026-12-02 14:05:52 ERROR order=12460 user=moe total=17.80 status=failed
```

Seven lines: every order that failed or went to retry. With `-E` the bar means or.

```bash
grep 'failed|retry' orders.log
```

No output. Without `-E` the bar is a plain bar character, and no line has `failed|retry` in it. Keep the quotes too: outside quotes, `|` is the shell's pipe.

```bash
grep -E 'ERROR|WARN' orders.log
```

The same seven lines: here every failed order is an ERROR line and every retry is a WARN line.

### ( ) keeps the or in its place

```bash
grep -oE 'user=amy|ben' orders.log | sort | uniq -c
```

```
      3 ben
      4 user=amy
```

The bar splits the whole pattern: this asks for `user=amy`, or `ben` anywhere. So the second count is `ben` on its own.

```bash
grep -oE 'user=(amy|ben)' orders.log | sort | uniq -c
```

```
      4 user=amy
      3 user=ben
```

Round brackets keep the or inside: `user=` and then amy or ben.

### Repeat a group

```bash
grep -oE '^([0-9]{1,3}\.){3}[0-9]{1,3}' visits.log | sort -u
```

```
192.0.2.140
198.51.100.23
198.51.100.250
203.0.113.7
```

`([0-9]{1,3}\.){3}` is one to three digits and a dot, three times; then the last number. It's the IP address pattern from video 2, shorter.

### grep -v: lines that don't match

```bash
grep -v 'status=paid' orders.log
```

```
2026-12-01 09:31:07 WARN order=12303 user=cara total=12.50 status=retry
2026-12-01 10:22:19 ERROR order=12305 user=eli total=56.00 status=failed
2026-12-01 12:05:13 INFO order=12351 user=fay total=7.50 status=refunded
2026-12-01 13:38:02 ERROR order=12352 user=gus total=105.00 status=failed
2026-12-01 15:26:58 WARN order=12451 user=hana total=42.00 status=retry
2026-12-02 09:12:48 ERROR order=12455 user=jon total=12.50 status=failed
2026-12-02 10:33:19 INFO order=12457 user=dev total=5.75 status=refunded
2026-12-02 11:20:40 WARN order=12458 user=lea total=88.00 status=retry
2026-12-02 14:05:52 ERROR order=12460 user=moe total=17.80 status=failed
```

`-v` turns grep around: it prints the lines that don't match. Nine lines aren't paid, two of them refunded.

```bash
grep -vE 'paid|refunded' orders.log
```

```
2026-12-01 09:31:07 WARN order=12303 user=cara total=12.50 status=retry
2026-12-01 10:22:19 ERROR order=12305 user=eli total=56.00 status=failed
2026-12-01 13:38:02 ERROR order=12352 user=gus total=105.00 status=failed
2026-12-01 15:26:58 WARN order=12451 user=hana total=42.00 status=retry
2026-12-02 09:12:48 ERROR order=12455 user=jon total=12.50 status=failed
2026-12-02 11:20:40 WARN order=12458 user=lea total=88.00 status=retry
2026-12-02 14:05:52 ERROR order=12460 user=moe total=17.80 status=failed
```

`-v` works with the bar too: leave out paid and refunded, and the seven problem orders are left.

### Whole words: -w and \b

```bash
cat stock.txt
```

```
sku   item                 qty   price
P101  fern (small)          12    8.00
P102  moss                  40    3.20
P103  moss ball             25    5.75
P104  mossy rock             6   19.99
P105  cactus                 0    7.50
P106  catnip                18    4.10
P107  cat palm               3   24.90
P108  snake plant (large)    9   15.00
```

```bash
grep moss stock.txt
```

```
P102  moss                  40    3.20
P103  moss ball             25    5.75
P104  mossy rock             6   19.99
```

`moss` is inside `mossy` too.

```bash
grep -w moss stock.txt
```

```
P102  moss                  40    3.20
P103  moss ball             25    5.75
```

`-w` matches whole words only. A word is letters, digits and underscores, so the space after `moss` in "moss ball" ends the word, and `mossy` is skipped.

```bash
grep -E '\bcat\b' stock.txt
```

```
P107  cat palm               3   24.90
```

`\b` marks a word edge inside the pattern: `cat` on its own, not catnip. It's `\b` with a b, not `\d`.

### Mistake: Unmatched ( or \(

```bash
grep -E 'plant (' stock.txt
```

```
grep: Unmatched ( or \(
```

With `-E` an open round bracket starts a group, and this one never closes. Two fixes:

```bash
grep -E 'plant \(' stock.txt
```

```
P108  snake plant (large)    9   15.00
```

A backslash makes it a real bracket.

```bash
grep -F 'plant (' stock.txt
```

```
P108  snake plant (large)    9   15.00
```

`-F` means fixed text: no symbols at all, every character is itself.

### Cheat sheet: OR, groups and NOT

| What | Pattern |
|---|---|
| this or that | `grep -E 'failed\|retry'` |
| or inside a part | `'user=(amy\|ben)'` |
| repeat a part | `([0-9]{1,3}\.){3}` |
| lines that don't match | `grep -v`, `grep -vE 'paid\|refunded'` |
| whole word | `grep -w moss` |
| word edge | `'\bcat\b'` |
| a real `(` | `\(` with `-E`, or `grep -F` |

### Beginner mistakes (video 3)

| You see | Why | Fix |
|---|---|---|
| `grep 'failed\|retry'` prints nothing | without `-E` the bar is a plain character | add `-E` |
| the bar outside quotes runs another command | outside quotes `\|` is the shell's pipe | keep the pattern in single quotes |
| `user=amy\|ben` counts `ben` on its own | the bar splits the whole pattern | round brackets: `user=(amy\|ben)` |
| `grep moss` also finds mossy | `moss` is inside `mossy` | `grep -w moss` |
| `grep: Unmatched ( or \(` | with `-E` an open bracket starts a group | `\(`, or `grep -F` |
| `parentheses not balanced` on a Mac | the same mistake in the Mac's words | the same fix |

## Video 4: find and replace with sed

[sed for beginners: find and replace, delete lines, and capture groups (sed s///g, -n p, \1, -i)](https://youtu.be/H-n8BMIabGc) (5:31). One sed command turns every year-first date into day.month.year. The video teaches `s/old/new/` and `g`, deleting lines with `/pattern/d`, printing some lines with `-n` and `p`, capture groups with `-E` and `\1 \2 \3`, the error ``unknown option to `s'``, and changing the file itself with `-i.bak`. It uses `customers.txt`, `orders.log` and `visits.log`, with GNU sed 4.9.

### Rewrite every date

```bash
sed -E 's/([0-9]{4})-([0-9]{2})-([0-9]{2})/\3.\2.\1/' customers.txt | head -3
```

```
amy    amy.lowe@example.com       555-0142   joined 14.03.2025
ben    ben_ortiz@example.org      555 0199   joined 02.07.2025
cara   cara@mail.example.com      5550173    joined 20.01.2026
```

The three round brackets catch the year, the month and the day; `\3.\2.\1` writes them back in the other order. Explained step by step below.

### s/old/new/ and g

```bash
sed 's/-/./' customers.txt | head -2
```

```
amy    amy.lowe@example.com       555.0142   joined 2025-03-14
ben    ben_ortiz@example.org      555 0199   joined 2025.07-02
```

`s` means substitute: find `-`, put `.` there. Without `g` only the first match on each line changes, so amy's phone number changed and her date didn't.

```bash
sed 's/-/./g' customers.txt | head -2
```

```
amy    amy.lowe@example.com       555.0142   joined 2025.03.14
ben    ben_ortiz@example.org      555 0199   joined 2025.07.02
```

`g` (global) changes every match on the line. Only the find part is a pattern; the replace part is plain text, apart from a few backslash codes like `\1`. sed prints the result and leaves the file alone.

### Delete lines: /pattern/d

```bash
sed '/status=paid/d' orders.log
```

```
2026-12-01 09:31:07 WARN order=12303 user=cara total=12.50 status=retry
2026-12-01 10:22:19 ERROR order=12305 user=eli total=56.00 status=failed
2026-12-01 12:05:13 INFO order=12351 user=fay total=7.50 status=refunded
2026-12-01 13:38:02 ERROR order=12352 user=gus total=105.00 status=failed
2026-12-01 15:26:58 WARN order=12451 user=hana total=42.00 status=retry
2026-12-02 09:12:48 ERROR order=12455 user=jon total=12.50 status=failed
2026-12-02 10:33:19 INFO order=12457 user=dev total=5.75 status=refunded
2026-12-02 11:20:40 WARN order=12458 user=lea total=88.00 status=retry
2026-12-02 14:05:52 ERROR order=12460 user=moe total=17.80 status=failed
```

The same nine lines as `grep -v 'status=paid'` in video 3.

### Print some lines: -n and p

```bash
sed -n '2,4p' orders.log
```

```
2026-12-01 09:15:42 INFO order=12302 user=ben total=24.90 status=paid
2026-12-01 09:31:07 WARN order=12303 user=cara total=12.50 status=retry
2026-12-01 10:04:55 INFO order=12304 user=dev total=3.20 status=paid
```

`-n` stops sed printing every line; `p` prints the ones you ask for: here lines 2 to 4.

```bash
sed -n '/ERROR/p' orders.log
```

```
2026-12-01 10:22:19 ERROR order=12305 user=eli total=56.00 status=failed
2026-12-01 13:38:02 ERROR order=12352 user=gus total=105.00 status=failed
2026-12-02 09:12:48 ERROR order=12455 user=jon total=12.50 status=failed
2026-12-02 14:05:52 ERROR order=12460 user=moe total=17.80 status=failed
```

### Capture groups: \1 \2 \3

The date command from the top: with `-E`, each pair of round brackets saves what it matched. They're numbered from the left, so `\1` is the year, `\2` the month, `\3` the day.

```bash
sed -nE 's/.*user=([a-z]+).*/\1/p' orders.log | sort | uniq -c | sort -rn | head -3
```

```
      4 amy
      3 ben
      2 fay
```

The pattern covers the whole line, so replacing it with `\1` leaves just the user name; `-n` with `p` prints only the lines where that worked. Then count them, as in video 2.

### Mistake: unknown option to `s'

```bash
sed 's//cart//basket/' visits.log
```

```
sed: -e expression #1, char 9: unknown option to `s'
```

The slash in `/cart` ended the s command early, and sed read what came after as options. Use another character to separate the parts: the first one after `s` wins.

```bash
sed 's#/cart#/basket#' visits.log | grep basket
```

```
203.0.113.7 - - [02/Dec/2026:09:12:48 +0000] "POST /basket HTTP/1.1" 500 87
203.0.113.7 - - [02/Dec/2026:09:13:05 +0000] "POST /basket HTTP/1.1" 500 87
192.0.2.140 - - [02/Dec/2026:09:13:30 +0000] "GET /basket HTTP/1.1" 200 640
203.0.113.7 - - [02/Dec/2026:09:13:31 +0000] "POST /basket HTTP/1.1" 500 87
```

### -i: change the file, keep a backup

```bash
sed -i.bak 's/retry/queued/' orders.log
ls
grep queued orders.log
```

```
customers.txt  orders.log  orders.log.bak  stock.txt  visits.log
```

```
2026-12-01 09:31:07 WARN order=12303 user=cara total=12.50 status=queued
2026-12-01 15:26:58 WARN order=12451 user=hana total=42.00 status=queued
2026-12-02 11:20:40 WARN order=12458 user=lea total=88.00 status=queued
```

`-i` changes the file itself and prints nothing. `.bak` straight after it (no space) keeps the old file as `orders.log.bak`. To start over: `mv orders.log.bak orders.log`.

### Cheat sheet: sed

| What | Command |
|---|---|
| replace the first; replace all | `s/old/new/`  `s/old/new/g` |
| delete matching lines | `/pattern/d` |
| print only these lines | `-n '2,4p'`  `-n '/x/p'` |
| groups | `-E 's/(..)-(..)/\2-\1/'` |
| paths in the pattern | `s#/a#/b#` |
| change the file, keep a backup | `-i.bak` |

### Beginner mistakes (video 4)

| You see | Why | Fix |
|---|---|---|
| only the first dash changed | `s` changes the first match on each line | add `g` |
| the file didn't change | sed prints the result and leaves the file alone | `-i.bak` |
| ``unknown option to `s'`` | a slash in the text ended the s command | use another character: `s#/a#/b#` |
| `bad flag in substitute command` (Mac) | the same mistake in the Mac's words | the same fix |
| ``invalid reference \1 on `s' command's RHS`` | without `-E`, round brackets are plain characters, so there's no group 1 | add `-E` |
| `invalid command code` (Mac) | plain `-i` with a space after it | video 5: use `-i.bak` |

## Video 5: Mac vs Linux regex errors

[sed -i "invalid command code" and grep -P "invalid option -- P" on a Mac: Mac vs Linux regex, fixed](https://youtu.be/25QOo9y0cRQ) (6:22). The same commands on a real Mac (BSD grep and BSD sed, the title bar says zsh) and in the Linux container (GNU, bash), side by side: why `sed -i` fails on a Mac, why the Mac fix fails on Linux, `grep -P`, `\d`, and commands that work on both. It uses `orders.log` and `customers.txt`. The Mac outputs below are copied from the video's frames; the Linux ones from the Linux run.

### Which grep and sed do I have?

| Mac (BSD) | Linux (GNU) |
|---|---|
| `grep --version`<br>`grep (BSD grep, GNU compatible) 2.6.0-FreeBSD` | `grep --version \| head -1`<br>`grep (GNU grep) 3.11` |
| `sed --version`<br>`sed: illegal option -- -` (then a usage message) | `sed --version \| head -1`<br>`sed (GNU sed) 4.9` |

The Mac's sed has no `--version` and no long options at all; that's how you know it's BSD sed. "GNU compatible" means BSD grep accepts many of the same options; it's still BSD grep.

### sed -i on a Mac: invalid command code

Mac:

```bash
sed -i 's/retry/queued/' orders.log
```

```
sed: 1: "orders.log
": invalid command code o
```

```bash
sed -i 's/retry/queued/' ./orders.log
```

```
sed: 1: "./orders.log
": invalid command code .
```

On a Mac, `-i` always takes the next word as the backup file's ending. With a space after `-i`, the s command became that ending, and the file name was read as the command: `o` from orders (or `.` from `./`) isn't a sed command. The file is not changed.

Mac fix, an empty ending (no backup):

```bash
sed -i '' 's/retry/queued/' orders.log
grep queued orders.log
```

```
2026-12-01 09:31:07 WARN order=12303 user=cara total=12.50 status=queued
2026-12-01 15:26:58 WARN order=12451 user=hana total=42.00 status=queued
2026-12-02 11:20:40 WARN order=12458 user=lea total=88.00 status=queued
```

And `-i.bak` with no space works on the Mac too:

```bash
sed -i.bak 's/queued/sent/' orders.log && ls orders.log*
```

```
orders.log      orders.log.bak
```

### sed -i '' breaks on Linux; -i.bak works on both

Linux:

```bash
sed -i '' 's/retry/queued/' orders.log
```

```
sed: can't read s/retry/queued/: No such file or directory
```

GNU sed only takes an ending stuck right onto `-i`. So the empty `''` became the sed command, and the s command was read as a file name.

```bash
sed -i.bak 's/retry/queued/' orders.log
grep queued orders.log
```

```
2026-12-01 09:31:07 WARN order=12303 user=cara total=12.50 status=queued
2026-12-01 15:26:58 WARN order=12451 user=hana total=42.00 status=queued
2026-12-02 11:20:40 WARN order=12458 user=lea total=88.00 status=queued
```

| | Mac (BSD sed) | Linux (GNU sed) |
|---|---|---|
| `sed -i 's/a/b/' f` | `invalid command code` | works, no backup |
| `sed -i '' 's/a/b/' f` | works, no backup | `can't read s/a/b/: No such file or directory` |
| `sed -i.bak 's/a/b/' f` | works, keeps `f.bak` | works, keeps `f.bak` |

### grep -P on a Mac: invalid option -- P

Mac:

```bash
grep -oP '\d+' customers.txt
```

```
grep: invalid option -- P
usage: grep [-abcdDEFGHhIiJLlMmnOopqRSsUVvwXxZz] [-A num] [-B num] [-C[num]]
        [-e pattern] [-f file] [--binary-files=value] [--color=when]
        [--context[=num]] [--directories=action] [--label] [--line-buffered]
        [--null] [pattern] [file ...]
```

`-P` means Perl-style patterns. The Mac's grep doesn't have it. `-E` with `[0-9]` does the same job everywhere:

```bash
grep -oE '[0-9]+' customers.txt | head -3
```

```
555
0142
2025
```

The same three lines on the Mac and on Linux.

### \d: a digit on a Mac, the letter d on Linux

| Command | Mac (BSD grep) | Linux (GNU grep) |
|---|---|---|
| `grep -oE '\d+' customers.txt \| head -3` | `555` `0142` `2025` (digits) | `d` `d` `d` (the letter d, as in video 2) |
| `grep -oP '\d+' customers.txt \| head -3` | `grep: invalid option -- P` | `555` `0142` `2025` (digits) |
| `grep -oE '[0-9]+' customers.txt \| head -3` | `555` `0142` `2025` | `555` `0142` `2025` |

On Linux the video ran `grep -E '\d+' customers.txt` without `-o`: every line is printed, because every line has a d in it (joined), and the colour shows only the letter d as the match.

### Write it once, run it anywhere

| Use | Why |
|---|---|
| `sed -i.bak 's/a/b/' f` | changes a file and keeps a backup on Mac and Linux |
| `grep -E '[0-9]+'` | digits everywhere: not `\d`, not `-P` |
| `grep --version` | BSD on a Mac, GNU on Linux |
| `brew install grep` | GNU grep on a Mac, as `ggrep`: it has `-P`. Not run in the video |
| Windows | WSL or Git Bash: the GNU tools, like Linux |

### Cheat sheet: error to fix

| You see | Where | Fix |
|---|---|---|
| `invalid command code o` / `.` | Mac `sed -i` | `-i.bak` (or `-i ''`) |
| `can't read s/...: No such file or directory` | Linux `sed -i ''` | `-i.bak` |
| `invalid option -- P` | Mac grep | `-E` and `[0-9]` |
| `\d` matches the letter d | GNU `grep -E` | `[0-9]` |
| `illegal option -- -` | Mac sed | no `--version`, no long options |

## Video 6: greedy vs lazy

[Greedy vs lazy regex: why .* matches too much and how to stop at the first match (\K, lookahead)](https://youtu.be/8YTE5pTGtPI) (4:37). One grep command prints just the amounts of the failed orders. The video teaches why `.*` takes as much as it can, `.*?` with `grep -P`, `[^ ]*` that works in every grep and sed, `\K`, lookbehind and lookahead. It uses `orders.log`, with GNU grep 3.11 and GNU sed 4.9 (`-P` needs GNU grep).

### The goal: just the money from failed orders

```bash
grep -oP 'total=\K[0-9.]+(?= status=failed)' orders.log
```

```
56.00
105.00
12.50
17.80
```

Not the lines, only the amounts. Every piece of it is explained below.

### Greedy: .* takes as much as it can

```bash
grep -o 'order=.* ' orders.log | head -3
```

```
order=12301 user=amy total=8.00 
order=12302 user=ben total=24.90 
order=12303 user=cara total=12.50 
```

The goal was just the order number, up to the first space. But `.*` is greedy: it takes as much as it can and still lets the space match, so it runs to the last space on the line, the one just before `status`.

### Lazy: .*? with grep -P

```bash
grep -oP 'order=.*? ' orders.log | head -3
```

```
order=12301 
order=12302 
order=12303 
```

`.*?` is lazy: as little as it can. It stops at the first space. Lazy needs `-P` (Perl-style patterns, video 5).

```bash
grep -oE 'order=.*? ' orders.log | head -3
```

```
order=12301 user=amy total=8.00 
order=12302 user=ben total=24.90 
order=12303 user=cara total=12.50 
```

The mistake: with GNU `grep -E`, `?` only means "maybe" (video 2), so `.*?` is still greedy.

### Works everywhere: [^ ]*

```bash
grep -o 'order=[^ ]*' orders.log | head -3
```

```
order=12301
order=12302
order=12303
```

`[^ ]*` means any number of characters that aren't a space (`^` at the start of square brackets means not, video 1). It can't run past a space, so no lazy is needed. It works in every grep and every sed, Mac included.

sed has no lazy at all:

```bash
sed -E 's/user=.*? /user=hidden /' orders.log | head -2
```

```
2026-12-01 09:02:11 INFO order=12301 user=hidden status=paid
2026-12-01 09:15:42 INFO order=12302 user=hidden status=paid
```

Greedy again: the total went too. Anything but a space fixes it:

```bash
sed -E 's/user=[^ ]* /user=hidden /' orders.log | head -2
```

```
2026-12-01 09:02:11 INFO order=12301 user=hidden total=8.00 status=paid
2026-12-01 09:15:42 INFO order=12302 user=hidden total=24.90 status=paid
```

### \K: keep only the part you want

```bash
grep -oP 'total=\K[0-9.]+' orders.log | head -3
```

```
8.00
24.90
12.50
```

`total=` must match, but `\K` drops everything matched before it from the output. `-P` only.

### Look behind and look ahead

```bash
grep -oP '(?<=user=)[a-z]+' orders.log | sort | uniq -c | sort -rn | head -2
```

```
      4 amy
      3 ben
```

`(?<=user=)` is a lookbehind: it checks that `user=` comes just before, and isn't printed.

```bash
grep -oP 'total=\K[0-9.]+(?= status=failed)' orders.log
```

```
56.00
105.00
12.50
17.80
```

`(?= status=failed)` is a lookahead: it checks what comes just after, and isn't printed either. So: after `total=`, the number, only when ` status=failed` follows.

### Cheat sheet: greedy vs lazy

| What | Pattern |
|---|---|
| greedy: as much as it can | `.*` |
| lazy: as little as it can (use `grep -P`) | `.*?` |
| up to the next space, everywhere | `[^ ]*` |
| print only what comes after | `\K` |
| must come before / after, not printed | `(?<=...)`  `(?=...)` |

### Beginner mistakes (video 6)

| You see | Why | Fix |
|---|---|---|
| `.*` grabbed half the line | `.*` is greedy | `[^ ]*`, or `.*?` with `grep -P` |
| `.*?` with `grep -E` or `sed -E` is still greedy (Linux) | there `?` just means maybe | `[^ ]*` |
| `grep: invalid option -- P` (Mac) | the Mac's grep has no `-P` | `[^ ]*`, or `brew install grep` and `ggrep -P` |
| `\K` with `grep -E` prints nothing | `\K` is `-P` only | `grep -oP` |

## On a Mac, Windows and Linux

| | Mac | Windows | Linux |
|---|---|---|---|
| which grep | BSD grep | use WSL or Git Bash: GNU grep, as shown | GNU grep, as shown |
| every pattern in the videos | same matches | same | same |
| red highlighting of matches | add `--color` | WSL: as on Linux | Ubuntu's own shell settings colour it for you |
| `uniq -c` output | numbers padded a little differently | as shown | as shown |
| the bracket mistake | `grep: parentheses not balanced` | WSL: as on Linux | `grep: Unmatched ( or \(` |
| `\d` | happens to work: use `[0-9]` anyway, so your commands work on servers too | the letter d | the letter d |
| unquoted `grep total=1.* orders.log` | `zsh: no matches found` | Git Bash is bash: may work today, break tomorrow | may work today, break tomorrow |
| sed: `s///g`, `/d`, `-n p`, `-E`, `\1` | same | WSL: as on Linux | as shown |
| `sed -i` | needs an ending: `-i.bak` (or `-i ''`), see video 5 | WSL: as on Linux | `-i` alone works; `-i.bak` works on both |
| the sed slash mistake | `bad flag in substitute command` | WSL: as on Linux | ``unknown option to `s'`` |
| `grep -P` | `invalid option -- P`: use `-E` and `[0-9]` | WSL: as on Linux | works |
| `.*?` lazy | `grep -E`: lazy; `sed -E`: an error | WSL: as on Linux | `grep -P` only; `grep -E` and `sed -E`: still greedy |
| `\K`, lookbehind, lookahead | need `-P`: `brew install grep`, then `ggrep -P` | WSL: as on Linux | `grep -P` |
| PowerShell's `Select-String` | | takes the same patterns, but ignores case by default and has no `-o` or `-c`: use WSL or Git Bash for this course | |
| making the practice files | any editor | inside WSL or Git Bash, not Notepad | any editor |

Not sure which grep you have? Run `grep --version`: on Linux and WSL the first line says GNU grep.

That's the whole course: six videos, from your first grep to lookahead. All six in one video: [the full course](https://youtu.be/hixlQmle0hA), with start times in [`regex-full-course/`](../regex-full-course/).
