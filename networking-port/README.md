# Port already in use? Every command from the video, with the real outputs

For the video [Port already in use? What a port really is, shown with 3 web servers on one laptop](https://youtu.be/_UEfls9Ifz8) (Networking for DevOps, video 2). Before this one: [IP addresses explained](https://youtu.be/Qwc3RV8d-dk), folder [`../networking-ip/`](../networking-ip/).

`docker run` says `Bind for 0.0.0.0:8091 failed: port is already allocated`. What is a port, and why can three web servers all use port 80 at once? The video starts three nginx containers on one laptop, publishes each with `-p 8091:80`, `8092:80` and `8093:80`, shows with `docker port` and the nginx config that all three listen on port 80 inside, and why that's fine: each container has its own IP address. Then a fourth server on a taken laptop port fails for real, and the fix is one number. Plus `Connection refused`, the well-known port numbers, and TCP vs UDP with a real UDP message between two containers.

Recorded on a Mac with Docker Desktop (Docker 29), `nginx` (nginx/1.31.11) and `alpine`. Every output below is copied from the video; your IDs, addresses and dates will differ. The Windows lines were not run in the video.

No files to download: everything runs in throwaway containers on Docker's default network.

## Get set up

- **Docker**: Docker Desktop on a Mac or Windows, Docker Engine on Linux. Start Docker Desktop and wait till it says it's running.
- Linux says `permission denied`? Put `sudo` in front.
- **One terminal**: Terminal on a Mac or Linux, PowerShell on Windows.
- On Windows, type `curl.exe`, not `curl`: in the PowerShell built into Windows, plain `curl` is a different command.
- The containers are `web1` to `web4`, `cli` and `box`. Already have containers with those names? Pick other names and type those everywhere.
- The laptop ports are `8091` to `8094`. One already used on your laptop? Any free number works: change it everywhere.

## What a port is

| Idea | Picture |
|---|---|
| IP address | gets data to the right computer: the building |
| port | says which program on that computer: the door number, 0 to 65535 |
| listening | a program opens a port and waits there for visitors |
| the rule | normally only one program can listen on a port, on the same address |

## Three web servers

```bash
docker run -d --name web1 -p 8091:80 nginx
docker run -d --name web2 -p 8092:80 nginx
docker run -d --name web3 -p 8093:80 nginx
```

```
a209fbf7a43ecf94f8e9194fbd7f9dca75802fd99a7c59ee098cf5c2fd84606f
9645752c014c33bf2e8e13abff5fd481ef1c9e03b1b596f25063e3bba3cfb457
```

(and a third ID for `web3`). The first time, Docker downloads nginx first.

- `-d`: run in the background.
- `-p 8091:80`: publish. **Left** of the colon is the laptop's port, **right** is the container's port. Anything that comes to the laptop's 8091 goes to the container's 80.

## Visit each one

```bash
curl -I localhost:8091
curl -I localhost:8092          # Windows: curl.exe -I localhost:8092
```

The second one:

```
HTTP/1.1 200 OK
Server: nginx/1.31.11
Date: Sun, 13 Dec 2026 15:40:53 GMT
Content-Type: text/html
Content-Length: 896
Last-Modified: Wed, 02 Dec 2026 17:52:24 GMT
Connection: keep-alive
ETag: "6b105ad8-380"
Accept-Ranges: bytes
```

`-I` shows only the headers. `localhost` means this laptop itself. A browser works too: `localhost:8092`.

## All three use port 80 inside

```bash
docker port web1
docker exec web1 grep "listen " /etc/nginx/conf.d/default.conf
docker port web2
```

```
80/tcp -> 0.0.0.0:8091
80/tcp -> [::]:8091
    listen       80;
    listen  [::]:80;
80/tcp -> 0.0.0.0:8092
80/tcp -> [::]:8092
```

- `docker port` reads the other way round from `-p`: the container's port 80 (TCP), arrow, the laptop's 8091.
- `0.0.0.0` means every IPv4 address of the laptop; `[::]` is the same for IPv6.
- `grep "listen "` (with the space) prints nginx's listen lines: port 80, and the same for IPv6.

So all three listen on port 80 at the same time, with no clash.

## Each container has its own IP

```bash
docker exec web1 hostname -i
docker exec web2 hostname -i
```

```
172.17.0.47
172.17.0.48
```

Different addresses, so web1's port 80 and web2's port 80 are different doors on different buildings. But Docker published web1 on every address of the laptop, so the laptop's 8091 is taken. On the laptop, each container needs its own number. The rule isn't one port per computer: it's **one program per address and port pair**.

## Port already in use, and the fix

```bash
docker run -d --name web4 -p 8091:80 nginx
```

```
201e1320912f36f36fddd3b4a81f28dd81d25e965bcfc8d97846e8f6ff4cfd72
docker: Error response from daemon: failed to set up container networking: driver failed programming external connectivity on endpoint ... (...): Bind for 0.0.0.0:8091 failed: port is already allocated

Run 'docker run --help' for more information
```

(The `...` stand for the endpoint name and a long hash, different on every machine.)

- First it printed an ID: Docker **made** `web4`. Then starting it failed.
- *Bind* means take hold of a port. web1 already holds the laptop's 8091.
- Outside Docker, the same problem says `address already in use`.

`web4` still exists, it just isn't running. Remove it, or your next try says the name is already in use:

```bash
docker rm web4
docker run -d --name web4 -p 8094:80 nginx
curl -I localhost:8094
```

```
web4
4a5e02d76d55ccee9bfea4e64df6f209fb159d88e645316d70c7d56c77002753
HTTP/1.1 200 OK
Server: nginx/1.31.11
Date: Tue, 15 Dec 2026 18:56:54 GMT
Content-Type: text/html
Content-Length: 896
Last-Modified: Wed, 02 Dec 2026 17:52:24 GMT
Connection: keep-alive
ETag: "6b105ad8-380"
Accept-Ranges: bytes
```

The fix is one number: a free laptop port on the left. The inside port stays 80.

## Connection refused: nobody listens

```bash
docker run -d --name cli alpine sleep infinity
docker run -d --name box alpine sleep infinity
IP=$(docker exec web1 hostname -i)
docker exec cli wget -qO- http://${IP}:81
```

```
29aa5f1761120526834f3f210ebf19ceab2f69286088487abad9e6e9686443c4
1a51dc1e939fe1f83fc90cc23f6e4bdd4ae53a4542bb28edbe050db730960af3
wget: can't connect to remote host (172.17.0.47): Connection refused
```

- `alpine sleep infinity`: a tiny Linux that just stays running so we can run commands in it.
- Inside `cli`, localhost means `cli` itself, so we use web1's address, kept in `IP`. PowerShell: `$IP = docker exec web1 hostname -i`.
- `${IP}`: the curly brackets keep the colon out of the name. PowerShell needs them; they work everywhere.
- **Refused**: the computer answered, but no program waits on port 81. **Already allocated** is the opposite: the door is taken.

## Well-known ports

| Port | Service |
|---|---|
| 22 | SSH |
| 80, 443 | the web: HTTP, HTTPS |
| 5432 | PostgreSQL |
| 3306 | MySQL |
| 6379 | Redis |
| 3000, 8080 | apps while you build them: habits, not rules |

Ports below 1024 are the well-known ones, set aside for standard services.

## TCP and UDP

- **TCP** sets up a connection first and checks everything arrives, in order: the web, SSH, databases.
- **UDP** just sends: no connection, nothing checks it arrived. Faster: DNS lookups, video calls, games.
- TCP port 53 and UDP port 53 are separate ports: the one-program rule is per kind too.

## Send a message over UDP

```bash
docker exec -d box sh -c "nc -lu -p 9999 > /tmp/got.txt"
B=$(docker exec box hostname -i)
docker exec cli sh -c "echo hello | nc -u -w1 $B 9999"
docker exec box cat /tmp/got.txt
```

```
hello
```

- `nc` (netcat) sends and receives raw data. `-lu`: listen, UDP. `-p 9999`: the port. `sh -c "..."` runs the whole line inside `box`, so the file is made there. `-d` keeps the listener in the background.
- The send prints nothing: UDP doesn't confirm anything. `-w1`: give up after one second.
- PowerShell: `$B = docker exec box hostname -i`.

## Beginner mistakes

| You see | Why | Fix |
|---|---|---|
| `Bind for 0.0.0.0:8091 failed: port is already allocated` | another container holds the laptop port | change the left number: `-p 8094:80` |
| `address already in use` | the same, outside Docker | find who holds it (below), or pick another port |
| the next try says the name is already in use | the failed container still exists | `docker rm web4` first |
| changing the right number to fix it | the right side is inside the container | change the left one |
| `Connection refused` | nothing listens on that port | check the port number, and that the program runs |
| `localhost` from inside `cli` doesn't reach web1 | inside a container, localhost is the container itself | use web1's address; see [`../networking-localhost/`](../networking-localhost/) |
| `$IP:81` breaks in PowerShell | PowerShell reads the colon as part of the name | `${IP}:81` |
| plain `curl` in Windows PowerShell | there it's another command | `curl.exe` |
| the UDP send printed nothing | UDP never confirms | read the file in `box` |

**Which program holds my port?** Mac: `lsof -i :8091` (Linux: `sudo lsof -i :8091`). Windows: `netstat -ano | findstr :8091`, the last number is the program's ID.

## On a Mac, Windows and Linux

| | Mac | Windows (PowerShell) | Linux |
|---|---|---|---|
| every `docker` line | as shown | the same | the same (`sudo` if needed) |
| curl | `curl -I localhost:8091` | `curl.exe -I localhost:8091` | as on the Mac |
| keep an address | `IP=$(docker exec web1 hostname -i)` | `$IP = docker exec web1 hostname -i` | as on the Mac |
| who holds a port | `lsof -i :8091` | `netstat -ano \| findstr :8091` | `sudo lsof -i :8091` |

The video was recorded on a Mac, not on Windows: check the PowerShell lines before you rely on them.

## Cheat sheet

| What | How |
|---|---|
| a port | which program, 0 to 65535 |
| `-p 8091:80` | laptop port : container port |
| where a container's ports lead | `docker port web1` |
| port is already allocated | change the left number |
| Connection refused | nothing listens there |
| TCP vs UDP | connection and checks vs just send |

## Clean up

```bash
docker rm -f web1 web2 web3 web4 cli box
```

```
web1
web2
web3
web4
cli
box
```

`-f` removes them even while they run. Use the names you used, so you only remove what you just made. The images stay downloaded.

Next: [localhost vs 127.0.0.1 vs 0.0.0.0: why your app works locally but not in Docker](https://youtu.be/EK-KNtR7OcY), with its commands and outputs in [`../networking-localhost/`](../networking-localhost/). For what `-p` does under the hood, see [`../networking-nat/`](../networking-nat/).
