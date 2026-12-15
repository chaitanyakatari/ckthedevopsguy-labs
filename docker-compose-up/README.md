# The everyday Compose commands: up, down, logs, exec, restart, --build

For the video [docker compose up, down, logs, exec: the commands you'll use every day](https://youtu.be/dJnzuENpE3w) (Docker Compose, zero to hero, video 2). Before it: [video 1, your first compose.yaml](https://youtu.be/3QGx7mp-tJ8) ([`../docker-compose-first/`](../docker-compose-first/)).

Same app as video 1. The video starts with a code change that doesn't show up, then runs `down`, `up` in the foreground, `ps -a`, `logs --tail` and `logs -f`, `exec`, `restart`, `stop`, `up -d web`, the fix (`up -d --build`), and the "port is already allocated" error.

Files:

- [`compose.yaml`](compose.yaml), [`nginx.conf`](nginx.conf), [`app/Dockerfile`](app/Dockerfile), [`app/app.py`](app/app.py): the project from video 1, unchanged.
- [`app.my-notes.py`](app.my-notes.py): `app.py` after the one-line code change of the video. Line 37 says `my notes:` instead of `notes:`. Nothing else is different.

`secret` is a practice password for your own computer only.

## Setup: the video's starting point

The video starts with the app running, two notes saved, and `app/app.py` already edited, while the image was still built from the old code. Get there like this.

Mac, Linux, WSL (still have `my-app` from video 1? Skip the clone and the copy, and just `cd my-app`):

```bash
git clone https://github.com/chaitanyakatari/ckthedevopsguy-labs.git
cp -R ckthedevopsguy-labs/docker-compose-up my-app
cd my-app
docker compose up -d                  # builds the image from the old app.py
curl -d 'buy milk' localhost:3000
curl -d 'learn compose' localhost:3000
cp app.my-notes.py app/app.py         # the code change (or edit line 37 yourself: notes: -> my notes:)
```

Windows PowerShell: `Copy-Item -Recurse ckthedevopsguy-labs\docker-compose-up my-app`, `curl.exe` instead of `curl`, and `Copy-Item app.my-notes.py app/app.py`. In PowerShell `cp` works too.

The folder must be called `my-app`, so the names match the video (`my-app-web-1`, `my-app_default`).

## My code change didn't show up

```bash
docker compose up -d                  # Running, Running, Running: nothing new happened
curl localhost:3000                   # notes: 2   (not "my notes")
```

## down, then up in the foreground

```bash
docker compose down                   # containers and the network my-app_default: Removed
docker compose up                     # no -d: every container's log, live
```

Each line starts with the service name (`db-1`, `app-1`, `web-1`). The file gives the database no volume, so after `down` Postgres sets itself up from scratch, restarts once, then it's ready. Press **Ctrl+C** (the control key, even on a Mac): `Gracefully stopping`, all three stop. Docker Desktop may show a row of shortcuts at the bottom: ignore it.

```bash
docker compose ps                     # nothing: ps lists running containers only
docker compose ps -a                  # all three: Exited (stopped, still there)
```

## up -d and logs

```bash
docker compose up -d                  # my-app-web-1 Started (and app, db)
curl -d 'buy milk' localhost:3000     # saved: buy milk
docker compose logs --tail 3 db       # ... ready to accept connections
docker compose logs -f app            # app: listening on port 8000, then it waits: Ctrl+C
```

Ctrl+C stops the log, not the app. The app keeps running.

## exec: run a command inside

```bash
docker compose exec db psql -U postgres -c 'select * from notes'    # the buy milk row
docker compose exec app sh            # a shell inside the app container (alpine has sh, not bash)
env | grep DATABASE                   # DATABASE_URL=postgresql://postgres:secret@db:5432/postgres
exit                                  # leaves the container, it keeps running
```

## restart, stop, start one service

```bash
docker compose restart app            # only the app (the output may stop on "Restarting": that's just the display)
docker compose stop web               # my-app-web-1 Stopped
docker compose ps                     # two running, web isn't listed
docker compose up -d web              # my-app-web-1 Started; app and db were already running
```

`restart` does not pick up code changes.

## Why didn't my change show up? --build

```bash
grep 'my notes' app/app.py            # the changed line
curl localhost:3000                   # notes: 1   (still the old code)
cat app/Dockerfile                    # COPY app.py /app.py: the code is copied in when the image is built
docker compose up -d --build          # Built: a new image, then a new app container
curl localhost:3000                   # my notes: 1
```

`up -d` doesn't build again if the image is already there. `up -d --build` does.

## Error: port is already allocated

In the video an old container held port 3000. To see the same error, make one (off camera in the video, `web` was removed first):

```bash
docker compose rm -sf web
docker run -d --name ck-dc-old -p 3000:80 nginx:alpine
```

Then, as in the video:

```bash
docker compose up -d                  # ... Bind for 0.0.0.0:3000 failed: port is already allocated
docker ps --filter publish=3000       # ck-dc-old
docker rm -f ck-dc-old                # stop and remove it in one go
docker compose up -d                  # my-app-web-1 Started
```

Or keep the other container and change the first number in `"3000:80"` (your computer's port) to a free one. If `docker ps` finds nothing, a program outside Docker has the port, and the error says the port is not available. Find it: Mac `lsof -i :3000`, Linux `sudo ss -tlnp` (look for `:3000`), Windows `netstat -ano | findstr :3000` (the last number is the program's ID: Task Manager, Details tab).

## stop vs down

- `stop`: the containers stop, but they're kept. `start` brings them back.
- `down`: containers and the network are removed. With no named volume (like this database), the data goes too.
- `down -v`: named volumes are removed too.
- `up -d --build`: after a code change.

Recorded with Docker Desktop on a Mac: Docker 29.9.3, Compose v5.7.1, `nginx:alpine`, `postgres:17-alpine`, `python:3.13-alpine`. Every command is the same on Mac, Windows and Linux (PowerShell: `curl.exe`, and `findstr` instead of `grep`).

## Clean up

Going on to the next video? `docker compose down` is enough. Finished with the project:

```bash
docker compose down -v --rmi local
cd ..
rm -r my-app                          # PowerShell: Remove-Item -Recurse my-app
```

Next video: [`../docker-compose-volumes/`](../docker-compose-volumes/), keep your data.
