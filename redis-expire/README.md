# Redis, zero to hero: video 4

For the video [Redis EXPIRE and TTL: keys that delete themselves (TTL -1 vs -2 explained)](https://youtu.be/5Vq8MmFHLrM) (7:34), video 4 of **Redis, zero to hero** ([playlist](https://www.youtube.com/playlist?list=PLYfERCSxRl2I)). Previous video: [Redis data types](../redis-types/).

No files to download: everything is typed inside `redis-cli`, so it's the same on Mac, Windows and Linux. Below is every command from the video with the output it printed. Recorded with Redis 8.12.2 (`redis:8.12-alpine`) in Docker on a Mac. Your TTL numbers will be a little different: they count down while you type.

## Before you start

| Step | Command |
|---|---|
| Start the container from video 1 | `docker start rd`, then `docker exec -it rd redis-cli` and `AUTH secret` |
| Why expire? | login codes, sessions, cached pages: data that should go away on its own |
| Windows | PowerShell works as is. In Git Bash, put `winpty` in front of `docker exec -it` |
| Linux | put `sudo` in front of `docker` if you get "permission denied" |

The container in the video is called `rdexpire`. Wherever you see `rdexpire`, type `rd`.

## A login code that deletes itself

```
$ docker exec -it rdexpire redis-cli
127.0.0.1:6379> AUTH secret
OK
127.0.0.1:6379> SET code 4821 EX 15
OK
127.0.0.1:6379> TTL code
(integer) 7
127.0.0.1:6379> GET code
(nil)
```

`EX 15` means "delete this in 15 seconds". `TTL` (time to live) shows the seconds left. Once it runs out, `GET` finds nothing.

## EXPIRE and TTL: -1 and -2

```
127.0.0.1:6379> SET name Ada
OK
127.0.0.1:6379> TTL name
(integer) -1
127.0.0.1:6379> TTL nothing
(integer) -2
127.0.0.1:6379> EXPIRE name 10
(integer) 1
127.0.0.1:6379> GET name
(nil)
127.0.0.1:6379> TTL name
(integer) -2
```

- `-1`: the key exists and never expires.
- `-2`: there is no such key (or it just expired).
- `EXPIRE` adds a timer to a key that already exists. It answers 1 when it worked, 0 when there was no such key.

## A plain SET removes the expiry (KEEPTTL, PERSIST)

```
127.0.0.1:6379> SET session abc EX 100
OK
127.0.0.1:6379> TTL session
(integer) 93
127.0.0.1:6379> SET session xyz
OK
127.0.0.1:6379> TTL session
(integer) -1
127.0.0.1:6379> EXPIRE session 100
(integer) 1
127.0.0.1:6379> SET session def KEEPTTL
OK
127.0.0.1:6379> TTL session
(integer) 83
127.0.0.1:6379> PERSIST session
(integer) 1
127.0.0.1:6379> TTL session
(integer) -1
```

This is the trap: overwriting a key with a plain `SET` silently drops its timer, so the session now lives forever. `KEEPTTL` changes the value and keeps the timer. `PERSIST` removes the timer on purpose.

## Expire one field of a hash: HEXPIRE

```
127.0.0.1:6379> DEL user:1
(integer) 0
127.0.0.1:6379> HSET user:1 name Ada token t1
(integer) 2
127.0.0.1:6379> HEXPIRE user:1 10 FIELDS 1 token
1) (integer) 1
127.0.0.1:6379> HGETALL user:1
1) "name"
2) "Ada"
127.0.0.1:6379> HTTL user:1 FIELDS 1 name
1) (integer) -1
```

`HEXPIRE` puts a timer on one field, not the whole key: ten seconds later the `token` is gone and `name` stays. `HTTL` is `TTL` for fields. `HEXPIRE` needs Redis 7.4 or newer.

## What TTL tells you

| TTL answers | Means |
|---|---|
| a number, like `93` | seconds left before the key is deleted |
| `-1` | the key exists and never expires |
| `-2` | no such key, or it already expired |

`EX`, `EXPIRE` and `TTL` work in seconds; `PX`, `PEXPIRE` and `PTTL` do the same in milliseconds.

## When you see...

| Message | Means |
|---|---|
| TTL -1 on a key that should expire | a plain SET removed it: `SET ... KEEPTTL` |
| TTL -2 | the key doesn't exist, or it expired |
| `EXPIRE` returns 0 | no such key: nothing to time |
| ERR invalid expire time in 'set' command | `EX` needs a number above 0 |
| HEXPIRE: unknown command | needs Redis 7.4 or newer |
| `EXPIRE key 0` | deletes the key at once (`SET ... EX 0` is the error) |

## Cheat sheet

| Do this | Command |
|---|---|
| set + timer | `SET code 4821 EX 60` |
| add a timer | `EXPIRE key 60` |
| time left | `TTL key` (-1 forever, -2 no key) |
| keep timer | `SET key value KEEPTTL` |
| remove timer | `PERSIST key` |
| one hash field | `HEXPIRE key 60 FIELDS 1 field`, `HTTL key FIELDS 1 field` |

A plain `SET` removes the timer. Always.

## Your turn

1. `SET otp 1234 EX 20`, then `TTL otp` a few times and watch it count down.
2. After 20 seconds: `GET otp` and `TTL otp` (you should see `(nil)` and `-2`).
3. Catch the trap: `SET cart 3 EX 100`, `SET cart 4`, `TTL cart`. Is it -1?
4. Give it a timer again and keep it: `EXPIRE cart 100`, `SET cart 5 KEEPTTL`, `TTL cart`. The timer survives the SET.

Next: [Why your app is slow, and the Redis cache that fixes it](../redis-cache/).
