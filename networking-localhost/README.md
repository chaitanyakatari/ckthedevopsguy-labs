# localhost vs 127.0.0.1 vs 0.0.0.0: every command from the video, with the real outputs

For the video [localhost vs 127.0.0.1 vs 0.0.0.0: why your app works locally but not in Docker](https://youtu.be/EK-KNtR7OcY) (Networking for DevOps). Before this one: [Port already in use? What a port really is](https://youtu.be/_UEfls9Ifz8), folder [`../networking-port/`](../networking-port/).

A small web app runs in a container. From inside the container it answers `200 OK`. The port is published, yet `curl` from the laptop says `Connection reset by peer`. The cause is one address: the app listens on `127.0.0.1`, and inside a container that is the container's own loopback. The video starts the app on `127.0.0.1`, shows it working inside and failing from the laptop, reads `netstat` to see who listens where, proves every container has its own localhost, then starts the same app on `0.0.0.0` and gets `200 OK`. Then `/etc/hosts`, and why `localhost` can mean `::1`.

Recorded on a Mac with Docker Desktop (Docker 29), the `python:3.13-alpine` image (Python 3.13.18) and `alpine`. The outputs below come from running these same lines in throwaway containers on Docker 29. Your container IDs, addresses and dates will differ. The Windows lines were not run in the video.

No files to download: everything runs in two throwaway containers.

## Get set up

- **Docker**: Docker Desktop on a Mac or Windows, Docker Engine on Linux.
- Open Docker Desktop first and wait till it says it's running. Otherwise every command says `Cannot connect to the Docker daemon`.
- Linux says `permission denied`? Put `sudo` in front. For `WIP=$(...)`, put `sudo` inside the brackets.
- **One terminal**: Terminal on a Mac or Linux, PowerShell on Windows. The `docker` commands are the same in all three.
- On Windows, type `curl.exe`, not `curl`. In the PowerShell built into Windows, plain `curl` is a different command (`Invoke-WebRequest`).
- The containers are called `web` and `cli`. Already have containers with those names? Use other names and type those everywhere.
- The laptop port is `8099`. Busy on your machine? Pick any free port and type it everywhere.
- You don't need Python on your laptop: it comes inside the image.

## What localhost means

| Name | What it is |
|---|---|
| `localhost` | a name for this computer itself |
| `127.0.0.1` | the IPv4 loopback address. Data sent there never leaves the computer |
| `::1` | the same loopback in IPv6 |
| `0.0.0.0` | for an app that listens: every IPv4 address this computer has. Not an address to visit |

To the network, every container is its own small computer, so every container has its own localhost.

## Start the app on 127.0.0.1 (the mistake)

```bash
docker run -d --name web -p 8099:8000 python:3.13-alpine python3 -m http.server 8000 --bind 127.0.0.1
```

```
382feae72f97cdf24f3c9cbc20c4583a79ffa905dac7846662c8a7134c4b1b65
```

- `-p 8099:8000`: the laptop's port 8099 goes to port 8000 in the container.
- `python3 -m http.server 8000`: Python's built-in web server, on port 8000.
- `--bind 127.0.0.1`: which address the app listens on. Many dev servers (Flask, uvicorn, Vite) listen on `127.0.0.1` by default. Python's server listens everywhere unless told otherwise, so here it is forced to `127.0.0.1` to copy them.
- The first time, a few download lines come before the ID: Docker downloads the Python image once. Wait for the prompt before the next command.

## It works inside the container

```bash
docker exec web wget -S --spider 127.0.0.1:8000
```

```
Connecting to 127.0.0.1:8000 (127.0.0.1:8000)
  HTTP/1.0 200 OK
  Server: SimpleHTTP/0.6 Python/3.13.18
  Date: Wed, 16 Dec 2026 11:04:52 GMT
  Content-type: text/html; charset=utf-8
  Content-Length: 805
  
remote file exists
```

`wget` fetches a web page. `--spider` only checks that it's there, `-S` prints the reply's headers. Inside the container, the app answers on its own localhost.

## It fails from the laptop

```bash
curl -sSI localhost:8099          # Windows: curl.exe -sSI localhost:8099
```

On the Mac:

```
curl: (56) Recv failure: Connection reset by peer
```

- `-s` quiet, `-S` but still show errors, `-I` headers only. Plain `curl -I` adds a progress meter, which is why the video uses `-sSI`.
- *Peer* means the other side. The laptop reached Docker, but nobody in the container took the call.
- On Linux with Docker Engine the error can read `Connection refused` or `Empty reply from server` instead. Same cause, same fix.

## Why: who listens where

```bash
docker exec web netstat -tln
```

```
Active Internet connections (only servers)
Proto Recv-Q Send-Q Local Address           Foreign Address         State       
tcp        0      0 127.0.0.1:8000          0.0.0.0:*               LISTEN      
```

- `-t` TCP, `-l` listening, `-n` numbers, not names.
- Read **Local Address**: `127.0.0.1:8000`. The app only listens on the container's own loopback.
- Ignore **Foreign Address** (`0.0.0.0:*`): that's who may call, not where the app listens.

The container's normal address, on Docker's network:

```bash
docker exec web hostname -i
```

```
172.17.0.6
```

Yours probably ends in another number: fine.

## The picture

1. On the laptop, `curl` asks for `localhost:8099`. That's the laptop's own localhost: Docker listens there for you.
2. Docker forwards it into the container. Docker is outside the container, and nothing outside can reach a loopback, so the request arrives at the container's `172.17` address, port 8000.
3. The app only listens on `127.0.0.1`, so on the `172.17` address the container refuses.
4. Docker had already picked up the laptop's call, so it hangs up on `curl`: `Connection reset by peer`.

From inside, `127.0.0.1` calls `127.0.0.1`. That's why it worked there.

## Each container has its own localhost

```bash
docker run -d --name cli alpine sleep infinity
docker exec cli wget -q --spider 127.0.0.1:8000
```

```
bbad0aa4bded7fd54f67cca6da060a0d56d765abfc35845b0ab63c397aaf31a7
wget: can't connect to remote host (127.0.0.1): Connection refused
```

Inside `cli`, `127.0.0.1` is `cli` itself, and nothing listens there. With Docker's normal networks, localhost is never another container. (Containers in one Kubernetes Pod, or with `--network container:...` or `--network host`, do share one: that's for later.)

