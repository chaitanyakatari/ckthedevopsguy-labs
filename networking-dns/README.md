# What is DNS? Every command from the video, with the real outputs

For the video [What is DNS? How a name becomes an IP, and why /etc/hosts wins (shown with containers)](https://youtu.be/Eio5Z4abfOo) (Networking for DevOps). Before this one: [localhost vs 127.0.0.1 vs 0.0.0.0](https://youtu.be/EK-KNtR7OcY), folder [`../networking-localhost/`](../networking-localhost/). Using Kubernetes? Pod and Service DNS has its own video and folder: [`../dns/`](../dns/).

You type a name, and something turns it into an IP address. That something is DNS. The video builds a small Docker network with two containers, `db` and `cli`, and watches it happen: `nslookup` shows Docker's own DNS server `127.0.0.11` answering with db's address, a name from outside Docker, what a typo looks like, why the same ping fails on Docker's default network, and how a line in `/etc/hosts` beats DNS, so `ping` and `nslookup` can disagree. Then your laptop's own hosts file, and TTL.

Recorded on a Mac with Docker Desktop (Docker 29), `alpine` and `nginx:alpine`. The outputs below come from running these same lines in throwaway containers on Docker 29. Your IDs and addresses will differ (the network may get `172.27`, `172.29` or another range). Nothing was run on Windows.

No files to download: everything runs in throwaway containers on one network.

## Get set up

- **Docker**: Docker Desktop on a Mac or Windows, Docker Engine on Linux.
- `Cannot connect to the Docker daemon`, or on Windows `error during connect`? Start Docker Desktop and wait till it says it's running.
- Linux says `permission denied`? Put `sudo` in front of `docker`.
- **One terminal**: Terminal on a Mac or Linux, PowerShell on Windows. Every command here is the same on all three, because the tools run inside Linux containers.
- The network is `shop`, the containers `db`, `cli` and `fake`. Docker says a name is already in use? Pick other names and type them everywhere: in `ping`, `nslookup` and `--add-host` too.

## What DNS is

DNS (Domain Name System) turns a name into an IP address. People remember names; computers connect to addresses. An app asks DNS first, gets the address, and only then connects. A **DNS server** is the computer that answers.

## A network and two containers

```bash
docker network create shop
docker run -d --name db --network shop alpine sleep infinity
docker run -d --name cli --network shop alpine sleep infinity
```

```
89689cdd5a7caaaf9d7665f498e6b54408589bc804b712512387e56c550de600
e649413a1315a03ee7d7e56a8c74dc1ea83cad264dd4e44108207a1d667cb5ac
caa39c425dc741e5d8d459bb98cf4d1215ae6408022371a91bcad2593879357c
```

Each long ID means it worked. The first time you also see `Unable to find image 'alpine:latest' locally` and download lines: that's Docker downloading alpine once, not an error.

## Ping by name

```bash
docker exec cli ping -c 1 db
```

```
PING db (172.29.0.2): 56 data bytes
64 bytes from 172.29.0.2: seq=0 ttl=64 time=0.668 ms

--- db ping statistics ---
1 packets transmitted, 1 packets received, 0% packet loss
round-trip min/avg/max = 0.668/0.668/0.668 ms
```

`cli` typed a name and ping printed an address in brackets. Something turned `db` into `172.29.0.2`: DNS.

## Ask DNS: nslookup

```bash
docker exec cli nslookup db
```

```
Server:		127.0.0.11
Address:	127.0.0.11:53

Non-authoritative answer:

Non-authoritative answer:
Name:	db
Address: 172.29.0.2

```

- **Server** `127.0.0.11`: the DNS server that answered. `:53` is its port: DNS servers listen on port 53.
- **Name / Address**: db's address, the same one ping used.
- `Non-authoritative answer` is only a label: the reply didn't come from the server officially in charge of the name.
- It shows twice because `nslookup` asks two questions: IPv4 (an **A** record) and IPv6 (**AAAA**). db has only IPv4, so one block is empty. The order can change.

## Docker's DNS: 127.0.0.11

```bash
docker exec cli grep nameserver /etc/resolv.conf
```

```
nameserver 127.0.0.11
```

`/etc/resolv.conf` says which DNS server to ask. `127.0.0.11` is a loopback address, the container itself: Docker catches the questions sent there and answers them. On every network you create, it knows the name of every container on that network.

## Names outside Docker

```bash
docker exec cli nslookup example.com
```

```
Server:		127.0.0.11
Address:	127.0.0.11:53

Non-authoritative answer:
Name:	example.com
Address: 2606:4700:10::6814:179a
Name:	example.com
Address: 2606:4700:10::ac42:93f3

Non-authoritative answer:
Name:	example.com
Address: 104.20.23.154
Name:	example.com
Address: 172.66.147.243

```

Docker's DNS doesn't know `example.com`, so it asks the DNS server your computer uses and passes the answer back. The lines with colons are IPv6. An address starting with `172` here is a public internet address, not a Docker one (Docker uses `172.16` to `172.31`; `172.66` is outside that range). Your addresses may be different: big sites have many. If this fails, your internet or a work VPN is blocking it; the rest still works.

## How a name becomes an IP

1. `ping` needs an address for the name `db`.
2. It looks in `/etc/hosts` first.
3. Not there, so it asks the DNS server in `/etc/resolv.conf`: `127.0.0.11`.
4. Docker's DNS knows every container on `shop`, so it answers with db's address.
5. Any other name it passes on to your computer's DNS server (often your router), which asks the internet.
6. With the address in hand, the app connects.

## A typo: bad address

```bash
docker exec cli ping -c 1 dbb
```

```
ping: bad address 'dbb'
```

With curl, in a throwaway container on the same network (`nginx:alpine` happens to include curl; `--rm` deletes the container when it ends):

```bash
docker run --rm --network shop nginx:alpine curl -sS http://dbb
```

```
curl: (6) Could not resolve host: dbb (Domain name not found)
```

No such name, so DNS has nothing to give back. *Resolve* means turning the name into an address; `6` is curl's error number for it. Other tools word it as `unknown host`, `Name or service not known`, or on Windows `could not find host`. Check the spelling first. More curl errors: [`../http-curl/`](../http-curl/).

## The default network has no names

```bash
docker run --rm alpine ping -c 1 db
```

```
ping: bad address 'db'
```

Spelled right, and it still fails. With no `--network`, the container lands on Docker's default network (`bridge`), where `db` isn't, and the container asks your computer's DNS, which has never heard of `db`. Even two containers both on the default network can't find each other by name, only by address. Names work only on a network you create. Docker Compose makes one per project for you.

## The hosts file

```bash
docker exec cli cat /etc/hosts
```

```
127.0.0.1	localhost
::1	localhost ip6-localhost ip6-loopback
fe00::	ip6-localnet
ff00::	ip6-mcastprefix
ff02::1	ip6-allnodes
ff02::2	ip6-allrouters
172.29.0.3	caa39c425dc7
```

An address, then a name. The `fe00` / `ff0x` lines are IPv6 housekeeping. The last line is cli's own address with its short container ID as a name. `db` is not in this file: that's why cli had to ask DNS. The hosts file is checked before DNS.

## Make the hosts file win

```bash
docker run -d --name fake --network shop --add-host db:192.0.2.10 alpine sleep infinity
docker exec fake grep -w db /etc/hosts
```

```
6f30c4b7b911dd25374fe0eeff240b17b8fd362fefb3f49511eb5fe73b601e56
192.0.2.10	db
```

`--add-host db:192.0.2.10` writes a line in fake's hosts file only; `cli` still finds the real db. `192.0.2.x` is a range kept for documentation, so no real computer is there. `grep -w` matches the whole word only.

## Hosts beats DNS

```bash
docker exec fake ping -c 1 -W 2 db
```

```
PING db (192.0.2.10): 56 data bytes

--- db ping statistics ---
1 packets transmitted, 0 packets received, 100% packet loss
```

```bash
docker exec fake nslookup db
```

```
Server:		127.0.0.11
Address:	127.0.0.11:53

Non-authoritative answer:

Non-authoritative answer:
Name:	db
Address: 172.29.0.2

```

`ping` used the hosts file (`192.0.2.10`, nobody there, 100% packet loss; `-W 2` waits two seconds at most). `nslookup` skips the hosts file and asks the DNS server, so it finds the real db. When `nslookup` and your app disagree about a name, look in the hosts file.

## Your laptop's hosts file

| OS | File | Edit with |
|---|---|---|
| Mac | `/etc/hosts` | `sudo` |
| Linux | `/etc/hosts` | `sudo` |
| Windows | `C:\Windows\System32\drivers\etc\hosts` | Notepad, *Run as administrator*, file type *All files* |

It wins over DNS on the laptop too. People add test names, like `myapp.test` pointing at `127.0.0.1` (`.test` is reserved, so it never clashes with a real site). Not changed in the video. On Docker Desktop a name in the laptop's hosts file often reaches containers too; on Linux it doesn't. To be sure, give the container its own line: `--add-host`, or `extra_hosts` in Docker Compose. A forgotten old line sends a real name to the wrong place.

## TTL: why DNS changes take time

- **A** record: a name's IPv4 address. **AAAA**: its IPv6 address.
- Computers keep DNS answers for a while (a cache) so they don't ask every time.
- **TTL** (time to live): how long an answer may be kept. `300` = 5 minutes. (The `ttl=64` in ping's output is a different TTL, for packets.)
- After someone changes a site's address, computers holding the old answer use it until their TTL runs out.

## Beginner mistakes

| You see | Why | Fix |
|---|---|---|
| `ping: bad address 'dbb'`, `Could not resolve host`, `unknown host` | no such name | check the spelling first |
| `ping: bad address 'db'` with the name spelled right | the container is on the default network | `--network shop` (your own network) for every container that talks to another |
| two `Non-authoritative answer` blocks, one empty | `nslookup` asks for IPv4 and IPv6 | normal: db has only IPv4 |
| `ping` and `nslookup` give different addresses | `/etc/hosts` has a line for the name; `nslookup` skips it | `grep -w name /etc/hosts` |
| a `172.x` address for `example.com` | a public address that happens to start with 172 | normal, not a Docker address |
| `nslookup example.com` fails | your internet or a VPN blocks it | the Docker names still work |
| the name is already in use | you already have `shop`, `db`, `cli` or `fake` | other names, typed everywhere |
| `Cannot connect to the Docker daemon` / `error during connect` | Docker Desktop isn't running | start it and wait |
| `permission denied` (Linux) | your user can't talk to Docker | `sudo` in front |
| editing the Windows hosts file "does nothing" | Notepad not run as administrator, or saved as `hosts.txt` | *Run as administrator*, file type *All files* |

## On a Mac, Windows and Linux

| | Mac | Windows (PowerShell) | Linux |
|---|---|---|---|
| every `docker` line here | as shown | the same | the same (`sudo` if needed) |
| `nslookup`, `ping`, `grep`, `cat` | run inside the container | the same: they run in Linux, so `ping -c 1` stays `-c` | the same |
| laptop hosts file | `/etc/hosts` | `C:\Windows\System32\drivers\etc\hosts` | `/etc/hosts` |
| laptop hosts names reach containers | often (Docker Desktop) | often (Docker Desktop) | no with Docker Engine: use `--add-host` |

The video was recorded on a Mac, not on Windows.

## Cheat sheet

| What | How |
|---|---|
| DNS | turns a name into an IP address |
| ask DNS | `docker exec cli nslookup db` |
| Docker's DNS | `127.0.0.11`, on networks you create |
| names between containers | only on your own network, not the default one |
| order | `/etc/hosts` first, then DNS: hosts beats DNS |
| add a hosts line to a container | `--add-host name:address`, or `extra_hosts` in Compose |
| `nslookup` | asks DNS only, skips the hosts file |
| TTL | how long an answer may be cached |

## Clean up

```bash
docker rm -f db cli fake
docker network rm shop
```

```
db
cli
fake
shop
```

`docker rm -f` deletes any container with these names, so only run it on the ones you just made. The `--rm` containers from the curl and ping steps already deleted themselves. The images stay downloaded for next time.

Next: [CIDR /24 vs /16 and 0.0.0.0/0, explained with Docker networks (what a subnet is)](https://youtu.be/Djr6YVK1LoY), with its commands and outputs in [`../networking-subnet/`](../networking-subnet/).
