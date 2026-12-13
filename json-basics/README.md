# JSON for beginners: practice files

For the video "JSON for beginners: read any API response, and the one comma that breaks it" (JSON and YAML, zero to hero, video 4).

You need jq. It is built into macOS 15 Sequoia and newer. Older Mac: `brew install jq`. Ubuntu, or WSL on Windows: `sudo apt update && sudo apt install jq`. Check with `jq --version`: 1.6, 1.7 or 1.8 all work.

Paste this into a terminal (Mac Terminal, Linux, or WSL on Windows), then press Enter. It makes a folder called `json-practice` in your home folder and moves you into it.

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

`ls` should show seven files: app.json, capital.json, comma.json, comment.json, missing.json, quote.json, single.json.

Check any file with `jq . file.json` or `python3 -m json.tool file.json`. If it prints the file, it's fine. If not, check the line it names, and the line above.

| File | What it shows | What the tool says |
|---|---|---|
| app.json | a valid file: text, a number, true/false, an array, null, an object | `jq . app.json` prints it in colour. `jq .database.port app.json`: `5432` |
| comma.json | a comma after the last item | `jq: parse error: Expected another key-value pair at line 4, column 1`. Python: `Illegal trailing comma before end of object: line 3 column 15 (char 35)` |
| single.json | `'name': 'notes'` (single quotes) | `jq: parse error: Invalid numeric literal at line 2, column 9`. Python: `Expecting property name enclosed in double quotes: line 2 column 3 (char 4)` |
| missing.json | no comma after `"notes"` | `jq: parse error: Expected separator between values at line 3, column 11`. Python: `Expecting ',' delimiter: line 3 column 3 (char 22)` |
| quote.json | `"notes,` (a missing quote) | `jq: parse error: Invalid string: control characters from U+0000 through U+001F must be escaped at line 3, column 3`. Python: `Invalid control character at: line 2 column 18 (char 19)` |
| comment.json | `// my app` (a comment) | `jq: parse error: Invalid numeric literal at line 2, column 5`. Python: `Expecting property name enclosed in double quotes: line 2 column 3 (char 4)` |
| capital.json | `False` with a capital | `jq: parse error: Invalid numeric literal at line 3, column 0`. Python: `Expecting value: line 2 column 12 (char 13)` |

These are from jq-1.7.1-apple and Python 3.15 (3.13 and newer word it the same). Python 3.12 and older says `Expecting property name enclosed in double quotes` for comma.json. jq 1.8 words the single.json error differently. Same mistakes, same fixes.

JSON vs YAML: `yq -p=json -o=yaml . app.json` prints the same data as YAML. yq is mikefarah/yq version 4. Mac: `brew install yq`. Ubuntu or WSL: `sudo snap install yq`, or download it from the GitHub releases. Not `apt install yq`: that's a different tool with the same name.

Clean up when you are done:

```bash
cd ~
rm -r json-practice
```