## The fix: listen on 0.0.0.0

Remove `web`, then the same line with one change at the very end:

```bash
docker rm -f web
docker run -d --name web -p 8099:8000 python:3.13-alpine python3 -m http.server 8000 --bind 0.0.0.0
```

```
web
7cce88c2442cdb85a882bb0df2617739452cd9fcef4800d63f8560f460c6933e
```

The same curl from the laptop:

```bash
curl -sSI localhost:8099          # Windows: curl.exe -sSI localhost:8099
```

```
HTTP/1.0 200 OK
Server: SimpleHTTP/0.6 Python/3.13.18
Date: Wed, 16 Dec 2026 11:04:55 GMT
Content-type: text/html; charset=utf-8
Content-Length: 805

```

## What 0.0.0.0 means

```bash
docker exec web netstat -tln
```

```
Active Internet connections (only servers)
Proto Recv-Q Send-Q Local Address           Foreign Address         State       
tcp        0      0 0.0.0.0:8000            0.0.0.0:*               LISTEN      
```

For an app that listens, `0.0.0.0` means every IPv4 address it has: the loopback and the `172.17` address. So `cli` can reach `web` by its address now:

```bash
WIP=$(docker exec web hostname -i)
docker exec cli wget -q --spider $WIP:8000 && echo works
```

```
works
```

- `$( ... )` runs the command and keeps what it prints. No spaces around the `=`.
- Windows PowerShell: `$WIP = docker exec web hostname -i`, then `docker exec cli wget -q --spider "${WIP}:8000"`. Without the curly brackets PowerShell reads `$WIP:8000` as something else. And `&&` doesn't work in the PowerShell built into Windows: no error means it worked.
- Linux with `sudo`: `WIP=$(sudo docker exec web hostname -i)`.

One container reaches another by its address, never by localhost.

## 0.0.0.0 in your own app

| Tool | Listen everywhere inside Docker |
|---|---|
| Python `http.server` | `--bind 0.0.0.0` (its default is already all IPv4 addresses) |
| Flask | `flask run --host 0.0.0.0` (or `app.run(host="0.0.0.0")`) |
| uvicorn (FastAPI) | `uvicorn main:app --host 0.0.0.0` |
| Vite | `vite --host` (through npm: `npm run dev -- --host`) |

