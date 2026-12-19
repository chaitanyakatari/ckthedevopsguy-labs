# Nginx, zero to hero: video 4

For the video [Nginx reverse proxy in Docker Compose: proxy_pass, the trailing slash trap, headers, load balancing](https://youtu.be/LvlWgyDDxvM) (11:33), video 4 of **Nginx, zero to hero** ([playlist](https://www.youtube.com/playlist?list=PLB8rV0GJ_l_g)). Previous video: [Nginx config for beginners](../nginx-config/).

| File | What |
|---|---|
| [`compose.yaml`](compose.yaml) | three services: `nginx` (the only one with a port, 8098), and two copies of the small app, `api` and `shop` |
| [`app.py`](app.py) | a tiny Python app that answers with what it received: the path, the `Host` header, the client address and `X-Forwarded-For`. Paths it doesn't have get a 404 from the app itself |
| [`conf.d/default.conf`](conf.d/default.conf) | the Nginx config as the video starts it: `proxy_pass http://api:3000;`, with no slash |
| [`stages/`](stages/) | the same config at each step of the video, `1-no-slash.conf` to `5-load-balance.conf`. Copy one over `conf.d/default.conf` to jump to that step |

You need Docker Compose: it comes with Docker Desktop on a Mac or Windows; on Linux, install the `docker compose` plugin. Check with `docker compose version` (docker, space, compose; the old `docker-compose` is retired). Recorded on a Mac with Docker Desktop and nginx 1.31.2 (`nginx:alpine`); every output below is from the video. Container IDs (`served_by`), dates and process numbers (`44#44`) will differ on yours. `172.31.0.4` is the Nginx container's address on the Compose network, and `192.168.65.1` is Docker Desktop's address for your computer; on Linux you'll see a `172.x.x.1` address instead.

## Get the files and start it

```
nginx-proxy/
├── compose.yaml
├── app.py
└── conf.d/
    └── default.conf
```

```bash
mkdir nginx-proxy
cd nginx-proxy
mkdir conf.d
curl -O https://raw.githubusercontent.com/chaitanyakatari/ckthedevopsguy-labs/main/nginx-proxy/compose.yaml
curl -O https://raw.githubusercontent.com/chaitanyakatari/ckthedevopsguy-labs/main/nginx-proxy/app.py
curl -o conf.d/default.conf https://raw.githubusercontent.com/chaitanyakatari/ckthedevopsguy-labs/main/nginx-proxy/conf.d/default.conf
```

In Windows PowerShell, use `curl.exe` instead of `curl`. `head`, `grep` and `sed` below aren't there: open the files in Notepad instead. In the older Windows PowerShell, run commands joined by `&&` one at a time.

## The compose file

```
$ head -17 compose.yaml
services:
  nginx:
    image: nginx:alpine
    ports:
      - "8098:80"
    volumes:
      - ./conf.d:/etc/nginx/conf.d
    depends_on:
      - api
      - shop
  api:
    image: python:3.13-alpine
    environment:
      NAME: api
    volumes:
      - ./app.py:/app.py
    command: python /app.py
$ cat conf.d/default.conf
server {
    listen 80;

    location /api/ {
        proxy_pass http://api:3000;
    }
}
$ docker compose up -d
[+] up 4/4
 ✔ Network nginx-proxy_default   Created     0.0s
 ✔ Container nginx-proxy-api-1    Started     0.2s
 ✔ Container nginx-proxy-shop-1   Started     0.3s
 ✔ Container nginx-proxy-nginx-1  Started     0.4s
```

In Compose, each service's name is its address: Nginx reaches the app at `api:3000`. Not `localhost`: inside a container, localhost is the container itself ([video 2](../nginx-502/)). `depends_on` only sets the start order. Nginx looks up `api` and `shop` when it starts, and stops with `host not found in upstream` if they don't exist. Port 8098 already in use? Change it in `compose.yaml`.

## The trailing slash trap

```
$ curl localhost:8098/api/notes
{
  "error": "api has no page /api/notes"
}
$ docker compose logs api
api-1  | api listening on port 3000
api-1  | api: GET /api/notes
```

The error came from the app, not from Nginx: the log shows the app was asked for `/api/notes`, but it only has `/notes`.

| `proxy_pass` | the request `/api/notes` reaches the app as |
|---|---|
| `http://api:3000;` | `/api/notes` (unchanged) |
| `http://api:3000/;` | `/notes` (`/api/` swapped for `/`) |

The rule: a path after the port, even just `/`, replaces the part the `location` matched. Add the slash, then test and reload:

```
$ sed -i.bak 's|api:3000;|api:3000/;|' conf.d/default.conf
$ docker compose exec nginx nginx -t && docker compose exec nginx nginx -s reload
nginx: the configuration file /etc/nginx/nginx.conf syntax is ok
nginx: configuration file /etc/nginx/nginx.conf test is successful
2026/12/19 00:25:56 [notice] 44#44: signal process started
$ curl localhost:8098/api/notes
{
  "app": "api",
  "served_by": "15f059b0a420",
  "path": "/notes",
  "host": "api:3000",
  "client": "172.31.0.4",
  "x_forwarded_for": null
}
```

`sed -i.bak` edits the file and keeps a backup, `default.conf.bak`. On Windows, add the slash in Notepad. The first `nginx` after `exec` is the service, the second is the program. If the test fails, it names the line, and the old config keeps running. The result is [`stages/2-slash.conf`](stages/2-slash.conf).

## Who is the visitor? Proxy headers

```
$ curl localhost:8098/api/notes
{
  "app": "api",
  "served_by": "fda3082b8712",
  "path": "/notes",
  "host": "api:3000",
  "client": "172.31.0.4",
  "x_forwarded_for": null
}
```

`"host": "api:3000"`: by default Nginx sends the name from `proxy_pass`, not the one the visitor asked for. `"client": "172.31.0.4"` is the Nginx container, so to the app every visitor looks like Nginx. Two lines fix it ([`stages/3-headers.conf`](stages/3-headers.conf)); test and reload after adding them:

```
$ cat conf.d/default.conf
server {
    listen 80;

    location /api/ {
        proxy_pass http://api:3000/;
        proxy_set_header Host $host;
        proxy_set_header X-Forwarded-For $proxy_add_x_forwarded_for;
    }
}
$ curl localhost:8098/api/notes
{
  "app": "api",
  "served_by": "c9844a3911c8",
  "path": "/notes",
  "host": "localhost",
  "client": "172.31.0.4",
  "x_forwarded_for": "192.168.65.1"
}
```

`Host` is now what you typed, and `X-Forwarded-For` carries your address. The client is still Nginx, but the app now knows who really asked.

## Two apps behind one Nginx

[`stages/4-two-apps.conf`](stages/4-two-apps.conf):

```
$ cat conf.d/default.conf
server {
    listen 80;

    location /api/ {
        proxy_pass http://api:3000/;
        proxy_set_header Host $host;
        proxy_set_header X-Forwarded-For $proxy_add_x_forwarded_for;
    }

    location /shop/ {
        proxy_pass http://shop:3000/;
    }
}
$ curl localhost:8098/shop/cart
{
  "app": "shop",
  "served_by": "82c7e10c557f",
  "path": "/cart",
  "host": "shop:3000",
  "client": "172.31.0.4",
  "x_forwarded_for": null
}
```

One address and one port, and Nginx sends each path to the right app. `/shop/` has no `proxy_set_header` lines, so the shop still sees `shop:3000` and `null`.

## Load balancing: two copies of the app

[`stages/5-load-balance.conf`](stages/5-load-balance.conf):

```
$ head -5 conf.d/default.conf
upstream api_servers {
    zone api_servers 64k;
    server api:3000;
}

$ grep proxy_pass conf.d/default.conf
        proxy_pass http://api_servers/;
        proxy_pass http://shop:3000/;
$ docker compose up -d --scale api=2
[+] up 4/4
 ✔ Container nginx-proxy-api-1    Running     0.0s
 ✔ Container nginx-proxy-shop-1   Running     0.0s
 ✔ Container nginx-proxy-nginx-1  Running     0.0s
 ✔ Container nginx-proxy-api-2    Started     0.1s
$ docker compose exec nginx nginx -s reload
2026/12/19 00:31:11 [notice] 39#39: signal process started
$ curl localhost:8098/api/
{
  "app": "api",
  "served_by": "1701b55a6d0d",
  "path": "/",
  "host": "localhost",
  "client": "172.31.0.4",
  "x_forwarded_for": "192.168.65.1"
}
$ curl localhost:8098/api/
{
  "app": "api",
  "served_by": "15862883d0e1",
  "path": "/",
  "host": "localhost",
  "client": "172.31.0.4",
  "x_forwarded_for": "192.168.65.1"
}
```

`upstream api_servers` is a named group of servers, and `proxy_pass` points at the group's name. Two different `served_by` values: Nginx took turns between the two copies (round robin).

- **Why `zone`?** Nginx runs several worker processes. Without a zone, each keeps its own turns, so a new request can land on a fresh worker that starts with the first copy, and you see the same copy every time. The zone keeps the turns in memory the workers share.
- **Why reload after scaling?** Nginx looks up the name `api` only when it starts or reloads. After `--scale api=2` the name has two addresses, but Nginx knows only the first until you reload.

## Clean up

```
$ docker compose down
[+] down 4/4
 ✔ Container nginx-proxy-nginx-1  Removed     0.2s
 ✔ Container nginx-proxy-api-1    Removed     3.2s
 ✔ Container nginx-proxy-shop-1   Removed     3.2s
 ✔ Network nginx-proxy_default    Removed     0.1s
```

Your files and the downloaded images stay. Delete the `default.conf.bak` that `sed` left, or the whole folder.

## Cheat sheet

| | |
|---|---|
| address | the service name: `http://api:3000` |
| path as-is | `proxy_pass http://api:3000;` |
| strip `/api/` | `proxy_pass http://api:3000/;` |
| real visitor | `proxy_set_header Host $host;` and `proxy_set_header X-Forwarded-For $proxy_add_x_forwarded_for;` |
| copies | `upstream` + `zone api_servers 64k;` |
| after changes | `nginx -t`, then `nginx -s reload` (after scaling, too) |

## On a server, and Windows

From the docs, not recorded here:

| | |
|---|---|
| no Docker | app on the same machine: `proxy_pass http://127.0.0.1:3000;` |
| Ubuntu | `sudo nginx -t` and `sudo systemctl reload nginx` |
| more headers | `proxy_set_header X-Real-IP $remote_addr;` and `proxy_set_header X-Forwarded-Proto $scheme;` |
| Windows | the same `docker compose` commands in PowerShell; `curl.exe` |

Next: [Nginx 403 Forbidden, fixed live](../nginx-403/). The HTTPS lesson this video ends on: [nginx-https](../nginx-https/).
