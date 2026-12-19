# NAT and port forwarding: every command from the video, with the real outputs

For the video [NAT and port forwarding explained: build a router with Docker and iptables (MASQUERADE, DNAT, -p)](https://youtu.be/bDt34yVdeTk) (Networking for DevOps, the last video). Before this one: [CIDR /24 vs /16 and 0.0.0.0/0](https://youtu.be/9oHtij_uHcU), folder [`../networking-subnet/`](../networking-subnet/).

Your container has a private address, yet it can reach the internet, and the internet can't reach it back. Why? The video builds a home network, a router and a stand-in internet from throwaway containers. Without NAT the request goes out but the reply never comes back. One iptables `MASQUERADE` rule on the router fixes that, and the web server's log shows the router's address, not the container's. Then the other direction: the internet can't reach your container until a `DNAT` port forwarding rule opens one port, which is what Docker's `-p` does for you. Last, a firewall: `DROP` gives `timed out`, `REJECT` gives `Connection refused`.

Recorded on a Mac with Docker Desktop (Docker 29), `python:3.13-alpine` and `alpine` (iptables v1.8.13). The outputs below come from running these lines in throwaway containers on Docker 29.9.3. Your IDs, times and interface numbers will differ. Nothing was run on Windows.

No files to download: everything runs in three throwaway containers on two networks.

## Get set up

- **Docker**: Docker Desktop on a Mac or Windows, Docker Engine on Linux.
- `failed to connect to the docker API` or `Cannot connect to the Docker daemon`? Start Docker Desktop and wait till it's running. On Linux: `sudo systemctl start docker`.
- Linux says `permission denied`? Put `sudo` in front.
- Windows says `no matching manifest`? Switch Docker Desktop back to Linux containers.
- **One terminal**: Terminal on a Mac or Linux, PowerShell on Windows. `ip`, `wget` and `iptables` run inside the containers, so there's nothing to install on your computer.
- The networks are `home` and `internet`, the containers `web`, `app` and `router`. Already have things with those names? Pick other names and use them everywhere.
- `Pool overlaps`? Another Docker network already uses `10.20` or `10.30`: swap in `10.50` and `10.60` everywhere.
- Your addresses differ from the ones below? Use the ones `hostname -i` and `ip -4 addr` show you.

## Private addresses and NAT

- Private ranges (`10.x`, `172.16` to `172.31`, `192.168.x`) can't be reached from the internet. See [`../networking-ip/`](../networking-ip/).
- **NAT** (network address translation): the router swaps the sender's private address for its own on the way out, and remembers the swap, so the reply finds its way back.

## Docker already does NAT

```bash
docker run --rm alpine ping -c 1 -W 2 example.com
```

```
PING example.com (172.66.147.243): 56 data bytes
64 bytes from 172.66.147.243: seq=0 ttl=63 time=14.020 ms

--- example.com ping statistics ---
1 packets transmitted, 1 packets received, 0% packet loss
round-trip min/avg/max = 14.020/14.020/14.020 ms
```

The container's address is private, yet the reply came back: Docker did NAT for it. (`172.66` is a public address of example.com, not a Docker one. Yours may differ.)

## The plan

| Piece | Network | Plays the part of |
|---|---|---|
| `app` | `home`, `10.20.0.0/24` | your laptop |
| `router` | both: `10.30.0.3` and `10.20.0.254` | your home router |
| `web` | `internet`, `10.30.0.0/24` | a web server on the internet |

`10.30` is private too: in this lab it plays the public internet.

## Build the internet and home

```bash
docker network create --subnet 10.20.0.0/24 home
docker network create --subnet 10.30.0.0/24 internet
docker run -d --name web --network internet --cap-add NET_ADMIN python:3.13-alpine python3 -m http.server 80
docker exec web hostname -i
```

```
71b2f307c80e48cbeddadb27e63123b63d21384ed4da99a1e6ac580f0674cc7e
03038efd39f711a93061e1d05fa24bbdca4f1326fdb4f5cc8b0bff4f205c3bad
aecf62c342596ebd7d33df012c8c0439705f98792fd01e9aae7ffba03e39c450
10.30.0.2
```

- `python3 -m http.server 80`: a tiny web server on port 80.
- `--cap-add NET_ADMIN`: lets the container change its own network settings.
- The first time, Docker downloads the images first: wait for the prompt.

The real internet has no way back to private addresses. This stand-in does, because Docker gives every container a default route. So remove it:

```bash
docker exec web ip route del default
```

No output means it worked. Now `web` only knows its own network.

```bash
docker run -d --name app --network home --cap-add NET_ADMIN python:3.13-alpine python3 -m http.server 80
docker exec app hostname -i
docker exec app wget -q -T 3 --spider 10.30.0.2
```

```
f76984a8f7b2db62c40271172eedf0e77eb9ad8b32bec073103718adcf69a7cc
10.20.0.2
wget: download timed out
```

`-q` quiet, `-T 3` give up after 3 seconds, `--spider` only check. Two networks and nothing joins them.

## Add a router

```bash
docker run -d --name router --network internet --cap-add NET_ADMIN --sysctl net.ipv4.ip_forward=1 alpine sleep infinity
docker network connect --ip 10.20.0.254 home router
docker exec router ip -4 addr
```

```
cfa92efdbdb4f4380088930ddaec39fb2417e2990344e949682ad30f347b14cd
1: lo: <LOOPBACK,UP,LOWER_UP> mtu 65536 qdisc noqueue state UNKNOWN qlen 1000
    inet 127.0.0.1/8 scope host lo
       valid_lft forever preferred_lft forever
11: eth0@if285: <BROADCAST,MULTICAST,UP,LOWER_UP,M-DOWN> mtu 1500 qdisc noqueue state UP 
    inet 10.30.0.3/24 brd 10.30.0.255 scope global eth0
       valid_lft forever preferred_lft forever
12: eth1@if286: <BROADCAST,MULTICAST,UP,LOWER_UP,M-DOWN> mtu 1500 qdisc noqueue state UP 
    inet 10.20.0.254/24 brd 10.20.0.255 scope global eth1
       valid_lft forever preferred_lft forever
```

- `net.ipv4.ip_forward=1`: the switch that makes a Linux machine pass traffic from one network to another. That's all a router is.
- `connect` prints nothing on success. `eth0` is on `internet` (`10.30.0.3`), `eth1` on `home` (`10.20.0.254`).

Send everything that isn't local from `app` to the router (its gateway):

```bash
docker exec app ip route replace default via 10.20.0.254
docker exec app ip route
docker exec app wget -q -T 3 --spider 10.30.0.2
```

```
default via 10.20.0.254 dev eth0 
10.20.0.0/24 dev eth0 scope link  src 10.20.0.2 
wget: download timed out
```

Still timed out, even with a router.

## Why the reply never comes back

1. `app` sends: from `10.20.0.2`, to `web`.
2. The router passes it on, unchanged.
3. `web` answers to `10.20.0.2`, but it has no route to `10.20`, so the reply is lost.

The fix: the router swaps the sender for its own internet address. That's NAT.

## Turn on NAT: MASQUERADE

```bash
docker exec router apk add -q iptables
docker exec router iptables -t nat -A POSTROUTING -j MASQUERADE
docker exec app wget -q -T 3 --spider 10.30.0.2 && echo works
docker logs web
```

```
works
10.30.0.3 - - [18/Dec/2026 09:17:09] "GET / HTTP/1.1" 200 -
```

- `apk add -q iptables`: installs iptables in the router (alpine's installer; no output means it worked).
- `-t nat`: the NAT table. `-A POSTROUTING`: add a rule for packets just before they leave. `-j MASQUERADE`: swap the sender for the router's own address. Type the capitals exactly.
- `&& echo works` runs only if `wget` succeeded. In Windows PowerShell 5, leave it off: no error means it worked.
- The log line starts with the visitor: `10.30.0.3`, the router, not `app`. The time is UTC.

What happened: from `10.20.0.2` became from `10.30.0.3`. The router keeps a table of every swap (Linux calls it connection tracking), so the reply to `10.30.0.3` is sent on to `10.20.0.2`. Your home router does this for every device in your house, and Docker does it for every container on a normal network.

## The internet can't reach your container

```bash
docker exec web wget -q -T 3 --spider 10.20.0.2
```

```
wget: can't connect to remote host (10.20.0.2): Network unreachable
```

NAT lets `app` start a conversation and get the replies, but nobody outside can start one with `app`.

## Port forwarding: DNAT

Through the router's address on the internet side (its "public" address here):

```bash
docker exec web wget -q -T 3 --spider 10.30.0.3:8080
```

```
wget: can't connect to remote host (10.30.0.3): Connection refused
```

Nothing listens on 8080 there. Forward it to `app`'s port 80:

```bash
docker exec router iptables -t nat -A PREROUTING -p tcp --dport 8080 -j DNAT --to-destination 10.20.0.2:80
docker exec web wget -q -T 3 --spider 10.30.0.3:8080 && echo works
docker logs app
```

```
works
10.20.0.254 - - [18/Dec/2026 09:17:09] "GET / HTTP/1.1" 200 -
```

- `-A PREROUTING`: for packets as they arrive. `--dport 8080`: destination port 8080. `-j DNAT --to-destination 10.20.0.2:80`: change where the packet goes.
- `app` sees the router (`10.20.0.254`) because our one `MASQUERADE` rule swaps the sender on the way out of either side. A real home router only swaps on the way out, and with Docker's `-p` your app usually sees the visitor's real address.

## -p is port forwarding

- **DNAT** (destination NAT): change where a packet goes. `docker run -p 8080:80` adds this same kind of rule for you.
- Your home router's *port forwarding* page does the same thing.
- Only the forwarded port is open; everything else still can't get in.
- **MASQUERADE** is the other kind, source NAT: it changes the sender, for the way out.

## A firewall: dropped vs refused

Block port 80 through the router (80, not 8080: by the time traffic passes through, DNAT has already changed it to `app`'s port 80):

```bash
docker exec router iptables -A FORWARD -p tcp --dport 80 -j DROP
docker exec web wget -q -T 3 --spider 10.30.0.3:8080
```

```
wget: download timed out
```

`DROP` throws the packet away and says nothing: the sender waits, then gives up. Replace rule 1 with a reject:

```bash
docker exec router iptables -R FORWARD 1 -p tcp --dport 80 -j REJECT --reject-with tcp-reset
docker exec web wget -q -T 3 --spider 10.30.0.3:8080
```

```
wget: can't connect to remote host (10.30.0.3): Connection refused
```

`REJECT` sends a no back (`tcp-reset`), so the sender knows at once.

## Timed out or refused?

| Error | Means | Look at |
|---|---|---|
| `timed out` | no answer at all | a firewall that drops, or a reply with no way back (like before NAT) |
| `Connection refused` | something answered no | nothing listens on that port, or a reject rule |
| `Network unreachable` | no route to that address | routes and gateways |

Cloud firewalls like AWS security groups drop what they block, so there, expect `timed out`. More on `ping`, `ss` and `curl`: [the Linux networking video](https://youtu.be/jNr8DUUATEc).

## Beginner mistakes

| You see | Why | Fix |
|---|---|---|
| `download timed out` with a router in place | no NAT: the reply has no way back | `iptables -t nat -A POSTROUTING -j MASQUERADE` on the router |
| an `executable file not found` error for `iptables` | alpine doesn't include it | `docker exec router apk add -q iptables` |
| `No chain/target/match by that name.` or `Chain 'masquerade' does not exist` | chain or target typed in small letters | capitals: `POSTROUTING`, `MASQUERADE`, `PREROUTING`, `DNAT`, `FORWARD`, `DROP`, `REJECT` |
| the firewall rule on 8080 blocks nothing | DNAT already changed the port to 80 | block `--dport 80` in `FORWARD` |
| `ip: RTNETLINK answers: Operation not permitted` | the container can't change its network | start it with `--cap-add NET_ADMIN` |
| `Pool overlaps` | `10.20` or `10.30` already used by another Docker network | `10.50` and `10.60` everywhere |
| your addresses differ | other containers took them | use what `hostname -i` and `ip -4 addr` show |
| `&& echo works` errors in Windows PowerShell 5 | `&&` needs PowerShell 7 | leave it off: no error means it worked |
| `no matching manifest` (Windows) | Docker Desktop on Windows containers | switch to Linux containers |
| `permission denied` (Linux) | your user can't talk to Docker | `sudo` in front |

## On a Mac, Windows and Linux

| | Mac | Windows (PowerShell) | Linux |
|---|---|---|---|
| every `docker` line here | as shown | the same | the same (`sudo` if needed) |
| `&& echo works` | yes | not in PowerShell 5: no error = it worked | yes |
| iptables | inside the router container | the same: nothing to install | the same |
| Docker's own NAT | inside Docker Desktop's hidden Linux machine | the same | iptables rules on your computer itself, for every network and every `-p` |
| `ufw` (Ubuntu's firewall) | n/a | n/a | ports published with `-p` skip `ufw`'s rules: `ufw` can say closed while Docker has it open |

To publish a port on your own computer only: `-p 127.0.0.1:8080:80` (see [`../networking-localhost/`](../networking-localhost/)). The video was recorded on a Mac, not on Windows.

## Cheat sheet

| What | How |
|---|---|
| NAT | the router swaps a private address for its own |
| going out | works: the router remembers each swap (`MASQUERADE`, source NAT) |
| coming in | nobody outside can start a connection to a private address |
| port forwarding | `DNAT` opens one port in; Docker's `-p` does exactly that |
| firewall | `DROP` → `timed out`; `REJECT` → `Connection refused` |
| Linux | `ufw` doesn't cover ports published with `-p` |

## Clean up

```bash
docker rm -f web app router
docker network rm home internet
```

```
web
app
router
home
internet
```

`docker rm -f` deletes any container with these names, so only run it on the ones you just made. The images stay downloaded for next time.

That's the whole Networking for DevOps course: IP addresses, ports, localhost and `0.0.0.0`, DNS, subnets, and NAT and firewalls. [The playlist](https://www.youtube.com/playlist?list=PLfyzWHQlptGY) has every video in order. All six in one video: [the full course](https://youtu.be/cHJiCs6fsIk), with start times in [`networking-full-course/`](../networking-full-course/).
