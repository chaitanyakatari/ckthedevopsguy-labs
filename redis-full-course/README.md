# Redis, zero to hero: the full course

For the video [Redis full course for beginners: Docker, keys, data types, TTL, caching, persistence](https://youtu.be/_NZQQA987tc) (59:21), part of **Redis, zero to hero** ([playlist](https://www.youtube.com/playlist?list=PLYfERCSxRl2I)).

The six Redis lessons in one video, in order, with new cards between them. Everything runs for real in Docker on a Mac with the official `redis:8.12-alpine` image (Redis 8.12.2), with the classic errors made and fixed live. The commands are the same on Mac, Windows and Linux. Each lesson was made as its own video, so "this video" means that lesson, "video one" means lesson 1, and "the next video" means the next lesson. Each lesson's commands and outputs are in its folder below.

## The six lessons

| Lesson | Starts at | What it covers | Lab folder |
|---|---|---|---|
| 1. Run Redis in Docker | [1:39](https://youtu.be/_NZQQA987tc?t=99) | `docker run`, redis-cli with PING, SET and GET, connection refused (the port isn't published), why `-p 6379:6379` opens Redis to your network, NOAUTH, stopping Redis, Windows and Valkey | [`redis-first/`](../redis-first/) |
| 2. Every key | [12:00](https://youtu.be/_NZQQA987tc?t=720) | KEYS and patterns, TYPE and EXISTS, WRONGTYPE, DEL, why `KEYS *` can stall a busy server, SCAN, the 16 databases with SELECT, FLUSHDB and FLUSHALL | [`redis-keys/`](../redis-keys/) |
| 3. Five data types | [21:55](https://youtu.be/_NZQQA987tc?t=1315) | strings and INCR, lists as a job queue, hashes as a record, sets for tags, sorted sets for a leaderboard, and which type to use | [`redis-types/`](../redis-types/) |
| 4. Keys that expire | [30:41](https://youtu.be/_NZQQA987tc?t=1841) | EXPIRE and TTL, what -1 and -2 mean, a plain SET removing the timer (KEEPTTL, PERSIST), HEXPIRE on one field of a hash | [`redis-expire/`](../redis-expire/) |
| 5. A cache, measured | [38:03](https://youtu.be/_NZQQA987tc?t=2283) | a slow app with Redis next to it, timing 2 seconds against 2 milliseconds, cache-aside in three steps, stale data and the TTL fix, Redis or Memcached | [`redis-cache/`](../redis-cache/) |
| 6. Keep your data | [48:10](https://youtu.be/_NZQQA987tc?t=2890) | what `docker restart` keeps and `docker rm` deletes, a volume on `/data` and SAVE, `docker stop` vs `rm -f`, `appendonly yes`, RDB or AOF, MISCONF caused on purpose and fixed | [`redis-persist/`](../redis-persist/) |

The course ends at [58:27](https://youtu.be/_NZQQA987tc?t=3507) with a recap card. All 75 chapters are on YouTube, so you can jump straight to an error.

## The mistakes, with their times

- Lesson 1: connection refused at [4:29](https://youtu.be/_NZQQA987tc?t=269), `-p 6379:6379` open to your whole network at [6:22](https://youtu.be/_NZQQA987tc?t=382), NOAUTH Authentication required at [7:36](https://youtu.be/_NZQQA987tc?t=456).
- Lesson 2: WRONGTYPE Operation against a key at [14:50](https://youtu.be/_NZQQA987tc?t=890), `KEYS *` stalling a busy server at [16:08](https://youtu.be/_NZQQA987tc?t=968).
- Lesson 4: a plain SET removes the expiry at [33:36](https://youtu.be/_NZQQA987tc?t=2016).
- Lesson 5: stale data at [42:58](https://youtu.be/_NZQQA987tc?t=2578), and the TTL fix at [44:13](https://youtu.be/_NZQQA987tc?t=2653).
- Lesson 6: `docker rm` deletes the data at [50:06](https://youtu.be/_NZQQA987tc?t=3006), `rm -f` doesn't save at [52:41](https://youtu.be/_NZQQA987tc?t=3161), MISCONF at [55:14](https://youtu.be/_NZQQA987tc?t=3314).

Every lesson also ends with a "When you see..." card that pairs each error with its fix.

## Your turn

Each lesson ends with a few steps to try yourself. Lesson 4's last step: `EXPIRE cart 100`, `SET cart 5 KEEPTTL`, `TTL cart`. The timer survives the SET.

## Between lessons

- You need Docker: Docker Desktop on a Mac or Windows (open it first), or Docker Engine on Linux. Redis has no official Windows version; in Docker it's the same everywhere.
- Lessons 1 to 4 use the one container from lesson 1, called `rd`, with a password: `AUTH` first in redis-cli. In the video each lesson's container has the lesson's name, like `rdkeys`; you type `rd`.
- Lesson 2's practice keys are in [`redis-keys/`](../redis-keys/). Paste one line at a time in redis-cli, after AUTH.
- Lesson 5 uses its own containers and files (`app.py`, `app_ttl.py`, `price.txt`) from [`redis-cache/`](../redis-cache/), so lesson 1's `rd` can stay.
- Lesson 6 shows its own clean up. When you're done with lessons 1 to 4: `docker rm -f rd`.
