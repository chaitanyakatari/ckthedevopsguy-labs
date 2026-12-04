# Healthchecks, depends_on and restart policies: started is not ready

🎬 Watch the video: https://youtu.be/ZdxwRkxv4HQ

Part of **Docker, hands-on** (start with the first: [what a container really is](https://youtu.be/r0YqNTYSJcs)).
An API and its Postgres database, started together with `docker compose up -d`. The database is up, and the API has
already exited with code 1: `connect: connection refused`. `depends_on` started the database first, but it wasn't ready
yet. We fix the start order with a healthcheck and `condition: service_healthy`, read the health log with
`docker inspect`, watch an unhealthy container that plain Docker (not Swarm) does not restart, and compare the restart policies `no`,
`on-failure:3`, `always` and `unless-stopped`.

Recorded with **Docker Desktop on an Apple silicon Mac** (linux/arm64), Docker 29.9.3, Compose v5.7.1,
`postgres:17-alpine` (server 17.12), `alpine:3.22`. Container ages, IP addresses, start times and the restart counts
of `always` and `unless-stopped` change from run to run: compare the states, not exact numbers.

## What you need
- Docker Engine 25.0 or later with Compose 2.20.2 or later (Docker Desktop, or Docker Engine with the compose plugin; `sick.yaml` uses `start_interval`) and BuildKit (the API's
  Dockerfile uses a cache mount).
- Internet access: the build pulls `golang:1.27-alpine` and `alpine:3.22`, and the database is `postgres:17-alpine`.
- A shell with `diff` (bash or zsh). Nothing is published on a host port.

## The files
| File | What it is |
|---|---|
| [orders/api/main.go](orders/api/main.go) | the API, a small Go program (standard library only). At start it connects to `DB_ADDR` (`db:5432`) and runs `show server_version`. If that fails it logs `api: failed: ...` and `api: exiting, code 1` and exits 1; if it works it logs `api: connected, postgres 17.12` and waits. `api -check` runs the same query: exit 0 (`db ok`) or 1 (`db not reachable: ...`) |
| [orders/api/Dockerfile](orders/api/Dockerfile) | a Go build stage, then `alpine:3.22` with `HEALTHCHECK --interval=2s --timeout=2s --retries=2 CMD ["api", "-check"]` |
| [orders/compose.yaml](orders/compose.yaml) | the mistake: project `ck-dk9-health`, the API with plain `depends_on: [db]`, and `db` (Postgres, trust auth **for this lab only**, data on a tmpfs, so every start is a fresh database) |
| [fixed/compose.yaml](fixed/compose.yaml) | the fix: a healthcheck for `db` (`pg_isready -h 127.0.0.1`, every 2s, 30 retries) and `depends_on: db: condition: service_healthy` |
| [orders/sick.yaml](orders/sick.yaml) | project `ck-dk9-sick`: alpine sleeping, `restart: always`, and a healthcheck that always fails (`CMD false`, every 2s, a 20s start period also checked every 2s) |

Work from `orders/`, as in the video. Build the API's image first (off camera in the video):
```bash
cd orders
docker compose build
```
The fix is applied with `cp`, which changes `orders/compose.yaml`: in a git clone, `git checkout compose.yaml` (run in
`orders/`) puts it back.

## The mistake: depends_on: [db]
```bash
cat compose.yaml
docker compose up -d
```
Give it a few seconds (the API needs a moment to fail), then:
```bash
docker compose ps -a --format 'table {{.Service}}\t{{.Status}}'
docker compose logs api
docker compose logs db | grep -E 'ready to|init process' | sed 's/.*UTC //;s/.*| //'
```
`up -d` starts `db`, then `api`, in that order. `ps`: `api   Exited (1)`, `db   Up`. The API's logs:
`api: failed: dial tcp 172.23.0.2:5432: connect: connection refused` (your IP will differ), then `api: exiting, code 1`.
The database container had started, but nothing listened on port 5432 yet.

The database's logs: `database system is ready to accept connections`, then
`PostgreSQL init process complete; ready for start up.`, then ready again as `[1]`. On a first start the Postgres image
runs a temporary server to set things up, then starts the real one. Only then is it ready. Docker's docs: "On startup,
Compose does not wait until a container is "ready", only until it's running." Plain `depends_on` is about order, not
readiness.

The API lost this race in every run of the video's lab, because the database spends a few seconds setting itself up
first. On a much faster machine it could, in principle, win it: then `ps` shows the API up instead.

## The fix: healthcheck + service_healthy
```bash
cat api/Dockerfile
diff --color=always compose.yaml ../fixed/compose.yaml
cp ../fixed/compose.yaml compose.yaml
docker compose up -d
```
A few seconds later (the API's own check runs every two seconds):
```bash
docker compose ps -a --format 'table {{.Service}}\t{{.Status}}'
docker compose logs api
```
The API's image has a `HEALTHCHECK`: every two seconds, a two-second timeout, two retries, running `api -check`. Exit 0
means healthy, 1 means unhealthy.

The diff: `depends_on: db: condition: service_healthy`, and a healthcheck for `db` in compose: `pg_isready` on
`127.0.0.1`, over TCP, the way the API connects, every two seconds. After 30 failures in a row it would count as
unhealthy. `up -d`: `Container ck-dk9-health-db-1  Healthy`, and only then `Container ck-dk9-health-api-1  Started`.
Compose waited for the check to pass. `ps`: both `(healthy)`. The API's logs: the first three lines are from the failed
run (it's the same container, started again), then `api: connected, postgres 17.12`. Fixed.

## The health log
Wait about ten seconds after the fix, so the database's health log fills up with passing checks (in the video it was
up for longer). Then:
```bash
H='{{range .State.Health.Log}}{{.ExitCode}} {{.Output}}{{end}}'
docker inspect -f "$H" ck-dk9-health-db-1
docker compose stop db
```
`H` is a template for `docker inspect`: for each entry in the health log, its exit code and its output. The database's:
`0 127.0.0.1:5432 - accepting connections`, five entries in the video. Then the database is stopped, not the API.
Wait about ten seconds:
```bash
docker compose ps -a --format 'table {{.Service}}\t{{.Status}}'
docker inspect -f "$H" ck-dk9-health-api-1
docker compose start db
```
`db   Exited (0)`, and the API is still `Up`, but `(unhealthy)`. Its health log:
`1 db not reachable: dial tcp: lookup db on 127.0.0.11:53: no such host` (Docker keeps the last five results, so an
older `0 db ok` can still be at the top). A stopped container isn't on the network, so
its name is gone. Two failures in a row made it unhealthy. Then the database is started again. Give it about fifteen
seconds:
```bash
docker compose ps -a --format 'table {{.Service}}\t{{.Status}}'
```
Both `(healthy)` again. Docker's docs: "Whenever a health check passes, it becomes healthy (whatever state it was
previously in)."

## Unhealthy, not restarted
```bash
cat sick.yaml
docker compose -f sick.yaml up -d
docker compose -f sick.yaml ps --format 'table {{.Service}}\t{{.Status}}'
```
Its own project name, alpine sleeping, `restart: always`, and a check that always fails: the command `false`, every two
seconds, with a 20-second start period, also checked every two seconds. First: `(health: starting)`. During the start
period, failed checks don't count. Wait about thirty seconds:
```bash
docker compose -f sick.yaml ps --format 'table {{.Service}}\t{{.Status}}'
docker inspect -f '{{.State.Health.Status}} {{.RestartCount}}' ck-dk9-sick
```
`(unhealthy)`, still `Up`. `unhealthy 0`: zero restarts. Another thirty seconds:
```bash
docker inspect -f '{{.State.Health.FailingStreak}} {{.RestartCount}}' ck-dk9-sick
```
The failing streak on the left keeps growing (`54` in the video), and still `0` restarts. Restart policies act when a
container exits. An unhealthy container is still running, so plain Docker leaves it alone. Health is a signal: for
`depends_on`, for you, for your tools. Not a restart button.

## Restart policies
Five containers that exit right away. `false` exits with code 1, `true` with 0.
```bash
docker run -d --name ck-dk9-r-no --restart no alpine:3.22 false
docker run -d --name ck-dk9-r-fail --restart on-failure:3 alpine:3.22 false
docker run -d --name ck-dk9-r-ok --restart on-failure alpine:3.22 true
docker run -d --name ck-dk9-r-always --restart always alpine:3.22 false
docker run -d --name ck-dk9-r-unless --restart unless-stopped alpine:3.22 false
```
A few seconds later:
```bash
docker ps -a -f name=ck-dk9-r- --format 'table {{.Names}}\t{{.Status}}'
docker inspect -f '{{.Name}} {{.RestartCount}}' $(docker ps -aq -f name=ck-dk9-r-)
```
`no` is the default. `on-failure:3`: at most three restarts. `ps`: `always` and `unless-stopped` are `Restarting (1)`,
the other three `Exited`. If `ck-dk9-r-fail` still says `Restarting`, it's in its last retry: a few seconds later it's
`Exited (1)`. Restart counts: `on-failure:3` stopped at `3`; `on-failure` with exit 0 stayed at `0`, a
clean exit isn't a failure; `no` stayed at `0`. `always` and `unless-stopped` had restarted several times already
(`10` and `9` in the video). Twenty seconds later:
```bash
docker inspect -f '{{.Name}} {{.RestartCount}}' $(docker ps -aq -f name=ck-dk9-r-)
```
Barely moving. Docker's docs: before each restart, "double the previous delay, starting at 100 milliseconds". Now stop
the two that keep restarting:
```bash
docker stop ck-dk9-r-always ck-dk9-r-unless
```
Ten seconds later:
```bash
docker ps -a -f name=ck-dk9-r- --format 'table {{.Names}}\t{{.Status}}'
```
All five `Exited`. A manual stop wins over `always` and over `unless-stopped`. Docker's docs: "If you manually stop a
container, the restart policy is ignored until the Docker daemon restarts or the container is manually restarted."

The difference between the two, from the docs (not shown in the video: restarting the Docker engine would stop
everything else running on it): a manually stopped `always` container "is restarted only when Docker daemon restarts
or the container itself is manually restarted"; `unless-stopped` is "similar to `always`, except that when the
container is stopped (manually or otherwise), it isn't restarted", even after the daemon restarts.

## Cheat sheet
| | |
|---|---|
| `depends_on: [db]` | started, not ready |
| `condition: service_healthy` | waits for the dependency's healthcheck to pass |
| `HEALTHCHECK CMD ...` / `healthcheck:` | exit 0 healthy, 1 unhealthy |
| states | `health: starting`, `healthy`, `unhealthy` |
| `docker inspect` `.State.Health.Log` | the last results of the check, with exit codes and output |
| `--restart` | `no` (default), `on-failure[:N]` on non-zero exits, `always` and `unless-stopped` whenever the container exits on its own |
| unhealthy alone | no restart (plain Docker, shown) |

## Clean up
```bash
docker rm -f ck-dk9-r-no ck-dk9-r-fail ck-dk9-r-ok ck-dk9-r-always ck-dk9-r-unless
docker compose -f sick.yaml down
docker compose down --rmi local
git checkout compose.yaml
```
`docker compose down --rmi local` also removes the API's image (`ck-dk9-health-api`). `postgres:17-alpine`,
`golang:1.27-alpine` and `alpine:3.22` stay; remove them with `docker rmi` if nothing else uses them.

Need help with containers, CI/CD or cloud costs? **[ckthedevopsguy.com](https://ckthedevopsguy.com)**
Subscribe for more, shown live: **[youtube.com/@CKTheDevOpsGuy](https://www.youtube.com/@CKTheDevOpsGuy?sub_confirmation=1)**
