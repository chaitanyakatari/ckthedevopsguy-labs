# Grafana dashboards for beginners: practice steps

For the video [Grafana dashboard for beginners: from a query to a panel, then import one](https://youtu.be/2NEQ3GUuoKE) (Prometheus and Grafana, zero to hero, video 4). Before it: [PromQL for beginners](https://youtu.be/Hufd8TN_98Q) ([lab](../prometheus-promql/)).

| File | What |
|---|---|
| [`compose.yaml`](compose.yaml) | Prometheus, node exporter and Grafana 13.4, the same file as video 1 ([`prometheus-first/`](../prometheus-first/)) |
| [`prometheus.yml`](prometheus.yml) | the Prometheus config from video 1: it scrapes itself and node exporter |

Recorded on a Mac with Docker Desktop and Grafana 13.4.0; every screen below is from the video. Your numbers will differ: your CPUs, your timing. Grafana is a page in your browser, so the steps are the same on Mac, Windows and Linux.

Put both files in a folder called `monitoring` (or use the one from video 1), open a terminal there and start everything:

```
$ docker compose up -d
[+] up 4/4
 ✔ Network monitoring_default          Created     0.0s
 ✔ Container monitoring-prometheus-1    Started     0.3s
 ✔ Container monitoring-grafana-1       Started     0.5s
 ✔ Container monitoring-node-exporter-1 Started     0.6s
```

Wait about 10 minutes so the graphs have some history, then open http://localhost:3000 and log in with `admin` / `admin` (the default of a brand-new Grafana; click Skip, or set a new password). Your data source from video 1 gone? Every video ended with `docker compose down`, which wipes Grafana: add it again.

## 1. The data source (and the localhost mistake)

Connections > Data sources > Add data source > Prometheus. Prometheus server URL:

```
http://prometheus:9090
```

Not `http://localhost:9090`: Grafana runs in its own container, and inside it localhost is Grafana itself. With localhost, Save & test says:

```
Post "http://localhost:9090/api/v1/query": dial tcp [::1]:9090: connect: connection refused - There was an error returned querying the Prometheus API.
```

With `http://prometheus:9090`:

```
Successfully queried the Prometheus API.
```
 Between containers, use the service name from `compose.yaml`. (Grafana installed straight on your computer, not in Docker? Then localhost is right.)

## 2. Your first panel

Dashboards > New > New dashboard > Panel > Configure visualization. Switch the query editor from Builder to Code, paste, Run queries:

```
100 * (1 - avg(rate(node_cpu_seconds_total{mode="idle"}[1m])))
```

Grafana first previews it as a table, because no visualization is picked yet (10 minutes after start-up; the first value is the start-up spike):

| Time | Value |
|---|---|
| 2026-12-19 00:50:30 | 58.1 |
| 2026-12-19 00:51:00 | 3.68 |
| 2026-12-19 00:51:30 | 3.28 |
| 2026-12-19 00:52:00 | 2.37 |
| 2026-12-19 00:52:30 | 4.99 |

- Pick the Time series suggestion.
- Title: `CPU busy %`.
- Search the options for `unit`, and pick Misc > Percent (0-100). Not Percent (0.0-1.0): the query already multiplies by 100. The axis then reads 0% to 60%.
- Time picker: Last 15 minutes (the default 6 hours squeezes a fresh lab's data against the right edge).
- Back, Save, title `My first dashboard`: "Dashboard saved".

## 3. Import a ready-made dashboard

Browse https://grafana.com/grafana/dashboards and search for the exporter you use. Node Exporter Full is ID 1860.

Dashboards > New > Import > `1860` > Load ("Importing dashboard from Grafana.com", Node Exporter Full, published by rfmoz) > Import. This Grafana version doesn't ask for a data source: the dashboard's own Datasource dropdown picks `prometheus`. No internet from Grafana (a proxy, an offline machine)? Download the dashboard's JSON on grafana.com and use Upload dashboard JSON file on the same Import page. Then set the time picker to Last 15 minutes: it opens on 24 hours.

- The dropdowns at the top (Datasource, Job, Nodename, Instance) are variables: every panel uses them.
- Root FS panels say N/A: they look for the disk mounted at `/`, and in a container `/` is the container's own file system, which node exporter skips. Everything else works.
- On a Mac or Windows, CPU cores and RAM are those of the Linux machine Docker runs in. In the video: CPU Cores 10, RAM Total 8 GiB, Uptime 1.4 days. On Linux, CPU and RAM are your real machine; disk and network need extra node exporter settings.

## Clean up

In this lab Grafana keeps its dashboards inside its container (no volume):

```
docker compose stop     # keeps your dashboards
docker compose down     # deletes the containers, and the dashboards with them
```

```
$ docker compose down
[+] down 4/4
 ✔ Container monitoring-prometheus-1    Removed     0.2s
 ✔ Container monitoring-grafana-1       Removed     3.2s
 ✔ Container monitoring-node-exporter-1 Removed     0.2s
 ✔ Network monitoring_default           Removed     0.1s
```

Same on Mac, Windows (PowerShell) and Linux.

## Cheat sheet

| | |
|---|---|
| data source (Grafana in Docker) | `http://prometheus:9090`, the Compose service name |
| a panel | New dashboard > Panel > Configure visualization > Code > Run queries |
| unit | Percent (0-100) when the query already multiplies by 100 |
| squeezed or empty graph | time picker: Last 15 minutes |
| ready-made | grafana.com/grafana/dashboards; Node Exporter Full is 1860 |
| keep dashboards | `docker compose stop`, not `down` |

Next: [Prometheus alerts for beginners](../prometheus-alerts/).
