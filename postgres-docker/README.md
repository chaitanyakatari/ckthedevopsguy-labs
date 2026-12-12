# PostgreSQL in Docker: the commands

For the video [PostgreSQL in Docker for beginners: run it, connect with psql, keep your data](https://youtu.be/okxIU0BgYd8) (PostgreSQL, zero to hero, video 1). Blog post with the real output: [ckthedevopsguy.com/blog/pgdocker/](https://ckthedevopsguy.com/blog/pgdocker/)

No files needed: everything runs from the official image `postgres:19`. You need Docker:

- **Mac**: Docker Desktop (Apple chip or Intel), then open Terminal.
- **Windows**: Docker Desktop (it uses WSL 2), then open PowerShell. Type each long command on one line, without the `\` at the end of the first line.
- **Linux**: Docker Engine, then `sudo usermod -aG docker $USER` and log out and back in (otherwise every docker command says permission denied).

`secret` is a practice password for your own computer only.

## 1. Check Docker, and the first error

```bash
docker version
docker run --name pg postgres:19
docker ps -a -l
docker rm pg
```

The run stops with `Database is uninitialized and superuser password is not specified`, and `docker ps -a -l` shows `Exited (1)`. `Cannot connect to the Docker daemon`? Start Docker Desktop (Linux: `sudo systemctl start docker`).

## 2. Start it with a password and connect

```bash
docker run -d --name pg --hostname ckthedevopsguy -e POSTGRES_PASSWORD=secret \
  postgres:19
docker logs --tail 3 pg
docker exec -it pg psql -U postgres
```

Wait for `database system is ready to accept connections`. `--hostname` is optional. Inside psql:

```sql
CREATE DATABASE shop;
\c shop
\q
```

Forgot the semicolon? The prompt turns into `postgres-#`: type `;` and Enter.

## 3. Keep the data: a named volume

Without `-v`, `docker rm -f pg` and a new container give `database "shop" does not exist`. On Postgres 18 and newer the volume goes on `/var/lib/postgresql` (the old `/var/lib/postgresql/data` path stops with an error):

```bash
docker rm -f pg
docker run -d --name pg --hostname ckthedevopsguy -e POSTGRES_PASSWORD=secret \
  -v pgdata:/var/lib/postgresql postgres:19
docker exec -it pg psql -U postgres
```

Create `shop` again, `\q`, remove the container, run the same command, and `\c shop` still works.

```bash
docker volume inspect pgdata
```

## 4. Connect from your own computer: -p 5432:5432

Install psql (the client only):

- **Mac** (shown in the video): `brew install libpq`, then run the PATH line it prints and open a new terminal (Apple chip `/opt/homebrew/opt/libpq/bin`, Intel `/usr/local/opt/libpq/bin`).
- **Windows**: the PostgreSQL installer from postgresql.org, Command Line Tools only (untick PostgreSQL Server), then add its `bin` folder (usually `C:\Program Files\PostgreSQL\<version>\bin`) to Path.
- **Linux**: `sudo apt install postgresql-client` (Ubuntu/Debian) or `sudo dnf install postgresql` (Fedora).

```bash
docker rm -f pg
docker run -d --name pg --hostname ckthedevopsguy -e POSTGRES_PASSWORD=secret \
  -v pgdata:/var/lib/postgresql -p 5432:5432 postgres:19
psql -h localhost -U postgres
```

Without `-p` you get `Connection refused`. On a shared network use `-p 127.0.0.1:5432:5432`. Port 5432 already in use? `-p 5433:5432`, then `psql -h localhost -p 5433 -U postgres`. A GUI app (pgAdmin, DBeaver) uses host localhost, port 5432, user postgres, password secret.

`POSTGRES_PASSWORD` is only used on the first start, while the volume is empty: changing it later gives `password authentication failed`, and the old password still works.

## 5. Stop, start, clean up

```bash
docker stop pg
docker start pg
docker rm -f pg
docker volume rm pgdata
```

`docker volume rm pgdata` deletes the data for good. Optional, to get disk space back: `docker volume prune`, `docker image rm postgres:19`, `docker system df`.