- `0.0.0.0` is an address to listen on, not one to visit. In your browser, use `localhost`.
- On a real server, `0.0.0.0` opens the app to the whole network. In a container, `-p` decides what's published; on a server, that's your firewall's job.

## localhost has two addresses

```bash
docker exec web cat /etc/hosts
```

```
127.0.0.1	localhost
::1	localhost ip6-localhost ip6-loopback
fe00::	ip6-localnet
ff00::	ip6-mcastprefix
ff02::1	ip6-allnodes
ff02::2	ip6-allrouters
172.17.0.6	7cce88c2442c
```

`localhost` appears twice: `127.0.0.1` and `::1`. Ask for the name instead of the number:

```bash
docker exec web wget -S --spider localhost:8000
```

```
Connecting to localhost:8000 ([::1]:8000)
wget: can't connect to remote host: Connection refused
```

This small `wget` (BusyBox) picked `::1` and never tries the other address. The Python server only listens on IPv4, and `::1` is not one of the IPv4 addresses `0.0.0.0` covers. `curl` and browsers do try both. So when `localhost` fails but `127.0.0.1` works, this is usually why: in containers, test with `127.0.0.1`.

## Beginner mistakes

| You see | Why | Fix |
|---|---|---|
| `Connection reset by peer` from the laptop (or `refused` / `Empty reply` on Linux) | the app inside listens on `127.0.0.1` | start it on `0.0.0.0` (Flask, uvicorn: `--host 0.0.0.0`; Vite: `--host`) |
| it works inside the container, so "the app is fine" | inside, `127.0.0.1` calls `127.0.0.1` | test from outside too, and read `netstat -tln` |
| reading the **Foreign Address** column in `netstat` | that's who may call | read **Local Address** |
| `127.0.0.1` from one container to another: `Connection refused` | every container has its own localhost | use the other container's address |
| `localhost` refused, `127.0.0.1` works | `localhost` went to `::1`, the app is IPv4 only | test with `127.0.0.1` |
| typing `0.0.0.0` in the browser | it's for listening, not visiting | use `localhost:8099` |
| `port is already allocated` | 8099 is busy | `docker rm web`, then pick a free port and type it everywhere |
| `Cannot connect to the Docker daemon` | Docker Desktop isn't running | open it and wait till it says it's running |
| `permission denied` (Linux) | your user can't talk to Docker | `sudo` in front, inside the brackets for `WIP=$(...)` |
| plain `curl` in Windows PowerShell doesn't act like curl | there it's another command (`Invoke-WebRequest`) | type `curl.exe` |

## On a Mac, Windows and Linux

| | Mac | Windows (PowerShell) | Linux |
|---|---|---|---|
| `docker run`, `exec`, `rm` | as shown | the same | the same (`sudo` if needed) |
| curl from the laptop | `curl -sSI localhost:8099` | `curl.exe -sSI localhost:8099` | as on the Mac |
| error with the app on `127.0.0.1` | `Connection reset by peer` | not tested | Docker Engine: `Connection refused` or `Empty reply`; Docker Desktop: like the Mac |
| keep the address | `WIP=$(docker exec web hostname -i)` | `$WIP = docker exec web hostname -i` | as on the Mac (`sudo` inside the brackets) |
| use it before a colon | `$WIP:8000` | `"${WIP}:8000"` | `$WIP:8000` |
| `&& echo works` | yes | not in the built-in PowerShell: no error = it worked | yes |
| works once the app is on `0.0.0.0` | yes | yes | yes |

Your laptop has its own `127.0.0.1` too. The container's loopback and the laptop's loopback are two different things. The video was recorded on a Mac, not on Windows: check the PowerShell lines before you rely on them.

## Cheat sheet

| What | How |
|---|---|
| `localhost` | a name for this computer: `127.0.0.1` or `::1` |
| `127.0.0.1` | the loopback: only this computer can reach it |
| `0.0.0.0` | listen on every IPv4 address. Not an address to visit |
| in Docker | the app inside should listen on `0.0.0.0` |
| who listens where | `docker exec web netstat -tln` → Local Address |
| another container | use its address, never localhost |

## Clean up

```bash
docker rm -f web cli
```

```
web
cli
```

It deletes any container with these names, so only run it on the ones you just made. The images stay downloaded for next time.

Next: [What is DNS? How a name becomes an IP, and why /etc/hosts wins (shown with containers)](https://youtu.be/Eio5Z4abfOo), with its commands and outputs in [`../networking-dns/`](../networking-dns/).
