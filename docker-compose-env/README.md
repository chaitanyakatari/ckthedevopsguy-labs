# Compose environment variables: .env, env_file and environment

For the video [Docker Compose environment variables: .env, env_file and environment explained](https://youtu.be/MhuCUXupYzg) (Docker Compose, zero to hero, video 5). Before it: [video 4, networking](https://youtu.be/ciXNrjACAGI) ([`../docker-compose-network/`](../docker-compose-network/)).

Same app, with the named volume from video 3, but the password is out of `compose.yaml`: it now says `${POSTGRES_PASSWORD}`. The video starts with the "variable is not set" warning, fixes it with a `.env` file, keeps `.env` out of Git, shows that `.env` is not inside the containers, adds `env_file:`, and walks into the password trap.

Files:

- [`compose.yaml`](compose.yaml): the starting point. `${POSTGRES_PASSWORD}` in two places (the app's `DATABASE_URL` and the db's `POSTGRES_PASSWORD`), and the named volume `pgdata`.
- [`practice.env`](practice.env): the one line the video puts in `.env`: `POSTGRES_PASSWORD=secret`. It has another name here on purpose: with a `.env` in the folder from the start, you wouldn't see the warning. You copy it to `.env` when the video makes the file.
- [`.gitignore`](.gitignore): one line, `.env`, so Git never tracks the real `.env`.
- [`compose.env-file.yaml`](compose.env-file.yaml): `compose.yaml` after the change of the video: under `app`, `env_file:` with `- app.env`.
- [`app.env`](app.env): two settings for the app: `APP_MODE=dev` and `APP_LOG_LEVEL=debug`.
- [`nginx.conf`](nginx.conf), [`app/Dockerfile`](app/Dockerfile), [`app/app.py`](app/app.py): unchanged from video 1.

`secret` and `newpass` are practice passwords for your own computer only.

## Setup

Mac, Linux, WSL:

```bash
git clone https://github.com/chaitanyakatari/ckthedevopsguy-labs.git
cp -R ckthedevopsguy-labs/docker-compose-env my-app
cd my-app
```

Windows PowerShell: `Copy-Item -Recurse ckthedevopsguy-labs\docker-compose-env my-app`. In PowerShell, use `findstr` instead of `grep`, and `curl.exe` instead of `curl`.

Following along in your `my-app` folder from video 3 or 4? Run `docker compose down -v` first: it empties the volume (your notes go with it), so Postgres sets the password up from scratch. The folder must be called `my-app`, so the names match the video.

## The variable is not set

```bash
docker compose up -d                  # WARN ... The "POSTGRES_PASSWORD" variable is not set. Defaulting to a blank string.
curl localhost:3000                   # (after a few seconds) an error: the app can't reach the database
docker compose logs db                # ... superuser password is not specified
```

The warning shows in front of every compose command until it's fixed. Postgres refuses to start without a password.

## ${VAR} and the .env file

```bash
grep PASSWORD compose.yaml            # ${POSTGRES_PASSWORD}, in two places
```

Compose fills in `${POSTGRES_PASSWORD}` before it starts anything. It looks in your terminal first, then in a file called `.env` next to `compose.yaml`. With neither: a blank value.

Make the `.env` file: in your editor (one line, `name=value`, no spaces, no quotes needed), or copy it:

```bash
cp practice.env .env                  # PowerShell: Copy-Item practice.env .env
ls -a                                 # plain ls hides files that start with a dot
cat .env                              # POSTGRES_PASSWORD=secret
docker compose down                   # clear away the failed start; the volume stays (still empty)
docker compose up -d                  # no warning this time
curl localhost:3000                   # (after a few seconds) notes: 0
```

Windows Notepad: choose "All files" when you save, so the file is called exactly `.env`, not `.env.txt`.

## Keep .env out of Git

```bash
cat .gitignore                        # .env
```

Git won't track `.env`. Share a `.env.example` file instead, with the names but no real values.

## .env is not inside the container

```bash
docker compose exec app env | grep POSTGRES     # nothing
docker compose exec app env | grep DATABASE     # DATABASE_URL=postgresql://postgres:secret@db:5432/postgres
```

`.env` is only for Compose, to fill in `${...}`. It doesn't go into containers by itself. The app gets what is under `environment:` in the compose file, with the password already filled in. The database gets the password because its `environment:` section names it.

## env_file: a file of variables for one service

```bash
cp compose.env-file.yaml compose.yaml # or add env_file: / - app.env under app, in your editor
grep -A1 env_file compose.yaml        # env_file:   - app.env
cat app.env                           # APP_MODE=dev   APP_LOG_LEVEL=debug
docker compose up -d                  # my-app-app-1 started again, with the new settings
docker compose exec app env | grep APP_         # APP_MODE=dev   APP_LOG_LEVEL=debug
```

`env_file:` puts every line of the file into that one container. Its values don't fill in `${...}`: only your terminal and `.env` do that.

## Mistake: changing the password later

```bash
curl -d 'buy milk' localhost:3000     # saved: buy milk
docker compose down                   # the volume, and the note, stay
POSTGRES_PASSWORD=newpass docker compose up -d  # a variable in your terminal wins over .env
curl localhost:3000                   # (after a few seconds) ... password authentication failed
docker compose down
docker compose up -d                  # back to .env: secret
curl localhost:3000                   # (after a few seconds) notes: 1   1. buy milk
```

Postgres reads `POSTGRES_PASSWORD` only the first time, when its volume is empty. The volume already has a database with the old password, so the app's `newpass` is refused. To really change a database password, change it inside Postgres, not just in `.env`.

Windows PowerShell, instead of `POSTGRES_PASSWORD=newpass docker compose up -d`:

```powershell
$env:POSTGRES_PASSWORD="newpass"; docker compose up -d
Remove-Item Env:POSTGRES_PASSWORD     # it stays set until you close the window: undo it before the next up
```

## .env vs env_file vs environment

- `.env`: Compose reads it to fill in `${VAR}` in `compose.yaml`. By itself it reaches no container.
- `environment:`: variables you write into one service in `compose.yaml`.
- `env_file:`: a whole file of variables, for one service.
- Who wins for `${VAR}`: your terminal, then `.env`.
- `${VAR:-default}` in `compose.yaml`: a default, used when the variable is unset or empty.

Recorded with Docker Desktop on a Mac: Docker 29.9.3, Compose v5.7.1, `nginx:alpine`, `postgres:17-alpine`, `python:3.13-alpine`.

## Clean up

Going on to the next video? `docker compose down` is enough. Finished with the project (this deletes the notes):

```bash
docker compose down -v --rmi local
cd ..
rm -r my-app                          # PowerShell: Remove-Item -Recurse my-app
```

Next video: [`../docker-compose-wait/`](../docker-compose-wait/), depends_on vs healthcheck.
