# Nginx, zero to hero: video 2

For the video [Nginx 502 Bad Gateway: every cause, fixed live (Docker, proxy_pass, localhost, timeouts)](https://youtu.be/ndIYcoMLifo) (15:02), video 2 of **Nginx, zero to hero** ([playlist](https://www.youtube.com/playlist?list=PLB8rV0GJ_l_g)). Previous video: [What is Nginx?](../nginx-first/).

| File | What |
|---|---|
| [`app.py`](app.py) | a tiny Python web app on port 3000: `/` says hello, `/slow` waits 10 seconds, `/crash` crashes while answering. `HOST` sets the address it listens on (default `0.0.0.0`). Same file as in `nginx-first/`. |
| [`conf.d/default.conf`](conf.d/default.conf) | the Nginx config: pass everything to `http://app:3000` |

You need Docker: Docker Desktop on a Mac or Windows, Docker Engine on Linux. Recorded on a Mac with nginx 1.31.2 (`nginx:alpine`) and curl 8.7.1; every output below is from the video. Dates, times, container IDs and the `172.28.0.x` addresses will differ on yours.

## Get the files and start it

```
nginx-502/
├── app.py
└── conf.d/
    └── default.conf
```

```bash
mkdir nginx-502
cd nginx-502
mkdir conf.d
curl -O https://raw.githubusercontent.com/chaitanyakatari/ckthedevopsguy-labs/main/nginx-502/app.py
curl -o conf.d/default.conf https://raw.githubusercontent.com/chaitanyakatari/ckthedevopsguy-labs/main/nginx-502/conf.d/default.conf
docker network create web
docker run -d --name app --network web -v "$PWD:/app" python:3.13-alpine python /app/app.py
docker run -d --name nginx --network web -p 8095:80 -v "$PWD/conf.d:/etc/nginx/conf.d" nginx:alpine
curl localhost:8095
```

The last line should print `{"message": "Hello from the app", "path": "/"}`. Then break it the ways below.

**Windows:** the docker commands are the same in PowerShell. Type `curl.exe`, not `curl`. Where a colon comes right after `$PWD`, write `${PWD}`: `-v "${PWD}:/app"`. There's no `sed`: open `conf.d/default.conf` in Notepad, change it, save.

**Linux:** put `sudo` in front of `docker` unless you're in the `docker` group.

## 502 Bad Gateway

To get there: `docker stop app`. (The first request after a stop can hang for up to a minute before the 502 appears.)

```
$ curl localhost:8095
<html>
<head><title>502 Bad Gateway</title></head>
<body>
<center><h1>502 Bad Gateway</h1></center>
<hr><center>nginx/1.31.2</center>
</body>
</html>
```

Nginx answered, so Nginx is running. The problem is behind it: 502 means Nginx asked the app and got no usable answer. 504 means the app took too long.

## Cause 1: the app is down

```
$ docker logs --tail 2 nginx
2026/12/18 17:02:38 [error] 29#29: *1 connect() failed (113: Host is unreachable) while connecting to upstream, client: 192.168.65.1, server: , request: "GET / HTTP/1.1", upstream: "http://172.28.0.2:3000/", host: "localhost:8095"
192.168.65.1 - - [18/Dec/2026:17:02:38 +0000] "GET / HTTP/1.1" 502 157 "-" "curl/8.7.1" "-"
$ docker ps -a --filter name=^app$ --format '{{.Names}}: {{.Status}}'
app: Exited (137) About a minute ago
$ docker start app
app
$ curl localhost:8095
{"message": "Hello from the app", "path": "/"}
```

In the Nginx image the error log goes to the container's output, so `docker logs` shows it. The `[error]` line says why; "upstream" is Nginx's word for your app. 113 is an error number from the operating system (on Ubuntu it reads "No route to host"). `Exited (137)`: the app was killed, here by `docker stop`. On a real server, `docker logs app` says why an app stopped.

## Nginx won't start: host not found

To get there: `docker stop app`, then:

```
$ docker restart nginx
nginx
$ docker logs --tail 1 nginx
nginx: [emerg] host not found in upstream "app" in /etc/nginx/conf.d/default.conf:5
$ docker start app nginx
app
nginx
$ curl localhost:8095
{"message": "Hello from the app", "path": "/"}
```

Nginx looks up the name `app` when it starts. With the app container stopped, that name doesn't exist, so Nginx refuses to start. Start the app first, then Nginx. If you recreate the app container, reload Nginx too.

## Cause 2: the wrong port

To get there: change `3000` to `3001` in `conf.d/default.conf`, then `docker restart nginx`.

```
$ docker logs --tail 2 nginx
192.168.65.1 - - [18/Dec/2026:17:09:07 +0000] "GET / HTTP/1.1" 502 157 "-" "curl/8.7.1" "-"
2026/12/18 17:09:07 [error] 30#30: *1 connect() failed (111: Connection refused) while connecting to upstream, client: 192.168.65.1, server: , request: "GET / HTTP/1.1", upstream: "http://172.28.0.2:3001/", host: "localhost:8095"
$ docker logs --tail 1 app
app listening on 0.0.0.0:3000
$ cat conf.d/default.conf
server {
    listen 80;

    location / {
        proxy_pass http://app:3001;
    }
}
$ sed -i.bak 's/3001/3000/' conf.d/default.conf
$ docker exec nginx nginx -t
nginx: the configuration file /etc/nginx/nginx.conf syntax is ok
nginx: configuration file /etc/nginx/nginx.conf test is successful
$ docker exec nginx nginx -s reload
2026/12/18 17:10:32 [notice] 45#45: signal process started
$ curl localhost:8095
{"message": "Hello from the app", "path": "/"}
```

111 Connection refused: Nginx reached the app's container, but nothing listened on that port. `sed -i.bak` edits the file and keeps a backup. After any config change: `nginx -t` to test, then `nginx -s reload`.

## Cause 3: localhost inside a container

To get there: set `proxy_pass http://localhost:3000;` and restart Nginx.

```
$ curl localhost:8095
<html>
<head><title>502 Bad Gateway</title></head>
<body>
<center><h1>502 Bad Gateway</h1></center>
<hr><center>nginx/1.31.2</center>
</body>
</html>
$ docker logs --tail 5 nginx
2026/12/18 17:13:22 [error] 29#29: *1 connect() failed (111: Connection refused) while connecting to upstream, client: 192.168.65.1, server: , request: "GET / HTTP/1.1", upstream: "http://[::1]:3000/", host: "localhost:8095"
2026/12/18 17:13:22 [warn] 29#29: *1 upstream server temporarily disabled while connecting to upstream, client: 192.168.65.1, server: , request: "GET / HTTP/1.1", upstream: "http://[::1]:3000/", host: "localhost:8095"
2026/12/18 17:13:22 [error] 29#29: *1 connect() failed (111: Connection refused) while connecting to upstream, client: 192.168.65.1, server: , request: "GET / HTTP/1.1", upstream: "http://127.0.0.1:3000/", host: "localhost:8095"
2026/12/18 17:13:22 [warn] 29#29: *1 upstream server temporarily disabled while connecting to upstream, client: 192.168.65.1, server: , request: "GET / HTTP/1.1", upstream: "http://127.0.0.1:3000/", host: "localhost:8095"
192.168.65.1 - - [18/Dec/2026:17:13:22 +0000] "GET / HTTP/1.1" 502 157 "-" "curl/8.7.1" "-"
$ sed -i.bak 's/localhost/app/' conf.d/default.conf
$ docker exec nginx nginx -t && docker exec nginx nginx -s reload
nginx: the configuration file /etc/nginx/nginx.conf syntax is ok
nginx: configuration file /etc/nginx/nginx.conf test is successful
2026/12/18 17:16:15 [notice] 45#45: signal process started
$ curl localhost:8095
{"message": "Hello from the app", "path": "/"}
```

`127.0.0.1` and `[::1]` are both localhost. Inside the Nginx container, localhost is the Nginx container itself, and nothing there listens on 3000.

| Where the app is | proxy_pass |
|---|---|
| another container on the same docker network | the container name: `http://app:3000` |
| Docker Compose | the service name |
| on your computer, outside Docker | `http://host.docker.internal:3000` (and the app must listen on more than localhost) |
| Linux without Docker Desktop | add `--add-host=host.docker.internal:host-gateway` to `docker run` |
| Nginx and the app on one server, no Docker | `localhost` is fine |

## Cause 4: the app listens on 127.0.0.1

To get there: `docker rm -f app`, then start it with `-e HOST=127.0.0.1`:
`docker run -d --name app --network web -e HOST=127.0.0.1 -v "$PWD:/app" python:3.13-alpine python /app/app.py`

```
$ docker logs --tail 2 nginx
2026/12/18 17:17:26 [error] 30#30: *1 connect() failed (111: Connection refused) while connecting to upstream, client: 192.168.65.1, server: , request: "GET / HTTP/1.1", upstream: "http://172.28.0.2:3000/", host: "localhost:8095"
192.168.65.1 - - [18/Dec/2026:17:17:26 +0000] "GET / HTTP/1.1" 502 157 "-" "curl/8.7.1" "-"
$ docker logs --tail 1 app
app listening on 127.0.0.1:3000
$ docker rm -f app
app
$ docker run -d --name app --network web -e HOST=0.0.0.0 -v "$PWD:/app" python:3.13-alpine python /app/app.py
b616cbf5e3b70096e4eaec84769243221a032dbd431307676db6d4dcc128b5a3
$ curl localhost:8095
{"message": "Hello from the app", "path": "/"}
```

Right container, right port, still refused: the app only accepts connections from inside its own container. `0.0.0.0` means every address. Many frameworks start on localhost by default (Flask needs `--host 0.0.0.0`).

## Cause 5: the app crashes

```
$ curl localhost:8095/crash
<html>
<head><title>502 Bad Gateway</title></head>
<body>
<center><h1>502 Bad Gateway</h1></center>
<hr><center>nginx/1.31.2</center>
</body>
</html>
$ docker logs --tail 2 nginx
2026/12/18 17:21:13 [error] 28#28: *1 upstream prematurely closed connection while reading response header from upstream, client: 192.168.65.1, server: , request: "GET /crash HTTP/1.1", upstream: "http://172.28.0.2:3000/crash", host: "localhost:8095"
192.168.65.1 - - [18/Dec/2026:17:21:13 +0000] "GET /crash HTTP/1.1" 502 157 "-" "curl/8.7.1" "-"
$ docker logs --tail 5 app
  File "/app/app.py", line 27, in do_GET
    print(notes["missing"])   # a bug: KeyError, so the app never answers
          ~~~~~^^^^^^^^^^^
KeyError: 'missing'
----------------------------------------
```

Nginx connected and sent the request, and the app hung up without answering. The real error is in the app's own logs.

## 504: the app is too slow

To get there: add `proxy_read_timeout 3s;` under `proxy_pass` and reload Nginx.

```
$ cat conf.d/default.conf
server {
    listen 80;

    location / {
        proxy_pass http://app:3000;
        proxy_read_timeout 3s;
    }
}
$ curl localhost:8095/slow
<html>
<head><title>504 Gateway Time-out</title></head>
<body>
<center><h1>504 Gateway Time-out</h1></center>
<hr><center>nginx/1.31.2</center>
</body>
</html>
$ docker logs --tail 2 nginx
2026/12/18 17:23:27 [error] 29#29: *1 upstream timed out (110: Operation timed out) while reading response header from upstream, client: 192.168.65.1, server: , request: "GET /slow HTTP/1.1", upstream: "http://172.28.0.2:3000/slow", host: "localhost:8095"
192.168.65.1 - - [18/Dec/2026:17:23:27 +0000] "GET /slow HTTP/1.1" 504 167 "-" "curl/8.7.1" "-"
```

`/slow` answers after 10 seconds; this Nginx waits only 3 (the default is 60). The real fix is a faster app. If slow is normal for one page, raise `proxy_read_timeout` for that location.

## Other 502 lines (not recorded)

| Log line | Usually |
|---|---|
| `php-fpm.sock` failed (2: No such file or directory) | php-fpm stopped, or the wrong version in the path (`ls /run/php`) |
| (13: Permission denied) | a PHP socket's owner; to a port on Red Hat, Rocky or Fedora: SELinux, `setsebool -P httpd_can_network_connect on` |
| upstream sent too big header | raise `proxy_buffer_size` (`fastcgi_buffer_size` for PHP): not a timeout |
| http vs https | the start of `proxy_pass` must match what the app speaks |
| a 502 page with Cloudflare branding | it came from your server: read your Nginx log. 521 or 522: Cloudflare can't reach your server |

## Cheat sheet

| Log says | Cause |
|---|---|
| 113 Host is unreachable / host not found | in Docker: the app's container is down |
| 111 Connection refused | nothing listening: app down, wrong port, or it listens on 127.0.0.1 |
| upstream `127.0.0.1` or `[::1]` | localhost inside a container: use the container or service name |
| upstream prematurely closed connection | the app crashed: read the app's logs |
| upstream timed out (110), 504 | the app is too slow |
| after a config change | `nginx -t`, then `nginx -s reload` |

## Without Docker

Not recorded in the video. On a Linux server with Nginx installed: `sudo tail /var/log/nginx/error.log` for the same error lines, `sudo nginx -t` and `sudo systemctl reload nginx` to test and reload, and `sudo ss -ltnp` to see what listens on each port and address.

## Clean up

```bash
docker rm -f app nginx
docker network rm web
```

Next: [Nginx config for beginners: server, location, root vs alias](../nginx-config/).
