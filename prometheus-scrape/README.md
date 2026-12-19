# How Prometheus scrapes: practice files

For the video [Prometheus target DOWN? connection refused, no such host, context deadline exceeded: fixed live](https://youtu.be/r8Hid5FsQAk) (13:41), video 2 of **Prometheus and Grafana, zero to hero** ([playlist](https://www.youtube.com/playlist?list=PLfphyIH3yrac)). Before it: [Prometheus and Grafana for beginners](https://youtu.be/EC7MTr9Loy8) ([lab](../prometheus-first/)).

Start from the `monitoring` folder of video 1 (`compose.yaml` and `prometheus.yml` from [`prometheus-first/`](../prometheus-first/)), then `docker compose up -d`. Prometheus: http://localhost:9090, Status, Target health.

Open prometheus.yml from the terminal: Mac `open -e prometheus.yml`, Windows `notepad prometheus.yml`, Linux `nano prometheus.yml`. Use spaces, never Tab.

## The five mistakes

| You change | You see | Why | Fix |
|---|---|---|---|
| `node-exporter:9100` → `localhost:9100`, save, no restart | Nothing changes: still node-exporter, UP | Prometheus doesn't watch the file | `docker compose restart prometheus` |
| the same, then restart | DOWN: `dial tcp [::1]:9100: connect: connection refused` | inside the Prometheus container, localhost is Prometheus itself | use the service name `node-exporter:9100` |
| `node-exportr:9100` (typo) | DOWN: `lookup node-exportr on 127.0.0.11:53: no such host` | Docker's name server doesn't know that name | fix the spelling (or put the container on the same network) |
| add stuck-app (below) | DOWN: `context deadline exceeded`, scrape takes 10 s | it accepts the connection and never answers; 10 s is the default scrape_timeout | fix the app; if it's only slow, raise `scrape_timeout` for that job (at most the scrape interval) |
| 3 spaces before `- job_name: node` | `docker compose ps`: no prometheus. `docker compose logs --tail 1 prometheus`: `yaml: line 8: did not find expected '-' indicator` | the dash doesn't line up; this kind of YAML error counts lines from 0, so line 8 = your editor's line 9 | remove the space, `docker compose up -d` |

## The stuck app

Paste [`stuck-compose.txt`](stuck-compose.txt) at the very end of `compose.yaml` (so `stuck-app:` lines up with `grafana:`), and [`stuck-job.txt`](stuck-job.txt) at the very end of `prometheus.yml` (so its dash lines up with the other two). Then:

```
docker compose up -d
docker compose restart prometheus
```

`nc -lk -p 8080 -e sleep 3600` (busybox, in alpine) accepts every connection and never sends a byte. The app target shows UNKNOWN for about half a minute, then DOWN.

## Every command from the video

```
cat prometheus.yml
docker compose restart prometheus        # after every edit of prometheus.yml
docker compose up -d                     # after editing compose.yaml
docker compose ps                        # is prometheus in the list?
docker compose logs --tail 1 prometheus  # why did it stop?
docker compose down                      # clean up: run this BEFORE you remove the stuck-app lines
```

Query in Prometheus: `up` (1 = the last scrape worked, 0 = it failed).

In a terminal, `docker compose restart` can stay on `restart 0/1 ... Restarting`. When the prompt comes back, the restart is done.

On Linux with Docker Engine, the refused address can be `127.0.0.1:9100` instead of `[::1]:9100`. If Prometheus is installed directly on a server (not in a container) with node exporter on that same server, `localhost:9100` is right.

Next: [PromQL for beginners: rate vs increase, sum by, and your first useful query](../prometheus-promql/).
