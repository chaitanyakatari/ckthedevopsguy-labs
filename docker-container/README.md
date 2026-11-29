# What a container really is: a Linux process, proven live

🎬 Watch the video: https://youtu.be/r0YqNTYSJcs

The first video of **Docker, hands-on**. A container isn't a small virtual machine: it's a normal Linux process, with
namespaces and cgroup limits around it. Each step below shows one fact live.

Recorded with **Docker Engine 29.9.3 in Docker Desktop on an Apple silicon Mac**, with the public images
`busybox:1.37` and `alpine:3.22`. Nothing is built, no files are needed: just Docker and a terminal.

On a Mac, Docker Desktop runs a small Linux VM, and the containers run inside it. So in this lab, **"the host" means
that VM**, not your Mac. The outputs below are from that setup. Process IDs, container IDs, namespace numbers, IP
addresses and timings change on every run.

## What you need
- Docker Desktop (the video used it on macOS, Apple silicon) and a terminal
- Internet access the first time, to pull `busybox:1.37` and `alpine:3.22`

The commands use double quotes around `{{...}}` templates, so they work the same in bash and zsh.

## The lab
Two containers from busybox, a tiny image:
- `ck-dk1-app`: the container we study. It runs `sleep 3600`, with hostname `app`
- `ck-dk1-vm`: a **lab-only helper** to look at the VM from the inside

```bash
docker run -d --name ck-dk1-app --hostname app busybox:1.37 sleep 3600
docker run -d --name ck-dk1-vm --pid=host --privileged busybox:1.37 sleep infinity
docker ps -f name=ck-dk1 --format "table {{.Names}}\t{{.Command}}\t{{.Status}}"
```
Both `Up`, each running a single command: `sleep`.

**Why the helper needs those flags, and why only here:**
- `--pid=host` puts it in the VM's own PID namespace, so `ps` in it lists the VM's processes, not just its own.
- `--privileged` gives it every capability. It needs that to read the namespace links of the VM's PID 1 and to
  `nsenter` them. Without it, `--pid=host` alone shows those links empty.
- Docker's docs: "A container with --privileged is not a securely sandboxed process." Never use this in production.
  Remove the helper when you're done (see Clean up).

## One process, two PIDs
```bash
docker top ck-dk1-app -o pid,args
docker exec ck-dk1-app ps
```
`docker top` shows `sleep 3600` with its PID in the VM (a big number). Inside the container, `ps` shows the same sleep
as PID `1`.

## Where the engine runs
```bash
uname -sm
docker info -f "{{.OperatingSystem}}, {{.KernelVersion}}, {{.Architecture}}"
```
`Darwin arm64` on the Mac: not Linux. Then `Docker Desktop, 7.0.14-linuxkit, aarch64`: the engine runs in Docker
Desktop's Linux VM.

## Fact 1: it's a process in the VM
```bash
PID=$(docker inspect -f "{{.State.Pid}}" ck-dk1-app)
echo $PID
docker exec ck-dk1-vm ps -o pid,ppid,user,args | awk 'NR<4 || /sleep 3600/'
pgrep -fl "sleep 3600" || echo "not on this Mac"
```
The helper sees the VM's PID 1 (`/initd`), PID 2 (`[kthreadd]`, the kernel's own) and our `sleep 3600` with the
same PID as `echo $PID`, run by `root` (other containers running `sleep 3600` show up too: match the PID). On the Mac, `pgrep` finds nothing: `not on this Mac`.

## Fact 2: namespaces, what it can see
```bash
docker exec ck-dk1-app ls -l /proc/self/ns | grep -v children
docker exec ck-dk1-vm ls -l /proc/1/ns | grep -v children
```
One link per namespace: cgroup, ipc, mnt, net, pid, time, user, uts. The number in brackets names the namespace.
Compare the container with the VM's PID 1: all differ except `user`. The video showed `user:[4026531837]` in both:
Docker didn't give the container its own user namespace (the docs: "available but not enabled by default").

Hostname (the UTS namespace) and network (the net namespace):
```bash
docker exec ck-dk1-app hostname
docker exec ck-dk1-vm nsenter -t 1 -u hostname
docker exec ck-dk1-app ip -4 -o addr | awk '{print $2, $4}'
docker exec ck-dk1-vm nsenter -t 1 -n ip -4 -o addr | awk '{print $2, $4}'
```
`app` inside, `docker-desktop` in the VM. The container has `lo` and one `eth0` in `172.17.0.0/16`. The VM has its own
`eth0`, `docker0 172.17.0.1/16` and a `br-...` bridge for each other Docker network you have.

