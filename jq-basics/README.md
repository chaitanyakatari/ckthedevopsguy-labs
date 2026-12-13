# jq for beginners: practice files

For the video "zsh: no matches found with jq? Pull any value out of JSON, the right way" (JSON and YAML, zero to hero, video 5).

You need jq. It is built into macOS 15 Sequoia and newer. Older Mac: `brew install jq` (Homebrew is at brew.sh). Ubuntu, or WSL on Windows: `sudo apt update && sudo apt install jq`. Press Y if apt asks. Check with `jq --version`: 1.6, 1.7 or 1.8 all work.

Paste this into a terminal (Mac Terminal, Linux, or WSL on Windows), then press Enter. It makes a folder called `jq-practice` in your home folder and moves you into it.

```bash
cd ~
mkdir -p jq-practice && cd jq-practice
printf '%s\n' '[ {"name": "notes", "stars": 120, "language": "Go", "owner": {"login": "ck"}, "topics": ["web", "api"]}, {"name": "todo", "stars": 45, "language": "Python", "owner": {"login": "ck"}, "topics": []}, {"name": "blog", "stars": 300, "language": "Go", "owner": {"login": "sam"}, "topics": ["web"]}]' > repos.json
printf '%s\n' '{"login": "ck", "first-name": "Sam", "repos": 3, "plan": null}' > user.json
```

`ls` should show two files: repos.json, user.json.

Always put the jq filter in single quotes: `jq '.[0].name' repos.json`. If a name has a dash, put it in double quotes inside: `jq '."first-name"' user.json`.

| File | What it shows | What the tool says |
|---|---|---|
| repos.json | one value from the first repo | `jq '.[0].name' repos.json`: `"notes"` |
| repos.json | every repo's name, raw (no quotes) | `jq -r '.[].name' repos.json`: `notes`, `todo`, `blog` |
| repos.json | how many repos | `jq 'length' repos.json`: `3` |
| repos.json | walk down into an object | `jq '.[].owner.login' repos.json`: `"ck"`, `"ck"`, `"sam"` |
| repos.json | forgetting the brackets | `jq '.name' repos.json`: `jq: error (at repos.json:1): Cannot index array with string "name"` |
| repos.json | select: more than 100 stars | `jq '.[] \| select(.stars > 100) \| .name' repos.json`: `"notes"`, `"blog"` |
| repos.json | select on text | `jq -r '.[] \| select(.language == "Go") \| .name' repos.json`: `notes`, `blog` |
| repos.json | no quotes, Mac (zsh) | `jq .[0].name repos.json`: `zsh: no matches found: .[0].name`. bash on Linux or WSL usually runs it |
| repos.json | no quotes with a pipe, Mac (zsh) | `jq .[] \| .name repos.json`: `zsh: no matches found: .[]` and `zsh: command not found: .name` |
| user.json | one value, and raw | `jq '.login' user.json`: `"ck"`. With `-r`: `ck` |
| user.json | a key that isn't there | `jq '.email' user.json`: `null` |
| user.json | a dash in the name | `jq .first-name user.json`: `jq: error: name/0 is not defined at <top-level>, line 1:` then `jq: 1 compile error`. Fix: `jq '."first-name"' user.json`: `"Sam"` |

These are from jq-1.7.1-apple. jq 1.8 adds a column number and `^^^^` under the problem to the `name/0` error. Same mistake, same fix.

Stuck at a `>` or `quote>` prompt? A quote is missing. Press Ctrl+C and type the command again. On Linux or WSL, if the unquoted pipe command hangs, press Ctrl+C.

Clean up when you are done:

```bash
cd ~
rm -r jq-practice
```
