# Nginx, zero to hero: video 5

For the video [Nginx 403 Forbidden: every common cause, fixed live (permissions, index, deny rules)](https://youtu.be/BNwzP_XoL8I) (10:51), video 5 of **Nginx, zero to hero** ([playlist](https://www.youtube.com/playlist?list=PLB8rV0GJ_l_g)). Previous video: [Nginx reverse proxy in Docker Compose](../nginx-proxy/). Got a 502 instead? See [Nginx 502 Bad Gateway](../nginx-502/).

| File | What |
|---|---|
| [`conf.d/default.conf`](conf.d/default.conf) | serves `/usr/share/nginx/html`, and only lets `127.0.0.1` into `/admin/` |

You need Docker: Docker Desktop on a Mac or Windows, Docker Engine on Linux. Recorded on a Mac with nginx 1.31.2 (`nginx:alpine`) and curl 8.7.1; every output below is from the video. Dates, times and process numbers (`30#30`) will differ on yours. `192.168.65.1` is Docker Desktop's address for your computer; on Linux you'll see a different one.

## Start it

```bash
mkdir nginx-403
cd nginx-403
mkdir conf.d
curl -o conf.d/default.conf https://raw.githubusercontent.com/chaitanyakatari/ckthedevopsguy-labs/main/nginx-403/conf.d/default.conf
docker run -d --name nginx -p 8095:80 -v "$PWD/conf.d:/etc/nginx/conf.d" nginx:alpine
```

Then make the site's files inside the container, as one line:

```bash
docker exec nginx sh -c 'cd /usr/share/nginx/html && echo "my notes" > notes.txt && chmod 600 notes.txt && mkdir private && echo "<h1>Private page</h1>" > private/page.html && chmod 700 private && mkdir docs && echo "<h1>Docs</h1>" > docs/index.htm && mkdir admin && echo "<h1>Admin</h1>" > admin/index.html'
```

That's one file only root may read (`notes.txt`, 600), a folder only root may enter (`private`, 700), a folder whose index file has the wrong name (`docs/index.htm`), and a page behind a deny rule (`admin/`). The files live inside the container on purpose: folders shared from a Mac or Windows into a container don't enforce these permissions, so `chmod 600` there would still serve the file. On Linux, mounted folders keep their permissions, and you'd see these 403s there too.

On Windows, the docker commands are the same in PowerShell; type `curl.exe` for `curl`.

## The 403

```
$ curl localhost:8095/notes.txt
<html>
<head><title>403 Forbidden</title></head>
<body>
<center><h1>403 Forbidden</h1></center>
<hr><center>nginx/1.31.2</center>
</body>
</html>
```

403 means Nginx understood the request and refuses it. Not 404 (nothing there), not 401 (log in first). The page never says why; the error log does: `docker logs nginx`.

## Cause 1: the file isn't readable

```
$ docker logs --tail 2 nginx
2026/12/19 00:36:51 [error] 30#30: *1 open() "/usr/share/nginx/html/notes.txt" failed (13: Permission denied), client: 192.168.65.1, server: , request: "GET /notes.txt HTTP/1.1", host: "localhost:8095"
192.168.65.1 - - [19/Dec/2026:00:36:51 +0000] "GET /notes.txt HTTP/1.1" 403 153 "-" "curl/8.7.1" "-"
$ docker exec nginx ls -l /usr/share/nginx/html/notes.txt
-rw-------    1 root     root             9 Dec 19 00:36 /usr/share/nginx/html/notes.txt
$ docker exec nginx grep '^user' /etc/nginx/nginx.conf
user  nginx;
$ docker exec nginx chmod 644 /usr/share/nginx/html/notes.txt
$ curl localhost:8095/notes.txt
my notes
```

`(13: Permission denied)`: 13 is the system's error number for permission denied. The line also shows the full path Nginx tried; if that isn't where your files are, the `root` or `alias` is wrong, not the permissions. Only root may read the file, and Nginx reads files as the user `nginx`. `chmod 644`: everyone reads, only the owner changes it. Never `chmod 777`.

## Cause 2: a folder in the way

```
$ curl localhost:8095/private/page.html
<html>
<head><title>403 Forbidden</title></head>
<body>
<center><h1>403 Forbidden</h1></center>
<hr><center>nginx/1.31.2</center>
</body>
</html>
$ docker logs --tail 2 nginx
2026/12/19 00:19:14 [error] 30#30: *2 open() "/usr/share/nginx/html/private/page.html" failed (13: Permission denied), client: 192.168.65.1, server: , request: "GET /private/page.html HTTP/1.1", host: "localhost:8095"
192.168.65.1 - - [19/Dec/2026:00:19:14 +0000] "GET /private/page.html HTTP/1.1" 403 153 "-" "curl/8.7.1" "-"
$ docker exec nginx ls -l /usr/share/nginx/html
total 24
-rw-r--r--    1 root     root           497 Jun 17  2026 50x.html
drwxr-xr-x    2 root     root          4096 Dec 19 00:19 admin
drwxr-xr-x    2 root     root          4096 Dec 19 00:19 docs
-rw-r--r--    1 root     root           896 Jun 17  2026 index.html
-rw-------    1 root     root             9 Dec 19 00:19 notes.txt
drwx------    2 root     root          4096 Dec 19 00:19 private
$ docker exec nginx chmod 755 /usr/share/nginx/html/private
$ curl localhost:8095/private/page.html
<h1>Private page</h1>
```

The same error, but the file is fine: the folder `private` is `drwx------`. To reach a file, Nginx needs `x` on every folder on the way (for a folder, `x` means "may go through"). `chmod 755`: the owner changes it, everyone can go through it. Nginx still won't list it on the web. On a Linux server, the classic case is a site in your home folder: give it `x` only (`chmod o+x`), or move the site to `/var/www`.

## Cause 3: no index.html

```
$ curl localhost:8095/docs/
<html>
<head><title>403 Forbidden</title></head>
<body>
<center><h1>403 Forbidden</h1></center>
<hr><center>nginx/1.31.2</center>
</body>
</html>
$ docker logs --tail 2 nginx
192.168.65.1 - - [19/Dec/2026:00:22:14 +0000] "GET /docs/ HTTP/1.1" 403 153 "-" "curl/8.7.1" "-"
2026/12/19 00:22:14 [error] 29#29: *2 directory index of "/usr/share/nginx/html/docs/" is forbidden, client: 192.168.65.1, server: , request: "GET /docs/ HTTP/1.1", host: "localhost:8095"
$ docker exec nginx ls /usr/share/nginx/html/docs
index.htm
$ docker exec -w /usr/share/nginx/html/docs nginx mv index.htm index.html
$ curl localhost:8095/docs/
<h1>Docs</h1>
```

When you ask for a folder, Nginx looks for an index file. This config has no `index` line, so the default applies: `index.html` only. With none there, Nginx won't list the folder, so: 403. Rename the file, or add the name to the index line (`index index.html index.htm;`, plus `index.php` for a PHP site), then `nginx -t` and `nginx -s reload`. `autoindex on;` would list every file in the folder: only use it if you want everyone to see them all.

## Cause 4: a deny rule

```
$ curl localhost:8095/admin/
<html>
<head><title>403 Forbidden</title></head>
<body>
<center><h1>403 Forbidden</h1></center>
<hr><center>nginx/1.31.2</center>
</body>
</html>
$ docker logs --tail 2 nginx
2026/12/18 21:38:21 [error] 30#30: *2 access forbidden by rule, client: 192.168.65.1, server: , request: "GET /admin/ HTTP/1.1", host: "localhost:8095"
192.168.65.1 - - [18/Dec/2026:21:38:21 +0000] "GET /admin/ HTTP/1.1" 403 153 "-" "curl/8.7.1" "-"
$ cat conf.d/default.conf
server {
    listen 80;
    root /usr/share/nginx/html;

    location /admin/ {
        allow 127.0.0.1;
        deny all;
    }
}
$ docker exec nginx wget -qO- 127.0.0.1/admin/
<h1>Admin</h1>
```

Nginx checks `allow` and `deny` from the top, and the first match wins. The request came in through Docker from `192.168.65.1`, not `127.0.0.1`, so `deny all` matched. From inside the container it's 127.0.0.1, and the page loads: the rule works as written. If you should get in, allow the address the log shows. Behind a load balancer, the log shows the balancer's address: allowing that lets everyone in. If you shouldn't get in, the 403 is doing its job.

## Clean up

```bash
docker rm -f nginx
```

(Not recorded in the video.)

## Other 403 causes you'll see

From the docs, not recorded here:

| | |
|---|---|
| SELinux (Red Hat, Rocky, Fedora) | 13 with permissions that look right: `restorecon -Rv /var/www` |
| home folder | `namei -l /full/path` shows every folder's permissions |
| `try_files $uri/` | a folder with no index: the same `directory index ... is forbidden` |
| Cloudflare / WAF | a branded 403 page didn't come from your Nginx; your log has no line for it |
| hidden files | keep rules that deny `/.` (they protect `.git`, `.env`), but let `/.well-known` through for Let's Encrypt |

## Read the log, find the cause

| The error log says | Fix |
|---|---|
| `13` on a file | files 644, folders 755. Never 777 |
| `13`, the file is fine | a folder without `x`: `chmod 755` |
| `directory index of ... is forbidden` | no `index.html`: add one, or fix the `index` line |
| `access forbidden by rule` | `allow` / `deny`: check the client address |
| `13`, permissions look right | SELinux: `restorecon -Rv` |
| no line at all | blocked before Nginx (CDN, firewall) |

## Windows, and Nginx without Docker

From the docs, not recorded here:

| | |
|---|---|
| Windows | the same docker commands in PowerShell; `curl.exe` |
| shared folders | Mac and Windows shares don't enforce `chmod` |
| Linux server | `sudo tail /var/log/nginx/error.log` |
| fix files | `sudo chmod 644 file`, `sudo chmod 755 folder` |
| Ubuntu / Debian | their own Nginx package runs as `www-data`: check the `user` line |

Next: [HTTPS on Nginx: a self-signed certificate, listen 443 ssl, and the redirect](../nginx-https/).
