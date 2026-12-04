# Docker networking: container DNS, -p, and three mistakes, fixed live

🎬 Watch the video: https://youtu.be/RBUCgS82f7U

Part of **Docker, hands-on** (start with the first: [what a container really is](https://youtu.be/r0YqNTYSJcs)).
Two containers on one machine, and one can't reach the other by name: `wget: bad address 'ck-dk7-api'`. We look at how
containers find each other, what `-p` really publishes, `--network none`, a container on two networks, and three common
mistakes, each fixed live.

Recorded with **Docker Desktop on an Apple silicon Mac** (Docker 29.9.3, linux/arm64). IDs, container IPs, subnets and
the DNS port in `netstat` change on every run: compare messages and ports, not addresses. Where Docker Desktop and a
Linux host behave differently, it says so below.

## What you need
- Docker (Docker Desktop or a Linux host), and `curl`.
- Internet access the first time: the build pulls `nginx:alpine`, and the commands pull `busybox:1.37`.
- Host ports **8070** and **8071** free.
- The commands work the same in bash and zsh.

## The files
| File | What it is |
|---|---|
| [Dockerfile](Dockerfile) | `ck-dk7-orders:1.0`: `nginx:alpine` serving one file |
| [index.html](index.html) | the file it serves: `{"orders":[101,102,103]}` |
| [orders/default.conf](orders/default.conf) | mistake 1: nginx listens on `127.0.0.1:80` |
| [orders/client.sh](orders/client.sh) | mistake 2: a busybox container that calls `http://localhost/` |
| [orders/web.sh](orders/web.sh) | mistake 3: starts the web container with `-p 8070:8080` |
| [fixed/](fixed/) | the fixed copies of those three files |

`client.sh` and `web.sh` are one-line scripts, each a single `docker run` command, run with `sh` in the video. Read them
before you run them: `cat orders/client.sh orders/web.sh`.

The video starts each part from a prepared state. The **Set up** blocks below create that state; they weren't shown on
camera. Everything else is what the video ran, in order. Run it all from the `orders/` folder, like the video
(the `diff` and `cp` commands use `../fixed/`).

## Set up: build the image, two containers on the default bridge
```bash
docker build -t ck-dk7-orders:1.0 .
docker run -d --name ck-dk7-api ck-dk7-orders:1.0
docker run -d --name ck-dk7-shell busybox:1.37 sleep 3600
cd orders
```

## The default bridge
```bash
docker exec ck-dk7-shell wget -qO- ck-dk7-api
docker network ls -f type=builtin
IP=$(docker inspect -f '{{.NetworkSettings.Networks.bridge.IPAddress}}' ck-dk7-api)
echo $IP
docker exec ck-dk7-shell wget -qO- $IP
docker exec ck-dk7-shell grep nameserver /etc/resolv.conf
```
By name: `wget: bad address 'ck-dk7-api'`. `docker network ls` shows `bridge`, `host` and `none`; a container started
without `--network` lands on `bridge`, the default bridge. By IP (`172.17.0.14` in the video), the same call returns
`{"orders":[101,102,103]}`: the network works, only the name fails. Docker's docs: on the default bridge, containers
"cannot refer to each other by name". The nameserver is a copy of the host's: on Docker Desktop that's
`192.168.65.7`, the DNS server of its Linux VM. On a Linux host you'll see your host's upstream DNS servers instead. Either
way, it doesn't know your container names.

## User-defined bridge: your own network
Set up:
```bash
docker rm -f ck-dk7-api ck-dk7-shell
```
Then:
```bash
docker network create ck-dk7-front
docker run -d --name ck-dk7-api --network ck-dk7-front ck-dk7-orders:1.0
docker run -d --name ck-dk7-shell --network ck-dk7-front busybox:1.37 sleep 3600
docker exec ck-dk7-shell wget -qO- ck-dk7-api
docker exec ck-dk7-shell grep nameserver /etc/resolv.conf
docker exec ck-dk7-shell ping -c 1 ck-dk7-api | head -2
docker network inspect ck-dk7-front | grep -E 'Name|IPv4A'
```
Without `--driver`, `docker network create` makes a bridge network. By name, it answers. The nameserver is now
`127.0.0.11`, Docker's embedded DNS server, which resolves the names of the containers on that network. `ping` and
`docker network inspect` show the same addresses (`172.21.0.x` in the video; the subnet varies).

## Publishing ports: -p host:container
```bash
docker run -d --name ck-dk7-web --network ck-dk7-front -p 8070:80 ck-dk7-orders:1.0
docker run -d --name ck-dk7-local -p 127.0.0.1:8071:80 ck-dk7-orders:1.0
docker ps -f name=ck-dk7 --format "table {{.Names}}\t{{.Ports}}"
curl localhost:8070
curl localhost:8071
lsof -nP -iTCP:8070-8071 -sTCP:LISTEN | awk '{print $1, $9}'
IP=$(ipconfig getifaddr en1)
curl -s -m 3 -o /dev/null -w '%{http_code}\n' $IP:8070
curl -s -m 3 -o /dev/null -w '%{http_code}\n' $IP:8071
```
- `docker ps`: `ck-dk7-web` shows `0.0.0.0:8070->80/tcp, [::]:8070->80/tcp`, every IPv4 and IPv6 address.
  `ck-dk7-local` shows `127.0.0.1:8071->80/tcp` only. `ck-dk7-api` shows `80/tcp` with no arrow: exposed by the image,
  not published. The shell shows nothing.
- From your own machine, both `curl localhost` calls answer.
- `lsof` (macOS): on Docker Desktop the listener is its backend, printed as `com.docke`, on `*:8070` and on
  `127.0.0.1:8071`. On a Linux host you'll usually find `docker-proxy` instead, and need `sudo` to see it.
- `ipconfig getifaddr en1` is this Mac's Wi-Fi address; on yours it may be `en0`. On Linux use your LAN address, for
  example the first one from `hostname -I`. From that address: `200` on 8070, `000` (no connection) on 8071.

Docker's docs: without an address, Docker publishes to all host addresses; with `127.0.0.1`, "only the Docker host
can access the published container port". And: "Publishing container ports is insecure by default."

## Container to container: use the container port
Set up:
```bash
docker rm -f ck-dk7-web ck-dk7-local
```
Then:
```bash
docker run -d --name ck-dk7-web --network ck-dk7-front -p 8070:80 ck-dk7-orders:1.0
docker exec ck-dk7-shell wget -qO- ck-dk7-web:8070
docker exec ck-dk7-shell wget -qO- ck-dk7-web:80
docker exec ck-dk7-shell wget -qO- ck-dk7-api
docker exec ck-dk7-web hostname -i
curl -sS -m 3 $(docker exec ck-dk7-web hostname -i)
```
`ck-dk7-web:8070` gives `wget: can't connect to remote host (...): Connection refused`: 8070 is the host port, and
inside the container nothing listens on it. `:80`, the container port, answers, and so does `ck-dk7-api`, which
publishes nothing. Docker's docs: containers on the same user-defined bridge "effectively expose all ports to each other".

The last `curl` goes from your machine to the container's own IP. On **Docker Desktop** it gives
`curl: (28) Connection timed out after 3001 milliseconds`: the container networks live inside its Linux VM, and the
docs say the bridge network is not reachable from the host. Use a published port. On a Linux host, the host itself can
usually reach container IPs, so this call answers there.

## --network none
```bash
docker run --rm --network none busybox:1.37 ip -o addr | awk '{print $2, $4}'
docker run --rm --network none busybox:1.37 wget -qO- ck-dk7-api
docker run --rm --network none busybox:1.37 ping -c 1 -W 2 1.1.1.1
```
Only `lo`, the loopback (the video's engine showed `lo 127.0.0.1/8` and `lo ::1/128`). The name gives
`wget: bad address 'ck-dk7-api'`, and `ping` gives `ping: sendto: Network is unreachable`.

## Two networks: one container, two networks
```bash
docker network create ck-dk7-back
docker run -d --name ck-dk7-db --network ck-dk7-back busybox:1.37 sleep 3600
docker exec ck-dk7-shell ping -c 1 -W 2 ck-dk7-db
docker network connect ck-dk7-back ck-dk7-api
docker exec ck-dk7-api ip -4 -o addr | awk '{print $2, $4}'
docker exec ck-dk7-api ping -c 1 ck-dk7-db | head -2
docker exec ck-dk7-api ping -c 1 ck-dk7-shell | head -2
docker exec ck-dk7-shell ping -c 1 -W 2 ck-dk7-db
docker network inspect ck-dk7-back | grep -E 'Name|IPv4A'
```
The shell, on the front network, gets `ping: bad address 'ck-dk7-db'`. After `docker network connect`, the API has
`eth0` (front) and `eth1` (back) and reaches both the database and the shell. The shell still can't see the database:
that's how you keep a database away from the front end. To put a container on two networks at start, repeat
`--network`.

## Mistake 1: the app listens on 127.0.0.1
Set up: a web container with the broken `default.conf` mounted as nginx's config.
```bash
docker rm -f ck-dk7-web
docker run -d --name ck-dk7-web --network ck-dk7-front -p 8070:80 \
  -v "$PWD/default.conf":/etc/nginx/conf.d/default.conf:ro ck-dk7-orders:1.0
```
Then:
```bash
curl localhost:8070
docker port ck-dk7-web
docker exec ck-dk7-web netstat -tln
diff --color=always default.conf ../fixed/default.conf
docker inspect -f '{{range .Mounts}}{{.Type}} {{.Destination}}{{end}}' ck-dk7-web
cp ../fixed/default.conf default.conf
docker restart ck-dk7-web
curl localhost:8070
```
On Docker Desktop, curl says `curl: (56) Recv failure: Connection reset by peer` (on Linux you may see
`Empty reply from server` or `Connection refused` instead). The port is published right (`80/tcp -> 0.0.0.0:8070`),
but `netstat` shows nginx on `127.0.0.1:80`, the container's own loopback. Docker forwards the port to the
container's network interface, so nginx never sees it. (The other `netstat` line, `127.0.0.11:<port>`, is Docker's
DNS.) `listen 127.0.0.1:80;` becomes `listen 80;`, restart, and it answers.

## Mistake 2: localhost is the container itself
Set up: none (`ck-dk7-api` is still on `ck-dk7-front`).
```bash
cat client.sh
sh client.sh
diff --color=always client.sh ../fixed/client.sh
cp ../fixed/client.sh client.sh
sh client.sh
```
`wget: can't connect to remote host (127.0.0.1): Connection refused`. Inside a container, `localhost` is that container
itself, and nothing listens in the client. The fix calls `http://ck-dk7-api/`: the container's name, on the same network.

## Mistake 3: publishing the wrong port
Set up: the web container, started by the broken `web.sh` (`-p 8070:8080`).
```bash
docker rm -f ck-dk7-web
sh web.sh
```
Then:
```bash
curl localhost:8070
docker ps -f name=ck-dk7-web --format '{{.Ports}}'
docker exec ck-dk7-web netstat -tln
diff --color=always web.sh ../fixed/web.sh
cp ../fixed/web.sh web.sh
docker rm -f ck-dk7-web
sh web.sh
curl localhost:8070
```
The same `Connection reset by peer` as mistake 1 on Docker Desktop (Linux may differ, as above), a different cause.
`docker ps` shows `0.0.0.0:8070->8080/tcp`, but `netstat` shows nginx on port 80 (`0.0.0.0:80` and `:::80`) and
nothing on 8080. In `-p host:container`, the right side is the port the app really listens on: `-p 8070:80`.

## Cheat sheet
| | |
|---|---|
| default bridge | reach containers by IP, not by name |
| `docker network create` | your own network: names via `127.0.0.11` |
| `-p 8070:80` | host:container |
| `-p 8070:80` (no address) | every host address, your LAN included |
| `-p 127.0.0.1:8071:80` | this machine only |
| container to container | the name + the container port |
| `--network none` | only the loopback |
| `docker network connect` | add a running container to a second network |
| `docker network inspect` | who's on a network |
| `127.0.0.1` in the app | listen on all interfaces instead |
| `localhost` in a container | that container itself: use the name |
| Docker Desktop | container IPs aren't reachable from the Mac: use a published port |

## Clean up
```bash
docker rm -f ck-dk7-api ck-dk7-shell ck-dk7-web ck-dk7-local ck-dk7-db
docker network rm ck-dk7-front ck-dk7-back
docker rmi ck-dk7-orders:1.0
```
The `cp` commands overwrote the broken files in `orders/` with the fixed ones. To start again, restore them from
git: `git checkout -- orders/`. `nginx:alpine` and `busybox:1.37` stay; remove them with `docker rmi` if nothing else
uses them.

Need help with containers, CI/CD or cloud costs? **[ckthedevopsguy.com](https://ckthedevopsguy.com)**
Subscribe for more, shown live: **[youtube.com/@CKTheDevOpsGuy](https://www.youtube.com/@CKTheDevOpsGuy?sub_confirmation=1)**
