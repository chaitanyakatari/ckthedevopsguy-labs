# Python health check script: alert and exit code 1, the practice files and every command

For the video [Python health check script: send an alert and exit with code 1 (cron, CI, Windows)](https://youtu.be/nWCGmAyuGcA) (Python for DevOps, video 4).

A service goes down and nobody is watching. A 30-line Python script notices: it checks a list of addresses and the disk, posts an alert, and exits with code 1 so a pipeline or a timer knows it failed. The video reads the script line by line, breaks one check on purpose, and then runs it the way cron would.

Recorded on Debian 13 with Python 3.13.5, requests 2.34.2 and PyYAML 6.0.4. The Mac commands are the same; the Windows lines, cron and Task Scheduler are from the docs (not run in the video).

Files:

- [`health_check.py`](health_check.py): the script. It reads `checks.yaml`, asks each address with a 2 second timeout, checks how full the disk is, and if anything is wrong posts one alert and exits with code 1.
- [`checks.yaml`](checks.yaml): what to check. `alert_url` (where the alert goes), `disk_max_percent` (90) and a list of `urls`.

The script talks to the practice API from the last video, [`../python-api/notes_api.py`](../python-api/notes_api.py). It listens on `localhost` port 8000, so nothing leaves your computer:

| Address | What it answers |
|---|---|
| `GET /health` | 200 `{"status": "ok"}` |
| `GET /servers/web1` | 200 |
| `POST /alerts` | 200 `"ok"`, like a Slack incoming webhook: it takes `{"text": ...}` and adds the text as a line to `/tmp/alerts.txt` |

## Get set up

Use the `practice` folder and venv from video 1 ([`../python-venv/`](../python-venv/)). Save `health_check.py`, `checks.yaml` and `notes_api.py` there.

Terminal 1: start the practice API and leave it running.

```bash
cd practice
python3 notes_api.py          # Windows: python notes_api.py
```

It prints nothing: that's normal. Ctrl+C stops it.

Terminal 2: everything else.

```bash
cd practice
source .venv/bin/activate     # Windows: .venv\Scripts\activate
pip install requests pyyaml
```

`(.venv)` at the start of your prompt means it's on. "No module named 'yaml'"? You install `pyyaml` but `import yaml`: activate the venv, then `pip install pyyaml`.

## The settings file

```bash
cat checks.yaml               # Windows: type checks.yaml
```

```yaml
# checks.yaml: what health_check.py checks
alert_url: http://localhost:8000/alerts
disk_max_percent: 90
urls:
  - http://localhost:8000/health
  - http://localhost:8000/servers/web1
```

To check one more thing, add a line under `urls`. The script doesn't change.

## The script, line by line

```bash
head -n 17 health_check.py    # lines 1 to 17
tail -n +19 health_check.py   # line 19 to the end
```

- `yaml.safe_load(f)` reads the settings into a dictionary (video 2).
- `problems = []` an empty list. Every failure is added to it, so one run sends one alert.
- `requests.get(url, timeout=2).raise_for_status()` asks the address, gives up after about 2 seconds, and turns a 4xx or 5xx into an error (video 3).
- `except requests.RequestException as err:` any requests error. `print("FAIL", url)`, then `problems.append(...)` adds a line.
- `type(err).__name__` is the error's name as text, like `ConnectionError`.
- `shutil.disk_usage("/")` gives the disk's total and used bytes. `round(disk.used / disk.total * 100)` is the percent. Over `disk_max_percent`? That's a problem too.
- `if problems:` an empty list counts as false, so this only runs when something failed.
- `", ".join(problems)` makes one line out of the list. `requests.post(cfg["alert_url"], json={"text": text}, timeout=2)` sends it as JSON with a `text` field: the shape a Slack incoming webhook takes.
- `sys.exit(1)` stops with exit code 1: failure. If the script reaches `print("all good")` and ends, Python exits with 0.

## Healthy: exit code 0

```bash
python health_check.py
echo $?
```

```
OK   http://localhost:8000/health
OK   http://localhost:8000/servers/web1
disk / is 4% full
all good
0
```

`echo $?` prints the exit code of the last command. Run it straight after the script: any other command in between replaces it. Your disk percent will be different.

## Broken: alert and exit code 1

Add an address where nothing is running (port 8001):

```bash
echo '  - http://localhost:8001/health' >> checks.yaml
tail -n 2 checks.yaml
```

```
  - http://localhost:8000/servers/web1
  - http://localhost:8001/health
```

Mistakes to avoid on that line:

- **One `>` instead of two** replaces the whole file with that one line. `>>` adds to the end.
- **No two spaces in front**: the line is no longer part of the `urls` list, and PyYAML stops with `expected <block end>, but found '-'`.

Run it again:

```bash
python health_check.py
echo $?
cat /tmp/alerts.txt
```

```
OK   http://localhost:8000/health
OK   http://localhost:8000/servers/web1
FAIL http://localhost:8001/health
disk / is 4% full
alert sent
1
health check failed: http://localhost:8001/health: ConnectionError
```

`/tmp/alerts.txt` is the practice chat channel: the alert says which address failed and how.

## Why exit codes matter: && and ||

With the broken address still in `checks.yaml`:

```bash
python health_check.py && echo "safe to deploy"
python health_check.py || echo "stop the deploy"
```

- `&&` runs the second command only if the first exited with 0. Here "safe to deploy" never prints.
- `||` runs it only if the first failed. Here "stop the deploy" prints.

A CI pipeline step works the same way: anything but 0 fails the step, and the steps after it don't run.

## Run it without activating the venv

```bash
.venv/bin/python health_check.py
```

A timer won't activate a venv for you, and doesn't need to: the venv's own Python uses the venv's packages. (Remove the 8001 line from `checks.yaml` first if you want to see `all good` again.)

## Every 5 minutes: cron and Windows Task Scheduler

Linux and Mac: `crontab -e`, then add:

```
*/5 * * * * cd ~/practice && .venv/bin/python health_check.py
```

- The five fields are minute, hour, day, month, weekday. `*/5` in the minute field means every 5 minutes.
- **Cron runs but nothing happens?** Keep the `cd`: the script opens `checks.yaml` from the folder it starts in, and cron doesn't start it in `practice`.

Windows: Task Scheduler, Create Task.

- Actions tab: Program is the full path to `practice\.venv\Scripts\python.exe`, Arguments is `health_check.py`, Start in is the `practice` folder.
- Triggers tab: Daily, then Repeat task every 5 minutes, for a duration of Indefinitely.

For real alerts, put a Slack incoming webhook address in `alert_url`. Slack takes the same `{"text": ...}` JSON, so the script doesn't change.

## On Windows and Mac

- Mac: every command here is the same.
- Exit code: PowerShell `$LASTEXITCODE`, cmd `echo %errorlevel%`. (`$?` in PowerShell is only True or False.)
- `&&` and `||`: PowerShell 7 or cmd. Not in the older Windows PowerShell 5.1.
- `head` / `tail`: `Get-Content health_check.py -TotalCount 17` · `Get-Content checks.yaml -Tail 2`.
- Add a line: `Add-Content checks.yaml '  - http://localhost:8001/health'`. In Windows PowerShell 5.1, `>>` writes UTF-16, which can break the YAML.
- No activate: `.venv\Scripts\python.exe health_check.py`.

## Cheat sheet

| Do | How |
|---|---|
| settings | a YAML file, `yaml.safe_load` |
| each check | `try` / `except requests.RequestException`, `timeout=2` |
| collect | `problems = []` then `problems.append(...)` |
| alert | `requests.post(url, json={"text": text}, timeout=2)` |
| exit code | `sys.exit(1)` on failure · `echo $?` to see it |
| chain | `&&` only if it worked · `\|\|` only if it failed |
| on a timer | `cd` first, then `.venv/bin/python` · Windows `.venv\Scripts\python.exe` |

## Clean up

Remove the 8001 line from `checks.yaml` in an editor. Press Ctrl+C in terminal 1 to stop the practice API. Leave the venv with `deactivate`. Next video: [Docker and Kubernetes from Python](../python-docker/), listing and restarting containers and listing pods.
