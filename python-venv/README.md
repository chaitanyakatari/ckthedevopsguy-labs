# Python venv: the practice file and every command

For the video [error: externally-managed-environment? Fix pip with a Python venv (Linux, Mac, Windows)](https://youtu.be/EggcNOnATTw) (Python for DevOps, video 1).

`pip install requests` says `error: externally-managed-environment` and installs nothing. The video shows that error on Debian Linux and on a Mac with Homebrew Python, explains why it's there, and fixes it the right way: a virtual environment (venv). No `--break-system-packages`.

Files:

- [`check.py`](check.py): three lines. It imports `requests` (the package pip refused) and prints its version.

## Get set up

- **Linux**: open a terminal (Ctrl+Alt+T on Ubuntu).
- **Mac**: Cmd+Space, type Terminal, press Enter.
- **Windows**: Start menu, type PowerShell, press Enter.

```bash
python3 --version     # Windows: py --version
mkdir practice
cd practice
# save check.py here
cat check.py          # works in PowerShell too
```

```python
import requests

print("requests", requests.__version__, "is ready")
```

On Windows, `python3` is `py`, and `source .venv/bin/activate` is `.venv\Scripts\activate`.

## The error

```bash
pip install requests
```

On Debian and Ubuntu: `error: externally-managed-environment`, with advice to `apt install python3-xyz` or to `create a virtual environment using python3 -m venv path/to/venv`.

On a Mac with Homebrew's Python, `pip install requests` first says `command not found: pip`: outside a venv the commands are `python3` and `pip3`. Then:

```bash
pip3 install requests     # Mac: the same error, advice says brew install
```

Why: the system Python is the copy your computer's own tools rely on (on Linux, and Homebrew's on a Mac). pip would mix your packages in with theirs, and one wrong version can break a system tool. So Debian, Ubuntu and Homebrew now block it (PEP 668). The fix is a venv: a private folder of packages, one per project. The error also offers `--break-system-packages`. The name says it: don't.

## Make a venv (and ensurepip is not available)

```bash
python3 -m venv .venv     # Windows: py -m venv .venv
```

On Debian and Ubuntu this can fail: `The virtual environment was not created successfully because ensurepip is not available` (it names `python3.13-venv`, or your own Python version). venv is a separate package there. Install it once per machine, then run the same command again:

```bash
sudo apt install -y python3-venv     # Debian, Ubuntu, WSL only; asks for your password
python3 -m venv .venv                # no output means it worked
ls -a                                # .venv, a hidden folder. PowerShell: dir -force
```

`python3-venv` is the same thing as `python3.13-venv`, for whichever Python 3 you have. The `debconf` lines apt prints are normal noise. On a Mac or Windows, venv is already there: skip the `apt` line.

## Activate it (and Permission denied)

```bash
.venv/bin/activate          # bash: .venv/bin/activate: Permission denied
source .venv/bin/activate   # Windows: .venv\Scripts\activate
```

`activate` isn't a program you run: `source` loads it into this terminal. The prompt now starts with `(.venv)`.

```bash
which python                # .../practice/.venv/bin/python
pip install requests        # Successfully installed: requests and the 4 packages it needs
python check.py             # requests 2.34.2 is ready
```

Inside a venv, plain `python` and `pip` work: no `3` needed. No `sudo`: pip installs into the project folder.

## Mistake: forgot to activate

Every new terminal starts with the venv switched off.

```bash
python3 check.py            # ModuleNotFoundError: No module named 'requests'
source .venv/bin/activate
python check.py             # requests 2.34.2 is ready
deactivate                  # back to the system Python
```

## requirements.txt: pip freeze

```bash
source .venv/bin/activate
pip freeze                          # every package, with its exact version
pip freeze > requirements.txt       # > sends the output into a file
cat requirements.txt
echo .venv/ >> .gitignore           # >> adds a line at the end; one > would replace the file
cat .gitignore
```

In the video, `requirements.txt` reads:

```
certifi==2026.11.20
charset-normalizer==3.5.3
idna==3.22
requests==2.34.2
urllib3==2.8.0
```

Yours may show newer versions. `requirements.txt` goes into Git; the `.venv` folder never does (it's big, and only works on this machine).

## pip install -r requirements.txt

On another machine (or after cloning the project: the script and `requirements.txt`, no venv):

```bash
python3 -m venv .venv
source .venv/bin/activate
pip install -r requirements.txt     # -r: read the list from this file
python check.py
```

## On Windows

From Python's own docs, not run in the video. Python from python.org doesn't block pip: use a venv anyway.

```powershell
py -m venv .venv
.venv\Scripts\activate
pip install -r requirements.txt
```

PowerShell says running scripts is disabled? Run this once (it lets your own scripts run, for your user only):

```powershell
Set-ExecutionPolicy -Scope CurrentUser RemoteSigned
```

## venv, virtualenv, pipenv, poetry, uv, pipx

- `venv`: built into Python 3. Start here.
- `virtualenv`: the older add-on venv grew out of.
- `pipenv`, `poetry`, `uv`: tools that make and fill the venv for you.
- `pipx`: for apps you run, like a command-line tool, not for your project's packages.

## Cheat sheet

| | |
|---|---|
| make | `python3 -m venv .venv` |
| activate | `source .venv/bin/activate` (every new terminal) |
| install | `pip install requests` |
| save list | `pip freeze > requirements.txt` |
| install list | `pip install -r requirements.txt` |
| stop | `deactivate` |
| Git | `echo .venv/ >> .gitignore` |
| Windows | `py -m venv .venv`, `.venv\Scripts\activate` |

Recorded on Debian 13 with Python 3.13.5 and pip 25.1.1 (requests 2.34.2), and on a Mac with Homebrew Python 3.15. Windows: from Python's docs, not recorded.

## Clean up

Keep the venv if you're going on to the next video: [`../python-files/`](../python-files/) uses it. To remove the practice folder (the venv is just a folder: deleting it removes everything you installed):

```bash
deactivate      # if (.venv) is in your prompt
cd ~
rm -r practice  # deletes the folder for good: check the name first
```

Nothing was ever installed into the system Python.
