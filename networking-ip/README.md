# IP addresses explained: every command from the video, with the real outputs

For the video [Why does my Docker container have a 172.17 IP? IP addresses explained (private vs public)](https://youtu.be/Qwc3RV8d-dk) (Networking for DevOps, video 1).

Start a Docker container, ask for its address, and you get something like 172.17.0.53. Why 172? Why can another container reach it while your laptop can't? The video starts three small containers, asks each one for its IP address, reads the `/16`, pings one container from another, then tries the same ping from the laptop. Then the three private ranges, the gateway, private versus public addresses, NAT and IPv4 versus IPv6.

Recorded on a Mac with Docker Desktop (Docker 29) and the `alpine` image. Every output below is copied from the video. The Windows lines are from the docs: they were not run in the video.

No files to download: everything runs in three throwaway containers.

## Get set up

- **Docker**: Docker Desktop on a Mac or Windows, Docker Engine on Linux.
- Open Docker Desktop first and wait till it says it's running. Otherwise every command says `Cannot connect to the Docker daemon`.
- Linux says `permission denied`? Put `sudo` in front, or add yourself to the `docker` group.
- **One terminal**: Terminal on a Mac or Linux, PowerShell on Windows. The `docker` commands are the same in all three.
- The containers are called `app1`, `app2` and `app3`. Already have containers with those names? Use other names, like `test1`, and type those everywhere instead.

## Start three containers

```bash
docker run -d --name app1 alpine sleep infinity
docker run -d --name app2 alpine sleep infinity
docker run -d --name app3 alpine sleep infinity
```

Each one prints a long container ID: that means it worked.

- `-d` (detached): run it in the background and give your terminal back.
- `--name app1`: a name you can type instead of the ID.
- `alpine`: a tiny Linux. `sleep infinity` just keeps it running.
- The very first time you see "unable to find image ... locally" and a few download lines before the ID. That's normal: Docker downloads alpine once.

## A container's IP address

```bash
docker exec app1 hostname -i
docker exec app2 hostname -i
docker exec app3 hostname -i
```

```
172.17.0.53
172.17.0.54
172.17.0.55
```

`docker exec` runs a command inside a container. `hostname -i` prints its IP address. All three start with `172.17`, and Docker hands out the last number one by one as containers start.

**Your numbers end differently?** Normal: it depends on what else runs in your Docker. On a fresh Docker they usually start at `.2`.

## The docker inspect line that fails

Many guides give this line. On newer Docker it fails:

```bash
docker inspect -f '{{.NetworkSettings.IPAddress}}' app2
```

```
template parsing error: template: :1:18: executing "" at <.NetworkSettings.IPAddress>: map has no entry for key "IPAddress"
```

Newer Docker versions dropped that field (on an older Docker it may still work). This line works on old and new:

```bash
docker inspect -f '{{range .NetworkSettings.Networks}}{{.IPAddress}}{{end}}' app2
```

```
172.17.0.54
```

It goes over each network the container is on, and prints that network's IP address. The single quotes work as typed in PowerShell too.

## Read the address: /16

```bash
docker exec app1 ip addr show eth0
```

Find the line that starts with `inet` (ignore the others for now):

```
    inet 172.17.0.53/16 brd 172.17.255.255 scope global eth0
```

- `eth0` is the container's virtual network card.
- Each of the four numbers is 8 bits. `/16` means the first 16 bits, here exactly the first two numbers (`172.17`), name the network. The last two name the computer in it.
- So on this Docker, every `172.17.x.x` address is a neighbour on the same network.

## Neighbours can talk by address

Keep app2's address in a variable, then ping it from app1:

```bash
IP=$(docker exec app2 hostname -i)
echo $IP
docker exec app1 ping -c 2 $IP
```

```
172.17.0.54
PING 172.17.0.54 (172.17.0.54): 56 data bytes
64 bytes from 172.17.0.54: seq=0 ttl=64 time=2.504 ms
64 bytes from 172.17.0.54: seq=1 ttl=64 time=0.161 ms

--- 172.17.0.54 ping statistics ---
2 packets transmitted, 2 packets received, 0% packet loss
round-trip min/avg/max = 0.161/1.332/2.504 ms
```

- `$( ... )` runs the command and keeps what it prints. No spaces around the `=`.
- Windows PowerShell: `$IP = docker exec app2 hostname -i` instead (no `$( )` there). The rest is the same.
- This ping runs inside the Linux container, so it's `-c 2` on every computer, Windows too.
- Two replies in a few milliseconds, 0% packet loss: same network, so they reach each other by address.

## The private ranges

Three ranges are set aside as private. Anyone can use them inside their own network:

| Range | Note |
|---|---|
| `10.x.x.x` | everything starting with 10 |
| `172.16.x.x` to `172.31.x.x` | `172.17` (Docker's default) is in here |
| `192.168.x.x` | what most home Wi-Fi gives your laptop |

Private addresses only work inside their own network. Millions of homes use the same `192.168` addresses, and they never clash.

## Can my laptop reach it?

From the laptop itself, not from a container (opened a new terminal since? set `IP` again first):

```bash
ping -c 2 $IP          # Windows: ping -n 2 $IP
```

On the Mac in the video:

```
PING 172.17.0.54 (172.17.0.54): 56 data bytes
Request timeout for icmp_seq 0

--- 172.17.0.54 ping statistics ---
2 packets transmitted, 0 packets received, 100.0% packet loss
```

The Mac's ping waits about ten seconds for the last reply before it prints the statistics, so give it a moment.

- **Mac and Windows**: Docker Desktop runs your containers inside a small hidden Linux machine. Its private network stays inside it, so the laptop can't reach that address. Nothing's broken: the containers are fine.
- **Linux with Docker Engine**: Docker runs right on your computer, so this ping works.
- **Docker Desktop on Linux**: it times out too, like the Mac.

## The gateway: the way out

```bash
docker exec app1 ip route
```

```
default via 172.17.0.1 dev eth0
172.17.0.0/16 dev eth0 scope link  src 172.17.0.53
```

`default via 172.17.0.1` is the gateway: anything not for a neighbour goes there, and from there, out.

## Private vs public, NAT, IPv4 and IPv6

- **Private**: your containers, and your laptop at home. Only meaningful inside their own network.
- **Public**: the one address the whole internet sees for your home. It has to be unique in the world. Usually your router holds it, and your internet provider gives it to you.
- **NAT**: on the way out, the router swaps the private address for the public one. For a container, Docker does the same swap first, on your computer, then the router does it again. So a website never sees `172.17`.
- **IPv4** (everything here): four numbers from 0 to 255, about 4.3 billion addresses. Not enough for every device, so private addresses and NAT stretch them.
- **IPv6**: the longer kind, written with colons. You'll spot it in outputs.

## Beginner mistakes

| You see | Why | Fix |
|---|---|---|
| `Cannot connect to the Docker daemon` | Docker Desktop isn't running | open it and wait till it says it's running |
| `permission denied` (Linux) | your user can't talk to Docker | `sudo` in front, or add yourself to the `docker` group |
| the name `app1` is already in use | you already have a container with that name | use other names, like `test1`, everywhere |
| your address ends in another number | other containers already run in your Docker | normal, nothing to fix |
| `map has no entry for key "IPAddress"` | old guide, newer Docker | use the `range .NetworkSettings.Networks` line |
| `IP=$(...)` fails in PowerShell | that's Mac and Linux syntax | `$IP = docker exec app2 hostname -i` |
| the laptop ping times out (Mac, Windows) | containers live in Docker Desktop's hidden Linux machine | expected: the containers are fine |
| reaching a container by name fails | names don't work on the default network | see [`../docker-networking/`](../docker-networking/) and its video |

## On a Mac, Windows and Linux

| | Mac | Windows (PowerShell) | Linux |
|---|---|---|---|
| `docker run`, `exec`, `inspect`, `rm` | as shown | the same | the same (`sudo` if needed) |
| keep the address | `IP=$(docker exec app2 hostname -i)` | `$IP = docker exec app2 hostname -i` | as on the Mac |
| ping inside `docker exec` | `-c 2` | `-c 2` (it runs in Linux) | `-c 2` |
| ping typed on the laptop | `ping -c 2 $IP` | `ping -n 2 $IP` | `ping -c 2 $IP` |
| laptop can ping a container's IP | no (Docker Desktop) | no (Docker Desktop) | yes with Docker Engine, no with Docker Desktop |

The video was recorded on a Mac, not on Windows: check the PowerShell lines before you rely on them.

## Cheat sheet

| What | How |
|---|---|
| an IP address | four numbers, 0 to 255 |
| a container's address | `docker exec app1 hostname -i` |
| from Docker's side | `docker inspect -f '{{range .NetworkSettings.Networks}}{{.IPAddress}}{{end}}' app2` |
| `/16` | the first 16 bits, here the first two numbers, name the network |
| private ranges | `10.x` · `172.16` to `172.31` · `192.168.x` |
| the gateway | `docker exec app1 ip route` → `default via ...` = the way out |

## Clean up

```bash
docker rm -f app1 app2 app3
```

```
app1
app2
app3
```

`-f` removes them even while they're running. It deletes any container with these names, so only run it on the ones you just made. The alpine image stays downloaded for next time.

Next: [localhost vs 127.0.0.1 vs 0.0.0.0: why your app works locally but not in Docker](https://youtu.be/EK-KNtR7OcY), with its commands and outputs in [`../networking-localhost/`](../networking-localhost/).
