# Shrink and harden a Docker image: 1.64GB to 114MB, non-root, distroless, read-only

🎬 Watch the video: https://youtu.be/L3yO0r0PDJk

Part of **Docker, hands-on** (start with the first: [what a container really is](https://youtu.be/r0YqNTYSJcs)).
The same small Python app, two images: 1.64GB and 114MB. The small one runs as a normal user, has no shell inside, and
runs with a read-only file system. We build it one step at a time: a `.env` copied into the image and `.dockerignore`,
the base image (full, slim, alpine), a non-root `USER`, distroless, `--read-only` with `--tmpfs /tmp`,
`--cap-drop ALL`, all of it in a Compose file with `no-new-privileges`, and pinning the base image by digest.

Recorded with **Docker Desktop on an Apple silicon Mac** (linux/arm64), Docker 29.9.3, Compose v5, BuildKit and the
containerd image store. Sizes below are the SIZE column of `docker images` on that machine (disk use). They depend on
the base image versions and the day you pull them, and on your platform: compare which image is bigger, not exact
numbers. Build times and container IDs differ too.

None of these steps makes an image unbreakable. Each one takes away one thing a mistake or an attacker could use.

## What you need
- Docker with BuildKit and Compose v2 or later (Docker Desktop, or Docker Engine with the compose and buildx plugins).
- Internet access: the builds pull `python:3.13` (over 1 GB on disk), `python:3.13-slim`, `python:3.13-alpine` and
  `gcr.io/distroless/python3-debian13:nonroot`, and pip downloads `flask` and `gunicorn` from PyPI.
- Port 8115 free on your machine.
- `curl`, `diff`, `cut` and `grep`; the commands work the same in bash and zsh.

## The files
| File | What it is |
|---|---|
| [orders/app.py](orders/app.py) | orders-api, a tiny Flask app: `GET /orders` returns three orders |
| [orders/requirements.txt](orders/requirements.txt) | `flask==3.1.3`, `gunicorn==27.0.1` |
| [orders/.env](orders/.env) | a **fake** secret, `DB_PASSWORD=not-a-real-password`, there to be leaked |
| [orders/Dockerfile](orders/Dockerfile) | the first one: `FROM python:3.13`, `COPY . .` then `pip install`, no `USER` |
| [orders/Dockerfile.slim](orders/Dockerfile.slim) | the same on `python:3.13-slim` (base comparison only) |
| [orders/Dockerfile.alpine](orders/Dockerfile.alpine) | the same on `python:3.13-alpine` (base comparison only) |
| [fixed/.dockerignore](fixed/.dockerignore) | `.git`, `.env`, `Dockerfile*`, `.dockerignore` |
| [fixed/Dockerfile.good](fixed/Dockerfile.good) | slim pinned by digest, requirements before code, `--no-cache-dir`, `useradd --uid 10001` + `USER app` |
| [fixed/Dockerfile.hard](fixed/Dockerfile.hard) | two stages: slim installs the packages into `/deps`, then distroless `python3-debian13:nonroot`, both pinned |
| [fixed/compose.yaml](fixed/compose.yaml) | the hardened run: `read_only`, `tmpfs /tmp`, `cap_drop ALL`, `no-new-privileges:true`, port 8115 |

Everything below runs from `orders/`, as in the video:
```bash
cd orders
```
If your clone has no `orders/.env` (some global gitignores skip `.env` files), create it:
`echo 'DB_PASSWORD=not-a-real-password' > .env`. In the video the folder also had a `.git` folder; a git repo can't
hold one inside another, so yours won't show it in the image. The `cp` commands below add files to `orders/`: the
clean-up at the end removes them.

## The first Dockerfile
```bash
cat Dockerfile
docker build -t ck-dk15-orders:full .
docker run -d --name ck-dk15-api -p 8115:8000 ck-dk15-orders:full
```
Give it a few seconds, then:
```bash
curl -s -w '\n' localhost:8115/orders
docker images ck-dk15-orders --format "table {{.Tag}}\t{{.Size}}"
```
`{"orders":[101,102,103],"version":"dev"}`: it works. `full   1.64GB` in the video. Remove the container before the
next step (the video starts each step fresh):
```bash
docker rm -f ck-dk15-api
```

## Step 1: COPY . . copies everything
```bash
docker run --rm ck-dk15-orders:full ls -a
docker run --rm ck-dk15-orders:full cat .env
```
`.env`, `.git` (in the video), `Dockerfile`, `Dockerfile.alpine`, `Dockerfile.slim`, `app.py`, `requirements.txt`.
None of the first five is needed to run the app. `cat .env`: `DB_PASSWORD=not-a-real-password`. A fake one here; in
a real project, anyone who can pull the image could read it.

The fix: a `.dockerignore`. Docker's docs: "You can use a .dockerignore file to exclude files or directories from the
build context."
```bash
cat ../fixed/.dockerignore
cp ../fixed/.dockerignore .
docker build -t ck-dk15-orders:full .
docker run --rm ck-dk15-orders:full ls -a
docker run --rm ck-dk15-orders:full cat .env
```
The `COPY . .` step runs again, because the context changed. Now only `app.py` and `requirements.txt`, and
`cat: .env: No such file or directory`. The size stays 1.64GB: this step is about what's inside, not size. Passwords
passed as build arguments are a different leak (`ARG` and `ENV` values can end up in the image and its history); use
a secret mount for those.

## Step 2: Pick the base image
```bash
diff --color=always Dockerfile Dockerfile.alpine
```
Only the `FROM` line differs: `python:3.13` against `python:3.13-alpine`. `Dockerfile.slim` is the same with `-slim`.
Build the other images (off camera in the video), and copy in the fixed files for the next steps:
```bash
docker build -f Dockerfile.slim -t ck-dk15-orders:slim .
docker build -f Dockerfile.alpine -t ck-dk15-orders:alpine .
cp ../fixed/Dockerfile.good ../fixed/Dockerfile.hard ../fixed/compose.yaml .
docker build -f Dockerfile.good -t ck-dk15-orders:good .
docker build -f Dockerfile.hard -t ck-dk15-orders:hard .
docker images ck-dk15-orders --format "table {{.Tag}}\t{{.Size}}"
```
`.dockerignore` leaves the Dockerfiles out of the build context, and `-f` still works: the build reads the Dockerfile
separately. In the video (your rows may come in another order):
```
TAG       SIZE
hard      114MB
good      226MB
alpine    101MB
slim      229MB
full      1.64GB
```
Full, 1.64GB; slim, 229MB; alpine, 101MB. Same app, same code. The full image brings a big Debian with lots of common
packages and compilers, for building packages. Docker Hub describes slim as containing "only the minimal Debian
packages needed to run python". Alpine is smaller still, but it uses musl instead of glibc: some Python packages
aren't ready-built for it, and then pip has to compile them. This app installed fine. Test yours before you switch.

## Step 3: It runs as root
```bash
docker run --rm ck-dk15-orders:full id
diff --color=always Dockerfile Dockerfile.good | cut -c1-84
docker run --rm ck-dk15-orders:good id
```
`uid=0(root)`: if someone breaks into the app, they're root inside the container. `Dockerfile.good` (the diff's
`FROM` line is cut at 84 characters):
- `FROM python:3.13-slim@sha256:...`: slim, pinned to a digest (step 7).
- `COPY requirements.txt .` before `COPY app.py .`, so the `pip install` layer stays cached when only the code changes.
- `pip install --no-cache-dir` keeps pip's download cache out of the image.
- `RUN useradd --uid 10001 --no-create-home app` and `USER app`.
- gunicorn's `--no-control-socket`: gunicorn 27 opens a control socket by default, in `$HOME/.gunicorn` when `XDG_RUNTIME_DIR` isn't set. This app
  doesn't use it, and on a read-only file system (step 5) gunicorn logs an error when it can't create it.

`uid=10001(app)`. Docker's docs: "If a service can run without privileges, use USER to change to a non-root user."
`good` is 226MB, only 3MB under `slim`: its wins are the user and the pin, not size.

## Step 4: Distroless
```bash
cut -c1-84 Dockerfile.hard
docker image inspect -f '{{.Config.User}}' ck-dk15-orders:hard
docker run --rm --entrypoint sh ck-dk15-orders:hard 2>&1 | grep -o "exec: .*"
docker images ck-dk15-orders --format "table {{.Tag}}\t{{.Size}}"
```
Two stages. The first, slim, is named `build` (at the end of its `FROM` line, cut off here) and installs the packages
into `/deps`. The second starts from `gcr.io/distroless/python3-debian13:nonroot`. `COPY --from=build /deps /deps`
takes the packages from stage one; `app.py` comes from the build context. `PYTHONPATH=/deps` tells Python where the
packages are. The base image's entrypoint is already Python, so `CMD` starts with `-m gunicorn`.

`65532`: not root, set by the base image. `exec: "sh": executable file not found in $PATH`: there's no shell to land in.
The distroless project's README: its images "contain only your application and its runtime dependencies. They do not
contain package managers, shells" or other programs you'd expect in a standard Linux distribution.

`hard`: 114MB. Alpine is smaller here (101MB): distroless is about what's missing (no shell, no package manager, not
root), not the smallest number.

