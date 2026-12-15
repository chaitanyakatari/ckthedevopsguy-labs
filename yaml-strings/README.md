# YAML strings and quotes: the practice files

For the video [YAML strings and quotes: when to quote, multi-line text, and values YAML changes behind your back](https://youtu.be/xWZNZsJIFk4) (JSON and YAML, zero to hero, video 3).

The video shows the values YAML quietly changes when they have no quotes (`NO` becomes False, `1.10` becomes 1.1, `22:22` becomes 1342, `01234` becomes 668), how quotes fix them, three mistakes with special characters (a colon, a hash, an apostrophe), and multi-line text with `|` and `>`. Builds on videos [1](../yaml-basics/) and [2](../yaml-lists/).

## Before you start

- **Ubuntu or WSL** (on Windows): first run `sudo apt install python3-venv yamllint`. On a Mac, nothing extra.
- **Windows**: use WSL, as in video 1.

## Get the practice files

Copy this whole block, paste it into your terminal (Mac: Cmd+V; WSL: Ctrl+V, then **Paste anyway**; Linux: Ctrl+Shift+V) and press Enter. It makes a folder called `yaml-strings` in your home folder and moves you into it. It also sets up Python's YAML reader (PyYAML) inside that folder, so it needs the internet. It prints nothing for about a minute: when your prompt comes back, it's done.

```bash
cd ~
mkdir -p yaml-strings && cd yaml-strings
printf -- '---\ncountries:\n  - GB\n  - NO\n  - SE\ndebug: yes\nversion: 1.10\nport: 22:22\nzip: 01234\n' > values.yaml
printf -- '---\ncountries:\n  - GB\n  - "NO"\n  - SE\ndebug: true\nversion: "1.10"\nport: "22:22"\nzip: "01234"\n' > fixed.yaml
printf -- '---\ntitle: Note: read me\n' > colon.yaml
printf -- '---\npassword: abc #123\nwifi: abc#123\n' > hash.yaml
printf -- "---\nmsg: 'it's fine'\n" > apostrophe.yaml
printf -- '---\nkeep: |\n  line one\n  line two\nfold: >\n  line one\n  line two\n' > multi.yaml
printf '#!/bin/sh\n# prints what Python'"'"'s YAML reader (PyYAML) sees in a file\n.venv/bin/python - "$1" <<'"'"'PY'"'"'\nimport sys, yaml\nfor k, v in yaml.safe_load(open(sys.argv[1])).items():\n    print(f"{k}: {v!r}  ({type(v).__name__})")\nPY\n' > show
chmod +x show
python3 -m venv .venv && .venv/bin/pip install -q --disable-pip-version-check pyyaml
```

`ls` should show six YAML files and `show`. `ls -a` also shows `.venv`, a hidden folder (names that start with a dot are hidden from plain `ls`): Python's reader lives in there.

The same files are in this folder:

- [`values.yaml`](values.yaml): `NO`, `yes`, `1.10`, `22:22` and `01234`, without quotes.
- [`fixed.yaml`](fixed.yaml): the same values in quotes, and `debug: true`.
- [`colon.yaml`](colon.yaml): **broken on purpose**. `title: Note: read me`, a colon and a space inside the text.
- [`hash.yaml`](hash.yaml): `password: abc #123` and `wifi: abc#123`.
- [`apostrophe.yaml`](apostrophe.yaml): **broken on purpose**. `msg: 'it's fine'`, an apostrophe inside single quotes.
- [`multi.yaml`](multi.yaml): `keep: |` and `fold: >`, two lines each.
- [`show`](show): a tiny script that prints what Python's YAML reader sees in a file. It needs the `.venv` folder the last line of the block makes, so if you download the files instead of pasting the block, run `chmod +x show` and that last line (`python3 -m venv ...`) in the same folder.

`./show values.yaml` (dot slash means: the `show` in this folder) prints each key, the value Python read, and in brackets its type: `list`, `bool` (true or false; Python writes `True` and `False` with a capital), `float` (a number with a point), `int` (a whole number), `str` (text, a string). Python puts single quotes around text when it prints it, like `'GB'`: they're not in your file. Ansible reads YAML with this same reader.

**`./show` fails** with an error about `ensurepip`, or no such file `.venv`? The Python step didn't work. On Ubuntu or WSL run the apt line above, remove the folder (`cd ~` then `rm -r yaml-strings`) and paste the block again. Or just skip `./show`: everything with yamllint still works.

## The commands, in the order of the video

### The values YAML changes

```bash
./show values.yaml
```

```
countries: ['GB', False, 'SE']  (list)
debug: True  (bool)
version: 1.1  (float)
port: 1342  (int)
zip: 668  (int)
```

```bash
cat -n values.yaml
```

Nothing looks wrong, and Python gives no error or warning. Python's reader follows the older YAML 1.1 rules: `no`, `No`, `NO` and `off` mean false (the Norway problem: Norway's country code is NO), `yes` and `on` mean true. `1.10` is a number, so the last zero goes. Two numbers with a colon, the second under 60, are minutes and seconds: 22 × 60 + 22 = 1342. A number starting with 0 is read in base 8: 01234 is 668.

