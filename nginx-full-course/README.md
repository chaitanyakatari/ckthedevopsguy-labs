# Nginx, zero to hero: the full course

For the video [Nginx full course for beginners: zero to hero (config, reverse proxy, HTTPS, 502 and 403)](https://youtu.be/kYdG5mP6m4I) (1:13:45), part of **Nginx, zero to hero** ([playlist](https://www.youtube.com/playlist?list=PLB8rV0GJ_l_g)).

The six Nginx lessons in one video, with new cards between them. Nothing was re-recorded: every command and output is the one from the lesson, run for real with nginx 1.31.2 in Docker on a Mac, mistakes included. Each lesson was made as its own video, so when a lesson says "this video" it means that lesson, and its files are in that lesson's folder below. The order here is not the order the lessons came out: 502 Bad Gateway is lesson 5 in the course, so "my 502 video" in lesson 3 means lesson 5, at [49:15](https://youtu.be/kYdG5mP6m4I?t=2955).

## The six lessons

| Lesson | Starts at | What it covers | Lab folder |
|---|---|---|---|
| 1. What Nginx is | [2:21](https://youtu.be/kYdG5mP6m4I?t=141) | Docker and a folder, Nginx as a web server, your own page, a missing page and the logs, Nginx as a reverse proxy, why put Nginx in front of an app | [`nginx-first/`](../nginx-first/) |
| 2. The Nginx config | [14:00](https://youtu.be/kYdG5mP6m4I?t=840) | how a config is built, reading it line by line, test then reload, a missing semicolon, which location wins, the root vs alias 404 trap | [`nginx-config/`](../nginx-config/) |
| 3. Reverse proxy in Docker Compose | [27:30](https://youtu.be/kYdG5mP6m4I?t=1650) | the compose file, the trailing slash trap, proxy headers, two apps behind one Nginx, load balancing | [`nginx-proxy/`](../nginx-proxy/) |
| 4. HTTPS on Nginx | [38:18](https://youtu.be/kYdG5mP6m4I?t=2298) | a self-signed certificate, `listen 443 ssl`, curl (60) and the browser warning, redirecting HTTP to HTTPS, Let's Encrypt on a real server | [`nginx-https/`](../nginx-https/) |
| 5. 502 Bad Gateway | [49:15](https://youtu.be/kYdG5mP6m4I?t=2955) | the error log, host not found, the wrong port, localhost inside a container, an app on 127.0.0.1, an app that crashes, 504 for a slow app | [`nginx-502/`](../nginx-502/) |
| 6. 403 Forbidden | [1:02:45](https://youtu.be/kYdG5mP6m4I?t=3765) | a file that isn't readable, a folder in the way, no index.html, a deny rule, reading the log | [`nginx-403/`](../nginx-403/) |

The course ends at [1:12:57](https://youtu.be/kYdG5mP6m4I?t=4377) with a recap card. Every lesson has its own chapters on YouTube, so you can jump straight to a cause.

## Between lessons

Clean up as each lesson shows, and use a new folder for each lesson. Lesson 5 has no clean-up of its own; before lesson 6, as the lesson 6 card says:

```
docker rm -f app nginx
docker network rm web
```

Then use lesson 6's own config: lesson 5's config points at an app that's gone, and Nginx would stop with "host not found in upstream".

On Windows PowerShell, type `curl.exe` instead of `curl`.

## More

New to curl? The curl and HTTP full course: [`http-curl/`](../http-curl/#the-full-course-all-six-lessons-in-one-video).
