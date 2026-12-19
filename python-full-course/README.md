# Python for DevOps: the full course

For the video [Python for DevOps full course for beginners: venv, YAML, APIs, an ops script, Docker and Kubernetes](https://youtu.be/DsKXvhwyNqo) (51:27), part of **Python for DevOps** ([playlist](https://www.youtube.com/playlist?list=PLPClz8nBHkCw)).

The five Python for DevOps lessons in one video, in order, with new cards between them. Nothing was re-recorded: every command and output is the one from the lesson, run for real, mistakes included. Lessons 1 to 4 run on Debian 13 with Python 3.13.5 (lesson 1 also on a Mac); lesson 5 runs on a Mac with Docker Desktop and a kind cluster. The Windows commands are in every lesson. Each lesson was made as its own video, so "this video" means that lesson. Make one practice folder and keep it, with its venv, from lesson to lesson; each lesson's files are in its folder below.

## The five lessons

| Lesson | Starts at | What it covers | Lab folder |
|---|---|---|---|
| 1. venv and pip | [1:43](https://youtu.be/DsKXvhwyNqo?t=103) | why pip says externally-managed-environment, making and activating a venv (ensurepip, Permission denied), forgetting to activate, `requirements.txt` with `pip freeze`, venv on Windows | [`python-venv/`](../python-venv/) |
| 2. Files, JSON and YAML | [11:39](https://youtu.be/DsKXvhwyNqo?t=699) | `json.load`, PyYAML and `yaml.safe_load`, a file called `yaml.py`, running shell commands with `subprocess`, the whole script line by line | [`python-files/`](../python-files/) |
| 3. Call an API | [22:17](https://youtu.be/DsKXvhwyNqo?t=1337) | `requests.get` and status codes, a 404 that raises nothing, ConnectionError, timeouts, `requests.post`, a retry script, and retrying only what can fix itself | [`python-api/`](../python-api/) |
| 4. A real ops script | [32:22](https://youtu.be/DsKXvhwyNqo?t=1942) | a health check with a settings file, the disk, an alert, exit code 0 and 1, `&&` and `\|\|`, and cron or Windows Task Scheduler every 5 minutes | [`python-script/`](../python-script/) |
| 5. Docker and Kubernetes | [39:38](https://youtu.be/DsKXvhwyNqo?t=2378) | the Docker SDK and the Kubernetes client, listing and restarting stopped containers, a file called `docker.py`, listing pods, and no kubeconfig | [`python-docker/`](../python-docker/) |

The course ends at [50:31](https://youtu.be/DsKXvhwyNqo?t=3031) with a recap card. All 68 chapters are on YouTube, so you can jump straight to a mistake.

## The mistakes, with their times

- Lesson 1: externally-managed-environment at [0:00](https://youtu.be/DsKXvhwyNqo?t=0) and on a Mac at [2:30](https://youtu.be/DsKXvhwyNqo?t=150), ensurepip is not available at [3:44](https://youtu.be/DsKXvhwyNqo?t=224), Permission denied at [5:43](https://youtu.be/DsKXvhwyNqo?t=343), forgot to activate at [7:02](https://youtu.be/DsKXvhwyNqo?t=422).
- Lesson 2: a file called `yaml.py` at [16:56](https://youtu.be/DsKXvhwyNqo?t=1016).
- Lesson 3: a 404 with no error at [25:23](https://youtu.be/DsKXvhwyNqo?t=1523), ConnectionError at [26:18](https://youtu.be/DsKXvhwyNqo?t=1578), retrying a 404 at [30:09](https://youtu.be/DsKXvhwyNqo?t=1809).
- Lesson 4: a broken check, alert and exit code 1 at [35:42](https://youtu.be/DsKXvhwyNqo?t=2142).
- Lesson 5: a file called `docker.py` at [44:09](https://youtu.be/DsKXvhwyNqo?t=2649), no kubeconfig at [47:46](https://youtu.be/DsKXvhwyNqo?t=2866).

## Between lessons

- Lesson 1 makes the `practice` folder and its venv: `mkdir practice`, `cd practice` (the same on Linux, Mac and Windows). Keep both.
- Deleted the folder in lesson 1's clean up? Before lesson 2: `mkdir practice`, `cd practice`, `python3 -m venv .venv`, activate it, and `pip install requests`.
- Lesson 3 needs the practice API from [`python-api/`](../python-api/) running in a second terminal in the practice folder: `python3 notes_api.py` (Windows: `py notes_api.py`). It prints nothing while it runs. Leave it open for lesson 4.
- Lesson 4 on Windows: the alerts go to `C:\tmp`, so make it first with `mkdir C:\tmp`, and read them with `type` instead of `cat`.
- Lesson 5 uses a new folder with its own venv, and needs Docker Desktop or Docker on Linux; for the pods part, any Kubernetes cluster. You can stop the practice API with Ctrl+C.
