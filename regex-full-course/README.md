# Regex, zero to hero: the full course

For the video [Regex full course for beginners: grep, grep -E, sed, and greedy vs lazy (zero to hero)](https://youtu.be/hixlQmle0hA) (36:25), part of **Regex, zero to hero** ([playlist](https://www.youtube.com/playlist?list=PLVvmFBEuIeyE)).

The six Regex lessons in one video, in order, with new cards between them. Every command and output is real, mistakes included: on Linux with GNU grep 3.11 and GNU sed 4.9 in a throwaway Ubuntu 24.04 container, and on a Mac with its own BSD grep and sed in lesson 5. Each lesson was made as its own video, so "this video" means that lesson, and "in the description" means that lesson's description. The practice files and every command with its output are in [`regex/`](../regex/).

## The six lessons

| Lesson | Starts at | What it covers | Lab steps |
|---|---|---|---|
| 1. Your first regex with grep | [1:33](https://youtu.be/hixlQmle0hA?t=93) | plain words, `^` and `$`, the dot, `[ ]`, the star, and why you always use single quotes | [`regex/`](../regex/#video-1-your-first-regex-with-grep) |
| 2. Extract data with grep -E | [8:25](https://youtu.be/hixlQmle0hA?t=505) | `+`, `?` and `{n}`, reading an email pattern, what it skipped, and `\d` that isn't a digit | [`regex/`](../regex/#video-2-extract-data-with-grep--e) |
| 3. OR, groups and NOT | [14:09](https://youtu.be/hixlQmle0hA?t=849) | `\|`, `( )`, repeating a group, `grep -v`, whole words with `-w` and `\b`, and `Unmatched ( or \(` | [`regex/`](../regex/#video-3-or-groups-and-not) |
| 4. Find and replace with sed | [19:38](https://youtu.be/hixlQmle0hA?t=1178) | `s/old/new/g`, `/pattern/d`, `-n` and `p`, capture groups `\1 \2 \3`, "unknown option to `s'", and `-i` with a backup | [`regex/`](../regex/#video-4-find-and-replace-with-sed) |
| 5. Mac vs Linux: the regex errors | [25:02](https://youtu.be/hixlQmle0hA?t=1502) | which grep and sed you have, `sed -i` "invalid command code", `-i.bak` on both, `grep -P` "invalid option -- P", `\d` on a Mac vs Linux | [`regex/`](../regex/#video-5-mac-vs-linux-regex-errors) |
| 6. Greedy vs lazy | [31:07](https://youtu.be/hixlQmle0hA?t=1867) | why `.*` takes too much, `.*?` with `grep -P`, `[^ ]*` that works everywhere, `\K`, lookbehind and lookahead | [`regex/`](../regex/#video-6-greedy-vs-lazy) |

The course ends at [35:40](https://youtu.be/hixlQmle0hA?t=2140) with a recap card. All 64 chapters are on YouTube, so you can jump straight to a mistake.

## The mistakes, with their times

- Lesson 1: always use single quotes at [6:36](https://youtu.be/hixlQmle0hA?t=396).
- Lesson 2: `\d` isn't a digit here at [12:32](https://youtu.be/hixlQmle0hA?t=752).
- Lesson 3: `Unmatched ( or \(` at [17:38](https://youtu.be/hixlQmle0hA?t=1058).
- Lesson 4: unknown option to `s' at [22:30](https://youtu.be/hixlQmle0hA?t=1350).
- Lesson 5: sed -i invalid command code at [26:37](https://youtu.be/hixlQmle0hA?t=1597), `sed -i ''` breaks on Linux at [27:56](https://youtu.be/hixlQmle0hA?t=1676), grep -P invalid option -- P at [28:31](https://youtu.be/hixlQmle0hA?t=1711), `\d` on a Mac vs Linux at [28:56](https://youtu.be/hixlQmle0hA?t=1736).
- Lesson 6: greedy `.*` takes as much as it can at [31:40](https://youtu.be/hixlQmle0hA?t=1900).

## Between lessons

- The practice files are all made up: `orders.log`, `customers.txt`, `visits.log` and `stock.txt`, all in [`regex/`](../regex/). Put them in one folder and run every command from there.
- Make them in the Mac's Terminal, Linux, WSL or Git Bash. A file saved in Windows Notepad has Windows line endings, and then `grep 'failed$' orders.log` finds nothing.
- Ran `sed -i` in lesson 4? Put the file back before lesson 5: `cp orders.log.bak orders.log`.
- `grep -P` isn't in a Mac's built-in grep: use WSL, a container or Linux, or `brew install grep` and `ggrep -P`.

## Next

The Linux and Bash courses: [Linux command line, zero to hero](../README.md#-linux-command-line-zero-to-hero) and [Bash scripting, zero to hero](../README.md#-bash-scripting-zero-to-hero).
