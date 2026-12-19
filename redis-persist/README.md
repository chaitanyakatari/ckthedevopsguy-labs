# Redis, zero to hero: video 6 (the last lesson)

For the video [Where did my Redis data go? Docker volumes, RDB, AOF and the MISCONF error](https://youtu.be/UnPzClan3zg) (12:35), video 6 of **Redis, zero to hero** ([playlist](https://www.youtube.com/playlist?list=PLYfERCSxRl2I)). Previous video: [the Redis cache](../redis-cache/).

No files to download: it's all `docker` commands, the same on Mac, Windows and Linux. Below is every command from the video with the output it printed. Recorded with Redis 8.12.2 (`redis:8.12-alpine`) in Docker on a Mac. Each `docker run -d` prints a long container ID; yours will be different.

## Before you start

| Step | Command |
|---|---|
| My names | container `rdpersist`, volumes `rdpersistdata` and `rdpersistaof` |
| `-e REDISCLI_AUTH=secret` | hands the password to `redis-cli` inside the container, so `docker exec rdpersist redis-cli SET ...` logs in for you (fine for practice) |
| `redis-cli GET` | with `-it` you see `(nil)`; without it, an empty line |
| "name already in use"? | `docker rm -f rdpersist`, then run it again |
| Windows | PowerShell: type each command on one line, without the `\`. Git Bash: `winpty docker exec -it ...` |
| Linux | put `sudo` in front of `docker` if you get "permission denied" |

Practice only: this lesson deletes containers and volumes.

## docker restart keeps it, docker rm deletes it

```
$ docker run -d --name rdpersist -e REDISCLI_AUTH=secret \
  redis:8.12-alpine --requirepass secret
$ docker exec rdpersist redis-cli SET name Ada
OK
$ docker restart rdpersist
rdpersist
$ docker exec -it rdpersist redis-cli GET name
"Ada"
$ docker rm -f rdpersist
rdpersist
$ docker run -d --name rdpersist -e REDISCLI_AUTH=secret \
  redis:8.12-alpine --requirepass secret
$ docker exec -it rdpersist redis-cli GET name
(nil)
```

Restart keeps the same container and its disk. `docker rm` deletes the container and its disk with it.

## A volume on /data, and SAVE

```
$ docker run -d --name rdpersist -e REDISCLI_AUTH=secret \
  -v rdpersistdata:/data redis:8.12-alpine --requirepass secret
$ docker exec rdpersist redis-cli SET name Ada
OK
$ docker rm -f rdpersist
rdpersist
$ docker run -d --name rdpersist -e REDISCLI_AUTH=secret \
  -v rdpersistdata:/data redis:8.12-alpine --requirepass secret
$ docker exec -it rdpersist redis-cli GET name
(nil)
```

`(nil)` even with a volume: Redis keeps data in memory and only writes a snapshot now and then (by default after an hour if 1 key changed, after 5 minutes if 100 did, after a minute if 10000 did). `rm -f` killed it before that. Save by hand:

```
$ docker exec rdpersist redis-cli SET name Ada
OK
$ docker exec rdpersist redis-cli SAVE
OK
$ docker exec rdpersist ls /data
dump.rdb
$ docker rm -f rdpersist
rdpersist
$ docker run -d --name rdpersist -e REDISCLI_AUTH=secret \
  -v rdpersistdata:/data redis:8.12-alpine --requirepass secret
$ docker exec -it rdpersist redis-cli GET name
"Ada"
```

## docker stop saves, rm -f doesn't

```
$ docker exec rdpersist redis-cli SET city Paris
OK
$ docker stop rdpersist
rdpersist
$ docker logs --tail 5 rdpersist
1:M 18 Dec 2026 20:17:35.871 * User requested shutdown...
1:M 18 Dec 2026 20:17:35.871 * Saving the final RDB snapshot before exiting.
1:M 18 Dec 2026 20:17:35.871 * BGSAVE done, 2 keys saved, 0 keys skipped, 116 bytes written.
1:M 18 Dec 2026 20:17:35.873 * DB saved on disk
1:M 18 Dec 2026 20:17:35.873 # Redis is now ready to exit, bye bye...
$ docker rm rdpersist
rdpersist
$ docker run -d --name rdpersist -e REDISCLI_AUTH=secret \
  -v rdpersistdata:/data redis:8.12-alpine --requirepass secret
$ docker exec -it rdpersist redis-cli GET city
"Paris"
```

## appendonly yes: every write, kept

```
$ docker run -d --name rdpersist -e REDISCLI_AUTH=secret \
  -v rdpersistaof:/data redis:8.12-alpine --requirepass secret --appendonly yes
$ docker exec rdpersist redis-cli SET name Ada
OK
$ docker exec rdpersist ls /data/appendonlydir
appendonly.aof.1.base.rdb
appendonly.aof.1.incr.aof
appendonly.aof.manifest
$ docker rm -f rdpersist
rdpersist
$ docker run -d --name rdpersist -e REDISCLI_AUTH=secret \
  -v rdpersistaof:/data redis:8.12-alpine --requirepass secret --appendonly yes
$ docker exec -it rdpersist redis-cli GET name
"Ada"
```

No SAVE, no stop, and the key survived `rm -f`. Run it with `--appendonly yes` again, or Redis ignores those files. By default the file is flushed to disk every second.

## RDB or AOF?

| | |
|---|---|
| RDB (the default) | a snapshot now and then: small file, fast start; you lose what changed since the last one |
| AOF (`--appendonly yes`) | every write, flushed every second: you lose about a second at most |
| a pure cache | no volume or AOF needed: the app fetches the data again |
| either way | a volume on `/data`, and `docker stop` before `docker rm` |

## MISCONF: caused on purpose, then fixed

`:ro` makes the volume read-only, a stand-in for a full disk or a folder Redis can't write to.

```
$ docker run -d --name rdpersist -e REDISCLI_AUTH=secret \
  -v rdpersistdata:/data:ro redis:8.12-alpine --requirepass secret
$ docker exec rdpersist redis-cli SET a 1
OK
$ docker exec rdpersist redis-cli BGSAVE
Background saving started
$ docker exec rdpersist redis-cli SET b 2
MISCONF Redis is configured to save RDB snapshots, but it's currently unable to persist to disk. Commands that may modify the data set are disabled, because this instance is configured to report errors during writes if RDB snapshotting fails (stop-writes-on-bgsave-error option). Please check the Redis logs for details about the RDB error.
$ docker exec rdpersist redis-cli GET a
1
$ docker logs --tail 3 rdpersist
1:M 18 Dec 2026 21:58:02.435 * Background saving started by pid 45
45:C 18 Dec 2026 21:58:02.435 # Failed opening the temp RDB file temp-45.rdb (in server root dir /data) for saving: Read-only file system
1:M 18 Dec 2026 21:58:02.467 # Background saving error
```

Reads still work; writes are blocked. The fix is the disk, not Redis:

```
$ docker rm -f rdpersist
rdpersist
$ docker run -d --name rdpersist -e REDISCLI_AUTH=secret \
  -v rdpersistdata:/data redis:8.12-alpine --requirepass secret
$ docker exec rdpersist redis-cli SET b 2
OK
$ docker exec rdpersist redis-cli BGSAVE
Background saving started
$ docker logs --tail 1 rdpersist
1:M 18 Dec 2026 21:59:30.199 * Background saving terminated with success
```

Don't "fix" MISCONF with `stop-writes-on-bgsave-error no`: writes come back, but none of them reach the disk.

## When you see...

| You see | Why, and the fix |
|---|---|
| `MISCONF Redis is configured to save RDB snapshots` | `docker logs`: the reason is on the last lines |
| `Read-only file system` | a `:ro` volume, or a read-only disk |
| `(nil)` after `docker rm` | no volume on `/data`: add `-v name:/data` |
| `(nil)` even with a volume | killed before a save: `SAVE`, `docker stop`, or `--appendonly yes` |
| advice to set `stop-writes-on-bgsave-error` to `no` | hides MISCONF while saves still fail: fix the disk |

## Cheat sheet

| | |
|---|---|
| volume | `docker run -d --name rdpersist -e REDISCLI_AUTH=secret -v rdpersistdata:/data redis:8.12-alpine --requirepass secret` |
| AOF | `... redis:8.12-alpine --requirepass secret --appendonly yes` |
| save now | `docker exec rdpersist redis-cli SAVE` (`BGSAVE`: in the background) |
| see files | `docker exec rdpersist ls /data` |
| stop safely | `docker stop rdpersist`, then `docker rm rdpersist` |
| MISCONF | `docker logs --tail 3 rdpersist`, then fix the disk |

## Your turn

0. Start clean: `docker rm -f rdpersist`, then `docker volume rm rdpersistdata rdpersistaof`.
1. No volume: `SET`, `docker restart`, `GET`; then `docker rm -f`, run, `GET`.
2. A volume: `SET`, `docker rm -f`, run, `GET`. Why `(nil)`?
3. `SET`, `SAVE`, `docker rm -f`, run, `GET`.
4. `--appendonly yes`: `SET`, `docker rm -f`, run, `GET`.

Clean up at the end the same way as step 0.

That's the whole course: Docker, keys, data types, expiry, a cache, and data that survives. Every lesson is in the [playlist](https://www.youtube.com/playlist?list=PLYfERCSxRl2I). All six in one video: [the full course](https://youtu.be/_NZQQA987tc), with start times in [`redis-full-course/`](../redis-full-course/).
