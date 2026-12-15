# Python for DevOps: JSON, YAML and shell commands, the practice files and every command

For the video [Python for DevOps: read JSON and YAML files, and run shell commands with subprocess](https://youtu.be/9dFAAthFtnI) (Python for DevOps, video 2).

Most DevOps scripts read a config file, run a command, and save a result. The video does all three in Python on Debian Linux, and hits the three mistakes everyone hits: `KeyError`, `pip install yaml`, and a file called `yaml.py`.

Files:

- [`app.json`](app.json): a JSON settings file (name, port, debug, a list of servers).
- [`app.yaml`](app.yaml): the same kind of settings in YAML (name, port, replicas, env).
- [`report.py`](report.py): the small script from the start of the video. It reads `app.yaml`, runs `df -h /`, and saves `status.json`.

## Get set up

Put the three files next to the venv from video 1 ([`../python-venv/`](../python-venv/)), which has `requests` in it. No venv yet? Make one there first. Then activate it:

```bash
cd practice
# save app.json, app.yaml and report.py here
source .venv/bin/activate     # Windows: .venv\Scripts\activate
```

Every new terminal needs that again: `(.venv)` at the start of your prompt means it's on.

## Read JSON: json.load

```bash
cat app.json
python
```

`>>>` is the Python prompt: it runs one line at a time, and shell commands don't work until you leave. (On a Mac, outside a venv, type `python3`.)

```python
import json
config = json.load(open("app.json"))
config
config["port"]
config["Port"]
config["servers"][0]
exit()
```

- `config` shows a dictionary: `{'name': 'notes', 'port': 8080, 'debug': False, 'servers': ['web1', 'web2']}`. Lower-case `false` in the file became Python's `False`.
- `config["port"]` gives `8080`, a number.
- **Mistake 1**: `config["Port"]` gives `KeyError: 'Port'`. Names are case sensitive: check the spelling against the file. Read the last line of an error first.
- Lists count from zero: `config["servers"][0]` is `'web1'`.
- `exit()` leaves Python on every version; plain `exit` works on 3.13 and newer.

## Read YAML: pip install pyyaml

```bash
cat app.yaml
python
```

```python
import yaml      # ModuleNotFoundError: No module named 'yaml'
exit()
```

YAML support doesn't come with Python: it's a package.

```bash
pip install yaml       # Mistake 2: ERROR: No matching distribution found for yaml
pip install pyyaml     # Successfully installed pyyaml-6.0.4
python
```

You `import yaml`, but you `pip install pyyaml`. The venv is active, so it goes into this project only.

```python
import yaml
app = yaml.safe_load(open("app.yaml"))
app
app["replicas"]
exit()
```

`app` is `{'name': 'notes', 'port': 8080, 'replicas': 3, 'env': [{'name': 'LOG_LEVEL', 'value': 'info'}]}`, and `app["replicas"]` is `3`. Always `safe_load`: it only reads data; plain `load` can run code hidden in a file.

## Mistake 3: a file called yaml.py

```bash
echo 'print("my yaml test")' > yaml.py
python report.py       # my yaml test, then: AttributeError: module 'yaml' has no attribute 'safe_load'
mv yaml.py my_yaml_test.py
python report.py       # works again
```

`import yaml` found your file first, in this folder, instead of the library. Never name your own file `yaml.py`, `json.py` or `requests.py`.

## Run shell commands: subprocess

```bash
python
```

```python
import subprocess
subprocess.run(["df", "-h", "/"])
r = subprocess.run(["df", "-h", "/"], capture_output=True, text=True)
print(r.stdout)
r = subprocess.run(["ls", "nope"], capture_output=True, text=True)
print("return code:", r.returncode)
r.stderr
exit()
```

- The first `run` prints the disk usage, then `returncode=0`: zero means success.
- `capture_output=True` keeps standard out and standard error for you; `text=True` gives text, not raw bytes. `print(r.stdout)` shows the `df` table with its `Use%` column.
- `ls nope` (a folder that doesn't exist): `return code: 2`. Anything but zero is a failure, and Python carries on anyway: always check the return code. On a Mac, `ls` returns `1`.
- `r.stderr` shows `ls: cannot access 'nope': No such file or directory` with `\n` (a new line) at the end.

**subprocess or os.system?** `os.system("df -h /")` is older: you only get the return code back. `subprocess.run([...])` gives you the output, the code and the errors. With a list there's no shell in between, so odd file names are safe. `check=True` makes Python stop with an error when the command fails. Python's docs recommend `subprocess`.

## The whole script

```bash
cat report.py
python report.py
cat status.json
```

`python report.py` prints three lines: `App notes: port 8080, 3 replicas`, `Disk / is N% full` (your own disk's number), and `Saved status.json`. `status.json` holds the app name and that percentage.

- `with open(...) as f:` opens the file and closes it for you at the end. In scripts, always use `with open`.
- `yaml.safe_load(f)` reads it; `print(f"...")` puts the values in the curly brackets into the text.
- `subprocess.run` runs `df` and captures its output. Line one of the output is headings, line two the data; `split()` cuts it into words, and word 4 (counting from zero) is the use percent.
- `json.dump(..., f, indent=2)` writes a dictionary to a file, readable.

## On Windows and Mac

- `open`, `json`, `yaml` and `subprocess.run` work the same everywhere.
- **Mac**: outside a venv, the commands are `python3` and `pip3`. `ls` on a missing folder returns 1 instead of 2: still not zero, still a failure.
- **Windows**: activate with `.venv\Scripts\activate`; `cat` is `type` and `mv` is `ren` in Command Prompt. There's no `df`: `shutil.disk_usage("C:\\")` works on every system. Commands built into cmd, like `dir`, need `["cmd", "/c", "dir"]`. (From Python's docs, not run in the video. `report.py` itself uses `df`, so it runs on Linux and Mac.)

## Cheat sheet

| | |
|---|---|
| JSON | `json.load(f)` / `json.dump(data, f, indent=2)` |
| YAML | `pip install pyyaml`, then `yaml.safe_load(f)` |
| files | `with open("x") as f:` closes it for you |
| values | `data["port"]`: KeyError? check the spelling |
| commands | `subprocess.run([...], capture_output=True, text=True)` |
| failed? | `.returncode` not 0, `.stderr` says why |
| names | never call your file `yaml.py` or `json.py` |
| leave | `exit()` works in every Python |

Recorded on Debian 13 with Python 3.13.5 and PyYAML 6.0.4. Windows: from Python's docs, not recorded.

## Clean up

```bash
deactivate
rm status.json my_yaml_test.py     # safe to delete
```

Keep the venv for the next video.
