# YAML strings and quotes: practice files

For the video "YAML strings and quotes: when to quote, multi-line text, and values YAML changes behind your back" (JSON and YAML, zero to hero, video 3).

Before you paste, on Ubuntu or WSL on Windows, run this once (yamllint is from video 1): `sudo apt install python3-venv yamllint`. On a Mac, nothing extra.

Paste this into a terminal (Mac Terminal, Linux, or WSL on Windows), then press Enter. It makes a folder called `yaml-strings` in your home folder and moves you into it. It also sets up Python's YAML reader (PyYAML) inside that folder, so it needs the internet. It prints nothing for about a minute: when your prompt comes back, it's done.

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

`ls` should show seven files: apostrophe.yaml, colon.yaml, fixed.yaml, hash.yaml, multi.yaml, show, values.yaml. Python's reader sits in a hidden folder, `.venv` (`ls` hides names that start with a dot).

`./show values.yaml` prints what Python's YAML reader sees in a file: each key, its value, and its type. Python puts single quotes around text, and writes True and False with a capital. Error about `ensurepip`, or no such file `.venv`? The Python step failed: on Ubuntu or WSL run the apt line above, remove the folder and paste the block again. Or skip `./show`: everything with yamllint still works.

| File | What it shows | What the tool says |
|---|---|---|
| values.yaml | `NO`, `yes`, `1.10`, `22:22`, `01234` without quotes | `./show values.yaml`: `countries: ['GB', False, 'SE']  (list)`, `debug: True  (bool)`, `version: 1.1  (float)`, `port: 1342  (int)`, `zip: 668  (int)`. yamllint: `4:5 warning truthy value should be one of [false, true] (truthy)`, the same at `6:8` |
| fixed.yaml | the same values in quotes, and `debug: true` | yamllint: nothing (fine). `./show fixed.yaml`: `countries: ['GB', 'NO', 'SE']`, `debug: True`, `version: '1.10'  (str)`, `port: '22:22'  (str)`, `zip: '01234'  (str)` |
| colon.yaml | `title: Note: read me` (colon space inside text) | yamllint: `2:12 error syntax error: mapping values are not allowed here (syntax)` |
| hash.yaml | `password: abc #123` and `wifi: abc#123` | `./show hash.yaml`: `password: 'abc'  (str)`, `wifi: 'abc#123'  (str)`. yamllint: `2:15 warning too few spaces before comment: expected 2 (comments)`, `2:16 warning missing starting space in comment (comments)` |
| apostrophe.yaml | `msg: 'it's fine'` (an apostrophe inside single quotes) | yamllint: `2:10 error syntax error: expected <block end>, but found '<scalar>' (syntax)` |
| multi.yaml | `keep: \|` and `fold: >` | `./show multi.yaml`: `keep: 'line one\nline two\n'`, `fold: 'line one line two\n'` |

The fixes: `title: "Note: read me"`, `password: "abc #123"`, `msg: 'it''s fine'` (two single quotes for an apostrophe).

Clean up when you are done. This also removes Python's YAML reader: it only lived in that folder. Python itself stays.

```bash
cd ~
rm -r yaml-strings
```
