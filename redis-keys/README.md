# Redis, zero to hero: video 2

For the video [Redis: see every key, count them, delete them (and why KEYS * can stall a server)](https://youtu.be/c7u0nWcc5T0) (10:21), video 2 of **Redis, zero to hero** ([playlist](https://www.youtube.com/playlist?list=PLYfERCSxRl2I)). Previous video: [Run Redis in Docker](../redis-first/).

No files to download: everything is typed inside `redis-cli`, so it's the same on Mac, Windows and Linux. Below is every command from the video with the output it printed. Recorded with Redis 8.12.2 (`redis:8.12-alpine`) in Docker on a Mac.

## Before you start

| Step | Command |
|---|---|
| Start the container from video 1 | `docker start rd` (no such container? run the `docker run` line from [video 1](../redis-first/) again) |
| Connect | `docker exec -it rd redis-cli`, then `AUTH secret` (your password) |
| Windows | PowerShell works as is. In Git Bash, put `winpty` in front of `docker exec -it` |

The container in the video is called `rdkeys`. Wherever you see `rdkeys`, type `rd`.

The six practice keys. Paste them one line at a time, Enter after each:

```
SET user:1 Ada
SET user:2 Ben
SET user:3 Cy
SET visits 41
RPUSH queue email:1 email:2
HSET product:1 name Mouse price 19
```

Kept keys from video 1? Your counts will be higher. That's fine.

## Every key, and how many

```
$ docker exec -it rdkeys redis-cli
127.0.0.1:6379> AUTH secret
OK
127.0.0.1:6379> KEYS *
1) "user:3"
2) "queue"
3) "user:1"
4) "visits"
5) "user:2"
6) "product:1"
127.0.0.1:6379> DBSIZE
(integer) 6
```

The order is not the order you made them in. `DBSIZE` counts the keys without listing them.

## Patterns, TYPE and EXISTS

```
127.0.0.1:6379> KEYS user:*
1) "user:3"
2) "user:1"
3) "user:2"
127.0.0.1:6379> TYPE queue
list
127.0.0.1:6379> TYPE product:1
hash
127.0.0.1:6379> EXISTS user:1 nope
(integer) 1
```

`*` means "anything". `EXISTS` answers with a count: of the two keys asked about, one exists.

## WRONGTYPE Operation against a key

```
127.0.0.1:6379> GET queue
(error) WRONGTYPE Operation against a key holding the wrong kind of value
127.0.0.1:6379> LRANGE queue 0 -1
1) "email:1"
2) "email:2"
```

`GET` only reads strings, and `queue` is a list. `TYPE` tells you what a key is; then use that type's command. `0 -1` means from the first item to the last.

## DEL: delete a key

```
127.0.0.1:6379> DEL user:3
(integer) 1
127.0.0.1:6379> DEL user:3
(integer) 0
127.0.0.1:6379> GET user:3
(nil)
127.0.0.1:6379> DEL user:2 visits
(integer) 2
127.0.0.1:6379> DBSIZE
(integer) 3
```

`DEL` returns how many keys it deleted: 0 the second time, because it was already gone. `(nil)` means "no such key", not an error.

## Why KEYS * can stall a busy server

Practice containers only: this makes a million keys.

```
127.0.0.1:6379> EVAL "for i=1,1000000 do redis.call('SET','test:'..i,i) end" 0
(nil)
(1.08s)
127.0.0.1:6379> DBSIZE
(integer) 1000006
127.0.0.1:6379> KEYS nothing*
(empty array)
127.0.0.1:6379> SLOWLOG GET 1
1) 1) (integer) 1
   2) (integer) 1797611839
   3) (integer) 59099
   4) 1) "KEYS"
      2) "nothing*"
   5) "127.0.0.1:36066"
   6) ""
   7) (integer) 2
   8) (integer) 58692
```

No key matches `nothing*`, but `KEYS` still had to look at all million. The third field is how long it took, in microseconds: 59099, about 59 ms. Redis runs one command at a time, so every other client waited that long.

## SCAN: the safe way on a busy server

```
127.0.0.1:6379> SCAN 0
1) "589824"
2)  1) "test:27152"
    2) "test:893386"
    3) "test:555731"
    4) "test:501689"
    5) "test:851318"
    6) "test:42181"
    7) "test:880106"
    8) "test:935889"
    9) "test:991440"
   10) "test:813616"
   11) "test:326009"
127.0.0.1:6379> SCAN 0 MATCH test:42* COUNT 1000
1) "803328"
2)  1) "test:42181"
    2) "test:42589"
    3) "test:429187"
    4) "test:42928"
    5) "test:429039"
    6) "test:420783"
    7) "test:423544"
    8) "test:427981"
    9) "test:423585"
   10) "test:428731"
   11) "test:426803"
   12) "test:428934"
   13) "test:42715"
127.0.0.1:6379> FLUSHDB
OK
127.0.0.1:6379> DBSIZE
(integer) 0
```

`SCAN` returns a cursor (the first line) and a few keys. Call `SCAN` again with that cursor, and keep going until the cursor comes back as `0`. Other clients get their turn between calls. `MATCH` filters by pattern, and `COUNT 1000` means look at about a thousand keys in this call. SCAN can return a key twice; that's allowed. `FLUSHDB` cleans up the million keys.

## 16 databases: SELECT, FLUSHDB and FLUSHALL

The six practice keys were put back first: paste them again if you flushed yours.

```
127.0.0.1:6379> SELECT 1
OK
127.0.0.1:6379[1]> KEYS *
(empty array)
127.0.0.1:6379[1]> SET note hello
OK
127.0.0.1:6379[1]> SELECT 0
OK
127.0.0.1:6379> INFO keyspace
# Keyspace
db0:keys=6,expires=0,avg_ttl=0,subexpiry=0
db1:keys=1,expires=0,avg_ttl=0,subexpiry=0
127.0.0.1:6379> FLUSHDB
OK
127.0.0.1:6379> INFO keyspace
# Keyspace
db1:keys=1,expires=0,avg_ttl=0,subexpiry=0
127.0.0.1:6379> FLUSHALL
OK
127.0.0.1:6379> INFO keyspace
# Keyspace
127.0.0.1:6379> SELECT 16
(error) ERR DB index is out of range
```

One Redis has 16 databases by default, numbered 0 to 15. The prompt shows `[1]` when you're not in database 0. `FLUSHDB` empties only the one you're in; `FLUSHALL` empties all 16. Neither asks "are you sure", and there's no undo.

## When you see...

| Message | Means |
|---|---|
| WRONGTYPE Operation against a key | `TYPE key`, then that type's command |
| `(nil)` | the key doesn't exist: not an error |
| `(empty array)` | no key matches, or you're in another database |
| ERR DB index is out of range | databases are 0 to 15 |
| NOAUTH Authentication required | `AUTH yourpassword` first |
| a slow app while `KEYS *` runs | use `SCAN` on servers others use |

## Cheat sheet

| Job | Commands |
|---|---|
| list | `KEYS *`, `KEYS user:*`, `SCAN 0`, `SCAN 0 MATCH user:*` |
| count | `DBSIZE`, `INFO keyspace` |
| check | `TYPE key`, `EXISTS key` |
| delete | `DEL key`, `DEL key1 key2` |
| databases | `SELECT 1` (0 to 15 by default) |
| empty | `FLUSHDB` (this database), `FLUSHALL` (all 16, no undo) |

`KEYS` on your laptop, `SCAN` on a shared server. Flush only what you can lose.

## Your turn

1. Add the six practice keys, then `KEYS *` and `DBSIZE`.
2. `GET queue`: see WRONGTYPE, then `TYPE queue`.
3. `SELECT 2`, `SET mine yes`, `SELECT 0`, `INFO keyspace`.
4. `DEL user:1`, `FLUSHDB`, then `INFO keyspace`: db2 is still there.

Next: [Redis data types: strings, lists, hashes, sets and sorted sets](../redis-types/).
