# CMD vs ENTRYPOINT: PID 1 and signals, shown live

🎬 Watch the video: https://youtu.be/VtSZ_VvzyHg

Part of **Docker, hands-on** (start with the first: [what a container really is](https://youtu.be/r0YqNTYSJcs)).
`time docker stop -t 5` takes a bit over five seconds, the logs show no goodbye, and the exit code is `137`: the app was
killed with SIGKILL. We find out why: shell form vs exec form, who is PID 1, how ENTRYPOINT and CMD share the work, an
entrypoint script without `exec`, `--init`, `STOPSIGNAL`, and how long `docker stop` really waits.

Recorded with **Docker Desktop on an Apple silicon Mac** (linux/arm64), Docker 29.9.3, `alpine:3.22`, `busybox:1.37`.
IDs, digests, child PIDs and stop times change on every run: compare PID 1, messages and exit codes, not hashes.

## What you need
- Docker (Docker Desktop or Docker Engine on Linux).
- Internet access: the first build pulls `golang:1.27` and `alpine:3.22`, and `busybox:1.37` is pulled on first run.
- `time` is the shell's: zsh prints `... 5.155 total`, bash prints `real 0m5.155s`. Same number.

## The files
| File | What it is |
|---|---|
| [base/](base) | `ck-dk5-sig:base`: a multi-stage build, `golang:1.27` then `alpine:3.22` with `/usr/local/bin/orders-api` |
| [base/main.go](base/main.go) | orders-api: prints its PID and arguments, then waits. On SIGTERM or SIGINT it logs `got <signal> - shutting down cleanly` and exits 0. It doesn't open a port: `--port` is only an argument it prints |
| [orders/Dockerfile](orders/Dockerfile) | mistake 1: `CMD orders-api --port 8080 \| tee /tmp/orders.log` (shell form) |
| [orders/Dockerfile.script](orders/Dockerfile.script) | `ENTRYPOINT ["docker-entrypoint.sh"]` + `CMD ["--port", "8080"]` |
| [orders/docker-entrypoint.sh](orders/docker-entrypoint.sh) | mistake 2: runs `orders-api "$@"` without `exec` |
| [orders/Dockerfile.int](orders/Dockerfile.int) | `ENTRYPOINT ["orders-api"]` + `STOPSIGNAL SIGINT` |
| [fixed/1-exec/Dockerfile](fixed/1-exec/Dockerfile) | the fix for mistake 1: exec form |
| [fixed/2-script/docker-entrypoint.sh](fixed/2-script/docker-entrypoint.sh) | the fix for mistake 2: `exec orders-api "$@"` |

Every Dockerfile in `orders/` starts `FROM ck-dk5-sig:base`, so build the base first (off camera in the video):
```bash
docker build -t ck-dk5-sig:base base
cd orders
```
Everything below runs from `orders/`, as in the video. The fixes are applied with `cp`, which changes files in
`orders/`: `git checkout orders` puts them back.

## Mistake 1: shell form, sh is PID 1
```bash
cat Dockerfile
docker build -q -t ck-dk5-sig:v1 .
docker run -d --name ck-dk5-app ck-dk5-sig:v1
docker logs ck-dk5-app
docker exec ck-dk5-app ps -o pid,args
docker inspect -f "{{json .Config.Cmd}}" ck-dk5-sig:v1
time docker stop -t 5 ck-dk5-app
docker inspect -f "{{.State.ExitCode}}" ck-dk5-app
```
The logs say `started, PID 7` (in the video; the number varies): not PID 1. `ps` shows PID 1 is `/bin/sh -c orders-api --port 8080 | tee /tmp/orders.log`,
with `orders-api` and `tee` as its children, and Docker stored the command as
`["/bin/sh","-c","orders-api --port 8080 | tee /tmp/orders.log"]`. Docker's docs: the shell form of CMD "is wrapped in
/bin/sh -c". `docker stop` sends SIGTERM to PID 1, the shell. PID 1 only gets the signals it has a handler for, and this
shell has none for SIGTERM, so the kernel drops it and the app never hears it. After the 5 s grace period: SIGKILL,
`5.221 total` and exit code `137`. When PID 1 dies, the kernel ends every other process in the container too.

One catch, to be precise:
```bash
docker run -d --name ck-dk5-plain ck-dk5-sig:base sh -c "orders-api --port 8080"
docker exec ck-dk5-plain ps -o pid,args
```
PID 1 is `orders-api --port 8080`. With a single plain command and no pipe, this shell (BusyBox sh in alpine) replaced
itself with the program. That's the shell's choice, not something Docker promises: with the pipe it stayed. Don't rely on it.

The fix, exec form:
```bash
diff --color=always Dockerfile ../fixed/1-exec/Dockerfile
cp ../fixed/1-exec/Dockerfile Dockerfile
docker build -q -t ck-dk5-sig:v1 .
docker rm -f ck-dk5-app
docker run -d --name ck-dk5-app ck-dk5-sig:v1
docker exec ck-dk5-app ps -o pid,args
time docker stop -t 5 ck-dk5-app
docker logs ck-dk5-app
docker inspect -f "{{.State.ExitCode}}" ck-dk5-app
```
`ENTRYPOINT ["orders-api"]` + `CMD ["--port", "8080"]`: JSON arrays, no shell, and no pipe into tee (the app writes to
standard output, and `docker logs` keeps it). PID 1 is `orders-api --port 8080`, the stop takes a fraction of a second
(`0.154 total`), the logs say `got terminated - shutting down cleanly`, exit code `0`.

## ENTRYPOINT + CMD
```bash
docker inspect -f "{{json .Config.Entrypoint}} {{json .Config.Cmd}}" ck-dk5-sig:v1
docker run -d --name ck-dk5-args ck-dk5-sig:v1 --port 9090
docker logs ck-dk5-args
docker run --rm --entrypoint ps ck-dk5-sig:v1
```
`["orders-api"] ["--port","8080"]`: Docker runs the entrypoint, then CMD. Arguments after the image name replace CMD and
are appended to the entrypoint: `args [--port 9090]`. Docker's docs: arguments to `docker run` "will be appended after all
elements in an exec form ENTRYPOINT, and will override all elements specified using CMD". `--entrypoint ps` replaces the
entrypoint: `ps` is PID 1, and it ran with no arguments, so CMD's `--port 8080` was dropped too.

## Mistake 2: an entrypoint script without exec
```bash
cat docker-entrypoint.sh
cat Dockerfile.script
docker build -q -f Dockerfile.script -t ck-dk5-sig:script .
docker run -d --name ck-dk5-script ck-dk5-sig:script
docker exec ck-dk5-script ps -o pid,args
time docker stop -t 5 ck-dk5-script
docker inspect -f "{{.State.ExitCode}}" ck-dk5-script
```
The ENTRYPOINT is in exec form, and it's still broken. The script prints a setup line (a stand-in for real setup work),
then runs `orders-api "$@"` as a child, so PID 1 is `/bin/sh /usr/local/bin/docker-entrypoint.sh --port 8080`. SIGTERM
goes to the shell and is dropped: `5.355 total`, exit code `137`.

The fix is one word:
```bash
diff --color=always docker-entrypoint.sh ../fixed/2-script/docker-entrypoint.sh
cp ../fixed/2-script/docker-entrypoint.sh docker-entrypoint.sh
docker build -q -f Dockerfile.script -t ck-dk5-sig:script .
docker rm -f ck-dk5-script
docker run -d --name ck-dk5-script ck-dk5-sig:script
docker exec ck-dk5-script ps -o pid,args
time docker stop -t 5 ck-dk5-script
docker logs ck-dk5-script
```
`exec orders-api "$@"`: the shell replaces itself with the app, so `orders-api --port 8080` is PID 1. `"$@"` (in quotes)
still passes every argument on as it was. The stop takes `0.091 total`; the logs show the script's line, then
`started, PID 1` and `got terminated - shutting down cleanly`. (The video removes the old container off camera;
`docker rm -f` does it here.)

## --init: 143 vs 137
```bash
docker run -d --name ck-dk5-sleep busybox:1.37 sleep 3600
docker run -d --init --name ck-dk5-init busybox:1.37 sleep 3600
docker exec ck-dk5-init ps -o pid,args
time docker stop -t 5 ck-dk5-init
time docker stop -t 5 ck-dk5-sleep
docker inspect -f "{{.Name}} {{.State.ExitCode}}" ck-dk5-sleep ck-dk5-init
```
`sleep` sets up no signal handler, so as PID 1 it ignores SIGTERM: `5.271 total`, exit `137` (128 + 9, SIGKILL). With
`--init`, PID 1 is `/sbin/docker-init -- sleep 3600`. Docker's docs: `--init` runs "an init inside the container that
forwards signals and reaps processes", and docker-init "is backed by tini". Tini passes SIGTERM to sleep, which isn't PID 1
there, so it ends: `0.205 total`, exit `143` (128 + 15, SIGTERM; tini exits with the code that says how its child ended).

## STOPSIGNAL and the timeout
```bash
cat Dockerfile.int
docker build -q -f Dockerfile.int -t ck-dk5-sig:int .
docker inspect -f "{{.Config.StopSignal}}" ck-dk5-sig:int
docker run -d --name ck-dk5-int ck-dk5-sig:int
docker stop -t 5 ck-dk5-int
docker logs ck-dk5-int
```
`SIGINT` is stored in the image config, and the logs say `got interrupt`: `docker stop` sent SIGINT, not SIGTERM. Without
`STOPSIGNAL`, the default is SIGTERM; `docker run --stop-signal` sets it per container.

How long does `docker stop` wait with no `-t`?
```bash
docker run -d --name ck-dk5-slow busybox:1.37 sleep 3600
time docker stop ck-dk5-slow
```
- **Docker Desktop** (the video): SIGKILL after about 3 s (`3.208 total`). Docker Desktop starts its engine inside its VM
  with a generated config, `/run/config/docker/daemon.json`, that has `"default-stop-timeout": 3` on the machine in the video.
- **Docker Engine on Linux**: the engine's own default. Docker's docs: "10 seconds for Linux containers" (and 30 for
  Windows containers), changed with `--default-stop-timeout` on dockerd or `"default-stop-timeout"` in its daemon.json.

To read Docker Desktop's config like the video does, you need a lab-only helper that shares the VM's processes and is
privileged. **A lab trick, never for production**, and Docker Desktop only:
```bash
docker run -d --name ck-dk5-vm --pid=host --privileged busybox:1.37 sleep infinity
P=$(docker exec ck-dk5-vm pidof dockerd)
docker exec ck-dk5-vm nsenter -t $P -m grep timeout /run/config/docker/daemon.json
docker rm -f ck-dk5-vm
```
The video shows `"default-stop-timeout": 3,` and `"shutdown-timeout": 2,`. Your Docker Desktop version may differ.

A container can set its own timeout, and it wins over the engine's default:
```bash
docker run -d --stop-timeout 6 --name ck-dk5-wait busybox:1.37 sleep 3600
time docker stop ck-dk5-wait
```
A bit over six seconds (`6.119 total`). So in scripts and pipelines, don't rely on the default: pass `-t`, or set
`--stop-timeout`. And make sure your app is PID 1, or has an init, and handles SIGTERM.

## Cheat sheet
| | |
|---|---|
| exec form | `ENTRYPOINT ["app"]` + `CMD ["--port", "8080"]`: the app is PID 1 |
| shell form | `CMD app ... \| tee ...`: `/bin/sh -c` is PID 1 |
| `docker run IMG ARGS` | ARGS replace CMD and are appended to ENTRYPOINT |
| `docker run --entrypoint X IMG` | replaces ENTRYPOINT (CMD was dropped too) |
| entrypoint script | end it with `exec app "$@"` |
| `143` | 128 + 15: ended by SIGTERM |
| `137` | 128 + 9: killed by SIGKILL |
| `--init` | an init (tini) as PID 1 that forwards signals |
| `STOPSIGNAL` | which signal `docker stop` sends (default SIGTERM) |
| `docker stop -t N` | how long it waits before SIGKILL |

## Clean up
```bash
docker rm -f ck-dk5-app ck-dk5-args ck-dk5-plain ck-dk5-script ck-dk5-sleep ck-dk5-init ck-dk5-int ck-dk5-slow ck-dk5-wait ck-dk5-vm
docker rmi ck-dk5-sig:v1 ck-dk5-sig:script ck-dk5-sig:int ck-dk5-sig:base
cd .. && git checkout orders
```
`golang:1.27`, `alpine:3.22` and `busybox:1.37` stay; remove them with `docker rmi` if nothing else uses them.

Need help with containers, CI/CD or cloud costs? **[ckthedevopsguy.com](https://ckthedevopsguy.com)**
Subscribe for more, shown live: **[youtube.com/@CKTheDevOpsGuy](https://www.youtube.com/@CKTheDevOpsGuy?sub_confirmation=1)**
