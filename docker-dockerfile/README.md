# Your first Dockerfile: written, built, run, every line proven live

🎬 Watch the video: https://youtu.be/llVtzaUk8VQ

Part of **Docker, hands-on** (start with the first: [what a container really is](https://youtu.be/r0YqNTYSJcs)).
A Dockerfile says `EXPOSE 8000`, the container runs, and `curl localhost:8000` can't connect. We write that Dockerfile
from scratch, one line at a time, build it, run it, and prove what each line does, including what `EXPOSE` doesn't do.

Recorded with **Docker Desktop on an Apple silicon Mac** (linux/arm64), BuildKit, `python:3.13-slim`. IDs, digests,
random ports and build times change on every run: compare steps, sizes and messages, not hashes.

## What you need
- Docker with BuildKit (Docker Desktop has it), and `curl`.
- Internet access: the first build pulls `python:3.13-slim` and pip downloads from PyPI.
- Run everything from this folder. The commands work the same in bash and zsh.

## The files
| File | What it is |
|---|---|
| [app.py](app.py) | orders-api, a tiny Flask app: `GET /orders` returns three order numbers and `APP_VERSION` |
| [requirements.txt](requirements.txt) | `flask==3.1.3`, `gunicorn==27.0.1` |
| [Dockerfile](Dockerfile) | the finished Dockerfile, the one written on camera |
| [Dockerfile.listen-localhost](Dockerfile.listen-localhost) | mistake 2: gunicorn bound to `127.0.0.1` |

The video writes the Dockerfile line by line. To type along, move the finished one aside first: `mv Dockerfile Dockerfile.done`.

## Write it
```bash
echo 'FROM python:3.13-slim' > Dockerfile
echo 'WORKDIR /orders-api' >> Dockerfile
echo 'COPY requirements.txt .' >> Dockerfile
echo 'RUN pip install --no-cache-dir -r requirements.txt' >> Dockerfile
echo 'COPY app.py .' >> Dockerfile
echo 'ENV APP_VERSION=1.0' >> Dockerfile
echo 'EXPOSE 8000' >> Dockerfile
echo 'CMD ["gunicorn", "--bind", "0.0.0.0:8000", "app:app"]' >> Dockerfile
cat Dockerfile
```
The first `echo` uses `>` (creates the file), the others `>>` (append). Eight lines, seven instructions:
- `FROM`: the base image, a slim Linux with Python and pip.
- `WORKDIR`: the folder the next instructions, and the container, work in. Docker creates it if it's missing.
- `COPY ... .`: from your folder into the image; the dot is the work dir.
- `RUN`: runs at build time and saves the result in the image. `--no-cache-dir` keeps pip's downloads out of it.
- `COPY app.py` comes after the dependencies on purpose: that's the build cache, a video of its own.
- `ENV`: a variable every container starts with.
- `EXPOSE`: the port the app listens on. Keep reading.
- `CMD`: what the container runs when it starts, in exec form (square brackets, double quotes).

## Build it
```bash
docker build -t ck-dk3-orders:1.0 .
docker build -t ck-dk3-orders:1.0 .
docker history --format "{{.Size}}\t{{.CreatedBy}}" ck-dk3-orders:1.0 | head -7
```
`-t` names the image, the final `.` is the build context. The first build: `(10/10) FINISHED` on the `desktop-linux`
builder, five numbered steps for eight lines. The second: steps 2 to 5 `CACHED`. `docker history`: `18.3MB` for
`pip install`, `0B` for ENV, EXPOSE and CMD. They're settings, not files.

## Run it
```bash
docker run --rm ck-dk3-orders:1.0 ls
docker run -d --name ck-dk3-orders -p 8080:8000 ck-dk3-orders:1.0
curl localhost:8080/orders
```
Anything after the image name replaces CMD: `ls` shows `app.py` and `requirements.txt`. With `-p 8080:8000` (port 8080
on your machine, to 8000 in the container): `{"orders":[101,102,103],"version":"1.0"}`.

## EXPOSE publishes nothing
```bash
docker rm -f ck-dk3-orders
docker run -d --name ck-dk3-orders ck-dk3-orders:1.0
curl localhost:8000/orders
docker ps -f name=ck-dk3 --format "table {{.Names}}\t{{.Ports}}"
docker run -d --name ck-dk3-all -P ck-dk3-orders:1.0
docker port ck-dk3-all
```
Without `-p`: curl can't connect, and the container shows `8000/tcp`, no arrow, no host port. Docker's docs: EXPOSE
"doesn't actually publish the port. It functions as a type of documentation". `-P` publishes every exposed port on a
random high port (`8000/tcp -> 0.0.0.0:55006` in the video). In practice, use `-p` with the port you choose.

## Tags
```bash
docker tag ck-dk3-orders:1.0 ck-dk3-orders
docker images ck-dk3-orders
```
`1.0` and `latest`, with the same image ID. If no tag is given, Docker uses `latest`. A tag is a name for an image,
not a copy, and `latest` doesn't mean newest.

## Mistake 1: forgetting the dot
```bash
docker build -t ck-dk3-orders:1.0
```
`ERROR: docker: 'docker buildx build' requires 1 argument`. The build context is a path, a URL or `-`. Docker never
assumes the current folder.

## Mistake 2: the app listens on 127.0.0.1
```bash
docker rm -f ck-dk3-orders ck-dk3-all
docker build -f Dockerfile.listen-localhost -t ck-dk3-orders:1.0 .
docker run -d --name ck-dk3-orders -p 8080:8000 ck-dk3-orders:1.0
docker port ck-dk3-orders
curl localhost:8080/orders
docker logs ck-dk3-orders 2>&1 | head -2
diff Dockerfile.listen-localhost Dockerfile
```
The port is published right (`8000/tcp -> 0.0.0.0:8080`), but curl gets `Connection reset by peer` (on Docker Desktop; on Linux you may see `Empty reply from server` or `Connection refused` instead). The logs say
`Listening at: http://127.0.0.1:8000`: the container's own loopback. Docker's port forward arrives on the container's
network interface, so the app never sees it. The fix is the CMD line: `127.0.0.1:8000` becomes `0.0.0.0:8000`.
```bash
docker build -q -t ck-dk3-orders:1.0 .
docker rm -f ck-dk3-orders
docker run -d --name ck-dk3-orders -p 8080:8000 ck-dk3-orders:1.0
curl localhost:8080/orders
```
The video applies the fix with `cp`; here the fixed version is already `Dockerfile`.

## Cheat sheet
| | |
|---|---|
| `FROM` | the base image |
| `WORKDIR` | sets the folder; created if missing |
| `COPY` | files from the build context into the image |
| `RUN` | runs at build time, saved in the image |
| `ENV` | variables every container starts with |
| `EXPOSE` | documents a port, publishes nothing |
| `CMD` | the start command, exec form `["..."]` |
| `docker build -t name:tag .` | don't forget the dot |
| `-p 8080:8000` | host:container |
| `-P` | publishes the EXPOSE ports on random host ports |
| `0.0.0.0` | bind the app to all interfaces |

## Clean up
```bash
docker rm -f ck-dk3-orders ck-dk3-all
docker rmi ck-dk3-orders:1.0 ck-dk3-orders:latest
```
`python:3.13-slim` stays; remove it with `docker rmi python:3.13-slim` if nothing else uses it.

Need help with containers, CI/CD or cloud costs? **[ckthedevopsguy.com](https://ckthedevopsguy.com)**
Subscribe for more, shown live: **[youtube.com/@CKTheDevOpsGuy](https://www.youtube.com/@CKTheDevOpsGuy?sub_confirmation=1)**
