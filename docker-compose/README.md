# Docker Compose: three services from one file, and three mistakes fixed live

🎬 Watch the video: https://youtu.be/E4Xm3QnEZVI

Part of **Docker, hands-on** (start with the first: [what a container really is](https://youtu.be/r0YqNTYSJcs)).
Three containers, started from one `compose.yaml`, all three `Up`, and the app answers
`dial tcp [::1]:6379: connect: connection refused`. We build up Docker Compose from a small app (web -> api -> redis):
`up -d`, `ps`, `logs`, `exec`, `down` and `down -v`, the project network and service-name DNS, published and
container ports, a named volume, `.env` and `environment:`, `docker compose config`, and `up --build`. Then three
mistakes, fixed live: `localhost` between services, a typo in a service name (`502 Bad Gateway`), and a host port that
is already taken (`port is already allocated`).

Recorded with **Docker Desktop on an Apple silicon Mac** (linux/arm64), Docker 29.9.3, Compose v5.7.1, `nginx:alpine`
(nginx 1.31.2), `redis:7.4-alpine` (Redis 7.4.12), `golang:1.27-alpine` (build stage) and `alpine:3.22`. IDs, IP
addresses, container ages, log timestamps and timings change from run to run.

## What you need
- Docker with the Compose plugin (Docker Desktop, or Docker Engine with `docker compose`) and BuildKit (the API's
  Dockerfile uses a cache mount).
- Internet access the first time: the images are `nginx:alpine`, `redis:7.4-alpine`, `golang:1.27-alpine` and
  `alpine:3.22`.
- `curl`, `diff`, and a shell (bash or zsh). Host ports 8090 and 8091 must be free, and nothing on your machine should
  listen on 8080 (the ports section calls `localhost:8080` and expects it to fail).

## The files
| File | What it is |
|---|---|
| [shop/compose.yaml](shop/compose.yaml) | the app: project name `ck-dk9-shop` (set by `name:`), three services. `web` (nginx, published on `${WEB_PORT}:80`, its config mounted read-only, `depends_on: [api]`), `api` (built from `./api`, `REDIS_HOST: redis` and `APP_ENV: ${APP_ENV}`, `depends_on: [redis]`), `redis` (`redis-server --appendonly yes`, named volume `redis-data` at `/data`) |
| [shop/.env](shop/.env) | `WEB_PORT=8090`, `APP_ENV=dev` |
| [shop/web/default.conf](shop/web/default.conf) | nginx: `/api/` is proxied to `http://api:8080`, `/` answers `web: ok`. The upstream is set in a variable with `resolver 127.0.0.11 valid=5s`, so nginx looks the name up per request (a recreated `api` gets a new IP address) |
| [shop/api/main.go](shop/api/main.go), [shop/api/go.mod](shop/api/go.mod) | the API, a small Go program (standard library only). Every request sends `INCR hits` to `$REDIS_HOST:6379` and answers `{"service":"api","version":"1","env":"<APP_ENV>","hits":N}`. On a Redis error: HTTP 500 and `{"error":"..."}`. Logs `listening on :8080, redis at <host>:6379` at start and `GET <path> hits=N` per request |
| [shop/api/Dockerfile](shop/api/Dockerfile) | a `golang:1.27-alpine` build stage, then `alpine:3.22` |
| [broken/1-localhost/compose.yaml](broken/1-localhost/compose.yaml) | mistake 1: `REDIS_HOST: localhost` |
| [broken/2-typo/web/default.conf](broken/2-typo/web/default.conf) | mistake 2: `set $api http://apii:8080;` |
| [fixed/1-localhost/compose.yaml](fixed/1-localhost/compose.yaml) | fix 1: `REDIS_HOST: redis` |
| [fixed/2-typo/web/default.conf](fixed/2-typo/web/default.conf) | fix 2: `set $api http://api:8080;` |
| [fixed/3-port/.env](fixed/3-port/.env) | fix 3: `WEB_PORT=8091` |
| [fixed/4-rebuild/api/main.go](fixed/4-rebuild/api/main.go) | the code change for `up --build`: `const version = "2"` |

Work from `shop/`, as in the video (the prompt there shows `shop`). Build the API's image first (off camera in the
video):
```bash
cd shop
docker compose build api
```
The fixes are applied with `cp`, which changes files in `shop/`: in a git clone,
`git checkout compose.yaml .env web/default.conf api/main.go` (run in `shop/`) puts them all back.

**Every section of the video starts from a fresh project, with the hit counter at zero** (off camera). To get the same
numbers, run this before each section that says so (it removes the volume, so the counter starts again):
```bash
docker compose down -v
docker compose up -d
```
Give it a few seconds before the first `curl`. Skip it and the `hits` numbers are just higher.

## The app: compose.yaml, up -d, ps
```bash
docker compose down -v
cat compose.yaml
cat .env
docker compose up -d
docker compose ps --format 'table {{.Service}}\t{{.Status}}\t{{.Ports}}'
curl -s localhost:8090/api/
curl -s localhost:8090/api/
```
(The `down -v` only makes sure nothing is running yet: not shown in the video.) `compose.yaml`: the project name, `ck-dk9-shop`, and three
services. Web: the nginx image, a port, its config file, and `depends_on: [api]`. The API is built from `./api`, with two
environment variables, and `depends_on: [redis]`. Redis: an image, a command, and a named volume. `${WEB_PORT}` and
`${APP_ENV}` come from `.env`: `WEB_PORT=8090`, `APP_ENV=dev`.

`up -d` (in the background):
```
[+] up 5/5
 ✔ Network ck-dk9-shop_default   Created
 ✔ Volume ck-dk9-shop_redis-data Created
 ✔ Container ck-dk9-shop-redis-1 Started
 ✔ Container ck-dk9-shop-api-1   Started
 ✔ Container ck-dk9-shop-web-1   Started
```
A network, a volume, and three containers: Redis, then the API, then web. Docker's docs: "Compose creates services in
dependency order." (Compose redraws its output in place; this is the final screen. The per-line times are left out.)

`ps`:
```
SERVICE   STATUS         PORTS
api       Up 3 seconds   8080/tcp
redis     Up 4 seconds   6379/tcp
web       Up 3 seconds   0.0.0.0:8090->80/tcp, [::]:8090->80/tcp
```
Only web has a port on the host: 8090. The two `curl`s go web -> API -> Redis and back:
`{"service":"api","version":"1","env":"dev","hits":1}`, then `"hits":2`. Each request adds one to the counter in Redis.

## One network, service names, and which ports are published
Start from a fresh project (above), then:
```bash
docker network ls -f name=ck-dk9-shop
docker network inspect ck-dk9-shop_default | grep '"Name"'
docker compose exec api ping -c 1 redis | head -2
```
One network: `ck-dk9-shop_default`. Docker's docs: "When you run docker compose up, Compose creates a network named
<project-name>_default". On it, the network itself and all three containers: `ck-dk9-shop-web-1`, `ck-dk9-shop-api-1`,
`ck-dk9-shop-redis-1`. From inside the API, `ping redis` resolves the name to an address on that network:
`PING redis (172.20.0.2): 56 data bytes` (your address will differ). The service name is the DNS name. Docker's docs: each
container is "reachable by other containers on that network, and discoverable by its service name."

Now the ports. The API listens on 8080. From the host:
```bash
curl -sS -m 3 localhost:8080
docker compose exec web wget -qO- http://api:8080/
```
`curl: (7) Failed to connect to localhost port 8080 after 2 ms: Couldn't connect to server`. 8080 isn't published: `ps`
showed the API with `8080/tcp` and no arrow, a container port, not a host port. From inside web, by service name, on the
container port: `{"service":"api","version":"1","env":"dev","hits":1}`. Docker's docs: "Networked service-to-service
communication uses the CONTAINER_PORT." and "The host port is only used when accessing the service from outside the
network."

## logs and exec, by service name
Start from a fresh project, then:
```bash
curl -s localhost:8090/api/
docker compose logs api
docker compose exec redis redis-cli get hits
```
`"hits":1`. The API's logs, each line starting with the service and its number:
```
api-1  | listening on :8080, redis at redis:6379
api-1  | GET /api/ hits=1
```
`redis-cli get hits` inside the Redis container: `"1"`. The counter lives in Redis. No container IDs needed.

## down vs down -v: named volumes survive down
Start from a fresh project, then:
```bash
curl -s localhost:8090/api/
docker compose down
docker volume ls -f name=ck-dk9-shop
```
`"hits":1`. `down`:
```
[+] down 4/4
 ✔ Container ck-dk9-shop-web-1   Removed
 ✔ Container ck-dk9-shop-api-1   Removed
 ✔ Container ck-dk9-shop-redis-1 Removed
 ✔ Network ck-dk9-shop_default   Removed
```
Web, then the API, then Redis: reverse order (Docker's docs: "Compose removes services in dependency order."). Then the
network. No volume in that list, and `docker volume ls` still shows `local     ck-dk9-shop_redis-data`. Docker's docs for
`down`: "By default, the only things removed are:" the containers for services, the networks defined in the `networks`
section, and the default network.
```bash
docker compose up -d
curl -s localhost:8090/api/
```
`up -d` shows `Network ck-dk9-shop_default   Created` and three containers `Started`, but no volume line: it already
exists. `"hits":2`: the new Redis container found the old data.
```bash
docker compose down -v
docker compose up -d
curl -s localhost:8090/api/
```
`down -v` adds `Volume ck-dk9-shop_redis-data Removed`, and the next `up -d` shows `Volume ck-dk9-shop_redis-data Created`
again. `"hits":1`: the data is gone. Docker's docs for `-v`: "Remove named volumes declared in the "volumes" section of
the Compose file and anonymous volumes attached to containers". `down -v` deletes your data: use it on purpose.

## .env and environment:, and docker compose config
Start from a fresh project, then:
```bash
docker compose config | grep -E 'APP_ENV|REDIS_HOST|published'
APP_ENV=prod docker compose config | grep APP_ENV
docker compose exec api env | grep -E 'APP_ENV|REDIS|WEB_PORT'
```
`docker compose config` prints the final model, with both variables filled in:
```
      APP_ENV: dev
      REDIS_HOST: redis
        published: "8090"
```
`APP_ENV: dev` comes from `.env`, `REDIS_HOST: redis` from the file itself, and the published port is `"8090"`. Docker's
docs: `.env` holds variables "made available for interpolation", and "The .env file should be placed at the root of the
project directory next to your compose.yaml file."

With `APP_ENV=prod` set in the shell for one command: `APP_ENV: prod`. The shell wins over `.env` (shell environment
variables come first in the docs' precedence list).

Inside the API container: `APP_ENV=dev` and `REDIS_HOST=redis`, the two variables listed under `environment:`. No
`WEB_PORT`: it was in `.env`, but only used to fill in the file. A `.env` value reaches a container only if you list it
under `environment:`.

## Changed the code? up --build
Start from a fresh project, then:
```bash
curl -s localhost:8090/api/
diff --color=always api/main.go ../fixed/4-rebuild/api/main.go
cp ../fixed/4-rebuild/api/main.go api/main.go
docker compose up -d
curl -s localhost:8090/api/
```
`"version":"1"`. The diff: `const version = "1"` becomes `const version = "2"`. `up -d` after the change:
```
[+] up 3/3
 ✔ Container ck-dk9-shop-web-1   Running
 ✔ Container ck-dk9-shop-api-1   Running
 ✔ Container ck-dk9-shop-redis-1 Running
```
Running, running, running, and the API still says `{"service":"api","version":"1","env":"dev","hits":2}`. The image
didn't change, so Compose kept the running containers. Now with `--build` (and `--quiet-build`, to keep the build log
short; if your Compose doesn't know `--quiet-build`, leave it out and you get the full build log):
```bash
docker compose up -d --build --quiet-build
curl -s localhost:8090/api/
```
```
[+] Building 0.0s (0/0)
[+] up 4/4
 ✔ Image ck-dk9-shop-api         Built
 ✔ Container ck-dk9-shop-web-1   Running
 ✔ Container ck-dk9-shop-redis-1 Running
 ✔ Container ck-dk9-shop-api-1   Started
```
Ignore the empty building line. The image is built, the API container is started again from the new image, Redis and web
kept running. `{"service":"api","version":"2","env":"dev","hits":3}`: version 2, and the hit counter kept counting,
because Redis never stopped. The build takes a few seconds (the Go build uses a cache mount).

Put the API back to version 1 before the mistakes (off camera in the video, every section starts from the original
files and image):
```bash
git checkout api/main.go
docker compose build api
```

## Mistake 1: localhost between services
Set up the broken state (off camera in the video):
```bash
cp ../broken/1-localhost/compose.yaml compose.yaml
docker compose down -v
docker compose up -d
```
The video opens on this state. Give it a few seconds, then:
```bash
curl -s localhost:8090/api/
docker compose ps --format 'table {{.Service}}\t{{.Status}}\t{{.Ports}}'
docker compose exec api env | grep REDIS
```
`{"error":"dial tcp [::1]:6379: connect: connection refused"}`, while `ps` shows all three services `Up`. `[::1]` is
localhost, in IPv6. The API container has `REDIS_HOST=localhost`. Inside the API container, localhost is the API container
itself. Redis isn't there: it's another container. The fix:
```bash
diff --color=always compose.yaml ../fixed/1-localhost/compose.yaml
cp ../fixed/1-localhost/compose.yaml compose.yaml
docker compose up -d
curl -s localhost:8090/api/
```
```
11c11
<       REDIS_HOST: localhost
---
>       REDIS_HOST: redis
```
`REDIS_HOST: localhost` becomes `redis`, the service name. `up -d`:
```
[+] up 3/3
 ✔ Container ck-dk9-shop-web-1   Running
 ✔ Container ck-dk9-shop-redis-1 Running
 ✔ Container ck-dk9-shop-api-1   Started
```
Web and Redis keep running, untouched; the API is started again, with the new setting (Compose prints `Started`, not
"Recreated"). `{"service":"api","version":"1","env":"dev","hits":1}`. Fixed. Between services, use the service name, not
localhost.

## Mistake 2: a typo in a service name
Set up the broken state (off camera in the video):
```bash
cp ../broken/2-typo/web/default.conf web/default.conf
docker compose down -v
docker compose up -d
```
Then:
```bash
curl -si localhost:8090/api/ | head -1
docker compose logs web | grep -o -m1 'error.*Host not found)'
```
`HTTP/1.1 502 Bad Gateway` (`-i` prints the response headers too; `head -1` keeps the first line). nginx, the proxy,
couldn't reach the service behind it. Web's logs: `error] 20#20: *2 apii could not be resolved (3: Host not found)`
(the numbers will differ). There's no service called `apii`. The fix:
```bash
diff --color=always web/default.conf ../fixed/2-typo/web/default.conf
cp ../fixed/2-typo/web/default.conf web/default.conf
docker compose exec web nginx -s reload
curl -s localhost:8090/api/
```
```
4c4
<     set $api http://apii:8080;
---
>     set $api http://api:8080;
```
The name must match the service name in `compose.yaml`, exactly. Reload nginx so it reads the new file:
`[notice] 30#30: signal process started` (after a timestamp). Then the API answers:
`{"service":"api","version":"1","env":"dev","hits":1}`. Fixed.

## Mistake 3: the port is already taken
Set up the broken state (off camera in the video): nothing of the project running, and an old container holding port 8090:
```bash
docker compose down -v
docker run -d --name ck-dk9-old -p 8090:80 nginx:alpine
```
Then:
```bash
docker compose up -d
docker compose ps -a --format 'table {{.Service}}\t{{.Status}}'
docker ps --filter publish=8090 --format '{{.Names}}  {{.Ports}}'
```
```
[+] up 5/5
 ✔ Network ck-dk9-shop_default   Created
 ✔ Volume ck-dk9-shop_redis-data Created
 ✔ Container ck-dk9-shop-redis-1 Started
 ✔ Container ck-dk9-shop-api-1   Started
 ✘ Container ck-dk9-shop-web-1   Error response from daemon: failed to set up ...
Error response from daemon: failed to set up container networking: driver failed programming external connectivity on
endpoint ck-dk9-shop-web-1 (...): Bind for 0.0.0.0:8090 failed: port is already allocated
```
Redis and the API started. Web: `Bind for 0.0.0.0:8090 failed: port is already allocated`. `ps -a`:
```
SERVICE   STATUS
api       Up 4 seconds
redis     Up 5 seconds
web       Created
```
Two up; web is only `Created`, it never started. Who has port 8090? `docker ps --filter publish=8090`:
`ck-dk9-old  0.0.0.0:8090->80/tcp, [::]:8090->80/tcp`, an old container, still running. Remove it, or pick another port.
The video moves ours:
```bash
diff --color=always .env ../fixed/3-port/.env
cp ../fixed/3-port/.env .env
docker compose up -d
curl -s localhost:8091/api/
```
```
1c1
< WEB_PORT=8090
---
> WEB_PORT=8091
```
One line in `.env`, and `compose.yaml` stays as it is. `up -d`:
```
[+] up 3/3
 ✔ Container ck-dk9-shop-redis-1 Running
 ✔ Container ck-dk9-shop-api-1   Running
 ✔ Container ck-dk9-shop-web-1   Started
```
Redis and the API were already running; only web is started. On 8091:
`{"service":"api","version":"1","env":"dev","hits":1}`. Fixed.

## Cheat sheet
| | |
|---|---|
| up | `docker compose up -d` (`--build` after code changes) |
| see | `docker compose ps` · `logs api` · `exec redis redis-cli` |
| down | `down` keeps named volumes · `down -v` deletes them |
| dns | services find each other by service name |
| ports | `ports: host:container` · between services: the container port |
| env | `.env` fills `${VARS}` · `environment:` goes into the container |
| check | `docker compose config`: the final model |
| mistake 1 | `localhost` is the container itself: use the service name |
| mistake 2 | `apii`: the name must match the service, exactly |
| mistake 3 | `port is already allocated`: free it, or change `.env` |

## Clean up
```bash
docker compose down -v --rmi local
docker rm -f ck-dk9-old
git checkout compose.yaml .env web/default.conf api/main.go
```
`down -v` removes the containers, the network and the volume; `--rmi local` also removes the API's image
(`ck-dk9-shop-api`) (not shown in the video). `nginx:alpine`, `redis:7.4-alpine`, `golang:1.27-alpine` and `alpine:3.22` stay; remove them
with `docker rmi` if nothing else uses them.

Need help with containers, CI/CD or cloud costs? **[ckthedevopsguy.com](https://ckthedevopsguy.com)**
Subscribe for more, shown live: **[youtube.com/@CKTheDevOpsGuy](https://www.youtube.com/@CKTheDevOpsGuy?sub_confirmation=1)**
