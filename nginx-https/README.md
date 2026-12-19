# Nginx, zero to hero: video 6

For the video [HTTPS on Nginx for beginners: self-signed certificate, listen 443 ssl, redirect HTTP to HTTPS](https://youtu.be/ZdsCpvT_P40) (11:20), video 6 of **Nginx, zero to hero** ([playlist](https://www.youtube.com/playlist?list=PLB8rV0GJ_l_g)). Previous video: [Nginx 403 Forbidden](../nginx-403/).

| File | What |
|---|---|
| [`conf.d/default.conf`](conf.d/default.conf) | the HTTPS server as the video starts it: `listen 443;`, **without** `ssl` (the bug), the certificate and key paths, and a `location /` that answers `Hello over HTTPS` |
| [`redirect.conf`](redirect.conf) | a port 80 server that sends every plain HTTP request to HTTPS with `return 301`. Copy it into `conf.d/` for the redirect part |

There's no certificate or key in this folder: you make your own with one command below. Never commit a private key; the [`.gitignore`](.gitignore) here keeps `certs/` out of git.

You need Docker: Docker Desktop on a Mac or Windows, Docker Engine on Linux. Recorded on a Mac with nginx 1.31.2 (`nginx:alpine`), the `alpine/openssl` image, and the Mac's curl 8.7.1 (LibreSSL); every output below is from the video. Container IDs, dates and process numbers (`45#45`) will differ on yours, and so will curl's error text on Linux or Windows (the numbers 35 and 60 stay the same). Ports: 8100 for HTTP and 8443 for HTTPS, so nothing else on your computer gets in the way; on a real server they're 80 and 443.

On Windows, use PowerShell, not Command Prompt: the docker commands are the same. Type `curl.exe` for `curl`. There's no `sed`: make the edit in an editor. In the older Windows PowerShell, run commands joined by `&&` one at a time.

## Get the files

```bash
mkdir nginx-https
cd nginx-https
mkdir conf.d
curl -o conf.d/default.conf https://raw.githubusercontent.com/chaitanyakatari/ckthedevopsguy-labs/main/nginx-https/conf.d/default.conf
curl -O https://raw.githubusercontent.com/chaitanyakatari/ckthedevopsguy-labs/main/nginx-https/redirect.conf
```

## Make a self-signed certificate

openssl runs from a small Docker image, so the command is the same on every OS and there's nothing to install:

```
$ mkdir certs
$ docker run --rm -v "$PWD/certs:/certs" alpine/openssl req -x509 -newkey rsa:2048 -nodes -keyout /certs/key.pem -out /certs/cert.pem -subj /CN=localhost -addext subjectAltName=DNS:localhost -quiet
-----
$ ls certs
cert.pem        key.pem
```

| Part | Means |
|---|---|
| `req -x509` | make a self-signed certificate |
| `-newkey rsa:2048` | with a new key |
| `-nodes` | no password on the key, so Nginx can read it (newer openssl also calls it `-noenc`) |
| `-keyout` / `-out` | where the key and the certificate go |
| `-subj /CN=localhost` and `-addext subjectAltName=DNS:localhost` | the name it's for |

`cert.pem` is the certificate (public), `key.pem` the private key: keep it secret, never share it, never put it on GitHub. With no `-days`, the certificate lasts 30 days; add `-days 365` for a year. The first run downloads the image.

## listen 443 ssl: the missing word

```
$ cat conf.d/default.conf
server {
    listen 443;
    ssl_certificate     /etc/nginx/certs/cert.pem;
    ssl_certificate_key /etc/nginx/certs/key.pem;

    location / {
        return 200 "Hello over HTTPS\n";
    }
}
$ docker run -d --name secure -p 8100:80 -p 8443:443 -v "$PWD/conf.d:/etc/nginx/conf.d" -v "$PWD/certs:/etc/nginx/certs" nginx:alpine
0d571fb5773fb0b89f3113d24236bc293340b7bab655e049b48cda567ea49e11
$ curl https://localhost:8443
curl: (35) LibreSSL/3.3.6: error:1404B42E:SSL routines:ST_CONNECT:tlsv1 alert protocol version
$ docker logs --tail 1 secure
192.168.65.1 - - [19/Dec/2026:01:29:43 +0000] "\x16\x03\x01\x01:\x01\x00\x016\x03\x03\xB3\xB7\x9F6A\x0B\xACK|\xEB\x1C\x08\x01\xF0\xF2\x06=80\x1E\xD7\xE6\xEAu\x93+\xFA1Lv\xD9\xC1 \xB3S\x14\xAB\xC6\xA8\x1B\xF4\x9A58\xE5](\x19Z\xB5#p\x12\x1D\xB53Q\xC1\xF1n" 400 157 "-" "-" "-"
$ sed -i.bak 's/listen 443;/listen 443 ssl;/' conf.d/default.conf
$ docker exec secure nginx -t && docker exec secure nginx -s reload
nginx: the configuration file /etc/nginx/nginx.conf syntax is ok
nginx: configuration file /etc/nginx/nginx.conf test is successful
2026/12/19 01:30:46 [notice] 45#45: signal process started
```

curl error 35: the secure connection never started. On a Mac curl says `protocol version`; on Linux it usually says `wrong version number`. The log shows why: curl opened an encrypted connection, but Nginx expected plain HTTP on that port, read scrambled bytes and answered 400. `listen 443;` alone doesn't turn on encryption. It needs the word `ssl`.

## Self-signed: curl (60) and the browser warning

```
$ curl https://localhost:8443
curl: (60) SSL certificate problem: self signed certificate
More details here: https://curl.se/docs/sslcerts.html

curl failed to verify the legitimacy of the server and therefore could not
establish a secure connection to it. To learn more about this situation and
how to fix it, please visit the web page mentioned above.
$ curl --cacert certs/cert.pem https://localhost:8443
Hello over HTTPS
```

35 meant no encryption at all. 60 means encryption works, but curl doesn't trust a certificate nobody vouched for: HTTPS is on. `--cacert` trusts exactly this certificate, so the connection is encrypted and checked. `-k` skips the check completely: only for a quick test.

In a browser (from the docs, not recorded here):

| | |
|---|---|
| Chrome, Edge | Your connection is not private |
| code | `NET::ERR_CERT_AUTHORITY_INVALID` |
| Firefox | Warning: Potential Security Risk Ahead |
| why | self-signed: no authority vouched for it |
| your own test | Advanced, then continue (only for localhost) |

## Redirect HTTP to HTTPS

Copy `redirect.conf` into `conf.d/`, then `docker exec secure nginx -t && docker exec secure nginx -s reload`:

```
$ cat conf.d/redirect.conf
server {
    listen 80;
    return 301 https://$host:8443$request_uri;
}
$ curl -I localhost:8100/notes
HTTP/1.1 301 Moved Permanently
Server: nginx/1.31.2
Date: Sat, 19 Dec 2026 00:14:34 GMT
Content-Type: text/html
Content-Length: 169
Connection: keep-alive
Location: https://localhost:8443/notes

$ curl -L --cacert certs/cert.pem localhost:8100/notes
Hello over HTTPS
```

`$host` is the name the visitor asked for, `$request_uri` the path. `:8443` is only there because of the practice port: on a real server it's `return 301 https://$host$request_uri;`. `-I` shows only the headers; `-L` follows the redirect, as browsers do.

## Clean up

```
$ docker rm -f secure
secure
$ rm -rf certs
```

Delete `certs`: it holds a private key. `rm -rf` has no undo, so check the name. On Windows: `Remove-Item -Recurse certs`.

## Let's Encrypt on a real server

From the docs, not recorded here (it needs a public domain):

| | |
|---|---|
| needs | a domain whose DNS points at your server |
| open | port 80 (and 443) to the internet |
| tool | certbot: `sudo certbot --nginx -d example.com` |
| it does | gets the certificate, adds the SSL lines to your Nginx config |
| renews | 90 days now, getting shorter (45 by 2028): certbot renews automatically. Check with `sudo certbot renew --dry-run` |
| files | `/etc/letsencrypt/live/<domain>/fullchain.pem` and `privkey.pem` |

## Cheat sheet

| | |
|---|---|
| turn it on | `listen 443 ssl;` (not just 443) |
| files | `ssl_certificate` + `ssl_certificate_key` |
| curl (35) | probably no `ssl` on the listen line |
| curl (60) | self-signed: `--cacert cert.pem` |
| redirect | `return 301 https://$host$request_uri;` |
| real site | Let's Encrypt: `certbot --nginx` |

## On a server, and Windows

From the docs, not recorded here:

| | |
|---|---|
| Ubuntu | `sudo snap install --classic certbot` (or the apt package `python3-certbot-nginx`) |
| test, reload | `sudo nginx -t`, `sudo systemctl reload nginx` |
| firewall | ports 80 and 443 open (ufw: `sudo ufw allow 'Nginx Full'`) |
| Mac / Windows | the same docker commands; Windows: no `sed`, `curl.exe` |

Next: [the full course](../nginx-full-course/), all six Nginx lessons in one video (1:13:45).
