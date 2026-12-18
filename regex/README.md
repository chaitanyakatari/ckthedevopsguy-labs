# Regex, zero to hero: the practice files, and every command from the videos with the real outputs

For the course **Regex, zero to hero** ([playlist](https://www.youtube.com/playlist?list=PLVvmFBEuIeyE)):

1. [Regex for beginners: find anything in any file with grep](https://youtu.be/awL9LntMaY0): [steps](#video-1-your-first-regex-with-grep)
2. [grep -E for beginners: extract emails, dates, phone numbers and IP addresses with regex](https://youtu.be/0PuxGEpoNxk): [steps](#video-2-extract-data-with-grep--e)
3. [grep OR, groups and NOT: match this or that, whole words, and lines that don't contain a word](https://youtu.be/Hye93cxhUpA): [steps](#video-3-or-groups-and-not)

Files, all made up (a small plant shop's data, nobody real):

| File | Used in | What's in it |
|---|---|---|
| [`orders.log`](orders.log) | videos 1, 2 and 3 | 22 lines of a shop's order log: date, time, level, order, user, total, status |
| [`customers.txt`](customers.txt) | video 2 | 8 customers: name, email, phone number, join date, in messy shapes on purpose |
| [`visits.log`](visits.log) | videos 2 and 3 | 10 lines of a web server's access log. The IP addresses come from the ranges kept for documentation (192.0.2.x, 198.51.100.x, 203.0.113.x), so they belong to nobody |
| [`stock.txt`](stock.txt) | video 3 | 8 products: sku, item, quantity, price. Some names are inside others (moss, mossy; cat, catnip) and two have round brackets, on purpose |

Recorded in a throwaway Ubuntu 24.04 container with GNU grep 3.11, the grep you get on Linux and in WSL. Every output below is copied from the video's own run on these exact files. The Mac lines were checked with the Mac's own grep; the PowerShell notes come from Microsoft's documentation and were not run.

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
| PowerShell's `Select-String` | | takes the same patterns, but ignores case by default and has no `-o` or `-c`: use WSL or Git Bash for this course | |
| making the practice files | any editor | inside WSL or Git Bash, not Notepad | any editor |

Not sure which grep you have? Run `grep --version`: on Linux and WSL the first line says GNU grep.

Next in the course: find and replace with sed.
