# Prometheus and Grafana: practice files

For the video [Prometheus and Grafana for beginners: what they do, running in 10 minutes](https://youtu.be/EC7MTr9Loy8) (Prometheus and Grafana, zero to hero, video 1).

The same on a Mac (Terminal), on Windows (PowerShell) and on Linux. You need Docker running: Docker Desktop on a Mac or Windows, Docker Engine with the Compose plugin on Linux.

## Start

1. Make a folder and go into it: `mkdir monitoring` then `cd monitoring`.
2. Save the two files from this folder into it, with these exact names: [`compose.yaml`](compose.yaml) and [`prometheus.yml`](prometheus.yml). On GitHub, open each file and use the download button (Download raw file). On Windows, check the names don't end in `.txt`.
3. `docker compose up -d`

The first run downloads about 600 MB of images (about 2 GB on disk).

| Open | What | Login |
|---|---|---|
| http://localhost:9090 | Prometheus | none |
| http://localhost:3000 | Grafana | admin / admin (you can Skip the new password on your own laptop) |

In Grafana: Connections, Data sources, Add data source, Prometheus. Set the Prometheus server URL to `http://prometheus:9090` (not localhost: Grafana runs in its own container), then Save & test.

## Every command from the video

```
ls                                       # compose.yaml  prometheus.yml
cat compose.yaml
cat prometheus.yml
docker compose up -d                     # start all three in the background
docker compose ps                        # all three Up?
curl localhost:9090/-/healthy            # Windows PowerShell: curl.exe
docker compose exec prometheus sh -c "wget -qO- node-exporter:9100/metrics | grep ^node_load"
docker compose down                      # stop and remove the containers and network
```

Query to type in Prometheus and in Grafana Explore (Code): `node_load1`

## If it goes wrong

- **cannot connect to the Docker daemon** (Windows: **error during connect**): start Docker Desktop and wait until it's running.
- **'compose' is not a docker command** (Linux): install the Docker Compose plugin.
- **port is already allocated**: something else uses 9090 or 3000. In `compose.yaml` change the left number only, e.g. `"9091:9090"` or `"3001:3000"`, and use that port in the browser and in curl. The Grafana data source stays `http://prometheus:9090`.
- **Only two containers in `docker compose ps`**: check the file is named exactly `prometheus.yml`. If it was missing, Docker made an empty folder with that name: delete the folder, save the file, `docker compose up -d` again.
- **Grafana page doesn't load**: the first start can take up to a minute. Wait and refresh.
- **Linux: permission denied**: put `sudo` in front.

`docker compose down` keeps the downloaded images, but the next `up` starts fresh: Grafana is new again (admin/admin, no data source) and the graph starts empty. To also delete Prometheus's old stored data: `docker compose down -v`.

On Docker Desktop (Mac, Windows), node exporter measures Docker's small Linux machine, not your whole laptop. On a Linux server, run node exporter as a normal program, or see the [node exporter README](https://github.com/prometheus/node_exporter#docker) for the Docker settings that let it see the whole host.

Next: [how Prometheus scrapes, and a target that's DOWN](../prometheus-scrape/).
