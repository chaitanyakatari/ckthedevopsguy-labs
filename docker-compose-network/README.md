# Compose networking: use the service name, not localhost

For the video [Docker Compose networking: use the service name, not localhost ("connection refused" fixed)](https://youtu.be/ciXNrjACAGI) (Docker Compose, zero to hero, video 4). Before it: [video 3, volumes](https://youtu.be/nsUSDFVthrk) ([`../docker-compose-volumes/`](../docker-compose-volumes/)).

Same app as the earlier videos, but the app looks for the database at `localhost` and answers `connection refused`. The video explains why, fixes it with the service name `db`, then shows published ports (`docker compose ps`), host port vs container port (`"4000:80"`), and ports vs expose.

Files:

- [`compose.broken.yaml`](compose.broken.yaml): **broken on purpose**, the video's starting point. The app's `DATABASE_URL` is `postgresql://postgres:secret@localhost:5432/postgres`.
- [`compose.fixed.yaml`](compose.fixed.yaml): the fix, `@db:5432` instead of `@localhost:5432`. It is the file from video 1.
- [`compose.4000.yaml`](compose.4000.yaml): the fixed file with the port change of the video, `"4000:80"` instead of `"3000:80"`.
- [`nginx.conf`](nginx.conf), [`app/Dockerfile`](app/Dockerfile), [`app/app.py`](app/app.py): unchanged from video 1.

Compose only reads `compose.yaml`, so each step below copies one of these files onto it. The video makes the same one-word edits in an editor: do that instead if you like.

`secret` is a practice password for your own computer only.

## Setup: the broken starting point

Mac, Linux, WSL:

```bash
git clone https://github.com/chaitanyakatari/ckthedevopsguy-labs.git
cp -R ckthedevopsguy-labs/docker-compose-network my-app
cd my-app
cp compose.broken.yaml compose.yaml   # or, in your own compose.yaml: change @db to @localhost
docker compose up -d
```

Windows PowerShell: `Copy-Item -Recurse ckthedevopsguy-labs\docker-compose-network my-app`, `Copy-Item compose.broken.yaml compose.yaml`, and `curl.exe` instead of `curl`. PowerShell has no `grep`: look at the file in your editor instead.

Still have `my-app` from video 3? Run `docker compose down -v` there first, or use a fresh folder like above. The folder must be called `my-app`, so the names match the video.

## Connection refused

```bash
curl localhost:3000                   # error: ... Connection refused
docker compose ps                     # my-app-db-1 is Up: the database is running
grep DATABASE_URL compose.yaml        # ...@localhost:5432/postgres: the mistake
```

`localhost` means "this computer, myself". Each container is like its own small computer: inside the app container, `localhost` is the app container. Postgres runs in a different container, `db`, so nothing answers on port 5432 inside the app: connection refused.

## The fix: the service name

```bash
cp compose.fixed.yaml compose.yaml    # or change localhost back to db in your editor
grep DATABASE_URL compose.yaml        # ...@db:5432/postgres
docker compose up -d                  # my-app-app-1 is replaced with the new setting, the others keep running
curl localhost:3000                   # notes: 0, no error
```

`up` creates one network for the project, `my-app_default`, and every service joins it. On that network each service name works like a computer name, and you use the port inside the container (Postgres: 5432). nginx has done this since video 1: `proxy_pass http://app:8000;`.

## From your computer: published ports

```bash
docker compose ps                     # web: 0.0.0.0:3000->80/tcp, [::]:3000->80/tcp    db: 5432/tcp
curl localhost:8000                   # curl: ... Couldn't connect to server
curl localhost:3000                   # notes: 0
```

On a narrow terminal the PORTS column wraps onto the next line. `0.0.0.0:3000->80/tcp` is published: your computer's port 3000 goes to port 80 in the container (`[::]` is the same, for IPv6). `5432/tcp` with no arrow is not published: only containers on the project's network can reach it. The app's port 8000 isn't published either, only `web` is.

## Host port vs container port

```bash
cp compose.4000.yaml compose.yaml     # or change 3000 to 4000 in your editor
grep -A1 ports: compose.yaml          # - "4000:80"
docker compose up -d                  # my-app-web-1 is replaced
curl localhost:4000                   # notes: 0
curl localhost:3000                   # curl: ... Couldn't connect to server
```

Left number: your computer's port. Right number: the port the program inside the container listens on (nginx: 80). Change the left one, leave the right one alone.

## ports vs expose, and which address to use

- `ports: "4000:80"` publishes: your computer can reach it. `expose: "8000"` publishes nothing: it is a label, `ps` shows it with no arrow.
- Containers in the same project reach each other by service name anyway, with no `ports` or `expose`.
- A database tool on your computer needs `db` published: `ports: "5432:5432"` (or `"127.0.0.1:5432:5432"` so only your computer can), then `localhost:5432` from your computer. The app still uses `db`.
- Left port already taken: `port is already allocated` (another container) or `address already in use` (a normal program, often a Postgres installed on your computer). Pick another left number, like `"5433:5432"`.
- From your computer: `localhost` and the left (published) port, here `localhost:4000`. From a container: the service name and the container's port, here `db:5432` and `app:8000`.
- From a container to a program on your own computer: `host.docker.internal` (Docker Desktop). Linux with plain Docker Engine: add `extra_hosts: ["host.docker.internal:host-gateway"]` to the service, and make the program listen on `0.0.0.0`.

Recorded with Docker Desktop on a Mac: Docker 29.9.3, Compose v5.7.1, `nginx:alpine`, `postgres:17-alpine`, `python:3.13-alpine`. Windows PowerShell: `curl.exe localhost:4000`, or open `http://localhost:4000` in a browser.

## Clean up

Going on to the next video? `docker compose down` is enough. Finished with the project:

```bash
docker compose down -v --rmi local
cd ..
rm -r my-app                          # PowerShell: Remove-Item -Recurse my-app
```

Next video: [`../docker-compose-env/`](../docker-compose-env/), environment variables.
