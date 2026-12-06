# Docker env vars, build args and secrets: what docker history and docker inspect show

🎬 Watch the video: https://youtu.be/_rAcm3fgyvg

Part of **Docker, hands-on** (start with the first: [what a container really is](https://youtu.be/r0YqNTYSJcs)).
Anyone with an image can read the database password it was built with: `docker history` prints
`DB_PASSWORD=s3cr3t-demo`, in plain text. We look at how configuration gets into a container and how a secret ends up
in an image without you noticing: ARG vs ENV, `--build-arg`, `--env-file` and `-e` (and which one wins), a password
passed as a build arg, a password file copied in and deleted (still in the image), the fix for both
(`RUN --mount=type=secret` with `docker build --secret`), and secrets at run time: `-e` vs a mounted file.

**The password in this lab is FAKE**: `s3cr3t-demo`, in `db_password.txt`, made up for this lab. Never put a real
password in these files.

Recorded with **Docker Desktop on an Apple silicon Mac** (linux/arm64), Docker 29.9.3, buildx v0.38.1 (BuildKit),
`alpine:3.22`, with Docker Desktop's containerd image store. Image IDs, container IDs, hostnames, blob digests and
dates change from run to run.

## What you need
- Docker with BuildKit (Docker Desktop has it; so does Docker Engine 23 and later). The `env=` option of
  `RUN --mount=type=secret` needs Dockerfile syntax 1.10 or later; Docker 29.9.3's built-in Dockerfile frontend has it
  (no `# syntax` line needed).
- Internet access the first time: the image is `alpine:3.22`.
- A shell (bash or zsh), `diff`, `tar` and `zgrep`.

## The files
| File | What it is |
|---|---|
| [orders/Dockerfile](orders/Dockerfile) | `ARG APP_VERSION=1.0`, `ENV APP_ENV=production LOG_LEVEL=info`, a `RUN` that writes the app version to `/version`, and `CMD ["env"]` |
| [orders/dev.env](orders/dev.env) | the env file: `APP_ENV=staging`, `LOG_LEVEL=debug` |
| [orders/db_password.txt](orders/db_password.txt) | the FAKE password, `s3cr3t-demo`, for the run-time part |
| [leak/Dockerfile](leak/Dockerfile) | mistake 1: `ARG DB_PASSWORD` and `ENV DB_PASSWORD=$DB_PASSWORD` |
| [fixed/leak/Dockerfile](fixed/leak/Dockerfile) | the fix for mistake 1: `RUN --mount=type=secret,id=db_password,env=DB_PASSWORD` |
| [copy/Dockerfile](copy/Dockerfile) | mistake 2: `COPY db_password.txt`, then one `RUN` that uses it and `rm`s it |
| [fixed/copy/Dockerfile](fixed/copy/Dockerfile) | the fix for mistake 2: `RUN --mount=type=secret,id=db_password` (a file at `/run/secrets/db_password`) |
| `leak/db_password.txt`, `copy/db_password.txt` | the same FAKE password, next to each Dockerfile |

The `RUN test ... && echo configured > /status` line in the mistake Dockerfiles is a stand-in for a build step that
needs the password, like downloading a private package.

In the video every terminal first sets two variables (off camera): `DOCKER_CLI_HINTS=false` turns off the CLI's tips,
and `BUILDX_NO_DEFAULT_ATTESTATIONS=1` builds without the default attestations. The outputs below were recorded with
both set. Set them, and start in `orders/`:
```bash
export DOCKER_CLI_HINTS=false BUILDX_NO_DEFAULT_ATTESTATIONS=1
cd orders
```
The fixes are applied with `cp`: in a git clone, `git checkout leak/Dockerfile copy/Dockerfile` (run in this folder,
`docker-env/`) puts both back.

## ARG vs ENV
```bash
cat Dockerfile
docker build -q -t ck-dk11-env:v1 .
docker run --rm ck-dk11-env:v1
docker run --rm ck-dk11-env:v1 cat /version
```
`-q` prints only the image ID (`sha256:...`). The container prints its environment:
```
PATH=/usr/local/sbin:/usr/local/bin:/usr/sbin:/usr/bin:/sbin:/bin
HOSTNAME=ea871c0f704c
APP_ENV=production
LOG_LEVEL=info
HOME=/root
```
`APP_ENV` and `LOG_LEVEL` are there, `APP_VERSION` is not: the ARG only existed while the image was being built. But
the `RUN` step could use it: `/version` holds `1.0`, the default. Now override the default:
```bash
docker build -q --build-arg APP_VERSION=2.1 -t ck-dk11-env:v1 .
docker run --rm ck-dk11-env:v1 cat /version
```
`2.1`: `--build-arg` beats the ARG default. Where does ENV live? A template for `docker inspect` in `E`, every entry
of the env list, one per line:
```bash
E='{{range .Config.Env}}{{println .}}{{end}}'
docker image inspect -f "$E" ck-dk11-env:v1
```
```
PATH=/usr/local/sbin:/usr/local/bin:/usr/sbin:/usr/bin:/sbin:/bin
APP_ENV=production
LOG_LEVEL=info
```
Baked into the image's config. No `APP_VERSION`. Docker's docs: "The environment variables set using ENV will persist
when a container is run from the resulting image." ARG "is not persisted in the final image". Not as a variable. But
look at the history:
```bash
docker history --format '{{.CreatedBy}}' ck-dk11-env:v1
```
```
CMD ["env"]
RUN |1 APP_VERSION=2.1 /bin/sh -c echo "$APP…
ENV APP_ENV=production LOG_LEVEL=info
ARG APP_VERSION=2.1
CMD ["/bin/sh"]
ADD alpine-minirootfs-3.22.8-aarch64.tar.gz …
```
`ARG APP_VERSION=2.1`, and the `RUN` line with the value in front. The value of a declared build arg is written into
the image's history. Remember that.

## Which value wins? ENV, --env-file and -e
ENV is only a default. At run time you can override it, in two ways:
```bash
docker run --rm ck-dk11-env:v1
cat dev.env
docker run --rm --env-file dev.env ck-dk11-env:v1
docker run --rm --env-file dev.env -e LOG_LEVEL=warn ck-dk11-env:v1
docker run --rm -e LOG_LEVEL=warn --env-file dev.env ck-dk11-env:v1
```
No flags: `APP_ENV=production` and `LOG_LEVEL=info`, from the Dockerfile. `dev.env` has one variable per line. With
`--env-file dev.env`: `APP_ENV=staging` and `LOG_LEVEL=debug`, the file beats the Dockerfile. Add `-e LOG_LEVEL=warn`:
```
PATH=/usr/local/sbin:/usr/local/bin:/usr/sbin:/usr/bin:/sbin:/bin
HOSTNAME=d52341a692fa
APP_ENV=staging
LOG_LEVEL=warn
HOME=/root
```
`-e` beats the file, and `APP_ENV` still comes from the file. The same flags the other way round, `-e` first: still
`LOG_LEVEL=warn`. The order on the command line didn't matter here: `-e` won both times. (Docker's docs don't state an
order between `-e` and `--env-file`; this is what Docker 29.9.3 did.)

`-e` with a name and no value:
```bash
APP_ENV=qa docker run --rm -e APP_ENV ck-dk11-env:v1
```
`APP_ENV=qa`. With no `=`, Docker takes the value from your shell. Docker's docs: "the Docker CLI client checks the
value the variable has in your local environment and passes it to the container."

## Mistake 1: a secret as ARG or ENV
The build needs a password, so it goes in as a build arg, and, to have it at run time too, as an ENV:
```bash
cd ../leak
cat Dockerfile
docker build -q --build-arg DB_PASSWORD=s3cr3t-demo -t ck-dk11-env:leak .
docker history --format '{{.CreatedBy}}' ck-dk11-env:leak
```
```
CMD ["cat" "/status"]
RUN |1 DB_PASSWORD=s3cr3t-demo /bin/sh -c te…
ENV DB_PASSWORD=s3cr3t-demo
ARG DB_PASSWORD=s3cr3t-demo
CMD ["/bin/sh"]
ADD alpine-minirootfs-3.22.8-aarch64.tar.gz …
```
The value, on the `RUN` line, on the `ENV` line, and on the `ARG` line. The image config and any container started
from it (`E` is the template from above; define it again in a new terminal):
```bash
docker image inspect -f "$E" ck-dk11-env:leak
docker run --rm ck-dk11-env:leak env
```
```
PATH=/usr/local/sbin:/usr/local/bin:/usr/sbin:/usr/bin:/sbin:/bin
DB_PASSWORD=s3cr3t-demo
```
and in the container's environment, `DB_PASSWORD=s3cr3t-demo` again. Stored in the image itself. Docker's docs:
"Build arguments and environment variables are inappropriate for passing secrets to your build, because they persist
in the final image."

BuildKit can warn you. `--check` runs the build checks, without building (`grep` keeps the check name and message):
```bash
docker build --check . 2>&1 | grep -oE 'SecretsUsedInArgOrEnv|Do not use.*'
```
```
SecretsUsedInArgOrEnv
Do not use ARG or ENV instructions for sensitive data (ARG "DB_PASSWORD")
SecretsUsedInArgOrEnv
Do not use ARG or ENV instructions for sensitive data (ENV "DB_PASSWORD")
```
Twice: once for the ARG, once for the ENV. The `docker build -q` above didn't print them.

### The fix: a secret mount
```bash
diff --color=always Dockerfile ../fixed/leak/Dockerfile
```
```diff
2,4c2,3
< ARG DB_PASSWORD
< ENV DB_PASSWORD=$DB_PASSWORD
< RUN test -n "$DB_PASSWORD" && echo configured > /status
---
> RUN --mount=type=secret,id=db_password,env=DB_PASSWORD \
>     test -n "$DB_PASSWORD" && echo configured > /status
```
ARG and ENV are gone. With `env=DB_PASSWORD`, the secret is an environment variable for this one `RUN` step only.
Docker's docs: "By default, the secret is mounted as a file. You can also mount the secret as an environment variable
by setting the env option." The secret comes from the file, with `--secret id=db_password,src=db_password.txt`:
```bash
cp ../fixed/leak/Dockerfile Dockerfile
docker build -q --secret id=db_password,src=db_password.txt -t ck-dk11-env:leak .
docker run --rm ck-dk11-env:leak
docker history --format '{{.CreatedBy}}' ck-dk11-env:leak
docker image inspect -f "$E" ck-dk11-env:leak
```
`configured`: the test inside `RUN` saw a non-empty password. The history:
```
CMD ["cat" "/status"]
RUN /bin/sh -c test -n "$DB_PASSWORD" && ech…
CMD ["/bin/sh"]
ADD alpine-minirootfs-3.22.8-aarch64.tar.gz …
```
No value anywhere. And the image config: only `PATH=/usr/local/sbin:/usr/local/bin:/usr/sbin:/usr/bin:/sbin:/bin`.

## Mistake 2: COPY it, then rm it
No build args this time: the password file is copied in, used, and deleted, in the same `RUN` step even.
```bash
cd ../copy
cat Dockerfile
docker build -q -t ck-dk11-env:copy .
docker run --rm ck-dk11-env:copy ls /tmp/db_password.txt
docker history --format 'table {{.CreatedBy}}\t{{.Size}}' ck-dk11-env:copy
```
`ls: /tmp/db_password.txt: No such file or directory`. Looks clean. The history, with the size of each layer:
```
CREATED BY                                      SIZE
CMD ["cat" "/status"]                           0B
RUN /bin/sh -c test -s /tmp/db_password.txt …   12.3kB
COPY db_password.txt /tmp/db_password.txt # …   12.3kB
CMD ["/bin/sh"]                                 0B
ADD alpine-minirootfs-3.22.8-aarch64.tar.gz …   9.2MB
```
Each instruction that changes files makes a layer. The `COPY` made its own layer. The `RUN` came later and only added
to the image: it can't change the layer below it. Prove it: `docker save` writes the image as a tar archive; unpack it
into a folder called `saved`, and search every blob for the password (`zgrep` reads compressed files, `-c` counts the
matches):
```bash
mkdir saved && docker save ck-dk11-env:copy | tar -x -C saved
cd saved/blobs/sha256
zgrep -c s3cr3t-demo *
```
```
add0d7522de86965897013ad05f8667498e521cba9b465547361859b12227dbf:0
b31096cd04c8b6ab78d4a41579d53599ce04eb1c16c6e048415e85175ee855fb:0
d9624842f778f4f79caac96843aa41b3782d4f83c82ec3bd2cd8836b0a7542ca:1
ddb8ad84df1d4cb6c7ab5c83d5cb2e29e76d0445645dc0e226a08506da4db114:0
fea5b91588ca539ff8a89d7d5df6c6d65d6ab7bd89145ba57f32c302cf02ffbe:0
```
One blob has a match (`:1`), the rest zero. Your digests will differ. Keep that blob's name in `L`, list it, and print
the file straight out of the layer:
```bash
L=$(zgrep -l s3cr3t-demo *); tar -tzvf $L
tar -xzOf $L tmp/db_password.txt
```
```
drwxrwxrwt  0 0      0           0 Nov 29 01:18 tmp/
-rw-r--r--  0 0      0          12 Nov 29 01:18 tmp/db_password.txt
```
That's the `COPY` layer: `tmp/`, and the password file, 12 bytes. The second command prints `s3cr3t-demo`, recovered
from an image where it was deleted. (The listing format is macOS `tar`'s; GNU `tar` on Linux shows the same files in a
different layout.)

So what did `rm` do? Find the blob that mentions `.wh.`, and list it:
```bash
tar -tzf $(zgrep -l .wh.db_password *)
cd ../../..
```
```
status
tmp/
tmp/.wh.db_password.txt
```
The `RUN` layer: the `status` file, and `.wh.db_password.txt`, a whiteout. It hides the file from the container. The
bytes stay in the layer below.

On Docker Desktop with the containerd image store, as in the video, `docker save` writes an OCI layout with
gzip-compressed layers under `blobs/sha256`. Other setups can write the layers differently (not shown in the video).

### The fix: a secret mount, as a file
```bash
diff --color=always Dockerfile ../fixed/copy/Dockerfile
```
```diff
2,4c2,3
< COPY db_password.txt /tmp/db_password.txt
< RUN test -s /tmp/db_password.txt && echo configured > /status \
<     && rm /tmp/db_password.txt
---
> RUN --mount=type=secret,id=db_password \
>     test -s /run/secrets/db_password && echo configured > /status
```
No `COPY`, no `rm`. Without `env`, the secret is a file at `/run/secrets/db_password`, only while this step runs.
Docker's docs: "The default file path of the secret, inside the build container, is /run/secrets/<id>."
```bash
cp ../fixed/copy/Dockerfile Dockerfile
docker build -q --secret id=db_password,src=db_password.txt -t ck-dk11-env:copy .
docker run --rm ck-dk11-env:copy
docker run --rm ck-dk11-env:copy ls /run/secrets
```
`configured`: the step could read the file. And `ls: /run/secrets: No such file or directory`: no secrets folder in
the image. Save it again, into a folder called `after`, and search every blob:
```bash
mkdir after && docker save ck-dk11-env:copy | tar -x -C after
cd after/blobs/sha256
zgrep -c s3cr3t-demo *
cd ../../..
```
```
73cbdc5dd83cfaf2408e79777937bf27587232fcf14a265f0237d9129588d10a:0
c2e48ac0b5f4123345e99e9a6830253a66f401fbf88560313a6744b254764783:0
cd98ec11b1c93e51270186c4b8220a48b31e581452a9999ec80266a7252cb987:0
fea5b91588ca539ff8a89d7d5df6c6d65d6ab7bd89145ba57f32c302cf02ffbe:0
```
Zero in every blob: not in any layer, not in the config.

## Secrets at run time: -e vs a mounted file
At run time the app needs the password too. The quick way is `-e`. Back in `orders/`, with the `ck-dk11-env:v1` image
from the first part (`E` is the template from above):
```bash
cd ../orders
docker run -d --name ck-dk11-e -e DB_PASSWORD=s3cr3t-demo ck-dk11-env:v1 sleep 600
docker inspect -f "$E" ck-dk11-e
```
```
DB_PASSWORD=s3cr3t-demo
PATH=/usr/local/sbin:/usr/local/bin:/usr/sbin:/usr/bin:/sbin:/bin
APP_ENV=production
LOG_LEVEL=info
```
The password, in plain text. Anyone who can run `docker inspect` on this machine can read it. Now a file instead: in
`S`, the mount, our password file at `/run/secrets/db_password`, read-only:
```bash
S=./db_password.txt:/run/secrets/db_password:ro
docker run -d --name ck-dk11-f -v $S ck-dk11-env:v1 sleep 600
docker inspect -f "$E" ck-dk11-f
docker inspect -f '{{range .Mounts}}{{.Destination}} rw={{.RW}}{{end}}' ck-dk11-f
docker exec ck-dk11-f cat /run/secrets/db_password
```
Its env list: `PATH`, `APP_ENV=production`, `LOG_LEVEL=info`, no password. Its mounts:
`/run/secrets/db_password rw=false`, the path, read-only, not the value. And the app reads it from the file:
`s3cr3t-demo`. Not in the image, not in `docker inspect`. Anyone who can exec into the container can still read it,
so keep that access tight.
```bash
docker rm -f ck-dk11-e ck-dk11-f
```

## Cheat sheet
| | |
|---|---|
| `ARG` | build time only, but its value is recorded in `docker history` |
| `ENV` | in the image config: `docker image inspect` |
| run time | ENV < `--env-file` < `-e` (`-e NAME`: the value from your shell) |
| build time | ARG default < `--build-arg` |
| never | secrets in ARG, ENV, or `COPY` + `rm` |
| build secrets | `RUN --mount=type=secret,id=x` + `docker build --secret id=x,src=f` |
| run-time secrets | mount the secret file `:ro`, not `-e` |

## Clean up
Run in `docker-env/`:
```bash
docker rm -f ck-dk11-e ck-dk11-f
docker rmi ck-dk11-env:v1 ck-dk11-env:leak ck-dk11-env:copy
rm -rf copy/saved copy/after
git checkout leak/Dockerfile copy/Dockerfile
```
Each rebuild that reused a tag (`v1`, `leak`, `copy`) left the older image behind, untagged; `docker image ls -f dangling=true`
lists them (not shown in the video). `docker image prune` removes every dangling image on the machine,
not just this lab's: only run it if that's what you want. `alpine:3.22` stays; remove it with `docker rmi alpine:3.22`
if nothing else uses it.

Need help with containers, CI/CD or cloud costs? **[ckthedevopsguy.com](https://ckthedevopsguy.com)**
Subscribe for more, shown live: **[youtube.com/@CKTheDevOpsGuy](https://www.youtube.com/@CKTheDevOpsGuy?sub_confirmation=1)**
