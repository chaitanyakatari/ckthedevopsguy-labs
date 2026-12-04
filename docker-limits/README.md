# Memory and CPU limits: OOMKilled, throttling and fork bombs, shown live

🎬 Watch the video: https://youtu.be/2UkcWWa-OIU

Part of **Docker, hands-on** (start with the first: [what a container really is](https://youtu.be/r0YqNTYSJcs)).
A container with a 64 MB memory limit runs a program that asks for 300. It stops at 60 MiB with no error message, and
`docker inspect` says `true 137`: OOMKilled, exit code 137. We take Docker's resource limits apart: what a container
gets with no limit, `--memory` and `docker stats`, `--memory-swap`, a compose service with a limit below what the app
needs, `--cpus` and CPU throttling, `--cpu-shares`, and `--pids-limit` against a fork bomb.

Recorded with **Docker Desktop on an Apple silicon Mac** (linux/arm64, cgroup v2), Docker 29.9.3, Compose v5.7.1,
`alpine:3.22`. Docker Desktop runs the engine in a Linux VM: in the video it had 10 CPUs, 7.748GiB of memory and
1024 MiB of swap (the VM's size is a Docker Desktop setting). On Docker Engine on a Linux host, "no limit" means the
host itself, and your numbers will differ. Times, loop counts, memory usage and the last `allocated` line change from
run to run: compare which limit is hit and how, not exact numbers.

## What you need
- Docker with Compose v2 (Docker Desktop, or Docker Engine with the compose plugin) on a host with **cgroup v2**: the
  files read below (`memory.max`, `memory.swap.max`, `cpu.max`, `cpu.stat`, `pids.max`) are cgroup v2 names. Check with
  `docker info | grep -i cgroup` (`Cgroup Version: 2`).
- Internet access: the image build pulls `golang:1.27-alpine` and `alpine:3.22`.
- A shell with `tail` and `diff` (bash or zsh).

## The files
| File | What it is |
|---|---|
| [hog/main.go](hog/main.go) | hog, a tiny load generator: `hog mem N` takes memory 10 MiB at a time up to N MiB, then holds it; `hog cpu N` does N million loops on one core and prints how long it took; `hog spin S` counts the million loops it gets through in S seconds |
| [hog/Dockerfile](hog/Dockerfile) | image `ck-dk11-hog`: built with `golang:1.27-alpine`, then `alpine:3.22` with `hog` and `bomb.sh` |
| [hog/bomb.sh](hog/bomb.sh) | a fork bomb. **Only ever run it with `--pids-limit`**, as below |
| [hog/compose.yaml](hog/compose.yaml) | the mistake: a worker running `hog mem 100` with `mem_limit: 64m` and `memswap_limit: 64m` |
| [hog/shares.yaml](hog/shares.yaml) | two services, `a` (`cpu_shares: 1024`) and `b` (`cpu_shares: 512`), both pinned to CPU 0 with `cpuset: "0"`, running `hog spin 10` |
| [fixed/compose.yaml](fixed/compose.yaml) | the fix: both limits `128m` |

Build the image first (off camera in the video), then work from `hog/`, as in the video:
```bash
cd hog
docker build -t ck-dk11-hog .
```
The fix is applied with `cp`, which changes `hog/compose.yaml`: in a git clone, `git checkout compose.yaml` (run in `hog/`) puts it back.

## Killed at 64 MB, no error
```bash
docker run --name ck-dk11-oom -m 64m --memory-swap 64m ck-dk11-hog hog mem 300
docker inspect -f '{{.State.OOMKilled}} {{.State.ExitCode}}' ck-dk11-oom
```
`hog: allocated 10 MiB`, `20`, `30` and so on, then it stops (at `60 MiB` in the video), short of 64. No error message
from the program. `docker inspect`: `true 137`. The kernel killed it for using too much memory.

## No limit: what Docker has to give
```bash
docker info | grep -E 'CPUs|Total Memory'
docker run --rm ck-dk11-hog nproc
docker run --rm -w /sys/fs/cgroup ck-dk11-hog cat memory.max cpu.max pids.max
```
In the video: `CPUs: 10` and `Total Memory: 7.748GiB`, the Docker Desktop VM's numbers, not the Mac's. `nproc` in a
container with no limits: `10`, all of the VM's. Its cgroup files: `max`, `max 100000` and `max`. No memory limit, no
CPU quota (`max`, per period of 100000 microseconds) and no process limit. Docker's docs: "By default, a container has
no resource constraints and can use as much of a given resource as the host's kernel scheduler allows." Here, the host
is the VM.

## Memory: --memory and docker stats
```bash
docker run -d --name ck-dk11-mem -m 64m ck-dk11-hog hog mem 40
docker run -d --name ck-dk11-free ck-dk11-hog hog mem 40
F='table {{.Name}}\t{{.MemUsage}}\t{{.CPUPerc}}\t{{.PIDs}}'
docker stats --no-stream --format "$F" ck-dk11-mem ck-dk11-free
docker rm -f ck-dk11-mem ck-dk11-free
```
`F` is a format for `docker stats`: name, memory usage and limit, CPU and the number of processes. `--no-stream`: one
snapshot instead of a live view. In the video: `44.47MiB / 64MiB` and `42.13MiB / 7.748GiB`. Both use a little over
40 MiB. The LIMIT column is 64MiB for the first; for the second, the whole VM.

## Memory: --memory-swap
```bash
docker run --rm ck-dk11-hog free -m
docker run --rm -m 64m -w /sys/fs/cgroup ck-dk11-hog cat memory.max memory.swap.max
docker run --name ck-dk11-swap -m 64m ck-dk11-hog hog mem 300 | tail -2
docker inspect -f '{{.State.OOMKilled}} {{.State.ExitCode}}' ck-dk11-swap
docker run --rm -m 64m --memory-swap 64m ck-dk11-hog hog mem 300 | tail -2
```
`free -m` shows the VM's memory and its swap: `Swap: 1024` in the video. With `-m 64m` alone, `memory.max` and
`memory.swap.max` are both `67108864`: 64 MiB of memory, and another 64 MiB of swap. The same 300 MB hog got to
`hog: allocated 110 MiB` (over a hundred; it varies), then `true 137`: it still died. Swap only bought it time.
Docker's docs: if `--memory-swap` is unset, "the container can use as much swap as the --memory setting, if the host
has swap memory configured." How much swap there is depends on the host: check yours with `free -m`.

`--memory-swap` is memory plus swap, together. Set it equal to `-m`, and the docs say "the container doesn't have
access to swap": the last run stopped short of 64 (`50 MiB` in the video).

## Mistake: a limit below what the app needs
Start the compose project with the 64m limit (off camera in the video), and give it a few seconds:
```bash
docker compose up -d
```
Then:
```bash
docker compose ps -a --format 'table {{.Service}}\t{{.Status}}'
docker compose logs --no-log-prefix worker | tail -2
docker inspect -f '{{.State.OOMKilled}} {{.State.ExitCode}}' ck-dk11-lim-worker-1
cat compose.yaml
```
`worker   Exited (137)`. Its last log lines stop short of 64 (`hog: allocated 60 MiB` in the video), and `docker inspect`
says `true 137`. The compose file: `command: hog mem 100`, so this worker needs 100 MiB, but `mem_limit: 64m` and
`memswap_limit: 64m` (no swap). The limit is below what the app needs.

The fix: room for the 100 MiB it needs, plus some headroom.
```bash
diff --color=always compose.yaml ../fixed/compose.yaml
cp ../fixed/compose.yaml compose.yaml
docker compose up -d
```
Both limits go from `64m` to `128m`, and `up -d` recreates the worker with the new limit. Wait a few seconds:
```bash
docker compose logs --no-log-prefix worker | tail -2
F='table {{.Name}}\t{{.MemUsage}}\t{{.CPUPerc}}\t{{.PIDs}}'
docker stats --no-stream --format "$F" ck-dk11-lim-worker-1
```
`hog: allocated 100 MiB`, then `hog: holding it`. `docker stats`: `103.9MiB / 128MiB` in the video. Fixed. Size a limit
from what `docker stats` shows under real load, not from a guess.

## CPU: --cpus 0.5
```bash
T='hog cpu 2000; cat cpu.max; grep throttled cpu.stat'
docker run --rm -w /sys/fs/cgroup ck-dk11-hog sh -c "$T"
docker run --rm --cpus 0.5 -w /sys/fs/cgroup ck-dk11-hog sh -c "$T"
```
`T` is the command for the container: 2000 million loops, then the CPU limit and the throttling counters, both files in
the container's cgroup folder (`-w` starts it there). No limit: `hog: 2000 million loops in 2.1 s`, `max 100000`,
`nr_throttled 0`. With `--cpus 0.5`: `4.1 s`, about twice as long; `cpu.max` is `50000 100000`, 50 ms of CPU time in
every 100 ms period; and `nr_throttled 41`: each time it used up its 50 ms, it had to wait for the next period. A memory
limit kills. A CPU limit doesn't: it slows the container down.

## CPU: --cpu-shares
Not a cap: a weight. Docker's docs: "This is only enforced when CPU cycles are constrained."
```bash
cat shares.yaml
docker compose -f shares.yaml up -d
```
Wait about ten seconds (`hog spin 10` runs for 10 s), then:
```bash
docker compose -f shares.yaml logs
docker run --rm --cpuset-cpus 0 --cpu-shares 512 ck-dk11-hog hog spin 10
```
Both services are pinned to CPU 0, so they have to share it. In the video `a-1` (1024 shares) did `6181 million loops
in 10 s` and `b-1` (512) did `3629`: same program, same 10 s, same CPU, and the shares decided who got more of it (more,
not exactly twice as much). Then B's settings alone, with nothing to compete with:
`9832 million loops in 10 s`, more than either. With no contention, the low share count didn't hold it back.

## Processes: --pids-limit
```bash
cat bomb.sh
docker run -d --name ck-dk11-bomb --pids-limit 20 -m 32m ck-dk11-hog bomb.sh
```
`bomb.sh` defines a function that calls itself twice, in the background, over and over: a fork bomb. Then the script
replaces itself with `sleep` (`exec sleep 3600`) to keep the container running. **Never run it without a limit.** The
memory limit is a second guard. A few seconds later:
```bash
F='table {{.Name}}\t{{.MemUsage}}\t{{.CPUPerc}}\t{{.PIDs}}'
docker stats --no-stream --format "$F" ck-dk11-bomb
docker logs --tail 2 ck-dk11-bomb
docker rm -f ck-dk11-bomb
```
The PIDS column: `20`, the limit exactly. The logs: `/usr/local/bin/bomb.sh: line 2: can't fork: Resource temporarily
unavailable`. `docker rm -f` removes it. The limit kept it inside the container, and Docker kept answering the whole
time.

## Cheat sheet
| | |
|---|---|
| no limit | the whole Docker Desktop VM (or Linux host): `docker info` |
| `-m 64m` | over it: the OOM killer kills a process; if it's the main one, exit code 137 and `.State.OOMKilled` true |
| `docker stats --no-stream` | usage against the limit, one snapshot |
| `--memory-swap` | memory plus swap: equal to `-m` means no swap; unset, a container can get as much swap again (if the host has swap) |
| `--cpus 0.5` | `cpu.max` `50000 100000`: throttled, not killed |
| `--cpu-shares` | a weight, only under contention |
| `--pids-limit 20` | forks fail, Docker keeps answering |

## Clean up
```bash
docker rm -f ck-dk11-oom ck-dk11-swap
docker compose down
docker compose -f shares.yaml down
docker rmi ck-dk11-hog
cd .. && git checkout hog
```
`golang:1.27-alpine` and `alpine:3.22` stay; remove them with `docker rmi` if nothing else uses them.

Need help with containers, CI/CD or cloud costs? **[ckthedevopsguy.com](https://ckthedevopsguy.com)**
Subscribe for more, shown live: **[youtube.com/@CKTheDevOpsGuy](https://www.youtube.com/@CKTheDevOpsGuy?sub_confirmation=1)**
