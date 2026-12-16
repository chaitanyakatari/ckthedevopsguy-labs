# CIDR /24 vs /16 and 0.0.0.0/0: every command from the video, with the real outputs

For the video [CIDR /24 vs /16 and 0.0.0.0/0, explained with Docker networks (what a subnet is)](https://youtu.be/Djr6YVK1LoY) (Networking for DevOps). Before this one: [What is DNS?](https://youtu.be/Eio5Z4abfOo), folder [`../networking-dns/`](../networking-dns/). The basics of an IP address: [`../networking-ip/`](../networking-ip/).

What does the `/24` in `10.20.0.0/24` mean? The video makes a Docker network with exactly that subnet and reads the address a container gets: `10.20.0.2/24`. Then it counts what fits in a `/24`, makes a `/16` next to it, and shows why the smaller number after the slash is the bigger network. The two networks can't talk until one container joins both. Then the error you'll meet for real, `Pool overlaps`, the subnet mask way of writing the same thing, and `0.0.0.0/0`.

Recorded on a Mac with Docker Desktop (Docker 29) and `alpine`. The outputs below come from running these lines in throwaway containers on Docker 29.9.3. Your IDs and the interface numbers (`11:`, `@if304`) will differ. Nothing was run on Windows.

## Read this first: name the containers aa and bb

The video types `--name a` and `--name b`. On Docker 29.9.3, a one-letter name is refused:

```bash
docker run -d --name a --network small alpine sleep infinity
```

```
docker: Error response from daemon: invalid container name (a): name must be at least 2 characters

Run 'docker run --help' for more information
```

So this folder uses `aa` and `bb`. Everything else is the same as the video. **Don't run the video's `docker exec a ...` or `docker rm -f a b` lines** if `a` and `b` were never created: Docker then treats `a` as the start of a container ID. On a busy machine you get `multiple IDs found with provided prefix: a`, and if exactly one container's ID starts with `a`, the command runs on that container, and `rm -f` deletes it.

No files to download: everything runs in throwaway containers.

## Get set up

- **Docker**: Docker Desktop on a Mac or Windows, Docker Engine on Linux.
- `failed to connect to the docker API` or `Cannot connect to the Docker daemon`? Start Docker Desktop and wait till it says it's running. On Linux: `sudo systemctl start docker`.
- Linux says `permission denied`? Put `sudo` in front.
- **One terminal**: Terminal on a Mac or Linux, PowerShell on Windows. Every command is the same on all three: `ip` and `ping` run inside the container.
- The networks are `small` and `big`, the containers `aa` and `bb`. Already have things with those names (`already in use`, `already exists`)? Pick other names, at least two characters, and type them everywhere.
- The ranges are `10.20` and `10.30`. `Pool overlaps` on the very first network? Another Docker network on your computer already uses them: swap in `10.50` and `10.60` everywhere.

## An address is 32 bits

- An IPv4 address is four numbers, each 0 to 255.
- Each number is stored as 8 bits. 8 bits count 256 values, 0 to 255.
- Four numbers × 8 bits = 32 bits.
- `/24`: the first 24 bits are the network part. 24 = 3 × 8, so that's the first three numbers, `10.20.0`. The last 8 bits, the last number, pick one computer.
- A **subnet** is a range of addresses that share the same network part: here `10.20.0.0` to `10.20.0.255`.
- Sizes that aren't a multiple of 8, like `/20`, cut a number in the middle. Same rule, harder to read by eye.

## Make a /24 network

```bash
docker network create --subnet 10.20.0.0/24 small
docker run -d --name aa --network small alpine sleep infinity
```

```
722073d0446f2bbbbfde901a769644c744eb6465291b2fe5b5b8de4e4d18823d
7dda89e263a9364a43b2f9e81c2826070888587de93b91b8ac1b8e93941e431d
```

`--subnet` sets the range the network hands out. Write it with its first address, ending in `.0`. Type `.5` and Docker tells you:

```bash
docker network create --subnet 10.20.0.5/24 small2
```

```
Error response from daemon: invalid network config:
invalid subnet 10.20.0.5/24: it should be 10.20.0.0/24
```

The first `docker run` also prints `Unable to find image 'alpine:latest' locally` and a few download lines: Docker downloads alpine once.

```bash
docker exec aa ip -4 addr show eth0
```

```
11: eth0@if304: <BROADCAST,MULTICAST,UP,LOWER_UP,M-DOWN> mtu 1500 qdisc noqueue state UP 
    inet 10.20.0.2/24 brd 10.20.0.255 scope global eth0
       valid_lft forever preferred_lft forever
```

- `eth0` is the container's network card, `inet` means IPv4.
- `10.20.0.2/24`: inside the range we chose.
- `brd 10.20.0.255`: the broadcast address, the last one in the range.
- The first line is details about the network card: ignore it.

## How many addresses in a /24?

8 bits are left for computers: 2 × 2 × ... eight times = **256**, from `10.20.0.0` to `10.20.0.255`.

| Address | Job |
|---|---|
| `.0` | names the network itself; no computer gets it |
| `.1` | the gateway, the router out of this network. Docker takes it |
| `.2` to `.254` | containers: 253 of them |
| `.255` | broadcast: a message to everyone on the network |

In AWS every subnet keeps 5 addresses (the first four and the last one), so a `/24` gives you 251.

## A /16 network

```bash
docker network create --subnet 10.30.0.0/16 big
docker run -d --name bb --network big alpine sleep infinity
docker exec bb ip -4 addr show eth0
```

```
f37f47a4e960e8be18a47953db7cab9e8347c3cb9f39e65e19de858d971aa1ba
57bce26a969b381161e72a476e7d10d3b4f5c39bab319849473586088bfb0278
11: eth0@if306: <BROADCAST,MULTICAST,UP,LOWER_UP,M-DOWN> mtu 1500 qdisc noqueue state UP 
    inet 10.30.0.2/16 brd 10.30.255.255 scope global eth0
       valid_lft forever preferred_lft forever
```

Only the first 16 bits, `10.30`, are the network. The last two numbers are free for computers, so the broadcast is `10.30.255.255`.

## Smaller number, bigger network

| CIDR | Addresses | Example |
|---|---|---|
| `/32` | 1 | one exact computer |
| `/24` | 256 | `10.20.0.0` to `10.20.0.255` |
| `/16` | 65,536 | `10.30.0.0` to `10.30.255.255` |
| `/8` | about 16.7 million | everything starting `10.` |
| `/0` | every IPv4 address | `0.0.0.0/0` |

## Two Docker networks can't talk

```bash
docker exec aa ping -c 2 -W 2 10.30.0.2
```

```
PING 10.30.0.2 (10.30.0.2): 56 data bytes

--- 10.30.0.2 ping statistics ---
2 packets transmitted, 0 packets received, 100% packet loss
```

`-c 2` sends two packets, `-W 2` waits at most two seconds for each reply, so it takes a few seconds. If `bb` got another address, use that. Docker keeps its networks apart on purpose. In the real world a router joins two subnets; Docker doesn't do that between its networks.

## Join both networks

```bash
docker network connect big aa
docker exec aa ip -4 addr
```

No output from `connect` means it worked.

```
1: lo: <LOOPBACK,UP,LOWER_UP> mtu 65536 qdisc noqueue state UNKNOWN qlen 1000
    inet 127.0.0.1/8 scope host lo
       valid_lft forever preferred_lft forever
11: eth0@if304: <BROADCAST,MULTICAST,UP,LOWER_UP,M-DOWN> mtu 1500 qdisc noqueue state UP 
    inet 10.20.0.2/24 brd 10.20.0.255 scope global eth0
       valid_lft forever preferred_lft forever
12: eth1@if307: <BROADCAST,MULTICAST,UP,LOWER_UP,M-DOWN> mtu 1500 qdisc noqueue state UP 
    inet 10.30.0.3/16 brd 10.30.255.255 scope global eth1
       valid_lft forever preferred_lft forever
```

- `lo`: the loopback. `127.0.0.1/8` means every address starting `127` is the container talking to itself.
- `eth0` on `small`: `10.20.0.2/24`.
- `eth1`, new, on `big`: `10.30.0.3/16`. `.3` because `bb` already has `.2`.

```bash
docker exec aa ping -c 2 -W 2 10.30.0.2
```

```
PING 10.30.0.2 (10.30.0.2): 56 data bytes
64 bytes from 10.30.0.2: seq=0 ttl=64 time=0.104 ms
64 bytes from 10.30.0.2: seq=1 ttl=64 time=0.132 ms

--- 10.30.0.2 ping statistics ---
2 packets transmitted, 2 packets received, 0% packet loss
round-trip min/avg/max = 0.104/0.118/0.132 ms
```

`aa` has an address in both subnets, so it reaches both. `bb` is still only on `big`: it can reach `aa`'s `10.30` address, not its `10.20` one.

Extra, not in the video: `aa`'s route table now has one line per subnet.

```bash
docker exec aa ip route
```

```
default via 10.30.0.1 dev eth1 
10.20.0.0/24 dev eth0 scope link  src 10.20.0.2 
10.30.0.0/16 dev eth1 scope link  src 10.30.0.3 
```

## Overlapping subnets: Pool overlaps

```bash
docker network create --subnet 10.20.0.0/16 clash
```

```
Error response from daemon: invalid pool request: Pool overlaps with other one on this address space
```

`10.20.0.0/16` is every address starting `10.20`, which includes `small`'s `10.20.0.0/24`. Two networks can't share addresses, or nobody would know where `10.20.0.2` lives. At work the same clash happens between a VPN, an office network and a cloud network that picked the same range: plan ranges before you build. (Swapped to `10.50` earlier? Type `10.50.0.0/16` here.)

## Subnet mask vs CIDR

| CIDR | Subnet mask |
|---|---|
| `/24` | `255.255.255.0` |
| `/16` | `255.255.0.0` |
| `/8` | `255.0.0.0` |

`255` means "this number is part of the network", `0` means "free for computers". `10.20.0.0/24` and `10.20.0.0` with mask `255.255.255.0` are the same thing.

## 0.0.0.0/0: everywhere

- `/0` has no network bits, so `0.0.0.0/0` matches every IPv4 address.
- **Default route**: a route says "to reach these addresses, send traffic that way". `0.0.0.0/0` is the catch-all: anything without a more exact rule goes there, usually out to the internet. (`default via` in `ip route` above is that route.)
- **Firewall / AWS security group**: a source of `0.0.0.0/0` means anyone on the internet. Opening SSH (port 22) or a database to it opens it to the whole internet, and bots scan for that all day.
- Better: allow only your own **public** address as a `/32` (search "what is my IP"; not the `192.168` Wi-Fi one). At home it can change: update the rule if you get locked out.
- Not the same as an app listening on `0.0.0.0`: that's about which of the computer's own addresses it answers on. See [`../networking-localhost/`](../networking-localhost/).

## Beginner mistakes

| You see | Why | Fix |
|---|---|---|
| `invalid container name (a): name must be at least 2 characters` | Docker 29 refuses one-letter names | `aa` and `bb` (or any names of 2+ characters) |
| `multiple IDs found with provided prefix: a` | `a` doesn't exist, so Docker reads it as an ID prefix | create the container first; never `rm -f` a name you didn't create |
| `invalid subnet 10.20.0.5/24: it should be 10.20.0.0/24` | a range is written with its first address | end it in `.0` |
| `Pool overlaps with other one on this address space` | the range is already used by another Docker network | pick a range nothing else uses (`10.50`, `10.60`) |
| `100% packet loss` between two networks | Docker keeps networks apart | `docker network connect` the container to both |
| "the bigger number is the bigger network" | it's the other way round | `/16` (65,536) is bigger than `/24` (256) |
| a container got `.2`, not `.1` | `.1` is Docker's gateway | normal |
| a Docker network on the same range as your Wi-Fi or VPN | Docker doesn't warn you | pick ranges nothing else uses |
| `0.0.0.0/0` in a firewall rule "to make it work" | opens it to the whole internet | your public IP as a `/32` |
| `failed to connect to the docker API` / `Cannot connect to the Docker daemon` | Docker isn't running | start Docker Desktop; Linux: `sudo systemctl start docker` |
| `permission denied` (Linux) | your user can't talk to Docker | `sudo` in front |

## On a Mac, Windows and Linux

| | Mac | Windows (PowerShell) | Linux |
|---|---|---|---|
| every `docker` line here | as shown | the same | the same (`sudo` if needed) |
| `ip`, `ping -c 2 -W 2` | run inside the container | the same: nothing to install (keep Docker Desktop on Linux containers, the default) | the same |
| the laptop gets a `10.20` address | no: the networks live in Docker Desktop's hidden Linux machine | no | yes with Docker Engine: the computer itself is `.1`, the gateway, and can reach the containers |

Your home Wi-Fi is very often a `/24` too. The video was recorded on a Mac, not on Windows.

## Cheat sheet

| What | How |
|---|---|
| subnet | a range of addresses that share the same network part |
| `/24` | first 24 bits fixed: 256 addresses (`255.255.255.0`) |
| `/16` | 65,536 addresses (`255.255.0.0`) |
| `/32` | one address |
| the rule | smaller number after the slash = bigger network |
| make one | `docker network create --subnet 10.20.0.0/24 small` |
| join two | `docker network connect big aa` |
| `Pool overlaps` | two networks can't share a range |
| `0.0.0.0/0` | everywhere: the default route, or anyone in a firewall rule |

## Clean up

```bash
docker rm -f aa bb
docker network rm small big
```

```
aa
bb
small
big
```

`docker rm -f` deletes any container with these names, so only run it on the ones you just made. The `clash` network was never made; if yours did get made, `docker network rm clash`. The alpine image stays downloaded for next time.

Next in the course: NAT, why your container can reach the internet but the internet can't reach your container.
