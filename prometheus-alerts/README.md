# Prometheus alerts for beginners: an alert that really fires

For the video [Prometheus alerts for beginners: an alert that really fires](https://youtu.be/Q9lzX5EKO50) (Prometheus and Grafana, zero to hero, video 5). Before it: [Grafana dashboards for beginners](https://youtu.be/2NEQ3GUuoKE) ([lab](../prometheus-grafana/)).

Recorded on a Mac with Docker Desktop, Prometheus v3.17.0 and Alertmanager v0.35.1; every output below is from the video. Times and dates will differ on yours.

Copy these five files into the `monitoring` folder of video 1 ([`prometheus-first/`](../prometheus-first/)):

| File | What it is |
|---|---|
| `compose.yaml` | replaces the old one: + Alertmanager (port 9093), + the receiver, + alerts.yml mounted into Prometheus |
| `prometheus.yml` | replaces the old one: + `evaluation_interval: 15s`, `rule_files`. The starting version: the `alerting:` block is added during the video (below) |
| `alerts.yml` | the alert rule: NodeExporterDown, `up{job="node"} == 0` for 1 minute |
| `alertmanager.yml` | send every alert to the webhook receiver; group_wait 10s, group_interval 1m |
| `receiver.py` | a tiny web server that prints every notification (runs in the python image: no Python needed on your computer) |

## The files, as in the video

```
$ cat alerts.yml
groups:
  - name: basics
    rules:
      - alert: NodeExporterDown
        expr: up{job="node"} == 0
        for: 1m
        labels:
          severity: critical
        annotations:
          summary: "node exporter is down"
$ cat alertmanager.yml
route:
  receiver: webhook
  group_by: [alertname]
  group_wait: 10s
  group_interval: 1m

receivers:
  - name: webhook
    webhook_configs:
      - url: http://receiver:8080/
$ cat prometheus.yml
global:
  scrape_interval: 15s
  evaluation_interval: 15s

rule_files:
  - alerts.yml

scrape_configs:
  - job_name: prometheus
    static_configs:
      - targets: ["localhost:9090"]

  - job_name: node
    static_configs:
      - targets: ["node-exporter:9100"]
```

## Make it fire

```
$ docker compose up -d
[+] up 6/6
 ✔ Network monitoring_default             Created     0.0s
 ✔ Container monitoring-receiver-1        Started     0.3s
 ✔ Container monitoring-node-exporter-1   Started     0.5s
 ✔ Container monitoring-alertmanager-1    Started     0.7s
 ✔ Container monitoring-grafana-1         Started     0.2s
 ✔ Container monitoring-prometheus-1      Started     0.8s
$ docker compose stop node-exporter
[+] stop 1/1
 ✔ Container monitoring-node-exporter-1   Stopped     0.1s
```

http://localhost:9090/alerts shows the group `basics /etc/prometheus/alerts.yml` with the rule NodeExporterDown. In the video, after the stop: PENDING, Active Since 12.423s, Value 0; a minute later FIRING, Active Since 1m 8.39s, with the labels `instance="node-exporter:9100"`, `job="node"`, `severity="critical"`.

- http://localhost:9090/alerts: wait about 30 s, refresh: NodeExporterDown is PENDING (click it to see Active Since). About a minute later: FIRING.
- http://localhost:9093: Alertmanager says "No alert groups found", and the receiver got nothing. That's the mistake from the video: see below.

```
$ docker compose logs receiver
receiver-1  | waiting for alerts on port 8080
```

In the video the fix (next section) comes first; then the cause is fixed too:

```
$ docker compose start node-exporter
[+] start 1/1
 ✔ Container monitoring-node-exporter-1   Started     0.1s
```

About a minute later (`group_interval: 1m`; with the default 5m it takes several minutes):

```
$ docker compose logs receiver
receiver-1  | waiting for alerts on port 8080
receiver-1  | FIRING NodeExporterDown - node exporter is down
receiver-1  | RESOLVED NodeExporterDown - node exporter is down
```

## The mistake from the video, and the fix

Firing in Prometheus, but Alertmanager says "No alert groups found" and the receiver gets nothing? `prometheus.yml` is missing the `alerting:` block. Add it under `rule_files`:

```yaml
alerting:
  alertmanagers:
    - static_configs:
        - targets: ["alertmanager:9093"]
```

```
$ docker compose restart prometheus
[+] restart 0/1
 ⠸ Container monitoring-prometheus-1 Restarting     0.2s
```

(That progress line is the last thing Docker drew; the prompt came back when the restart was done.)

`rule_files` tells Prometheus what to check; `alerting` tells it where to send. After any change: `docker compose restart prometheus` (or reload without a restart: `docker compose kill -s SIGHUP prometheus`). After a restart the rule goes through pending again: give it about a minute and a half, then Alertmanager shows the group `webhook` / `alertname="NodeExporterDown"`, 1 alert, and the receiver gets it:

```
$ docker compose logs receiver
receiver-1  | waiting for alerts on port 8080
receiver-1  | FIRING NodeExporterDown - node exporter is down
```

## Stuck in pending?

Pending means the query is true, but not yet for the whole `for:` duration. Nothing is sent while pending. Time to a notification ≈ the failed scrape + evaluation_interval + for + group_wait (here about 1.5 minutes).

| Setting | What it does |
|---|---|
| `evaluation_interval` | 15 s here (default 1m): how often rules are checked |
| `for: 1m` | how long the query must stay true |
| `group_wait: 10s` | wait for more alerts, then send |
| `group_interval: 1m` | updates and RESOLVED (default 5m) |
| `repeat_interval` | still firing? remind every 4h (default) |

## Real notifications

Replace the webhook receiver in `alertmanager.yml` with Slack (`slack_configs`) or email (`email_configs`): see https://prometheus.io/docs/alerting/latest/configuration/

## Clean up

```
$ docker compose down
[+] down 6/6
 ✔ Container monitoring-receiver-1        Removed     3.1s
 ✔ Container monitoring-grafana-1         Removed     3.2s
 ✔ Container monitoring-prometheus-1      Removed     0.2s
 ✔ Container monitoring-node-exporter-1   Removed     0.2s
 ✔ Container monitoring-alertmanager-1    Removed     0.2s
 ✔ Network monitoring_default             Removed     0.1s
```

This also deletes Grafana's dashboards and data source (Grafana has no volume in this lab). Your files stay.

Same on Mac, Windows (PowerShell) and Linux.

Next: [Kubernetes monitoring with Prometheus and Grafana](../prometheus-kubernetes/).
