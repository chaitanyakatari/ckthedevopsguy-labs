# Redis cache in front of a slow app (cache-aside, with a TTL)

For the video [Why your app is slow, and the Redis cache that fixes it (measured)](https://youtu.be/eMd4PzRUmEI) (10:58), video 5 of **Redis, zero to hero** ([playlist](https://www.youtube.com/playlist?list=PLYfERCSxRl2I)). Previous video: [Redis EXPIRE and TTL](../redis-expire/).

- `app.py`: a tiny Python app. Its "database" is `price.txt`, and every read takes 2 seconds on purpose. It asks Redis first; on a miss it reads the database and saves the answer in Redis.
- `app_ttl.py`: the same app with one change: the cached price expires after 60 seconds (`ex=60`).
- `price.txt`: the price in the "database".

Run it (Docker Desktop on Mac or Windows, or Docker on Linux), from this folder:

```
docker network create rdcachenet
docker run -d --name rdcache --network rdcachenet redis:8.12-alpine --requirepass secret
docker run -d --name rdcacheapp --network rdcachenet -v "$PWD":/app -w /app python:3.13-alpine sleep infinity
docker exec rdcacheapp pip install redis
docker exec rdcacheapp python app.py
docker exec rdcacheapp sh -c "echo 25 > price.txt"
docker exec -it rdcache redis-cli -a secret DEL price
docker exec rdcacheapp python app_ttl.py
```

Windows PowerShell: write `-v ${PWD}:/app` instead of `-v "$PWD":/app`.

Before `app_ttl.py`, delete the price key that `app.py` cached (it has no expiry), or `app_ttl.py` keeps reading that old copy.

## What you should see

Recorded with Redis 8.12.2 (`redis:8.12-alpine`) and `python:3.13-alpine` in Docker on a Mac. Your times will be a little different.

`pip install redis` ends with `Successfully installed redis-8.2.1` and a warning about running pip as root. That warning is harmless inside a throwaway container.

First run (a miss: Redis is empty, so the app reads the slow database), then a second run (a hit):

```
$ docker exec rdcacheapp python app.py
Price: 19 (from the database)
Took 2006 ms
$ docker exec rdcacheapp python app.py
Price: 19 (from Redis)
Took 2 ms
```

Look inside Redis (`docker exec -it rdcache redis-cli`, then `AUTH secret`):

```
127.0.0.1:6379> GET price
"19"
127.0.0.1:6379> TTL price
(integer) -1
```

`-1` means the copy never expires. Change the price in the database, and the app keeps showing the old one:

```
$ docker exec rdcacheapp sh -c "echo 25 > price.txt"
$ docker exec rdcacheapp cat price.txt
25
$ docker exec rdcacheapp python app.py
Price: 19 (from Redis)
Took 2 ms
```

Delete the cached copy (`DEL price` in redis-cli prints `(integer) 1`), and the next run reads the database again:

```
$ docker exec rdcacheapp python app.py
Price: 25 (from the database)
Took 2004 ms
```

The only change in `app_ttl.py`:

```
$ docker exec rdcacheapp diff app.py app_ttl.py
--- app.py
+++ app_ttl.py
@@ -13,7 +13,7 @@
     if price is not None:
         return price + " (from Redis)"
     price = from_database()
-    r.set("price", price)
+    r.set("price", price, ex=60)
     return price + " (from the database)"

 start = time.time()
```

With `DEL price` done first, `app_ttl.py` caches the price for 60 seconds:

```
$ docker exec rdcacheapp python app_ttl.py
Price: 25 (from the database)
Took 2008 ms
$ docker exec rdcacheapp python app_ttl.py
Price: 25 (from Redis)
Took 2 ms
$ docker exec rdcacheapp sh -c "echo 30 > price.txt"
$ docker exec rdcacheapp python app_ttl.py
Price: 25 (from Redis)
Took 3 ms
```

60 seconds later the copy has expired by itself:

```
$ docker exec rdcacheapp python app_ttl.py
Price: 30 (from the database)
Took 2005 ms
```

Clean up:

```
docker rm -f rdcache rdcacheapp
docker network rm rdcachenet
```

Next: [Where did my Redis data go? Docker volumes, RDB, AOF and the MISCONF error](../redis-persist/).
