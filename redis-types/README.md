# Redis, zero to hero: video 3

For the video [Redis data types in 10 minutes: strings, lists, hashes, sets and sorted sets](https://youtu.be/_1OlNS0Af64) (9:12), video 3 of **Redis, zero to hero** ([playlist](https://www.youtube.com/playlist?list=PLYfERCSxRl2I)). Previous video: [every key, counted and deleted](../redis-keys/).

No files to download: everything is typed inside `redis-cli`, so it's the same on Mac, Windows and Linux. Below is every command from the video with the output it printed. Recorded with Redis 8.12.2 (`redis:8.12-alpine`) in Docker on a Mac.

## Before you start

| Step | Command |
|---|---|
| Start the container from video 1 | `docker start rd`, then `docker exec -it rd redis-cli` and `AUTH secret` |
| Start clean | `FLUSHDB` deletes the keys from video 2 (practice containers only) |
| Windows | PowerShell works as is. In Git Bash, put `winpty` in front of `docker exec -it` |

The container in the video is called `rdtypes`. Wherever you see `rdtypes`, type `rd`. A colon in a key name, like `user:1` or `page:views`, is only part of the name.

## Strings: a counter with INCR

```
$ docker exec -it rdtypes redis-cli
127.0.0.1:6379> AUTH secret
OK
127.0.0.1:6379> SET page:views 0
OK
127.0.0.1:6379> INCR page:views
(integer) 1
127.0.0.1:6379> INCRBY page:views 10
(integer) 11
127.0.0.1:6379> GET page:views
"11"
127.0.0.1:6379> SET name Ada
OK
127.0.0.1:6379> INCR name
(error) ERR value is not an integer or out of range
127.0.0.1:6379> SET name Ada Lovelace
(error) ERR syntax error
127.0.0.1:6379> SET name "Ada Lovelace"
OK
```

`INCR` only counts whole numbers. Without quotes, Redis reads `Lovelace` as an extra option to `SET` (like `EX` for expiry), and it isn't one.

## Lists: a job queue with LPUSH and RPOP

```
127.0.0.1:6379> LPUSH jobs email:1
(integer) 1
127.0.0.1:6379> LPUSH jobs email:2
(integer) 2
127.0.0.1:6379> LRANGE jobs 0 -1
1) "email:2"
2) "email:1"
127.0.0.1:6379> RPOP jobs
"email:1"
127.0.0.1:6379> LLEN jobs
(integer) 1
```

`LPUSH` adds on the left, `RPOP` takes from the right, so the oldest job comes out first. `0 -1` means from the first item to the last.

## Hashes: a record (a dictionary) with HSET

```
127.0.0.1:6379> HSET user:1 name Ada city London visits 3
(integer) 3
127.0.0.1:6379> HGET user:1 city
"London"
127.0.0.1:6379> HGETALL user:1
1) "name"
2) "Ada"
3) "city"
4) "London"
5) "visits"
6) "3"
127.0.0.1:6379> HINCRBY user:1 visits 1
(integer) 4
```

`HSET` answers with the number of new fields. `HGETALL` lists field, value, field, value.

## Sets: tags with no duplicates

```
127.0.0.1:6379> SADD tags:post1 redis docker redis
(integer) 2
127.0.0.1:6379> SMEMBERS tags:post1
1) "redis"
2) "docker"
127.0.0.1:6379> SISMEMBER tags:post1 docker
(integer) 1
127.0.0.1:6379> SADD tags:post2 docker linux
(integer) 2
127.0.0.1:6379> SINTER tags:post1 tags:post2
1) "docker"
```

Three values in, two added: the second `redis` was already there. `SISMEMBER` answers 1 for yes, 0 for no. `SINTER` gives what both sets have.

## Sorted sets: a leaderboard with ZADD

```
127.0.0.1:6379> ZADD scores 120 ada 95 ben 140 cy
(integer) 3
127.0.0.1:6379> ZRANGE scores 0 -1 WITHSCORES
1) "ben"
2) "95"
3) "ada"
4) "120"
5) "cy"
6) "140"
127.0.0.1:6379> ZINCRBY scores 30 ben
"125"
127.0.0.1:6379> ZRANGE scores 0 -1 REV WITHSCORES
1) "cy"
2) "140"
3) "ben"
4) "125"
5) "ada"
6) "120"
127.0.0.1:6379> LPUSH scores x
(error) WRONGTYPE Operation against a key holding the wrong kind of value
127.0.0.1:6379> TYPE scores
zset
```

`ZRANGE` lists lowest score first; `REV` turns it into a leaderboard. If you typed the `ZADD` at the start of the video, it answers 0 the second time: already there, which is fine. `zset` is a sorted set, so use the `Z` commands on it.

## Which type should I use?

| You need | Type | Commands |
|---|---|---|
| a count, a value | string | `SET`, `GET`, `INCR` |
| a queue, a to-do list | list | `LPUSH`, `RPOP`, `LRANGE` |
| a record, a dictionary | hash | `HSET`, `HGET`, `HGETALL` |
| unique tags, who liked it | set | `SADD`, `SMEMBERS`, `SINTER` |
| a ranking, a leaderboard | sorted set | `ZADD`, `ZRANGE ... REV` |

Redis 8 also has JSON built in (`JSON.SET`): a later video.

## When you see...

| Message | Means |
|---|---|
| WRONGTYPE Operation against a key | `TYPE key`, then that type's commands |
| ERR value is not an integer or out of range | `INCR` needs a whole number |
| ERR syntax error | quotes around a value with spaces |
| `(integer) 0` from `SADD` | it was already in the set: not an error |
| `(nil)` | no such key, or nothing left to pop |
| `(empty array)` | the key doesn't exist (Redis removes empty lists) |

## Cheat sheet

| Type | Commands |
|---|---|
| string | `SET k v`, `GET k`, `INCR k`, `INCRBY k 10` |
| list | `LPUSH k v`, `RPOP k`, `LRANGE k 0 -1`, `LLEN k` |
| hash | `HSET k f v`, `HGET k f`, `HGETALL k`, `HINCRBY k f 1` |
| set | `SADD k v`, `SMEMBERS k`, `SISMEMBER k v`, `SINTER k1 k2` |
| sorted set | `ZADD k 10 m`, `ZRANGE k 0 -1 REV WITHSCORES`, `ZINCRBY k 5 m` |
| any | `TYPE k` |

k = key, v = value, f = field, m = member.

## Your turn

1. A likes counter: `SET likes 0`, then `INCR` it three times.
2. A to-do queue: `LPUSH` three tasks, `RPOP` the oldest.
3. Yourself as a hash: `HSET me name ... city ...`
4. Your top 3 films: `ZADD films 9 "The Matrix"` (score = your rating). Names with spaces need quotes.

Next: [Redis EXPIRE and TTL: keys that delete themselves](../redis-expire/).
