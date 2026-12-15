# jq for beginners: the practice files

For the video [zsh: no matches found with jq? Pull any value out of JSON, the right way](https://youtu.be/qH2-3dCSOaM) (JSON and YAML, zero to hero, video 5).

The video pulls values out of JSON with jq: one key, the first item of an array, every item, `length`, and `select` to keep only what matches. Along the way: `Cannot index array with string`, the Mac's `zsh: no matches found` (fixed with one pair of single quotes), and a key with a dash in its name. Builds on [video 4](../json-basics/): objects, arrays, values.

## What you need

- **jq**. It's built into macOS 15 Sequoia and newer: try `jq --version`. Older Mac: `brew install jq` (Homebrew is at brew.sh). Ubuntu, or WSL on Windows: `sudo apt update && sudo apt install jq` (press Y if apt asks). Fedora: `sudo dnf install jq`. Arch: `sudo pacman -S jq`. jq 1.6, 1.7 or 1.8 all work.
- **Windows**: use WSL, as in [video 1](../yaml-basics/).

## Get the practice files

Copy this whole block, paste it into your terminal (Mac: Cmd+V; WSL: Ctrl+V, then **Paste anyway**; Linux: Ctrl+Shift+V) and press Enter. It makes a folder called `jq-practice` in your home folder and moves you into it.

```bash
cd ~
mkdir -p jq-practice && cd jq-practice
printf '%s\n' '[ {"name": "notes", "stars": 120, "language": "Go", "owner": {"login": "ck"}, "topics": ["web", "api"]}, {"name": "todo", "stars": 45, "language": "Python", "owner": {"login": "ck"}, "topics": []}, {"name": "blog", "stars": 300, "language": "Go", "owner": {"login": "sam"}, "topics": ["web"]}]' > repos.json
printf '%s\n' '{"login": "ck", "first-name": "Sam", "repos": 3, "plan": null}' > user.json
```

`ls` should show two files. The same files are in this folder:

- [`repos.json`](repos.json): an array of three repos (name, stars, language, owner, topics), on one long line, the way many APIs send it.
- [`user.json`](user.json): one user, with a key that has a dash in it: `first-name`.

**The one habit:** always put the jq filter (the part that says which value you want) in single quotes: `jq '.[0].name' repos.json`.

## The commands, in the order of the video

### No matches found?

```bash
jq .[0].name repos.json     # Mac (zsh): zsh: no matches found: .[0].name
jq '.[0].name' repos.json   # "notes"
```

Without quotes, jq never even runs on a Mac: zsh, the Mac's shell, reads square brackets as a file-name pattern, like `*`, and no file matches. On Linux or WSL the shell is usually bash, which passes the text on unchanged when nothing matches, so it often works there. But not always: if a file happens to match, bash swaps the file name in. Quote the filter on every computer.

### One line of JSON, and one value

```bash
ls
cat repos.json              # one long line: hard to read
jq '.' user.json            # . = the whole thing, neatly, in colour
jq '.login' user.json       # "ck"
jq -r '.login' user.json    # ck   (-r = raw: no quotes, for scripts)
jq '.email' user.json       # null (no such key: no error, check your spelling)
```

### Arrays: .[0] and .[]

```bash
jq '.[0]' repos.json        # the first repo (computers count from 0)
```

```
{
  "name": "notes",
  "stars": 120,
  "language": "Go",
  "owner": {
    "login": "ck"
  },
  "topics": [
    "web",
    "api"
  ]
}
```

Add dots to walk down: `.[0].name` is `"notes"`, `.[0].owner.login` is `"ck"`, `.[0].topics[1]` is `"api"` (the second topic).

```bash
jq '.[].name' repos.json    # .[] = every item: "notes" "todo" "blog", one per line
jq -r '.[].name' repos.json # notes todo blog, without quotes
jq 'length' repos.json      # 3
```

### Error: Cannot index array

```bash
jq '.name' repos.json
```

```
jq: error (at repos.json:1): Cannot index array with string "name"
```

repos.json is an array, a list: it has no name, its items do. Fix: add `.[]` or `.[0]` first, `jq '.[].name' repos.json`.

### Filter: select

```bash
jq '.[] | select(.stars > 100) | .name' repos.json           # "notes" "blog"
jq -r '.[] | select(.language == "Go") | .name' repos.json   # notes blog
```

Read it left to right: `.[]` every repo, one at a time; `select(...)` keeps it only if the test is true; `.name` then takes its name; each `|` passes the result to the right. todo has 45 stars, so the first select dropped it. Double quotes inside (`"Go"`), single quotes outside.

Forget the closing quote, and nothing happens:

```bash
jq '.name repos.json        # the prompt turns into  quote>  (bash: >)
```

The shell is waiting for the closing quote. Press Ctrl+C (the Control key, even on a Mac), then type the command again with both quotes.

### Mistake: no quotes on a Mac

```bash
jq .[] | .name repos.json
```

```
zsh: no matches found: .[]
zsh: command not found: .name
```

Two errors: no matches for the brackets, and the shell took the pipe for itself and tried to run `.name` as a program. On Linux or WSL, jq may sit waiting instead: if it hangs, press Ctrl+C. Fix: `jq '.[] | .name' repos.json`.

### Mistake: a dash in the name

```bash
jq '.first-name' user.json
```

```
jq: error: name/0 is not defined at <top-level>, line 1:
.first-name
jq: 1 compile error
```

jq read it as `.first` minus `name`. Compile error means jq couldn't understand the filter, so it never read the file. Fix: double quotes around the name, inside the single quotes:

```bash
jq '."first-name"' user.json   # "Sam"
```

Any name with a dash, a space, a dot, or that starts with a number needs those double quotes. Newer jq (1.8) adds a column number and little `^^^^` arrows to the `name/0` error: it's the same error.

| You see | Fix |
|---|---|
| `zsh: no matches found` | put the filter in `'single quotes'` |
| `Cannot index array` | add `.[]` or `.[0]` first |
| `name/0 is not defined` | a dash in the name: `."first-name"` |
| `null` | no such key, or the value really is null: check the spelling |
| a `quote>` prompt | a quote is missing: Ctrl+C, type it again |

With a real API, `curl` fetches the JSON and a pipe hands it to jq: `curl -s URL | jq '.name'`.

## Clean up

```bash
cd ~
rm -r jq-practice
ls jq-practice              # ... No such file or directory
```

Recorded on a Mac in zsh with jq-1.7.1-apple (built into macOS). Previous: [JSON for beginners](../json-basics/). Next: [yq for beginners](../yq-basics/).
