# Docker images and layers: taken apart live

🎬 Watch the video: https://youtu.be/5y1nCLSgurQ

The second video of **Docker, hands-on** (start with the first: [what a container really is](https://youtu.be/r0YqNTYSJcs)).
Two images both write a 50 MB file and both delete it again. One is 113MB on disk, the other 12.8MB. To see why, we
take images apart: the manifest, the config, the layers, tags and digests, the container's own layer, and one tag for
many platforms.

Recorded with **Docker Engine 29.9.3 in Docker Desktop on an Apple silicon Mac** (linux/arm64). Every pull comes from a
local registry, so after the setup nothing comes from the internet. Digests, image IDs and container IDs change on
every run: compare sizes, line counts and statuses, not hashes.

## What you need
- Docker Desktop (the video used it on macOS, Apple silicon), with **Buildx** and the **containerd image store**.
  Docker's docs: "The containerd image store is enabled by default." Check:
  ```bash
  docker info | grep -A1 'Storage Driver'
  ```
  `driver-type: io.containerd.snapshotter.v1` means you have it. With the older store, `docker image ls` shows a single
  SIZE column and the image ID is a different digest, so some outputs below look different.
- `jq` and `curl`, and internet access once, for the setup.
- Run everything from this folder. The commands work the same in bash and zsh.

## The lab
| Image | What it is |
|---|---|
| `localhost:5052/alpine:3.21` | a copy of the official `alpine:3.21.10`: all 8 platforms, with their attestations |
| `localhost:5052/shop/base:1.0` | alpine's files copied into **one** layer ([shop/base/Dockerfile](shop/base/Dockerfile)) |
| `localhost:5052/shop/worker:1.0` | base + `worker.sh`, `ENV QUEUE=orders`, `CMD ["worker.sh"]` |
| `localhost:5052/shop/mailer:1.0` | base + `mailer.sh` |
| `localhost:5052/shop/fat:1.0` | base, one `RUN` writes 50 MB to `/big.bin`, the next `RUN` deletes it ([fat/v1](fat/v1/Dockerfile)) |
| `localhost:5052/shop/fat:2.0` | base, write and delete in the **same** `RUN` ([fat/v2](fat/v2/Dockerfile)) |

## Setup: a local registry and a builder
Short way: `./build.sh` runs steps 1 to 3 below in one go. The steps explain what it does.

**1. A registry** on port 5052 of your machine, and a copy of alpine 3.21 in it:
```bash
docker run -d --name ck-dk2-registry -p 127.0.0.1:5052:5000 registry:3.1.2
docker buildx imagetools create -t localhost:5052/alpine:3.21 alpine:3.21.10
curl -s localhost:5052/v2/_catalog
```
`imagetools create` copies the whole index (every platform) registry to registry, without pulling it.

**2. A builder of its own.** Why not the normal `docker build`? It would put every image straight into your local image
store, and the pulls below would say "Already exists" instead of downloading. So the images are built in a separate
BuildKit container and pushed to the registry. Your machine only gets them through `docker pull`, like in the video.
```bash
docker network create ck-dk2-net
docker network connect ck-dk2-net ck-dk2-registry
docker buildx create --name ck-dk2-builder --driver docker-container \
  --driver-opt network=ck-dk2-net --buildkitd-config buildkitd.toml
```
Inside the builder's container, `localhost` is the builder itself, not your machine. So it reaches the registry by its
container name on a shared network: `ck-dk2-registry:5000`. [buildkitd.toml](buildkitd.toml) tells it that registry
speaks plain HTTP.

**3. Build and push.** One small shell function. The Dockerfiles say `FROM localhost:5052/...` (the name you pull
with). Each `--build-context` line tells the builder: for that name, fetch `ck-dk2-registry:5000/...` instead.
`--provenance=false --sbom=false` gives each image a single plain manifest, without attestations.
```bash
build() {
  name=$1; dir=$2; shift 2
  docker buildx build -q --builder ck-dk2-builder --provenance=false --sbom=false "$@" \
    --build-context localhost:5052/alpine:3.21=docker-image://ck-dk2-registry:5000/alpine:3.21 \
    --build-context localhost:5052/shop/base:1.0=docker-image://ck-dk2-registry:5000/shop/base:1.0 \
    --output "type=image,name=ck-dk2-registry:5000/$name,push=true" "$dir"
}
build shop/base:1.0 shop/base --build-arg BUILD_ID="$(date +%s)"
build shop/worker:1.0 shop/worker
build shop/mailer:1.0 shop/mailer
build shop/fat:1.0 fat/v1
build shop/fat:2.0 fat/v2
curl -s localhost:5052/v2/_catalog
```
`{"repositories":["alpine","shop/base","shop/fat","shop/mailer","shop/worker"]}`: five repositories.
`BUILD_ID` writes a new value into the base on every build, so its layer gets new bytes and new digests. Rebuild before
a second run: on Docker Desktop, the layers of a removed image can stay in the local store for a while, and the same
bytes would then say "Already exists".

## Fact 1: an image is a manifest
```bash
W=localhost:5052/shop/worker:1.0
M=$(docker buildx imagetools inspect --raw $W)
echo "$M" | jq .config
echo "$M" | jq '.layers[]'
```
One config (about 1 kB, `"size": 1210` in the video) and two layers (about 4 MB and about 300 bytes), each named by its
`sha256:` digest. Now pull it:
```bash
docker pull $W
docker image ls localhost:5052/shop/worker
```
One `Pull complete` line per layer: the IDs are the first 12 characters of the layer digests from the manifest.
The video: CONTENT SIZE `3.98MB` (the compressed files the pull downloaded), DISK USAGE `12.8MB` (those, plus the
unpacked layers).

## Fact 2: which line made which layer
```bash
docker history --format '{{.Size}}\t{{.CreatedBy}}' $W
docker inspect -f '{{json .RootFS.Layers}}' $W | jq
docker image inspect -f '{{json .Config}}' $W | jq
```
Read the history from the bottom: `8.8MB` for alpine's files (`COPY / /`), `0B` for the base's ENV and CMD, `20.5kB` for
`COPY worker.sh`, `0B` for ENV and CMD. 3.98MB + 8.8MB + 20.5kB is the 12.8MB disk usage.
Six rows, but `.RootFS.Layers` lists **two** layers. Docker's docs: "Commands that modify the filesystem create a new
layer." ENV and CMD only change the config: there they are, `QUEUE=orders` and `worker.sh`.

## Fact 3: two images, one base layer
```bash
docker pull localhost:5052/shop/mailer:1.0
docker inspect -f '{{index .RootFS.Layers 0}}' $W
docker inspect -f '{{index .RootFS.Layers 0}}' localhost:5052/shop/mailer:1.0
```
The base layer: `Already exists`. Only the mailer's own small layer is downloaded (`Pull complete`). Both images' first
layer is the same digest: one layer, used by two images.

## Fact 4: tags and digests
```bash
docker image inspect -f '{{.Id}}' $W
docker buildx imagetools inspect --raw $W | sha256sum
```
The same hash: with the containerd store, the image ID is the digest of the manifest, and the manifest holds the
digest of every layer. (On macOS without `sha256sum`, use `shasum -a 256`.)
```bash
docker tag $W localhost:5052/shop/worker:stable
docker image ls localhost:5052/shop/worker
docker tag localhost:5052/shop/mailer:1.0 localhost:5052/shop/worker:stable
docker image ls 'localhost:5052/shop/*'
```
First two names, one ID. Then `stable` has the mailer's ID: same name, different image. A tag is a name that can move.
When it has to be exactly this image, use the digest.

## Fact 5: the container's own layer
`worker.sh` appends a line to `/var/log/worker.log` every two seconds.
```bash
docker run -d --name ck-dk2-worker $W
docker diff ck-dk2-worker
docker exec ck-dk2-worker rm /etc/motd
docker diff ck-dk2-worker
docker run --rm $W ls -l /etc/motd
```
`A /var/log/worker.log` (added) and `C` (changed) for the folders above it. After the delete: `D /etc/motd`, recorded in
the container's writable layer. A new container from the same image still has `/etc/motd`: the image didn't change.
Docker's docs: "When the container is deleted, the writable layer is also deleted."

## Fact 6: a delete doesn't shrink it
```bash
cat fat/v1/Dockerfile
docker pull localhost:5052/shop/fat:1.0
docker history --format '{{.Size}}\t{{.CreatedBy}}' localhost:5052/shop/fat:1.0
docker run --rm localhost:5052/shop/fat:1.0 ls -C /
```
The base: `Already exists`. The 50 MB layer is downloaded, for a file that gets deleted. (The small `rm` layer is the
same bytes on every build, so after a first run it can say `Already exists` too.) History: `50MB` for the write,
`4.1kB` for the delete. `ls /` shows no `big.bin`: hidden, but its bytes still ship in the image.
```bash
cat fat/v2/Dockerfile
docker pull -q localhost:5052/shop/fat:2.0
docker image ls localhost:5052/shop/fat
```
The video: fat:1.0 `113MB` disk usage, `54MB` content size. fat:2.0 `12.8MB` and `3.98MB`. Write and delete in the
same `RUN`, and the file is gone before the layer is saved.

## Fact 7: one tag, many platforms
```bash
docker buildx imagetools inspect localhost:5052/alpine:3.21 | head -3
docker buildx imagetools inspect localhost:5052/alpine:3.21 | grep Platform:
docker buildx imagetools inspect localhost:5052/alpine:3.21 | grep reference.type
docker pull -q localhost:5052/alpine:3.21
docker image ls --tree localhost:5052/alpine
```
MediaType `application/vnd.oci.image.index.v1+json`: an index, a list of manifests. Eight platforms (linux/amd64,
arm/v6, arm/v7, arm64/v8, 386, ppc64le, riscv64, s390x), with `unknown/unknown` in between: those are the 8
`attestation-manifest` entries. Docker's docs: "Build attestations describe how an image was built, and what it
contains." `--tree` (still marked experimental) shows that only your machine's platform has content: linux/arm64/v8 on
an Apple silicon Mac, linux/amd64 on an Intel or AMD machine.

## Six misconceptions, tested
| Misconception | What the lab shows |
|---|---|
| one layer per Dockerfile line | 6 history rows, 2 layers |
| each image has its own copy of the base | `Already exists`, same first layer |
| a tag pins the content | `stable` moved to another image |
| changing a container changes its image | `docker diff`, and `/etc/motd` is still in the image |
| a later delete makes the image smaller | fat:1.0 still 113MB |
| one tag, one platform | alpine:3.21: 8 platforms in one index |

## Cheat sheet
| | |
|---|---|
| `docker buildx imagetools inspect --raw` | the manifest |
| `docker pull` | one line per layer, `Already exists` = already stored |
| `docker history` | size per instruction, `0B` = config only |
| `docker image inspect` `.RootFS.Layers`, `.Config` | the layers, the settings |
| raw manifest `\| sha256sum` | the digest (= the image ID with the containerd store) |
| `docker diff` | A added, C changed, D deleted |
| write and delete in the same `RUN` | keeps a file out of the image |

## Clean up
```bash
docker rm -f ck-dk2-worker
docker rm -fv ck-dk2-registry
docker buildx rm ck-dk2-builder
docker network rm ck-dk2-net
docker rmi localhost:5052/shop/worker:1.0 localhost:5052/shop/worker:stable localhost:5052/shop/mailer:1.0 \
  localhost:5052/shop/fat:1.0 localhost:5052/shop/fat:2.0 localhost:5052/alpine:3.21
```
`-v` also removes the registry's data volume. The `registry:3.1.2` and `moby/buildkit` images stay; remove them too
with `docker rmi` if nothing else uses them.

Need help with containers, CI/CD or cloud costs? **[ckthedevopsguy.com](https://ckthedevopsguy.com)**
