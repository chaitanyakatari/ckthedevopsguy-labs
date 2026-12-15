# depends_on vs healthcheck: make Compose wait for the database

For the video [depends_on vs healthcheck: make Docker Compose wait for the database](https://youtu.be/GqMhwPy95M0) (Docker Compose, zero to hero, video 6). Before it: [video 5, environment variables](https://youtu.be/MhuCUXupYzg) ([`../docker-compose-env/`](../docker-compose-env/)).

Back to the simple compose file from video 1, with a new `app.py` that connects to the database once, when it starts, and exits with code 1 if it can't, like most real apps. It starts before Postgres is ready and crashes. The video shows why `depends_on` didn't wait, and fixes it with a healthcheck and `condition: service_healthy`.

Files:

- [`compose.yaml`](compose.yaml): the starting point, the simple file from video 1 (plain `depends_on: - db`, no volume).
- [`compose.healthcheck.yaml`](compose.healthcheck.yaml): the fix, with the two changes of the video. Under `db`, a `healthcheck:` (`pg_isready -U postgres -h localhost`, `interval: 2s`, `timeout: 5s`, `retries: 10`). Under `app`, `depends_on:` / `db:` / `condition: service_healthy`.
- [`app/app.py`](app/app.py): **the new app for this video.** At start it prints `app: connecting to the database`, then `app: connected` and `app: listening on port 8000`. If it can't connect, it prints the error and exits with code 1. The rest is the notes app from video 1.
- [`nginx.conf`](nginx.conf), [`app/Dockerfile`](app/Dockerfile): unchanged from video 1.

`secret` is a practice password for your own computer only.

## Setup

Mac, Linux, WSL:

```bash
git clone https://github.com/chaitanyakatari/ckthedevopsguy-labs.git
cp -R ckthedevopsguy-labs/docker-compose-wait my-app
cd my-app
```

Windows PowerShell: `Copy-Item -Recurse ckthedevopsguy-labs\docker-compose-wait my-app`, and `curl.exe` instead of `curl`.

Still have `my-app` from an earlier video? Run `docker compose down -v` there first, then use this fresh folder. The folder must be called `my-app`, so the names match the video.

## Started, then crashed

```bash
docker compose up -d --build          # new code, so --build: Built, then Started, Started, Started
docker compose ps -a                  # (a few seconds later) the app: Exited (1)
docker compose logs app               # app: connecting to the database, then ... Connection refused
```

If `web` stopped too, that's because nginx couldn't find the app after it crashed. On a fast computer it might work, by luck: sometimes yes, sometimes no. That's the problem.

`depends_on: - db` only means: start `db` first, then the app. The `db` container was running, but Postgres inside needs a few seconds to get ready (longer on the very first start, when it sets up a new database). The app knocked straight away, and nobody answered yet.

## healthcheck + service_healthy

Make the two changes in your editor (spaces, not tabs), or copy the finished file:

```bash
cp compose.healthcheck.yaml compose.yaml    # PowerShell: Copy-Item compose.healthcheck.yaml compose.yaml
cat compose.yaml
```

```yaml
  app:
    build: ./app
    environment:
      DATABASE_URL: postgresql://postgres:secret@db:5432/postgres
    depends_on:
      db:
        condition: service_healthy

  db:
    image: postgres:17-alpine
    environment:
      POSTGRES_PASSWORD: secret
    healthcheck:
      test: ["CMD-SHELL", "pg_isready -U postgres -h localhost"]
      interval: 2s
      timeout: 5s
      retries: 10
```

- `test`: the check. Docker runs it inside the `db` container, so you don't need Postgres on your computer. `CMD-SHELL` runs the line through the container's shell. `pg_isready` asks Postgres: are you ready?
- `-U postgres`: as the postgres user. `-h localhost` asks over the network, like the app does. On the first start Postgres runs a setup server that doesn't answer over the network, so without `-h` the check can pass too early.
- `interval: 2s`: check every 2 seconds. `timeout: 5s`: a check slower than this counts as failed. `retries: 10`: after 10 failed checks in a row, `db` is unhealthy.
- `condition: service_healthy`, on the service that has to wait: wait until the healthcheck passes.

## Now it waits

```bash
docker compose down                   # a clean start: the database sets itself up from scratch again
docker compose up -d                  # db: Waiting, then Healthy. Only then the app starts
curl localhost:3000                   # notes: 0, no crash
docker compose ps                     # db: Up ... (healthy)
```

While the check is still running, `ps` says `(health: starting)`. One limit: this only helps at start. If the database restarts later, the app has to cope by itself.

If `db` never gets healthy, `up` stops with `dependency failed to start: container ... is unhealthy`. Then read its log: `docker compose logs db`. On a slower computer, give it more `retries`, or a `start_period` (a grace time at the start where failed checks don't count).

Other databases have their own ready checks: MySQL `mysqladmin ping -h 127.0.0.1`, Redis `redis-cli ping`.

Recorded with Docker Desktop on a Mac: Docker 29.9.3, Compose v5.7.1, `nginx:alpine`, `postgres:17-alpine`, `python:3.13-alpine`.

## Clean up

That's the end of the course. Remove everything:

```bash
docker compose down -v --rmi local
cd ..
rm -r my-app                          # PowerShell: Remove-Item -Recurse my-app
```