## Step 5: A read-only file system
```bash
docker run -d --name ck-dk15-api --read-only ck-dk15-orders:hard
```
Wait about ten seconds, then:
```bash
docker ps -a --filter name=ck-dk15 --format "{{.Names}}  {{.Status}}"
docker logs ck-dk15-api 2>&1 | tail -1 | cut -c1-64
```
`ck-dk15-api  Exited (255)`. The last log line: `FileNotFoundError: [Errno 2] No usable temporary directory found`.
gunicorn writes a small heartbeat file for each worker in a temp folder (gunicorn's docs: worker tmp dir is "A
directory to use for the worker heartbeat temporary file."), and with `--read-only` it can't write it anywhere.
Docker's docs: "The --read-only flag mounts the container's root filesystem as read only".

Give it one writable folder, `/tmp`, as a tmpfs: in memory, not in the image.
```bash
docker run -d --name ck-dk15-ro --read-only --tmpfs /tmp ck-dk15-orders:hard
```
A few seconds later:
```bash
docker ps -a --filter name=ck-dk15 --format "{{.Names}}  {{.Status}}"
```
`ck-dk15-ro  Up ...`; the first one is still exited. With the root file system read-only, the app (and anyone who gets
into it) can't change the container's files; `/tmp` is still writable.

## Step 6: Drop capabilities
The slim image still runs as root, so only the capabilities differ:
```bash
docker run --rm ck-dk15-orders:slim grep CapEff /proc/1/status
docker run --rm --cap-drop ALL ck-dk15-orders:slim grep CapEff /proc/1/status
docker run --rm --cap-drop ALL ck-dk15-orders:slim id
docker run --rm --cap-drop ALL ck-dk15-orders:slim chown 10001 /app/app.py
```
`CapEff: 00000000a80425fb` in the video: a bitmask, each one bit a capability Docker gives by default. Docker's docs:
"By default, Docker starts containers with a restricted set of capabilities." With `--cap-drop ALL`:
`0000000000000000`. `id` still says `uid=0(root)`, but `chown` fails: `Operation not permitted`. Root, without the
capability. Drop them all, then add back only what your app needs (`--cap-add`). This app needs none: it only serves
HTTP, as the next step shows.

## All together: the hardened run
Remove the two containers from step 5 first (the Compose file reuses the name `ck-dk15-api`):
```bash
docker rm -f ck-dk15-api ck-dk15-ro
cat compose.yaml
docker compose up -d
```
`read_only: true`, a tmpfs on `/tmp`, `cap_drop: ALL`, and `no-new-privileges:true`: the process can't gain more
privileges than it started with (Docker's docs: "Disable container processes from gaining new privileges"). Compose
names the project after the folder, so the network is `orders_default`. Give it a few seconds:
```bash
curl -s -w '\n' localhost:8115/orders
docker inspect -f '{{.HostConfig.CapDrop}}' ck-dk15-api
docker inspect -f '{{.HostConfig.ReadonlyRootfs}}' ck-dk15-api
```
The three orders, from a container that runs as user 65532, can't write to its files and has no capabilities.
`[ALL]` and `true`.

## Step 7: Pin the base image
```bash
grep FROM Dockerfile.good | cut -c1-60
docker buildx imagetools inspect python:3.13-slim | head -3
```
`FROM python:3.13-slim@sha256:70729b46...`: the digest of the image tested for the video, pulled in October 2026.
`imagetools inspect` asks the registry where the tag points today: a different digest (`sha256:168d3a5d10f2...` when
the video was recorded; yours may differ again). Docker's docs: "Image tags are mutable", and you "can pin
the image version to a specific digest". With the digest pinned, the build still gets the image that was tested. The
price: no automatic security fixes. You update the digest yourself, on purpose.

## You'll meet these in production (explained, not shown)
| | |
|---|---|
| scan | `docker scout cves IMAGE`: known vulnerabilities |
| SBOM | `docker buildx build --sbom=true`: a list of the packages inside |
| secrets | `RUN --mount=type=secret`, never `ARG` or `ENV` |
| daemon | on Linux, the Docker engine can run rootless, or with `userns-remap` |
| health | distroless has no `curl` or shell: an exec-form `HEALTHCHECK` with Python, or let the platform probe the port |

## Cheat sheet
| | |
|---|---|
| `.dockerignore` | `.git`, `.env`, `Dockerfile*`: they never reach `COPY` |
| base | `-slim`, `-alpine` (musl: test your packages), distroless |
| user | `RUN useradd --uid 10001 app` + `USER app` (distroless: the `nonroot` tag) |
| read-only | `docker run --read-only --tmpfs /tmp` |
| capabilities | `--cap-drop ALL`, then add back only what you need |
| privileges | `--security-opt no-new-privileges` |
| pin | `FROM python:3.13-slim@sha256:...`, updated on purpose |

## Clean up
```bash
docker compose down
docker rmi ck-dk15-orders:full ck-dk15-orders:slim ck-dk15-orders:alpine ck-dk15-orders:good ck-dk15-orders:hard
rm .dockerignore Dockerfile.good Dockerfile.hard compose.yaml
```
The base images stay; remove them with `docker rmi` if nothing else uses them (`python:3.13` alone is over 1 GB).

Need help with containers, CI/CD or cloud costs? **[ckthedevopsguy.com](https://ckthedevopsguy.com)**
Subscribe for more, shown live: **[youtube.com/@CKTheDevOpsGuy](https://www.youtube.com/@CKTheDevOpsGuy?sub_confirmation=1)**
