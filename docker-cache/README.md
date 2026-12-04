# Why your Docker build is slow: the build cache, measured live

🎬 Watch the video: https://youtu.be/YmPdr1EbCEY

Part of **Docker, hands-on** (start with the first: [what a container really is](https://youtu.be/r0YqNTYSJcs)).
One line of Python changes, you rebuild, and `pip install` runs again: every dependency, installed again. We find out
why: how the build cache decides what to reuse, the wrong instruction order, a huge build context, an ARG that breaks
the cache on every build, `--no-cache`, and a cache mount that keeps pip's downloads.

Recorded with **Docker Desktop on an Apple silicon Mac** (linux/arm64), Docker 29.9.3, BuildKit, `python:3.13-slim`.
pip downloads from PyPI, so build times depend on your network and machine: compare the step list, the `CACHED`
markers and pip's `Downloading` / `Using cached` lines, not seconds. IDs, digests and byte counts of small files can
differ too.

## What you need
- Docker with BuildKit (Docker Desktop has it; so does Docker Engine 23 and later).
- Internet access: the first build pulls `python:3.13-slim`, and pip downloads from PyPI on every build that runs it.
- `python3` on your machine, only to create the big test file for mistake 2.
- The commands work the same in bash and zsh.

## The files
| File | What it is |
|---|---|
| [orders-api/app.py](orders-api/app.py) | orders-api, a tiny Flask app (`GET /orders`), the same as in Your first Dockerfile |
| [orders-api/requirements.txt](orders-api/requirements.txt) | `flask==3.1.3`, `gunicorn==27.0.1` |
| [orders-api/Dockerfile](orders-api/Dockerfile) | the slow one: `COPY . .` before `RUN pip install` |
| [orders-api/Dockerfile.arg-early](orders-api/Dockerfile.arg-early) | mistake 3: `ARG BUILD_TIME` near the top, used only by a `LABEL` at the end |
| [fixed/1-order/Dockerfile](fixed/1-order/Dockerfile) | the fix for mistake 1: `COPY requirements.txt .`, install, then `COPY . .` |
| [fixed/2-arg/Dockerfile](fixed/2-arg/Dockerfile) | the fix for mistake 3: the ARG moved next to the `LABEL` |
| [fixed/3-cache-mount/Dockerfile](fixed/3-cache-mount/Dockerfile) | `RUN --mount=type=cache,target=/root/.cache/pip pip install` |

Everything below runs from `orders-api/`, as in the video:
```bash
cd orders-api
```
The fixes are applied with `cp` and `echo`, which change files in `orders-api/`: `git checkout orders-api` puts them back.

## How the cache decides
```bash
cat Dockerfile
docker build -t ck-dk3-orders:dev .
docker build -t ck-dk3-orders:dev .
```
Four numbered steps: `FROM`, `WORKDIR`, `COPY . .` and `RUN pip install`. The first build runs pip, which downloads and
installs every dependency. The second, with nothing changed: `CACHED [2/4]`, `CACHED [3/4]` and
`CACHED [4/4] RUN pip install`. Docker reuses a step when it's the same instruction, on top of the same layers, and for
`COPY`, the same files. If not, it runs that step again, and every step after it. Docker's docs: "If a layer changes,
all other layers that come after it are also affected."

## Mistake 1: the wrong order
```bash
echo 'VERSION = "1.1"' >> app.py
docker build -t ck-dk3-orders:dev .
```
`CACHED [2/4] WORKDIR`, then `[3/4] COPY . .` runs (app.py changed), and so does `[4/4] RUN pip install`. pip didn't
change, but it comes after a step that did.

The fix: copy only `requirements.txt` first, install, then copy the rest.
```bash
diff --color=always Dockerfile ../fixed/1-order/Dockerfile
cp ../fixed/1-order/Dockerfile Dockerfile
docker build -t ck-dk3-orders:dev .
echo 'VERSION = "1.2"' >> app.py
docker build -t ck-dk3-orders:dev .
```
Five steps now. The first build with the new order runs pip one more time (the steps are new). After the next
one-line change: `CACHED [4/5] RUN pip install`, and only `[5/5] COPY . .` runs. Docker's docs: put the expensive
steps near the beginning, and the steps that change often near the end.

## Mistake 2: sending everything to the builder
The final `.` of `docker build` is the build context: the folder Docker sends to the builder. Put a big data export
in it (the video's file, 4,000,001 CSV lines):
```bash
mkdir -p exports
python3 - exports/orders-2026.csv <<'PY'
import sys
with open(sys.argv[1], "w") as f:
    f.write("order_id,customer_id,amount,created_at\n")
    for i in range(4_000_000):
        f.write(f"{100000 + i},{7000 + i % 997},{(i * 37) % 50000 / 100:.2f},2026-{1 + i % 12:02d}-{1 + i % 28:02d}T10:00:00Z\n")
PY
wc -c exports/orders-2026.csv
docker build -t ck-dk3-orders:dev .
docker run --rm ck-dk3-orders:dev ls exports
```
`162220039` bytes. The build says `transferring context: 162.26MB`: Docker sent the whole folder to the builder, then
`COPY . .` ran. `ls exports` in a container shows `orders-2026.csv`: the export is inside the image, shipped to every
server that pulls it. (The app never reads it.)

The fix, a `.dockerignore` file next to the Dockerfile:
```bash
echo 'exports/' > .dockerignore
docker build -t ck-dk3-orders:dev .
docker run --rm ck-dk3-orders:dev ls exports
```
`transferring context: 140B`, and `load .dockerignore` now transfers `49B` (it was `2B`, no file). `ls exports`:
`No such file or directory`. The export was never sent to the builder, so it's not in the image. Docker's docs:
`.dockerignore` "lets you exclude files and directories from the build context." 162.26MB and 140B are build context sizes; 49B is the .dockerignore file itself. They measure what Docker sends to the builder,
not the size of the image.

You can delete the export now (`rm -rf exports`). Keep the `.dockerignore`.

## Mistake 3: an ARG in the wrong place
```bash
cp Dockerfile.arg-early Dockerfile
cat Dockerfile
docker build --build-arg BUILD_TIME=$(date +%s) -t ck-dk3-orders:dev .
docker build --build-arg BUILD_TIME=$(date +%s) -t ck-dk3-orders:dev .
```
`ARG BUILD_TIME` sits right after `WORKDIR`, and only `LABEL build-time=$BUILD_TIME` at the end uses it. (The video
builds it once off camera; the first build here runs pip anyway: `ARG BUILD_TIME` is new above it, so pip's step now gets a build-arg value it didn't have before.) On the second build,
with a new time: `CACHED [2/5] WORKDIR` and `CACHED [3/5] COPY requirements.txt .`, but `[4/5] RUN pip install` runs
again. pip never reads `BUILD_TIME`. Docker's docs: "all RUN instructions following an ARG instruction use the ARG
variable implicitly (as an environment variable), thus can cause a cache miss." A new value, every build: a cache miss
for pip, every build.

The fix: declare the ARG right where it's used.
```bash
diff --color=always Dockerfile ../fixed/2-arg/Dockerfile
cp ../fixed/2-arg/Dockerfile Dockerfile
docker build --build-arg BUILD_TIME=$(date +%s) -t ck-dk3-orders:dev .
```
`CACHED [4/5] RUN pip install`, with a brand new time. `[5/5] COPY . .` still runs: the Dockerfile changed, and
`COPY . .` copies it too.

## --no-cache: when you want a fresh build
If a `RUN` line and the layers before it don't change, Docker reuses it. Docker's docs: "The cache for RUN instructions
isn't invalidated automatically between builds." So a rebuild a week later gets the same packages as before.
```bash
docker build --no-cache -t ck-dk3-orders:dev .
```
`[3/5] COPY requirements.txt .`, `[4/5] RUN pip install` and `[5/5] COPY . .` all run. Only `[2/5] WORKDIR` still
printed `CACHED` in the video. Use it when you want fresh packages from unpinned dependencies (add --pull for a fresh base image), or to check that every `RUN` step still works.

## Cache mounts: keep pip's downloads
When `requirements.txt` changes, `pip install` has to run. A cache mount keeps pip's downloads in the builder between
builds:
```bash
diff --color=always Dockerfile ../fixed/3-cache-mount/Dockerfile
cp ../fixed/3-cache-mount/Dockerfile Dockerfile
docker build --progress=plain -t ck-dk3-orders:dev . 2>&1 | grep -E "Download|Using"
```
`RUN --mount=type=cache,target=/root/.cache/pip`: `/root/.cache/pip` is where pip keeps its downloads, and
`--no-cache-dir` is gone, so pip uses it. `--progress=plain` prints pip's own output, and `grep` keeps the download lines.
The mount starts empty: `Downloading`, for every package (flask, gunicorn, blinker, click, itsdangerous, jinja2,
markupsafe, werkzeug). If you've run this lab before, the mount may already hold them, and you'll see `Using cached`
here too.

Now add a dependency:
```bash
echo 'python-dotenv==1.2.4' >> requirements.txt
docker build --progress=plain -t ck-dk3-orders:dev . 2>&1 | grep -E "Download|Using"
docker run --rm ck-dk3-orders:dev ls /root/.cache
```
`requirements.txt` changed, so `pip install` runs again: `Using cached` for every old package, `Downloading` only
`python_dotenv`. Docker's docs: "Any unchanged packages are reused from the cache mount." And `ls /root/.cache`:
`No such file or directory`. The cache mount lives in the builder, not in the image.

On an Apple silicon Mac pip picks the `aarch64` markupsafe wheel; on an Intel or AMD machine you'll see `x86_64`.

## Cheat sheet
| | |
|---|---|
| `CACHED` | same steps above + same instruction + same files |
| order | rarely-changing first, your code last |
| `COPY` | `requirements.txt`, install, then `COPY . .` |
| `.dockerignore` | keep `exports/` (and anything the image never needs) out of the context |
| `ARG` | declare it right where it's used |
| `--no-cache` | re-runs `RUN` and `COPY` |
| `--mount=type=cache` | keeps pip's downloads between builds, outside the image |

## Clean up
```bash
docker rmi ck-dk3-orders:dev
rm -rf exports .dockerignore
cd .. && git checkout orders-api
```
`python:3.13-slim` stays; remove it with `docker rmi python:3.13-slim` if nothing else uses it. The build cache and the
pip cache mount stay in the builder too. `docker builder prune` clears build cache for the whole builder, **every** project
on it, not just this lab: only run it if that's what you want.

Need help with containers, CI/CD or cloud costs? **[ckthedevopsguy.com](https://ckthedevopsguy.com)**
Subscribe for more, shown live: **[youtube.com/@CKTheDevOpsGuy](https://www.youtube.com/@CKTheDevOpsGuy?sub_confirmation=1)**