Files (the mount namespace):
```bash
docker exec ck-dk1-app ls -C /
docker exec ck-dk1-app df -h /
```
A small Linux tree, mostly from the busybox image, on an `overlay` filesystem: the image's read-only layers plus a thin
writable layer for this container.

## Fact 3: cgroups, what it can use
```bash
docker run -d --name ck-dk1-limited --memory 64m --cpus 0.5 busybox:1.37 sleep 3600
docker exec ck-dk1-limited cat /sys/fs/cgroup/memory.max
docker exec ck-dk1-limited cat /sys/fs/cgroup/cpu.max
docker exec ck-dk1-app cat /sys/fs/cgroup/memory.max
```
`67108864` (64 x 1024 x 1024 bytes), `50000 100000` (50 ms in every 100 ms: half a CPU), and `max` for the container
with no limit.

Go over the limit: `tail` reads 200 MB of zeros with no newline, so it holds it all in memory.
```bash
docker exec ck-dk1-limited sh -c 'head -c 200m /dev/zero | tail'
docker exec ck-dk1-limited grep oom_kill /sys/fs/cgroup/memory.events
```
`Killed`, then `oom_kill 1`: the kernel enforced the limit.

## Fact 4: docker stop is a signal
Wait about a minute after the last `docker run` of `ck-dk1-app` (so `--since 1m` below shows only this stop), then:
```bash
time docker stop -t 5 ck-dk1-app
```
A bit over 5 seconds for a `sleep`. Give the event log a few seconds (straight after the stop it can still miss the
last event), then:
```bash
docker events --since 1m --until 1s -f container=ck-dk1-app | grep -o "signal=.*"
docker inspect -f "{{.State.ExitCode}}" ck-dk1-app
``` `signal=15)` (SIGTERM), then `signal=9)` (SIGKILL), and exit code `137` = 128 + 9.
If `signal=9)` is missing, run the `docker events` line again.

Why sleep ignored SIGTERM: in its PID namespace it's PID 1, and PID 1 only gets the signals it has set up a handler for
(the `pid_namespaces` man page). `sleep` sets up none. SIGKILL sent from outside the namespace is always delivered.
Docker's docs: the main process receives SIGTERM, and after a grace period, SIGKILL (unless the image or `docker run`
sets another stop signal). `-t` sets that grace period; the lab always passes it, so it doesn't depend on your
engine's default.

Start it again for the next part:
```bash
docker rm ck-dk1-app
docker run -d --name ck-dk1-app --hostname app busybox:1.37 sleep 3600
```

## Three misconceptions, tested
Its own kernel?
```bash
docker exec ck-dk1-app uname -r
docker run --rm alpine:3.22 uname -r
```
Both print the same kernel release (`7.0.14-linuxkit` in the video): the VM's. A VM boots its own kernel; containers
share one.

Starting one boots something?
```bash
time docker run --rm busybox:1.37 true
```
Create, run `true`, remove: well under a second (`0.364 total` in the video). No kernel boots.

Root in a container is fake root?
```bash
docker exec ck-dk1-app id
docker exec ck-dk1-app hostname newname
```
`uid=0(root)`, in the VM's user namespace (Fact 2). But `hostname: sethostname: Operation not permitted`: Docker
starts containers with a restricted set of capabilities, and changing the hostname needs `SYS_ADMIN`. Real root, with
a fence. That's why your images should still run as a normal user.

## Cheat sheet
| | |
|---|---|
| `docker top` | its processes, with the VM's PIDs |
| `docker inspect -f "{{.State.Pid}}"` | the main process's PID in the VM |
| `ls -l /proc/self/ns` | one link per namespace |
| `--pid=host --privileged`, `nsenter -t 1` | look at the VM (lab only) |
| `/sys/fs/cgroup/memory.max` | your `--memory` |
| `docker stop -t N` | SIGTERM, then SIGKILL if still running after N s |
| exit code `137` | 128 + 9: killed by SIGKILL |

## Clean up
```bash
docker rm -f ck-dk1-app ck-dk1-vm ck-dk1-limited
```
The images stay; remove them too with `docker rmi busybox:1.37 alpine:3.22` if nothing else uses them.

Need help with containers, CI/CD or cloud costs? **[ckthedevopsguy.com](https://ckthedevopsguy.com)**
