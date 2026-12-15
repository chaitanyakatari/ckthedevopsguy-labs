# JSON for beginners: the practice files

For the video [JSON for beginners: read any API response, and the one comma that breaks it](https://youtu.be/MHKhtVwLFAo) (JSON and YAML, zero to hero, video 4).

The video reads a JSON file (objects, arrays, text, numbers, true, false, null), checks it with `jq .` and `python3 -m json.tool`, pulls one value out with `jq .database.port`, then breaks JSON six ways: a trailing comma, single quotes, a missing comma, a missing quote, a comment, and a capital `False`. It ends with the same data as YAML, using yq.

## What you need

- **jq**. It's built into macOS 15 Sequoia and newer. Older Mac: `brew install jq` (no brew? brew.sh). Ubuntu, or WSL on Windows: `sudo apt update && sudo apt install jq`. Check with `jq --version`: 1.6, 1.7 or 1.8 all work. Where one error looks different, it's noted below.
- **Python 3**, for `python3 -m json.tool`. It's on most Linux machines already. On a Mac, it may first ask to install the developer tools: say yes.
- **Windows**: use WSL, as in [video 1](../yaml-basics/).

## Get the practice files

Copy this whole block, paste it into your terminal (Mac: Cmd+V; WSL: Ctrl+V, then **Paste anyway**; Linux: Ctrl+Shift+V) and press Enter. It makes a folder called `json-practice` in your home folder and moves you into it.

```bash
cd ~
mkdir -p json-practice && cd json-practice
printf '{\n  "name": "notes",\n  "version": 2,\n  "debug": false,\n  "tags": ["web", "db"],\n  "owner": null,\n  "database": {\n    "host": "db",\n    "port": 5432\n  }\n}\n' > app.json
printf '{\n  "name": "notes",\n  "version": 2,\n}\n' > comma.json
printf "{\n  'name': 'notes'\n}\n" > single.json
printf '{\n  "name": "notes"\n  "version": 2\n}\n' > missing.json
printf '{\n  "name": "notes,\n  "version": 2\n}\n' > quote.json
printf '{\n  // my app\n  "name": "notes"\n}\n' > comment.json
printf '{\n  "debug": False\n}\n' > capital.json
```

`ls` should show seven files. The same files are in this folder:

- [`app.json`](app.json): a good file. Text, a number, `false`, an array, `null`, and an object inside.
- [`comma.json`](comma.json): **broken on purpose**. A comma after the last item.
- [`single.json`](single.json): **broken on purpose**. `'name': 'notes'`, single quotes.
- [`missing.json`](missing.json): **broken on purpose**. No comma after `"notes"`.
- [`quote.json`](quote.json): **broken on purpose**. `"notes,`, the closing quote is missing.
- [`comment.json`](comment.json): **broken on purpose**. `// my app`, a comment.
- [`capital.json`](capital.json): **broken on purpose**. `False` with a capital F.

## The commands, in the order of the video

```bash
jq --version                # jq-1.7.1-apple here; 1.6 or 1.8 are fine too
ls
cat -n app.json
jq . app.json               # the dot means: the whole file. Printed back neatly, in colour
jq .database.port app.json  # 5432
python3 -m json.tool app.json
```

If jq prints your file, it's almost certainly valid JSON. If not, check the line it names, and the line above: that's where it noticed.

### Mistake 1: a trailing comma

```bash
jq . comma.json
cat -n comma.json
python3 -m json.tool comma.json
```

```
jq: parse error: Expected another key-value pair at line 4, column 1
Illegal trailing comma before end of object: line 3 column 15 (char 35)
```

A comma means: another item comes next. After the last item, there is none. Fix: `"version": 2` with no comma. Python 3.13 and newer word it like this. Older Python (the Mac's built-in `/usr/bin/python3` is 3.9) says `Expecting property name enclosed in double quotes: line 4 column 1 (char 37)`: the same words as the next mistake, so check the line above too.

### Mistake 2: single quotes

```bash
cat -n single.json
jq . single.json
python3 -m json.tool single.json
```

```
jq: parse error: Invalid numeric literal at line 2, column 9
Expecting property name enclosed in double quotes: line 2 column 3 (char 4)
```

There's no number here: jq says `Invalid numeric literal` when it finds a word it can't read. jq 1.8 (what brew installs) says it more clearly: `Invalid string literal; expected ", but got '`. Fix: double quotes, always.

### Mistake 3: a missing comma

```bash
cat -n missing.json
jq . missing.json
python3 -m json.tool missing.json
```

```
jq: parse error: Expected separator between values at line 3, column 11
Expecting ',' delimiter: line 3 column 3 (char 22)
```

The separator, or delimiter, is the comma. jq notices on the next line. Fix: a comma after `"notes"`.

### Mistake 4: a missing quote

```bash
cat -n quote.json
jq . quote.json
python3 -m json.tool quote.json
```

```
jq: parse error: Invalid string: control characters from U+0000 through U+001F must be escaped at line 3, column 3
Invalid control character at: line 2 column 18 (char 19)
```

The text never closed, so it ran on into the new line. Python points right after `notes,`, where the quote should close. Fix: `"notes",`.

### Mistake 5: a comment, or a capital

```bash
cat -n comment.json
jq . comment.json
cat -n capital.json
jq . capital.json
```

```
jq: parse error: Invalid numeric literal at line 2, column 5
jq: parse error: Invalid numeric literal at line 3, column 0
```

JSON has no comments at all (VS Code's settings files use a JSON-with-comments variant; `package.json` does not). And `true`, `false` and `null` are always small letters: `False` is how Python writes it. Python's checker, if you try it (not shown in the video): `Expecting property name enclosed in double quotes: line 2 column 3 (char 4)` for comment.json, `Expecting value: line 2 column 12 (char 13)` for capital.json.

| jq says | it means |
|---|---|
| `Expected another key-value pair` | a comma too many |
| `Expected separator between values` | a comma missing |
| `Invalid numeric literal` | a word jq can't read: a `'` quote, a `//` comment, or `False` |
| `Invalid string literal` | jq 1.8, for a `'` quote |
| `control characters ... must be escaped` | a closing quote missing |
| `line N` | check line N, and the line above |

### JSON vs YAML

```bash
yq -p=json -o=yaml . app.json
```

```
name: notes
version: 2
debug: false
tags:
  - web
  - db
owner: null
database:
  host: db
  port: 5432
```

The same data as YAML: no braces, no quotes, no commas, indentation does the work. JSON is valid YAML 1.2, so almost any YAML reader can read a JSON file. Not the other way round. JSON when programs talk to each other (APIs, `package.json`), YAML for config people edit (Compose, Kubernetes).

You probably don't have yq yet: just watch, or install it. It's mikefarah/yq version 4. Mac: `brew install yq`. Ubuntu or WSL: `sudo snap install yq`, or download it from its GitHub releases (the exact line is on the [yq-basics](../yq-basics/) page). Not `apt install yq`: that's a different tool with the same name. [Video 6](../yq-basics/) is all about yq.

## Clean up

```bash
cd ~
rm -r json-practice
ls json-practice            # ... No such file or directory
```

Recorded on a Mac with jq-1.7.1-apple (built into macOS), Python 3.15 (`python3 -m json.tool`) and yq v4.54.3. The jq 1.8 wording for single.json is from jq's source, not recorded. Previous: [YAML strings and quotes](../yaml-strings/). Next: [jq for beginners](../jq-basics/).
