# Docker volumes, bind mounts and tmpfs: what survives docker rm

🎬 Watch the video: https://youtu.be/hnLIxnZuDto

Part of **Docker, hands-on** (start with the first: [what a container really is](https://youtu.be/r0YqNTYSJcs)).
A container saves an order in a file. `docker rm`, a new container from the same image, and the file is gone:
`No such file or directory`. We look at where a container's data really lives and how to keep it: the writable layer,
named volumes, the anonymous volume an image's `VOLUME` creates (postgres), bind mounts and `:ro`, tmpfs, what
happens when you mount over a folder the image already has, and the `Permission denied` a non-root image hits on a
new volume.

Recorded with **Docker Desktop on an Apple silicon Mac** (linux/arm64), Docker 29.9.3, `alpine:3.22`, `nginx:alpine`,
`postgres:16-alpine`. Container IDs, volume names, dates and sizes change from run to run. Two results are specific to
Docker Desktop and are marked where they come up: where volumes live (inside Docker Desktop's Linux VM) and who owns a
bind-mounted folder (Docker Desktop's file sharing fakes the owner; a Linux host doesn't).

## What you need
- Docker (Docker Desktop, or Docker Engine on Linux).
- Internet access the first time: the images are `alpine:3.22`, `nginx:alpine` and `postgres:16-alpine`.
- `curl`, and a shell (bash or zsh). Host port 8077 must be free (change `8077` everywhere if it isn't).

## The files
| File | What it is |
|---|---|
| [orders/site/index.html](orders/site/index.html) | the web page for the bind mount: `Orders: 3` |
| [orders/Dockerfile](orders/Dockerfile) | the mistake: alpine, a user `app` with user ID 1000, `USER app`, and a `CMD` that writes the date to `/data/upload.txt`, then prints `saved`. The image has no `/data` folder |
| [fixed/Dockerfile](fixed/Dockerfile) | the fix: `mkdir /data && chown app:app /data` in the same `RUN` line, so the image has the folder, owned by `app` |

Work from `orders/`, as in the video. The video also uses an empty folder, `empty/` (git doesn't keep empty folders,
so create it), and nginx's web folder in `H`:
```bash
cd orders
mkdir -p empty
H=/usr/share/nginx/html
```
The fix is applied with `cp`, and the bind mount section edits `site/index.html`: in a git clone,
`git checkout Dockerfile site/index.html` (run in `orders/`) puts both back.

## The writable layer: docker rm deletes it
Off camera in the video, a container with an order in a file:
```bash
docker run -d --name ck-dk7-app alpine:3.22 sleep 3600
docker exec ck-dk7-app sh -c 'echo order-101 > /orders.txt'
```
Then:
```bash
docker exec ck-dk7-app cat /orders.txt
docker diff ck-dk7-app
docker stop -t 1 ck-dk7-app
docker start ck-dk7-app
docker exec ck-dk7-app cat /orders.txt
```
`order-101`. `docker diff` lists what changed compared to the image: `A /orders.txt`, added. The file lives in the
container's writable layer, a thin layer on top of the image's read-only layers; every container gets its own.
`docker stop` and `docker start` keep it: `order-101` again. Now remove the container and try a new one from the same
image:
```bash
docker rm -f ck-dk7-app
docker run --rm alpine:3.22 cat /orders.txt
```
`cat: can't open '/orders.txt': No such file or directory`. Docker's docs: "When a container is destroyed, the
writable layer is destroyed with it."

## Named volumes
```bash
docker volume create ck-dk7-data
docker run --rm -v ck-dk7-data:/data alpine:3.22 touch /data/order-101
docker run --rm -v ck-dk7-data:/data alpine:3.22 ls /data
docker volume ls -f name=ck-dk7
docker volume inspect -f '{{.Mountpoint}}' ck-dk7-data
ls /var/lib/docker
```
`-v` takes the volume name, a colon, and the path inside the container. `--rm` removes each container when it exits.
The first container creates `/data/order-101` and is gone; the second one lists `order-101`. The file survived the
container that made it. Docker's docs: "Using a volume ensures that the data is persisted even if the container using
it is removed."

`docker volume inspect` says the mount point is `/var/lib/docker/volumes/ck-dk7-data/_data`. **On Docker Desktop**
that path is inside its Linux VM, not on the Mac: `ls /var/lib/docker` on the Mac says
`No such file or directory`. You work with volumes through `docker` commands. (On a Linux host running Docker Engine
the path is on the host itself, readable as root.)

## Anonymous volumes: VOLUME in the image
Off camera in the video, a postgres container (the password is for this lab only):
```bash
docker run -d --name ck-dk7-pg -e POSTGRES_PASSWORD=lab postgres:16-alpine
```
Then:
```bash
docker image inspect -f '{{json .Config.Volumes}}' postgres:16-alpine
docker inspect -f '{{range .Mounts}}{{.Type}} {{.Destination}}{{end}}' ck-dk7-pg
V=$(docker inspect -f '{{range .Mounts}}{{.Name}}{{end}}' ck-dk7-pg)
echo $V
docker rm -f ck-dk7-pg
docker volume ls -q -f name=$V
```
The image declares a volume: `{"/var/lib/postgresql/data":{}}`. The container has a mount there,
`volume /var/lib/postgresql/data`, that we never asked for: Docker created it because the image declares it. Its name
is a long random hex string: an anonymous volume. Docker's docs: "Anonymous volumes are given a random name that's
guaranteed to be unique within a given Docker host." After `docker rm -f` the volume is still listed: left behind,
with only that random name.

Now the same postgres, with `--rm`:
```bash
docker run --rm -d --name ck-dk7-pg -e POSTGRES_PASSWORD=lab postgres:16-alpine
V2=$(docker inspect -f '{{range .Mounts}}{{.Name}}{{end}}' ck-dk7-pg)
echo $V2
docker stop ck-dk7-pg
```
Give it a second (the removal runs just after the container exits; straight after `docker stop` the volume can still be
listed), then:
```bash
docker volume ls -q -f name=$V2
docker volume rm $V
```
A different random name: a new container gets a new volume. After `docker stop`, `--rm` removes the container, and
`docker volume ls` prints nothing for `V2`. Docker's docs for `--rm`: "Automatically remove the container and its
associated anonymous volumes when it exits". For a container you remove yourself, `docker rm -v` removes its
anonymous volumes. The last line cleans up the one we left behind. For data you want to keep, like a database, give
the volume a name.

## Bind mounts: a host folder, inside the container
```bash
cat site/index.html
docker run -d --name ck-dk7-web -p 8077:80 -v "$PWD/site":$H nginx:alpine
curl localhost:8077
echo '<h1>Orders: 4</h1>' > site/index.html
curl localhost:8077
```
`Orders: 3` on the host, and nginx serves it. With a path on the left of `-v`, it's a bind mount. Edit the file on the
host: `Orders: 4`, with no rebuild and no restart. The container sees the host file itself, not a copy. The other way
round:
```bash
docker exec ck-dk7-web touch $H/from-container.txt
ls site
docker exec ck-dk7-web grep nginx/html /proc/mounts | cut -d' ' -f1-3
```
`from-container.txt` is in the host folder. Docker's docs: "Bind mounts have write access to files on the host by
default." **On Docker Desktop for Mac**, `/proc/mounts` shows `/run/host_mark/Users /usr/share/nginx/html fakeowner` (for a
folder under `/Users`):
Docker Desktop's file sharing brings Mac folders into its Linux VM (`/Users` is shared by default). On a Linux host
the bind mount comes straight from the host's file system, with no file sharing in between.

Read-only:
```bash
docker rm -f ck-dk7-web
docker run -d --name ck-dk7-web -p 8077:80 -v "$PWD/site":${H}:ro nginx:alpine
docker exec ck-dk7-web touch $H/again.txt
curl localhost:8077
```
`touch: /usr/share/nginx/html/again.txt: Read-only file system`, and nginx still serves `Orders: 4`. Docker's docs:
"You can use the `readonly` or `ro` option to prevent the container from writing to the mount."

**zsh trap:** write `${H}:ro`, not `$H:ro`. In zsh, `:r` right after a variable name is a modifier (it drops an
extension), so `$H:ro` becomes `/usr/share/nginx/htmlo`: the mount lands on a new, empty folder and `touch` works.

Clean up this part (`from-container.txt` is in your host folder now):
```bash
docker rm -f ck-dk7-web
rm site/from-container.txt
```

## tmpfs: memory only
```bash
docker run -d --name ck-dk7-tmp --tmpfs /cache alpine:3.22 sleep 3600
docker exec ck-dk7-tmp df -h /cache
docker exec ck-dk7-tmp sh -c 'echo abc > /cache/token; echo abc > /notes.txt'
docker exec ck-dk7-tmp ls /cache /notes.txt
docker restart -t 1 ck-dk7-tmp
docker exec ck-dk7-tmp ls /cache /notes.txt
```
`df`: the file system of `/cache` is `tmpfs`, memory, not disk (on Docker Desktop, the Linux VM's memory; the size
depends on that memory, `3.9G` in the video). One file in `/cache`, one in the writable layer. After the restart,
`/notes.txt` is still there and `/cache` is empty. Docker's docs: "When the container stops, the tmpfs mount is
removed, and files written there won't be persisted." Also from the docs: "the temporary data may be written to a swap
file, and thereby persisted to the filesystem." Good for scratch files you don't want kept, not for secrets you must
never hit a disk.
```bash
docker rm -f ck-dk7-tmp
```

## Mounting over a folder: hide, or copy?
```bash
docker run --rm nginx:alpine ls $H
ls -A empty
docker run --rm -v "$PWD/empty":$H nginx:alpine ls $H
docker run --rm -v ck-dk7-html:$H nginx:alpine ls $H
docker run --rm -v ck-dk7-html:/v alpine:3.22 ls /v
```
The image has `50x.html` and `index.html` in its web folder. `empty` is empty (`-A` shows hidden files too). Bind mount
it over the web folder: `ls` prints nothing. The files are still in the image, but the mount hides them. Docker's
docs: "the directory's existing contents are obscured by the bind mount."

A volume that doesn't exist yet, on the same folder: both files are there. Docker created the volume and copied what
the image has at that path into it. Docker's docs: "these files or directories are propagated (copied) into the volume
by default." Alpine, with the volume at `/v`, lists the same two files: they live in the volume now. A bind mount
hides, a new volume copies. (The docs' `volume-nocopy` option turns the copy off.)

## The mistake: a non-root image on a new volume
Build the image first (off camera in the video):
```bash
docker build -q -t ck-dk7-uploader:1.0 .
```
Then:
```bash
cat Dockerfile
docker run --rm -v ck-dk7-uploads:/data ck-dk7-uploader:1.0
docker run --rm ck-dk7-uploader:1.0 id
docker run --rm -v ck-dk7-uploads:/data alpine:3.22 ls -ld /data
```
`sh: can't create /data/upload.txt: Permission denied`. The container runs as `uid=1000(app)`, and the new volume's
top folder belongs to `root root`. The image has no `/data` folder, so the new volume had nothing to copy, and `app`
can't write in a folder owned by root. The fix:
```bash
diff --color=always Dockerfile ../fixed/Dockerfile
cp ../fixed/Dockerfile Dockerfile
docker build -q -t ck-dk7-uploader:1.0 .
docker run --rm -v ck-dk7-uploads:/data ck-dk7-uploader:1.0
docker run --rm -v ck-dk7-uploads:/data alpine:3.22 ls -ld /data
```
Line 2: after `adduser`, `mkdir /data && chown app:app /data`. Same command, same volume: `saved`. The owner is now
`1000 1000` (alpine has no name for user 1000). The volume was still empty, so Docker copied the image's `/data` into
it, owner included.

This works because the volume was still empty. A volume that already holds files keeps its own owner: there, fix the
owner of the files in the volume, or start from a new volume.

## Docker Desktop: bind-mount ownership is faked
```bash
docker run --rm --user 1000 -v "$PWD/site":/site alpine:3.22 ls -ldn /site
ls -ldn site
```
Inside the container, user 1000 sees `/site` owned by `1000` (group `0`). On the Mac, the same folder is owned by your
Mac user (`501 20` in the video). **On Docker Desktop**, file sharing (the `fakeowner` mount above) shows a
bind-mounted folder as owned by the user that asks, so a non-root container can write to it (not shown in the video). A volume shows its real
owner (`root` above), which is why the write failed there.

**On a Linux host** this is different: a bind mount shows the host folder's real numeric owner, so a container user
with another user ID can get `Permission denied` on a bind mount too. Test your permissions where you deploy, on
volumes and bind mounts.

## Cheat sheet
| | |
|---|---|
| writable layer | kept by stop/start, deleted by `docker rm` |
| `-v name:/path` | a named volume: survives `docker rm` |
| `VOLUME` in the image | an anonymous volume: random name, left behind by `docker rm` |
| `--rm` | also removes the container's anonymous volumes (`docker rm -v` for a container you remove) |
| `-v "$PWD/dir":/path` | a bind mount: host edits show at once; `:ro` makes it read-only |
| `--tmpfs /path` | memory only, gone when the container stops |
| mount over a folder | a bind mount hides the image's files; a new, empty volume gets a copy |
| non-root image | `mkdir` and `chown` the folder in the Dockerfile, before the volume first gets data |
| Docker Desktop | volumes live inside the Linux VM; bind-mount owners are faked |

## Clean up
```bash
docker rm -f ck-dk7-app ck-dk7-pg ck-dk7-web ck-dk7-tmp
docker volume rm ck-dk7-data ck-dk7-html ck-dk7-uploads
docker rmi ck-dk7-uploader:1.0
rm -f site/from-container.txt
git checkout Dockerfile site/index.html
```
`alpine:3.22`, `nginx:alpine`
and `postgres:16-alpine` stay; remove them with `docker rmi` if nothing else uses them.

Need help with containers, CI/CD or cloud costs? **[ckthedevopsguy.com](https://ckthedevopsguy.com)**
Subscribe for more, shown live: **[youtube.com/@CKTheDevOpsGuy](https://www.youtube.com/@CKTheDevOpsGuy?sub_confirmation=1)**
