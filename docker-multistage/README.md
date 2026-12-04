# Multi-stage builds: the same Go app, 1.43GB vs 12.5MB, measured live

🎬 Watch the video: https://youtu.be/0u9ycfWGREM

Part of **Docker, hands-on** (start with the first: [what a container really is](https://youtu.be/r0YqNTYSJcs)).
The same 14-line Go web server, built two ways: one stage on `golang:1.27`, and two stages, `golang:1.27` then
`scratch`. We measure both, look inside both, and hit the most common multi-stage mistake on the way:
`exec /orders-api: no such file or directory`, for a file that is there.

Recorded with **Docker Desktop on an Apple silicon Mac** (linux/arm64), Docker 29.9.3 with the containerd image store,
BuildKit, `golang:1.27` (go1.27.4). IDs, digests, build times and dates change on every run: compare steps and messages;
sizes will be close but depend on your architecture and image store.

## What you need
- Docker with BuildKit (Docker Desktop has it), and `curl`.
- Internet access: the first build pulls `golang:1.27` (Go on Debian). `scratch` is reserved: there is nothing to pull.
- Everything below runs from `orders/`, as in the video. The fix is applied with `cp`, which changes
  `orders/Dockerfile`: `git checkout orders` puts it back.

## The files
| File | What it is |
|---|---|
| [orders/main.go](orders/main.go) | orders-api: standard library only, `GET /orders` returns two orders as JSON text, port 8080 |
| [orders/go.mod](orders/go.mod) | `module orders-api`, `go 1.27` |
| [orders/Dockerfile.single](orders/Dockerfile.single) | one stage: `FROM golang:1.27`, `go build`, `CMD ["orders-api"]` |
| [orders/Dockerfile](orders/Dockerfile) | two stages, `golang:1.27 AS build` then `FROM scratch` + `COPY --from=build` (the mistake: cgo left on) |
| [fixed/Dockerfile](fixed/Dockerfile) | the fix: `RUN CGO_ENABLED=0 go build ...` |

```bash
cd orders
```

## One stage
```bash
cat main.go
cat Dockerfile.single
docker build -f Dockerfile.single -t ck-dk5-orders:single .
docker run -d --name ck-dk5-api -p 8095:8080 ck-dk5-orders:single
curl -s localhost:8095/orders
docker images ck-dk5-orders --format "table {{.Tag}}\t{{.Size}}"
```
`-f` picks the Dockerfile. Four steps; step 4, `go build`, is the slow one. curl returns
`[{"id":1,"item":"keyboard"},{"id":2,"item":"monitor"}]`. The image: `1.43GB`.

What `SIZE` means: Docker's docs call `{{.Size}}` the "Image disk size". That's disk use on your machine, not the size
of the image's layers, and it depends on the image store (the video uses the containerd image store).

## Fact 1: one stage ships the compiler
```bash
docker run --rm ck-dk5-orders:single go version
docker run --rm ck-dk5-orders:single ls /src
docker run --rm ck-dk5-orders:single ls -l /usr/local/bin/orders-api
```
`go version go1.27.4 linux/arm64`: the whole Go toolchain is in the image. `/src` holds `go.mod` and `main.go`: the
source ships too. The program itself is `8096198` bytes, about 8 MB. That's the program. Built with cgo on, it also needs libc and its loader from Debian (more on that below), but most of that gigabyte is only there to build it.

## Fact 2: two stages, one Dockerfile
```bash
cat Dockerfile
docker build -t ck-dk5-orders:multi .
docker images ck-dk5-orders --format "table {{.Tag}}\t{{.Size}}"
docker run --rm ck-dk5-orders:multi
```
Two `FROM` lines, two stages. `AS build` names the first. The second starts `FROM scratch`, Docker's reserved, minimal
starting point, and `COPY --from=build /out/orders-api /orders-api` takes one file out of the build stage. Docker's
docs: "You can selectively copy artifacts from one stage to another, leaving behind everything you don't want in the
final image."

The build output names the steps `[build 2/4]` ... `[build 4/4]`, then `[stage-1 1/1] COPY --from=build`: the second
stage has no name, so it's called by its number, counting from 0. In the video, `[build 2/4]` and `[build 3/4]` were
`CACHED` (the same steps as the one-stage build), and `[build 4/4]` ran because its output path is new. Your cache may differ.

The image: `12.6MB`. Run it, and it fails:
```
exec /orders-api: no such file or directory
```

## The common mistake: no such file or directory
Is the file there? `scratch` has no shell and no `ls`, so create a container without starting it, and list its files:
```bash
docker create --name ck-dk5-peek ck-dk5-orders:multi
docker export ck-dk5-peek | tar -t
```
`orders-api` is there, at the top level. The other entries (`.dockerenv`, `dev/`, `etc/hosts`, `etc/resolv.conf` ...)
are set up by Docker for the container.

Build only the build stage, and look at the program there:
```bash
docker build --target build -t ck-dk5-orders:build .
docker run --rm ck-dk5-orders:build ldd /out/orders-api
docker run --rm ck-dk5-orders:build go env CGO_ENABLED
```
`--target build` stops at the stage named `build`. Only `[build N/4]` steps are listed: Docker's docs say BuildKit
"only builds the stages that the target stage depends on."

`ldd` lists `libc.so.6` and `/lib/ld-linux-aarch64.so.1`: the program is dynamically linked, and needs the C library
and the loader that loads it. `scratch` has neither. execve(2) gives this exact error, ENOENT, when "The file pathname
or a script or ELF interpreter does not exist". Here it's the interpreter (the loader). On an amd64 machine the loader
has another name (`ld-linux-x86-64.so.2`); the error is the same.

Why linked? `go env CGO_ENABLED` prints `1`: cgo is on in the `golang:1.27` image. With cgo on, Go's `net` package uses
the C library, and this web server uses `net/http`. So the program was linked against libc.

## The fix
```bash
diff --color=always Dockerfile ../fixed/Dockerfile
cp ../fixed/Dockerfile Dockerfile
docker build -t ck-dk5-orders:multi .
```
One change, on the `go build` line: `RUN CGO_ENABLED=0 go build -o /out/orders-api .`. With cgo off, Go uses its own
code instead of the C library. `[build 4/4]` runs again, and the copy runs again, because the file it copies changed.

```bash
docker build -q --target build -t ck-dk5-orders:build .
docker run --rm ck-dk5-orders:build ldd /out/orders-api
docker rm -f ck-dk5-api
docker run -d --name ck-dk5-api -p 8095:8080 ck-dk5-orders:multi
curl -s localhost:8095/orders
docker images ck-dk5-orders --format "table {{.Tag}}\t{{.Size}}"
```
`not a dynamic executable`: nothing to load, so it can run on `scratch`. curl returns the same two orders, from the
small image. Sizes: `multi 12.5MB`, `build 1.43GB`, `single 1.43GB`. You keep the small one, and ship it.
(The video removes the first `ck-dk5-api` off camera; `docker rm -f` does it here.)

## Fact 3: what's in the final image
```bash
docker history --format "table {{.CreatedBy}}\t{{.Size}}" ck-dk5-orders:multi
docker run --rm ck-dk5-orders:multi go version 2>&1 | grep -o "exec: .*"
docker run --rm ck-dk5-orders:multi sh 2>&1 | grep -o "exec: .*"
```
`CMD` and `EXPOSE`: `0B`, they're settings. One step with content, the copy: `8.02MB`. Nothing came from `scratch`.
`docker images` reports 12.5MB for the same image: that's disk use on this machine, not the layer.
`go` and `sh`: `executable file not found in $PATH`. No compiler, no shell, no package manager, no source code.
(`2>&1 | grep -o` only trims Docker's long error line down to the part that matters.)

`COPY --from` also works with an image, not just a stage: `COPY --from=<image> <src> <dest>`. Docker's docs:
"You can use the COPY --from instruction to copy from a separate image."

## Cheat sheet
| | |
|---|---|
| `FROM golang:1.27 AS build` | name a stage |
| `COPY --from=build /out/app /app` | copy one file out of a stage |
| `FROM scratch` | start the final stage empty |
| `docker build --target build` | build up to one stage, and stop |
| `ldd ./app` | does it need libc? `not a dynamic executable` means no |
| `CGO_ENABLED=0` | a Go program that doesn't need libc |
| `no such file or directory` | file there? Check for a missing loader with `ldd` |
| `docker create` + `docker export \| tar -t` | list the files of an image with no shell |

## Clean up
```bash
docker rm -f ck-dk5-api ck-dk5-peek
docker rmi ck-dk5-orders:single ck-dk5-orders:multi ck-dk5-orders:build
cd .. && git checkout orders
```
`golang:1.27` stays; remove it with `docker rmi golang:1.27` if nothing else uses it.

Need help with containers, CI/CD or cloud costs? **[ckthedevopsguy.com](https://ckthedevopsguy.com)**
Subscribe for more, shown live: **[youtube.com/@CKTheDevOpsGuy](https://www.youtube.com/@CKTheDevOpsGuy?sub_confirmation=1)**
