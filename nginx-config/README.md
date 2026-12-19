# Nginx, zero to hero: video 3

For the video [Nginx config for beginners: server, location, root vs alias (and why your change did nothing)](https://youtu.be/5MClzn_fEp4) (14:37), video 3 of **Nginx, zero to hero** ([playlist](https://www.youtube.com/playlist?list=PLB8rV0GJ_l_g)). Previous video: [Nginx 502 Bad Gateway](../nginx-502/).

| File | What |
|---|---|
| [`conf.d/default.conf`](conf.d/default.conf) | the site's config as the video starts it: `location /` serves Nginx's own page, `location /hello` answers `Hello, version 1` |
| [`files/hello.txt`](files/hello.txt) | one line, `a file from the files folder`, for the root vs alias part |

You need Docker: Docker Desktop on a Mac or Windows, Docker Engine on Linux. Recorded on a Mac with nginx 1.31.2 (`nginx:alpine`) and curl 8.7.1; every output below is from the video. Dates, times and process numbers (`45#45`) will differ on yours. `192.168.65.1` in the logs is Docker Desktop's own address for your computer.

## Get the files and start it

```
nginx-config/
├── conf.d/
│   └── default.conf
└── files/
    └── hello.txt
```

```bash
mkdir nginx-config
cd nginx-config
mkdir conf.d files
curl -o conf.d/default.conf https://raw.githubusercontent.com/chaitanyakatari/ckthedevopsguy-labs/main/nginx-config/conf.d/default.conf
curl -o files/hello.txt https://raw.githubusercontent.com/chaitanyakatari/ckthedevopsguy-labs/main/nginx-config/files/hello.txt
docker run -d --name mysite -p 8097:80 -v "$PWD/conf.d:/etc/nginx/conf.d" -v "$PWD/files:/srv/files" nginx:alpine
curl localhost:8097/hello
```

Windows PowerShell: the same `docker run` line works; type `curl.exe` instead of `curl`, and make the edits below in Notepad instead of `sed`. In PowerShell 5 there is no `&&`: run the two commands one after the other. `sed -i.bak` is the Mac form; on Linux plain `sed -i` works too.

## My change did nothing

```
$ curl localhost:8097/hello
Hello, version 1
$ sed -i.bak 's/version 1/version 2/' conf.d/default.conf
$ curl localhost:8097/hello
Hello, version 1
```

The file changed; Nginx didn't. It reads its config only when it starts or reloads.

## Read the config, line by line

```
$ docker exec mysite grep include /etc/nginx/nginx.conf
    include       /etc/nginx/mime.types;
    include /etc/nginx/conf.d/*.conf;
$ cat conf.d/default.conf
server {
    listen 80;
    server_name localhost;

    location / {
        root /usr/share/nginx/html;
    }

    location /hello {
        return 200 "Hello, version 2\n";
    }
}
```

| Word | Means |
|---|---|
| directive | a name and a value, ending in `;` |
| block | a name, then `{ more directives }` |
| `nginx.conf` | the main file; includes every `conf.d/*.conf` |
| `server` | one site: `listen` (port), `server_name` |
| `location` | one path in the site: what to do with it |

## Test, then reload

```
$ docker exec mysite nginx -t
nginx: the configuration file /etc/nginx/nginx.conf syntax is ok
nginx: configuration file /etc/nginx/nginx.conf test is successful
$ docker exec mysite nginx -s reload
2026/12/18 16:27:40 [notice] 45#45: signal process started
$ curl localhost:8097/hello
Hello, version 2
```

## A missing semicolon

Change to version 3 and drop the `;` after the `return` line:

```
$ sed -i.bak -e 's/version 2/version 3/' -e 's/";$/"/' conf.d/default.conf
$ docker exec mysite nginx -t
2026/12/18 21:11:25 [emerg] 39#39: unexpected "}" in /etc/nginx/conf.d/default.conf:11
nginx: [emerg] unexpected "}" in /etc/nginx/conf.d/default.conf:11
nginx: configuration file /etc/nginx/nginx.conf test failed
$ docker exec mysite nginx -s reload
2026/12/18 21:11:55 [emerg] 45#45: unexpected "}" in /etc/nginx/conf.d/default.conf:11
nginx: [emerg] unexpected "}" in /etc/nginx/conf.d/default.conf:11
$ curl localhost:8097/hello
Hello, version 2
```

Line 11 is only where Nginx noticed: the missing `;` is on line 10. A failed reload keeps the old config running. A restart is different:

```
$ docker restart mysite
mysite
$ curl localhost:8097/hello
curl: (7) Failed to connect to localhost port 8097 after 0 ms: Couldn't connect to server
$ docker logs --tail 1 mysite
nginx: [emerg] unexpected "}" in /etc/nginx/conf.d/default.conf:11
$ sed -i.bak 's/"$/";/' conf.d/default.conf
$ docker start mysite
mysite
$ curl localhost:8097/hello
Hello, version 3
```

## Which location wins?

```
$ curl localhost:8097/hello-there
Hello, version 3
$ sed -i.bak 's|location /hello|location = /hello|' conf.d/default.conf
$ docker exec mysite nginx -t && docker exec mysite nginx -s reload
nginx: the configuration file /etc/nginx/nginx.conf syntax is ok
nginx: configuration file /etc/nginx/nginx.conf test is successful
2026/12/18 16:36:07 [notice] 45#45: signal process started
$ curl localhost:8097/hello-there
<html>
<head><title>404 Not Found</title></head>
<body>
<center><h1>404 Not Found</h1></center>
<hr><center>nginx/1.31.2</center>
</body>
</html>
```

`location /hello` matches every path that starts with `/hello`. `location = /hello` matches only `/hello`.

## root vs alias: the 404 trap

Add this block inside `server` (between `location /` and `location /hello`), with `location /hello` back as it was, then test and reload:

```
    location /files/ {
        root /srv/files;
    }
```

```
$ cat conf.d/default.conf
server {
    listen 80;
    server_name localhost;

    location / {
        root /usr/share/nginx/html;
    }

    location /files/ {
        root /srv/files;
    }

    location /hello {
        return 200 "Hello, version 3\n";
    }
}
$ curl localhost:8097/files/hello.txt
<html>
<head><title>404 Not Found</title></head>
<body>
<center><h1>404 Not Found</h1></center>
<hr><center>nginx/1.31.2</center>
</body>
</html>
$ docker logs --tail 2 mysite
2026/12/18 16:38:11 [error] 29#29: *1 open() "/srv/files/files/hello.txt" failed (2: No such file or directory), client: 192.168.65.1, server: localhost, request: "GET /files/hello.txt HTTP/1.1", host: "localhost:8097"
192.168.65.1 - - [18/Dec/2026:16:38:11 +0000] "GET /files/hello.txt HTTP/1.1" 404 153 "-" "curl/8.7.1" "-"
```

`root` adds the whole request path to the folder: `/srv/files` + `/files/hello.txt`. `alias` replaces the location's part instead:

```
$ sed -i.bak 's|root /srv/files;|alias /srv/files/;|' conf.d/default.conf
$ docker exec mysite nginx -t && docker exec mysite nginx -s reload
nginx: the configuration file /etc/nginx/nginx.conf syntax is ok
nginx: configuration file /etc/nginx/nginx.conf test is successful
2026/12/18 21:15:08 [notice] 45#45: signal process started
$ curl localhost:8097/files/hello.txt
a file from the files folder
```

Drop the slash at the end of the alias, and it breaks again:

```
$ sed -i.bak 's|alias /srv/files/;|alias /srv/files;|' conf.d/default.conf
$ docker exec mysite nginx -t && docker exec mysite nginx -s reload
nginx: the configuration file /etc/nginx/nginx.conf syntax is ok
nginx: configuration file /etc/nginx/nginx.conf test is successful
2026/12/18 21:15:53 [notice] 67#67: signal process started
$ curl localhost:8097/files/hello.txt
<html>
<head><title>404 Not Found</title></head>
<body>
<center><h1>404 Not Found</h1></center>
<hr><center>nginx/1.31.2</center>
</body>
</html>
$ docker logs --tail 2 mysite
2026/12/18 21:16:03 [error] 74#74: *2 open() "/srv/fileshello.txt" failed (2: No such file or directory), client: 192.168.65.1, server: localhost, request: "GET /files/hello.txt HTTP/1.1", host: "localhost:8097"
192.168.65.1 - - [18/Dec/2026:21:16:03 +0000] "GET /files/hello.txt HTTP/1.1" 404 153 "-" "curl/8.7.1" "-"
```

| For `/files/hello.txt` | Nginx opens |
|---|---|
| `root /srv/files;` | `/srv/files/files/hello.txt` (adds) |
| `root /srv;` | `/srv/files/hello.txt` (would work) |
| `alias /srv/files/;` | `/srv/files/hello.txt` (replaces) |
| `alias /srv/files;` | `/srv/fileshello.txt` (slash lost) |

Tip: if the folder's name ends in the location's name, use `root` with the folder above.

## Cheat sheet

| | |
|---|---|
| after a change | `nginx -t`, then `nginx -s reload` |
| test failed at a `}` | look one line above, usually for a `;` |
| never | restart with an untested config |
| `location /x` | every path starting `/x`; `location = /x` is exact |
| `root` | adds the path to the folder |
| `alias` | replaces it: match the slashes at the end |

## On a Linux server, and Windows

| | |
|---|---|
| test | `sudo nginx -t` |
| reload | `sudo systemctl reload nginx` |
| Ubuntu (apt) | your site is `/etc/nginx/sites-available/default` |
| see it all | `sudo nginx -T`: the whole config, joined |
| logs | `sudo`, and `/var/log/nginx/error.log` |
| Windows | Notepad to edit; PowerShell 5: one command at a time |

## Clean up

```
$ docker rm -f mysite
mysite
```

Next: [Nginx reverse proxy in Docker Compose](../nginx-proxy/).
