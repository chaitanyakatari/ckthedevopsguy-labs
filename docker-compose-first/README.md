# Your first compose.yaml: a web server, an app and a database

For the video [Docker Compose for beginners: a real app + database + web server from one file](https://youtu.be/3QGx7mp-tJ8) (Docker Compose, zero to hero, video 1).

One file, one command: `docker compose up -d` starts nginx, a small Python notes app and Postgres together. The video reads every line of `compose.yaml`, then shows `ps`, `logs`, the "wrong folder" mistake, and why the notes are gone after `down`.

Files (the project the video starts from):

- [`compose.yaml`](compose.yaml): three services. `web` (`nginx:alpine`, port `"3000:80"`, mounts `nginx.conf`), `app` (built from `./app`, `DATABASE_URL` points at host `db`), `db` (`postgres:17-alpine`, password `secret`, no volume in the file).
- [`nginx.conf`](nginx.conf): listen on port 80, pass every request to `http://app:8000`.
- [`app/Dockerfile`](app/Dockerfile): Python 3.13 alpine, installs the Postgres driver (psycopg), copies in `app.py`, runs it.
- [`app/app.py`](app/app.py): the notes app. `curl localhost:3000` lists the notes (`notes: N`), `curl -d 'text' localhost:3000` saves one (`saved: text`).

`secret` is a practice password for your own computer only. Never use it for real.

## Setup

You need Docker Desktop (Mac, Windows) running, or Docker Engine with the `docker-compose-plugin` package (Linux; do the post-install step so `docker` works without `sudo`). The folder must be called `my-app`: Compose uses the folder name as the project name, so you get the same names as the video (`my-app-web-1`, `my-app_default`).

Mac, Linux, WSL:

```bash
git clone https://github.com/chaitanyakatari/ckthedevopsguy-labs.git
cp -R ckthedevopsguy-labs/docker-compose-first my-app
cd my-app
```

Windows PowerShell:

```powershell
git clone https://github.com/chaitanyakatari/ckthedevopsguy-labs.git
Copy-Item -Recurse ckthedevopsguy-labs\docker-compose-first my-app
cd my-app
```

No Git? Download the four files above into a folder called `my-app` (with `app.py` and `Dockerfile` inside a folder called `app`), and open a terminal in it.

## The commands, in the order of the video

```bash
docker compose up -d                  # a network, then three containers: Created, Started
curl -d 'buy milk' localhost:3000     # saved: buy milk
curl localhost:3000                   # notes: 1   then   1. buy milk
```

Your first `up` also downloads the images and builds the app: a minute or two.

```bash
docker compose version                # Docker Compose version v5.7.1 in the video
docker-compose version                # the old Compose v1 name, with a dash: use the space
ls                                    # app  compose.yaml  nginx.conf  (plus this README.md)
cat compose.yaml
cat nginx.conf
cat app/Dockerfile
```

```bash
docker compose ps                     # three containers, all Up
curl -d 'learn compose' localhost:3000
docker compose logs app               # app-1 | app: listening on port 8000, then every request
```

In `docker compose ps`, only `web` shows a published port: `0.0.0.0:3000->80/tcp`. The database shows `5432/tcp` with no arrow: open inside Docker only, not on your computer.

Windows PowerShell: type `curl.exe` instead of `curl` (plain `curl` is a different command there), or open `http://localhost:3000` in a browser.

## Mistake: the wrong folder

```bash
cd ..
docker compose ps                     # no configuration file provided: not found
cd my-app
```

Compose looks for `compose.yaml` in the folder you are in, or a folder above it. Fix: `cd` into the folder that has `compose.yaml`.

## down, and where did my notes go?

```bash
docker compose down                   # the three containers and the network my-app_default: Removed
curl localhost:3000                   # curl: ... Couldn't connect to server
docker compose up -d
curl localhost:3000                   # notes: 0
```

The notes are gone. `down` removed the database container, and the new one started with an empty database. The file gives `db` no volume, so the old data is left on disk in a nameless volume that nothing uses. Video 3 fixes it with a named volume.

Practise: change `"3000:80"` to `"3001:80"` in `compose.yaml`, run `docker compose up -d`, then `curl localhost:3001`.

Recorded with Docker Desktop on a Mac: Docker 29.9.3, Compose v5.7.1, `nginx:alpine`, `postgres:17-alpine`, `python:3.13-alpine`.

## Clean up

Done for today, but going on to the next video? Stop here:

```bash
docker compose down
```

Finished with the project? This also removes the database's volume and the app image Compose built (`my-app-app`), then the folder:

```bash
docker compose down -v --rmi local
cd ..
rm -r my-app                          # PowerShell: Remove-Item -Recurse my-app
```

Nameless volumes left over from earlier `down`s stay on disk, with long random names. You can see and delete them in Docker Desktop's Volumes tab, or with `docker volume ls` and `docker volume rm <name>`.

Next video: [`../docker-compose-up/`](../docker-compose-up/), the everyday commands.
