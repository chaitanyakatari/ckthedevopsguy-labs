# Compose volumes: keep your database data

For the video [Docker Compose volumes: why your database data vanished, and how to keep it](https://youtu.be/nsUSDFVthrk) (Docker Compose, zero to hero, video 3). Before it: [video 2, the everyday commands](https://youtu.be/dJnzuENpE3w) ([`../docker-compose-up/`](../docker-compose-up/)).

Same app as videos 1 and 2. The notes vanish after `down` and `up`. The video adds a named volume (two changes in `compose.yaml`), proves the data survives `down`, shows the `down -v` mistake, and the bind mount that was in the file all along.

Files:

- [`compose.yaml`](compose.yaml): the starting point, the file from video 1. `db` has no volume.
- [`compose.with-volume.yaml`](compose.with-volume.yaml): the same file after the two changes of the video. Under `db`: `volumes:` with `- pgdata:/var/lib/postgresql/data`. At the very bottom, at the left edge like `services:`, a top-level `volumes:` with `pgdata:` under it.
- [`nginx.conf`](nginx.conf), [`app/Dockerfile`](app/Dockerfile), [`app/app.py`](app/app.py): unchanged from video 1.

`secret` is a practice password for your own computer only.

## Setup

Mac, Linux, WSL (still have `my-app` from video 2? Put its `compose.yaml` back to the video 1 file, or start fresh like this):

```bash
git clone https://github.com/chaitanyakatari/ckthedevopsguy-labs.git
cp -R ckthedevopsguy-labs/docker-compose-volumes my-app
cd my-app
docker compose up -d
curl -d 'buy milk' localhost:3000
curl -d 'learn compose' localhost:3000
```

Windows PowerShell: `Copy-Item -Recurse ckthedevopsguy-labs\docker-compose-volumes my-app`, and `curl.exe` instead of `curl`.

The folder must be called `my-app`, so the names match the video (`my-app-db-1`, `my-app_pgdata`).

## My notes are gone

```bash
curl localhost:3000                   # notes: 2   1. buy milk   2. learn compose
docker compose down                   # ... Network my-app_default Removed
docker compose up -d                  # my-app-web-1 Started
curl localhost:3000                   # (after a few seconds) notes: 0
```

Postgres keeps its files in `/var/lib/postgresql/data` inside its container. The file gives it no volume, so Docker made a nameless one, just for that container. `down` removed the container; `up` made a new container with a new, empty volume. The old data is still on disk, but nothing uses it.

## Add a named volume

Make the two changes in your editor (spaces, not tabs), or copy the finished file:

```bash
cp compose.with-volume.yaml compose.yaml       # PowerShell: Copy-Item compose.with-volume.yaml compose.yaml
cat compose.yaml
```

The end of the file now reads:

```yaml
  db:
    image: postgres:17-alpine
    environment:
      POSTGRES_PASSWORD: secret
    volumes:
      - pgdata:/var/lib/postgresql/data

volumes:
  pgdata:
```

`volumes:` under `db` lines up with `environment:`. Leave out the top-level `volumes:` section and Compose stops with an "undefined volume" error. The path is for Postgres 17: Postgres 18 and newer use `/var/lib/postgresql` instead.

```bash
docker compose up -d                  # Volume my-app_pgdata Created; the db container is replaced
docker compose volumes                # my-app_pgdata
```

The new database starts empty: the old notes stay behind in the old nameless volume. Compose puts the project name in front: `my-app_pgdata`. `docker compose volumes` says unknown command? Update Docker Desktop, or look in its Volumes tab.

## down and up: the data stays

```bash
curl -d 'buy milk' localhost:3000     # (give the fresh database a few seconds first) saved: buy milk
docker compose down                   # containers and network removed, no volume line
docker compose up -d
curl localhost:3000                   # notes: 1   1. buy milk
```

Plain `down` keeps named volumes. The new container got the same volume back.

## Mistake: down -v

```bash
docker compose down -v                # ... Volume my-app_pgdata Removed
docker compose up -d                  # Volume my-app_pgdata Created: new and empty
curl localhost:3000                   # (after a few seconds) notes: 0
```

`-v` deletes named volumes too. Use it only when you really want a fresh, empty database. Plain `down` is the safe one.

## Bind mount: a file from your computer

```bash
grep nginx.conf compose.yaml          # - ./nginx.conf:/etc/nginx/conf.d/default.conf
docker compose exec web cat /etc/nginx/conf.d/default.conf    # the same file: proxy_pass http://app:8000;
```

Windows PowerShell: `Select-String nginx.conf compose.yaml` instead of `grep`.

`./nginx.conf` is a file from your folder, not a copy. Edit it on your computer, then `docker compose restart web`, so nginx reads it again.

- Starts with `./`, `/` or a Windows drive letter: a **bind mount**, a file or folder from your computer. Use it for config files and code you're editing.
- Just a name, like `pgdata`: a **named volume**, managed by Docker. Use it for database files and other data you don't edit by hand.
- `down` keeps both. `down -v` deletes named volumes, never the files in your folder.

Where are named volumes? Mac and Windows: inside Docker Desktop (its Volumes tab), not in your folders. Linux with plain Docker Engine: `/var/lib/docker/volumes` (needs `sudo`; don't edit them by hand).

Recorded with Docker Desktop on a Mac: Docker 29.9.3, Compose v5.7.1, `nginx:alpine`, `postgres:17-alpine`, `python:3.13-alpine`.

## Clean up

Going on to the next video? `docker compose down` keeps the volume. Finished with the project (this deletes the notes):

```bash
docker compose down -v --rmi local
cd ..
rm -r my-app                          # PowerShell: Remove-Item -Recurse my-app
```

Next video: [`../docker-compose-network/`](../docker-compose-network/), service names, not localhost.
