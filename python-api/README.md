# Python requests for DevOps: status codes, timeouts and retries, the practice files and every command

For the video [Python requests for DevOps: status codes, timeouts and retries (503, 404, ConnectionError)](https://youtu.be/Opwi_py1dOs) (Python for DevOps, video 3).

An API your script depends on answers 503 twice. A 20-line Python script waits, tries again and gets its answer instead of crashing. The video builds that script from nothing with `requests`, against a small practice API on your own computer, and makes the mistakes everyone makes: trusting a 404, waiting forever, and retrying something that can't fix itself.

Recorded on Debian 13 with Python 3.13.5 and requests 2.34.2. The Mac commands are the same; the Windows lines are from Python's and Microsoft's docs (not run on Windows).

Files:

- [`call_api.py`](call_api.py): the retry script from the start of the video. It asks an address up to 3 times, with a 2 second timeout and 1 second between tries.
- [`notes_api.py`](notes_api.py): the practice API (Python standard library only). It listens on `localhost` port 8000, so nothing leaves your computer:

| Address | What it answers |
|---|---|
| `GET /health` | 200 `{"status": "ok"}` |
| `GET /servers/web1`, `/servers/web2` | 200 |
| `GET /servers/<anything else>` | 404 `{"error": "no server called ..."}` |
| `GET /slow` | answers only after 60 seconds |
| `GET /flaky` | 503 the first 2 times, then 200 |
| `POST /notes` | 201, sends back your JSON with an `id` |

(`/servers` and `POST /alerts` are for the next video.)

## Get set up

Use the `practice` folder and venv from video 1 ([`../python-venv/`](../python-venv/)), with `requests` installed in it. Save `call_api.py` and `notes_api.py` there.

Terminal 1: start the practice API and leave it running.

```bash
cd practice
python3 notes_api.py          # Windows: python notes_api.py
```

It prints nothing: that's normal. Ctrl+C stops it. `/flaky` counts from the start each time you start it again.

Terminal 2: everything else.

```bash
cd practice
source .venv/bin/activate     # Windows: .venv\Scripts\activate
```

`(.venv)` at the start of your prompt means it's on. "No module named requests"? Activate the venv first, then `pip install requests` (video 1).

## requests.get and status codes

```python
python
import requests
r = requests.get("http://localhost:8000/health")
r                    # <Response [200]>
r.status_code        # 200
r.json()             # {'status': 'ok'}
r.json()["status"]   # 'ok'
```

`r.json()` turns the JSON answer into a Python dictionary.

Status codes, by the first digit:

- **2xx** it worked: 200 OK, 201 Created.
- **3xx** go somewhere else: requests follows it for you.
- **4xx** your request is wrong: 404 Not Found, 401/403 not allowed. Fix your request.
- **5xx** the server's problem: 500 error, 503 busy. Wait and try again.

## Mistake: a 404 is not an error, unless you ask

```python
r = requests.get("http://localhost:8000/servers/web9")
r.status_code        # 404
r.json()             # {'error': 'no server called web9'}
r.raise_for_status()
```

The first three lines give no error at all: a script would carry on with that answer as if it were fine. `raise_for_status()` turns a 4xx or 5xx into an error:

```
requests.exceptions.HTTPError: 404 Client Error: Not Found for url: http://localhost:8000/servers/web9
```

Leave Python with `exit()`.

## ConnectionError: nobody's there

Nothing listens on port 8001:

```python
python
import requests
requests.get("http://localhost:8001/health")
```

A wall of red. Read the **last line** first:

```
requests.exceptions.ConnectionError: HTTPConnectionPool(host='localhost', port=8001): Max retries exceeded with url: /health (... [Errno 111] Connection refused'))
```

Connection refused: nothing is listening there. "Max retries exceeded" sounds like it retried, but it didn't: by default requests tries once.

## Mistake: waiting forever (timeouts)

```python
requests.get("http://localhost:8000/slow")
```

It hangs: by default requests has no time limit. Press **Ctrl+C** (the Control key, on a Mac too): `KeyboardInterrupt`. Now with a timeout:

```python
requests.get("http://localhost:8000/slow", timeout=2)
```

After 2 seconds: `requests.exceptions.ReadTimeout: ... Read timed out. (read timeout=2)`. Always pass a timeout.

## Send data: requests.post

```python
note = {"text": "deploy done"}
r = requests.post("http://localhost:8000/notes", json=note, timeout=2)
r.status_code        # 201
r.json()             # {'id': 1, 'text': 'deploy done'}
exit()
```

`json=` turns the dictionary into JSON for you.

## The retry script, line by line

```bash
cat call_api.py      # Windows: type call_api.py
```

- `def get_json(url, tries=3):` a function: a named block you can call later.
- `for attempt in range(1, tries + 1):` runs the block with attempt 1, 2, then 3.
- `try:` get the address with `timeout=2`; `r.raise_for_status()` turns a bad code into an error; `return r.json()` hands back the answer and stops the loop.
- `except requests.RequestException as err:` catches any requests error. The `f"..."` fills in `{attempt}` and `{err}`. Then `time.sleep(1)` and try again.
- `sys.exit(f"gave up on {url}")` if all three fail: a message and a failure exit code.
- `sys.argv[1]` is the first word after the script name: the address.

Run it:

```bash
python call_api.py http://localhost:8000/flaky
```

```
attempt 1 failed: 503 Server Error: Service Unavailable for url: http://localhost:8000/flaky
attempt 2 failed: 503 Server Error: Service Unavailable for url: http://localhost:8000/flaky
{'status': 'ok'}
```

Run it again and it answers at once: `/flaky` only fails twice. Restart `notes_api.py` in terminal 1 to see the 503s again.

Nothing listening:

```bash
python call_api.py http://localhost:8001/health
echo $?
```

Three `attempt N failed: HTTPConnectionPool(host='localhost', port=8001): ... Connection refused` lines, then `gave up on http://localhost:8001/health`. `echo $?` prints `1`: anything but 0 means it failed, so a pipeline or cron job can tell. Windows: `$LASTEXITCODE` in PowerShell, `echo %errorlevel%` in cmd.

## Mistake: retrying a 404

```bash
python call_api.py http://localhost:8000/servers/web9
```

Three tries, three `404 Client Error: Not Found` lines, then `gave up`. Waiting won't make web9 exist: three wasted tries, and on a real API a slower script.

Retry only what can fix itself:

- **Retry:** timeouts, connection errors, 500, 502, 503, 504, and 429 Too Many Requests (wait, then retry).
- **Don't retry** other 4xx (400, 401, 403, 404): fix the request.
- **Wait a bit longer each time** (backoff), so a busy server has room to recover.

The library way (urllib3 comes with requests):

```python
from urllib3.util import Retry
from requests.adapters import HTTPAdapter

retry = Retry(total=3, backoff_factor=1, status_forcelist=[429, 500, 502, 503, 504])
session = requests.Session()
session.mount("https://", HTTPAdapter(max_retries=retry))
```

The video shows this on a card; it was not run on screen.

## On Windows and Mac

- The requests code is exactly the same everywhere.
- Mac, outside a venv: `python3` and `pip3`.
- Windows: `.venv\Scripts\activate`, then `python call_api.py ...`. `type` shows a file like `cat`.

## Cheat sheet

| Do | How |
|---|---|
| ask | `r = requests.get(url, timeout=2)` |
| send | `requests.post(url, json={...}, timeout=2)` |
| result | `r.status_code` · `r.json()` |
| bad code? | `r.raise_for_status()` turns 4xx/5xx into an error |
| catch | `except requests.RequestException as err:` |
| retry | 5xx, 429, timeouts, refused. Not other 4xx |
| red wall? | read the last line first |

## Clean up

Press Ctrl+C in terminal 1 to stop the practice API. Leave the venv with `deactivate`. Keep the `practice` folder for the next video.
