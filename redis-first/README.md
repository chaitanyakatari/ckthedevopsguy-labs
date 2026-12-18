# Redis, zero to hero: video 1

For the video [Could not connect to Redis at 127.0.0.1:6379? Run Redis in Docker, the right way](https://youtu.be/dlT6KEOFhvk) (11:45), the first video of **Redis, zero to hero** ([playlist](https://www.youtube.com/playlist?list=PLYfERCSxRl2I)).

No files to download: this lesson is docker and redis-cli commands only. Below is every command from the video with the output it printed. Container IDs and log times are different on every run.

Recorded on a Mac with Docker Desktop and the official `redis:8.12-alpine` image (Redis 8.12.2). The commands are the same on Mac, Windows and Linux (see [the end](#windows-and-linux)).

## The words

| Word | Meaning |
|---|---|
| Redis | a database that keeps keys and values in memory: fast, used as a cache, for sessions, for queues |
| `redis-server` | the Redis program itself |
| `redis-cli` | the command you type to talk to Redis |
| container | a running copy of an image, with its own network |
| `-p` | publish a port: a door from your computer into the container |
| `127.0.0.1` | "this machine". Inside a container, that's the container |

## Run Redis

```
$ docker run -d --name rd --hostname ckthedevopsguy \
> redis:8.12-alpine
b05adcb53cd6eed28898e32d5b1c22333630d381dbe58609b54cd8e6a083cab8
$ docker logs rd
...
1:M 18 Dec 2026 16:03:12.053 * Server initialized
1:M 18 Dec 2026 16:03:12.053 * Ready to accept connections tcp
1:M 18 Dec 2026 16:03:12.053 # WARNING: Redis does not require authentication and is not protected by network restrictions. Redis will accept connections from any IP address on any network interface.
$ docker port rd
$
```

`-d` runs it in the background, and the long line is the container ID. "Ready to accept connections" means Redis is up. `docker port rd` prints nothing: no port is published yet. (`--hostname ckthedevopsguy` only names the container's machine; you can leave it out.)

## PING, SET and GET

```
$ docker exec -it rd redis-cli
127.0.0.1:6379> PING
PONG
127.0.0.1:6379> SET greeting hello
OK
127.0.0.1:6379> GET greeting
"hello"
127.0.0.1:6379> GET nothing
(nil)
127.0.0.1:6379> quit
```

`docker exec` runs `redis-cli` inside the container, so it can reach Redis. `(nil)` means there is no key with that name.

## Connection refused: the port isn't published

From your computer (here, a throwaway redis-cli container on the host's network):

```
$ docker run --rm --network host redis:8.12-alpine redis-cli PING
Could not connect to Redis at 127.0.0.1:6379: Connection refused
```

Two different `127.0.0.1`: inside the container it's the container, where Redis is. On your computer it's your computer, and nothing is on port 6379 there. Publish the port:

```
$ docker rm -f rd
rd
$ docker run -d --name rd --hostname ckthedevopsguy \
> -p 6379:6379 redis:8.12-alpine
275b43b1675cf6f40294b6e1f3df032792d28958d094b6f8d49bc10f30952795
$ docker port rd
6379/tcp -> 0.0.0.0:6379
6379/tcp -> [::]:6379
$ docker run --rm --network host redis:8.12-alpine redis-cli PING
PONG
```

`--network host` on Docker Desktop needs version 4.34 or later, signed in, with Settings, Resources, Network, Enable host networking turned on. If you have `redis-cli` installed on your computer, plain `redis-cli PING` does the same test.

## -p 6379:6379 opens Redis to your whole network

```
$ docker port rd
6379/tcp -> 0.0.0.0:6379
6379/tcp -> [::]:6379
$ docker exec -it rd redis-cli CONFIG GET protected-mode
1) "protected-mode"
2) "no"
```

`0.0.0.0` and `[::]` mean every network your computer is on, and this image runs with protected mode off, with no password. Anyone on the same Wi-Fi can read and change your data. Lock it: `127.0.0.1` in front of the port, and a password.

```
$ docker rm -f rd
rd
$ docker run -d --name rd --hostname ckthedevopsguy \
> -p 127.0.0.1:6379:6379 redis:8.12-alpine --requirepass secret
8a5aebfa3dba790f58ae4ae37e55c37a99fcb373d879eb8c63d44b33e6a64ec1
$ docker port rd
6379/tcp -> 127.0.0.1:6379
```

Use your own password instead of `secret`.

## NOAUTH Authentication required

```
$ docker exec -it rd redis-cli
127.0.0.1:6379> PING
(error) NOAUTH Authentication required.
127.0.0.1:6379> AUTH wrong
(error) WRONGPASS invalid username-password pair or user is disabled.
127.0.0.1:6379> AUTH secret
OK
127.0.0.1:6379> PING
PONG
127.0.0.1:6379> SET greeting hello
OK
127.0.0.1:6379> quit
$ docker exec -it rd redis-cli -a secret
Warning: Using a password with '-a' or '-u' option on the command line interface may not be safe.
127.0.0.1:6379> quit
$ docker exec rd redis-server --version
Redis server v=8.12.2 sha=00000000:1 malloc=jemalloc-5.3.0 bits=64 build=6f9be8675a95dee
```

`AUTH` logs you in for that redis-cli session only. `-a` works too, with a warning. To skip the warning: `docker exec -e REDISCLI_AUTH=secret -it rd redis-cli`.

## How do I stop Redis?

```
$ docker stop rd
rd
$ docker logs rd
...
1:signal-handler (1797174172) Received SIGTERM scheduling shutdown...
1:M 13 Dec 2026 15:02:52.300 * User requested shutdown...
1:M 13 Dec 2026 15:02:52.300 * Saving the final RDB snapshot before exiting.
1:M 13 Dec 2026 15:02:52.304 * BGSAVE done, 1 keys saved, 0 keys skipped, 110 bytes written.
1:M 13 Dec 2026 15:02:52.307 * DB saved on disk
1:M 13 Dec 2026 15:02:52.307 # Redis is now ready to exit, bye bye...
$ docker start rd
rd
$ docker exec -it rd redis-cli -a secret GET greeting
Warning: Using a password with '-a' or '-u' option on the command line interface may not be safe.
"hello"
```

On a normal stop Redis saves a snapshot, so `docker start rd` brings your keys back. `docker rm` deletes the container and the data in it.

## When you see...

| Message | Fix |
|---|---|
| Cannot connect to the Docker daemon | open Docker Desktop first |
| Could not connect to Redis at 127.0.0.1:6379: Connection refused | `docker run` with `-p 127.0.0.1:6379:6379` |
| NOAUTH Authentication required | `AUTH yourpassword`, or `redis-cli -a` |
| WRONGPASS invalid username-password pair | the password from `--requirepass` |
| port is already allocated | `-p 127.0.0.1:6380:6379`, then use port 6380 from your computer (`docker exec` is unchanged) |
| name "/rd" is already in use | `docker start rd`, or `docker rm -f rd` |
| WARNING: Redis does not require authentication | add `--requirepass` |

## Cheat sheet

| Command | What |
|---|---|
| `docker run -d --name rd -p 127.0.0.1:6379:6379 redis:8.12-alpine --requirepass secret` | run Redis, locked |
| `docker exec -it rd redis-cli` then `AUTH secret` | connect |
| `PING`, `SET greeting hello`, `GET greeting`, `quit` | try it |
| `docker exec rd redis-server --version` | the version |
| `docker stop rd` / `docker start rd` | stop and start, keys kept |
| `docker logs rd` | the logs |
| `docker rm -f rd` | clean up |

## Windows and Linux

- **Windows:** there is no official Redis for Windows. Use Docker Desktop, exactly like this, or WSL. In PowerShell type each command on one line, or end a line with a backtick instead of a backslash. In Git Bash, put `winpty` in front of `docker exec -it`.
- **Linux:** put `sudo` in front of `docker`, or add yourself to the `docker` group. If Redis is already installed, stop it first so port 6379 is free: `sudo systemctl stop redis-server` (on Fedora the service is called `redis`).

Next: [every key in Redis: see, count, delete](../redis-keys/).
