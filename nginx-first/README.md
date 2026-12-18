# Nginx, zero to hero: video 1

For the video [What is Nginx? Web server vs reverse proxy, explained with a real container](https://youtu.be/ZW3tAb31V0U) (14:01), the first video of **Nginx, zero to hero** ([playlist](https://www.youtube.com/playlist?list=PLB8rV0GJ_l_g)).

| File | What |
|---|---|
| [`app.py`](app.py) | a tiny Python web app on port 3000. `/` answers `{"message": "Hello from the app", "path": ...}`. (It also has `/slow` and `/crash` pages; this video doesn't use them.) |
| [`conf.d/default.conf`](conf.d/default.conf) | the Nginx config for job 2: files from `/usr/share/nginx/html`, and `/api/` passed to the app |

You need Docker: Docker Desktop on a Mac or Windows, Docker Engine on Linux. You don't install Nginx; Docker downloads `nginx:alpine` the first time. Recorded on a Mac with nginx 1.31.2 (`nginx:alpine`) and curl 8.7.1; every output below is from the video. Container IDs, dates and times will differ on yours.

## Get the files

Make a folder, go into it, and save `app.py` there and `default.conf` in a `conf.d` folder inside it (on GitHub: open the file, Download raw file):

```
nginx-first/
├── app.py
└── conf.d/
    └── default.conf
```

```bash
mkdir nginx-first
cd nginx-first
mkdir conf.d
curl -O https://raw.githubusercontent.com/chaitanyakatari/ckthedevopsguy-labs/main/nginx-first/app.py
curl -o conf.d/default.conf https://raw.githubusercontent.com/chaitanyakatari/ckthedevopsguy-labs/main/nginx-first/conf.d/default.conf
```

**Windows:** the docker commands are the same in PowerShell. Type `curl.exe`, not `curl`, so you get the real curl.

## Job 1: a web server

```
$ docker run -d --name web -p 8096:80 nginx:alpine
a5a58534c1bede112012c9252273508603ed058b460f02fd7ed96ae90ba81c4a
$ curl -I localhost:8096
HTTP/1.1 200 OK
Server: nginx/1.31.2
Date: Wed, 16 Dec 2026 04:48:25 GMT
Content-Type: text/html
Content-Length: 896
Last-Modified: Wed, 17 Jun 2026 15:58:07 GMT
Connection: keep-alive
ETag: "6a32c40f-380"
Accept-Ranges: bytes
```

`-d` runs it in the background, `--name web` names the container, `-p 8096:80` connects your port 8096 to port 80 inside. `curl -I` asks only for the headers. Open http://localhost:8096 in a browser for the "Welcome to nginx!" page.

```
$ docker port web
80/tcp -> 0.0.0.0:8096
80/tcp -> [::]:8096
$ docker exec web ls /usr/share/nginx/html
50x.html
index.html
$ docker rm -f web
web
```

## Your own page

```
$ mkdir site
$ echo '<h1>My first site</h1>' > site/index.html
$ docker run -d --name web -p 8096:80 -v "$PWD/site:/usr/share/nginx/html" nginx:alpine
83363b3dd2394dc440d6b2e0e2cddf01bc0ef91b7920d5dce2f8cf7762b51e94
$ curl localhost:8096
<h1>My first site</h1>
$ echo '<h1>My first site, version 2</h1>' > site/index.html
$ curl localhost:8096
<h1>My first site, version 2</h1>
```

`-v` shares your `site` folder as Nginx's html folder. A changed file shows up at once, no restart. (A changed *config* needs a reload: next lesson.)

**Windows PowerShell 5:** make the file with `Set-Content site/index.html '<h1>My first site</h1>'` instead of `>`, or it gets the wrong encoding (PowerShell 7 is fine with `>`). Where a colon comes right after `$PWD`, write `${PWD}`, as in `-v "${PWD}:/app"`. These come from Microsoft's docs and weren't run in the video.

## A missing page, and the logs

```
$ curl localhost:8096/nope.html
<html>
<head><title>404 Not Found</title></head>
<body>
<center><h1>404 Not Found</h1></center>
<hr><center>nginx/1.31.2</center>
</body>
</html>
$ docker logs --tail 2 web
2026/12/13 13:28:14 [error] 35#35: *2 open() "/usr/share/nginx/html/nope.html" failed (2: No such file or directory), client: 192.168.65.1, server: localhost, request: "GET /nope.html HTTP/1.1", host: "localhost:8096"
192.168.65.1 - - [13/Dec/2026:13:28:14 +0000] "GET /nope.html HTTP/1.1" 404 153 "-" "curl/8.7.1" "-"
```

The error log line shows the exact path Nginx tried; the access log line shows the request and the 404. (192.168.65.1 is Docker Desktop's address for your Mac.)

## Job 2: a reverse proxy

```
$ docker network create shop
9b0b4899dd61f82d7daafc2a532efa8d94a0108048a1d29a749c031c7e06bbdf
$ docker run -d --name hello --network shop -v "$PWD:/app" python:3.13-alpine python /app/app.py
1401c86181f1dfd113fb57b2532fc0ad16c3a5b555391cd1ae2cd5d6f2a5c2b0
$ cat conf.d/default.conf
server {
    listen 80;

    location / {
        root /usr/share/nginx/html;
    }

    location /api/ {
        proxy_pass http://hello:3000;
    }
}
$ docker rm -f web
web
$ docker run -d --name web --network shop -p 8096:80 -v "$PWD/site:/usr/share/nginx/html" -v "$PWD/conf.d:/etc/nginx/conf.d" nginx:alpine
200a1b7672d033d9be87b23c24bc4d18dd43153ac1804af22bf149bdc35d1b16
$ curl localhost:8096
<h1>My first site, version 2</h1>
$ curl -i localhost:8096/api/
HTTP/1.1 200 OK
Server: nginx/1.31.2
Date: Wed, 16 Dec 2026 04:57:57 GMT
Content-Type: application/json
Content-Length: 51
Connection: keep-alive

{"message": "Hello from the app", "path": "/api/"}
$ docker logs hello
app listening on 0.0.0.0:3000
app: GET /api/
```

- The app container `hello` has no `-p`: you can't reach it from your computer, only through Nginx.
- On the `shop` network, Nginx finds the app by its container name: `http://hello:3000`.
- The second `-v` puts `conf.d/` over Nginx's config folder, so `/` still serves your files and `/api/` goes to the app.
- `curl -i` shows the headers and the body: `Server: nginx/1.31.2`, but the body came from the app.

## Clean up

```
$ docker rm -f web hello
web
hello
$ docker network rm shop
shop
```

Your `site` folder, `app.py` and `conf.d/` stay on your computer.

## Cheat sheet

| Command | What |
|---|---|
| `docker run -d --name web -p 8096:80 nginx:alpine` | Nginx on port 8096 |
| `-v "$PWD/site:/usr/share/nginx/html"` | serve your own files |
| `-v "$PWD/conf.d:/etc/nginx/conf.d"` | use your own config |
| `docker logs web` | access log and error log |
| `location /api/ { proxy_pass http://hello:3000; }` | pass requests to an app |
| `docker rm -f web hello` | clean up |

## If it goes wrong

- **Port 8096 is taken:** use any free number on the left of `-p`, like `8097:80`, and use it everywhere.
- **The browser still shows the old page:** that's the browser's cache. `curl` never caches.

## Without Docker

Not recorded in the video. On Ubuntu: `sudo apt install nginx` (it starts on its own; `systemctl status nginx`), pages in `/var/www/html`, config in `/etc/nginx`, logs in `/var/log/nginx`. On a Mac: `brew install nginx`, then `brew services start nginx` (port 8080 by default). On Windows, use Docker as in the video.

Next: [Nginx 502 Bad Gateway: every cause, fixed live](../nginx-502/).