Other tools (cards in the video, checked off camera): Kubernetes reads `yes` and `no` as true and false too, and refuses an environment variable with `value: yes` (`cannot unmarshal bool into Go struct field EnvVar.spec.containers.env.value of type string`). yq follows YAML 1.2: there `yes` and `no` stay text, but `1.10` is still a number and `01234` becomes 1234. Docker's Compose docs say to always write ports as strings.

### Can yamllint catch it?

```bash
yamllint values.yaml
```

```
values.yaml
  4:5       warning  truthy value should be one of [false, true]  (truthy)
  6:8       warning  truthy value should be one of [false, true]  (truthy)
```

Two warnings, for `NO` (line 4) and `yes` (line 6). Warnings, not errors, and nothing about the version, the port or the zip code. Don't rely on it: know the rule.

### The fix: quotes

```bash
cat -n fixed.yaml
./show fixed.yaml
```

```
countries: ['GB', 'NO', 'SE']  (list)
debug: True  (bool)
version: '1.10'  (str)
port: '22:22'  (str)
zip: '01234'  (str)
```

```bash
yamllint fixed.yaml         # prints nothing: no warnings
```

If you mean true, write `true`. If you mean text, quote it. Quote anything that looks like a yes or no (`yes`, `no`, `on`, `off`, also `Yes`, `NO`), a version (`"1.10"`), a time or a port (`"22:22"`), or a number with a leading 0 (zip codes, phone numbers). `~` and `null` mean nothing at all: quote them if you mean the word.

### Mistake: a colon inside text

```bash
cat -n colon.yaml
yamllint colon.yaml
```

```
colon.yaml
  2:12      error    syntax error: mapping values are not allowed here (syntax)
```

The same message as video 1. Colon-space means a key starts here, so YAML sees a second key inside the value. Fix: quotes around the whole text, `title: "Note: read me"`. A colon at the very end of the text needs quotes too. A colon with no space after it, like `url: http://example.com`, is fine.

### Mistake: # starts a comment

```bash
cat -n hash.yaml
./show hash.yaml
```

```
password: 'abc'  (str)
wifi: 'abc#123'  (str)
```

Space-hash starts a comment, and YAML ignores comments: the rest of the password is gone, with no error. `wifi` kept everything, because there's no space before its hash.

```bash
yamllint hash.yaml
```

```
hash.yaml
  2:15      warning  too few spaces before comment: expected 2  (comments)
  2:16      warning  missing starting space in comment  (comments)
```

Only warnings about comment spacing: it thinks you wrote a comment. Fix: `password: "abc #123"`.

### Mistake: an apostrophe in single quotes

```bash
cat -n apostrophe.yaml
yamllint apostrophe.yaml
```

```
apostrophe.yaml
  2:10      error    syntax error: expected <block end>, but found '<scalar>' (syntax)
```

A scalar is a single value. The apostrophe in `it's` is also a single quote, so it ended the text, and `s fine'` is left over. Fix: `msg: "it's fine"`, or inside single quotes type the apostrophe twice: `msg: 'it''s fine'`.

Single or double? Single quotes keep everything exactly as typed: `\n` stays a backslash and an n. In double quotes, `\n` becomes a new line, so a Windows path like `"C:\new"` quietly goes wrong. Use single quotes, unless you need a new line, or the text has an apostrophe.

### Multi-line text: pipe and fold

```bash
cat -n multi.yaml
./show multi.yaml
```

```
keep: 'line one\nline two\n'  (str)
fold: 'line one line two\n'  (str)
```

`\n` is how Python shows a new line. `|` keeps the line breaks (scripts in a GitHub Actions file, certificates, a config file inside a Kubernetes ConfigMap). `>` folds them into one line, with a space (one long sentence you want to wrap in the file). Both end with one new line: `|-` or `>-` drops it.

## Clean up

This also removes Python's YAML reader: it only lived in that folder. Python itself stays.

```bash
cd ~
rm -r yaml-strings
ls yaml-strings             # ... No such file or directory
```

Recorded on a Mac with yamllint 1.38.0 and PyYAML 6.0.3. Previous: [YAML lists vs maps](../yaml-lists/). Next: [JSON for beginners](../json-basics/).
