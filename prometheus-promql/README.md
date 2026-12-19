# PromQL for beginners: practice queries

For the video [PromQL for beginners: rate vs increase, sum by, and your first useful query](https://youtu.be/Hufd8TN_98Q) (11:18), video 3 of **Prometheus and Grafana, zero to hero** ([playlist](https://www.youtube.com/playlist?list=PLfphyIH3yrac)). Before it: [Prometheus target DOWN?](https://youtu.be/r8Hid5FsQAk) ([lab](../prometheus-scrape/)).

Start from the `monitoring` folder of video 1 ([`prometheus-first/`](../prometheus-first/)): `docker compose up -d`, wait a few minutes so there is some data, then open http://localhost:9090 (Query).

## The queries, in the order of the video

```
node_cpu_seconds_total{mode="idle"}                      # a counter: seconds each CPU was idle, only goes up
rate(node_cpu_seconds_total{mode="idle"}[15s])           # empty: a 15 s window holds at most one sample
rate(node_cpu_seconds_total{mode="idle"}[1m])            # per second: about 0.98 = 98 % idle
prometheus_http_requests_total{handler="/-/healthy"}     # Prometheus's own request counter
increase(prometheus_http_requests_total{handler="/-/healthy"}[1m])   # how many in the last minute
rate(prometheus_http_requests_total{handler="/-/healthy"}[1m]) * 60  # the same number: increase = rate × window
sum(rate(node_cpu_seconds_total[1m]))                    # one number, every label gone
sum by (mode) (rate(node_cpu_seconds_total[1m]))         # one line per mode
100 * (1 - avg(rate(node_cpu_seconds_total{mode="idle"}[1m])))       # CPU busy, in %
```

## What the video got

Your numbers will differ (a different number of CPUs, different timing); the way to read them is the same.

| Query | In the video |
|---|---|
| `rate(node_cpu_seconds_total{mode="idle"}[1m])` | 10 lines (10 CPUs), each about 0.98 |
| `rate(node_cpu_seconds_total{mode="idle"}[15s])` | Empty query result |
| `increase(prometheus_http_requests_total{handler="/-/healthy"}[1m])` after 10 requests | 10.832018489299761 |
| `rate(prometheus_http_requests_total{handler="/-/healthy"}[1m]) * 60` | 10.832018489299763 |
| the same `increase` a minute and a half later, `[1m]` / `[5m]` | 0 / about 10.29 |
| `sum(rate(node_cpu_seconds_total[1m]))` | about 9.97, labels gone: `{}` |
| `sum by (mode) (rate(node_cpu_seconds_total[1m]))` | idle 9.80, user 0.077, system 0.047, softirq 0.042, iowait 0.0016, irq/nice/steal 0 |
| `100 * (1 - avg(rate(node_cpu_seconds_total{mode="idle"}[1m])))` | about 1.98 (% busy) |

## Make the counter go up

Mac and Linux:

```
for i in $(seq 10); do curl -s localhost:9090/-/healthy; done
```

Windows PowerShell:

```
1..10 | % { curl.exe -s localhost:9090/-/healthy }
```

Or open http://localhost:9090/-/healthy in your browser and refresh it 10 times.

Then wait about half a minute (Prometheus sees the new number at its next scrape), but not much longer: after one minute the requests drop out of a `[1m]` window. Have the next queries ready, or use `[5m]`.

## Why increase says about 10.8, not 10

A `[1m]` window holds 4 samples, 15 s apart: they cover about 45 s, not 60. `increase` (and `rate`) take the change they saw and stretch it out towards the edges of the window, so 10 becomes a bit more. Use increase for "about how many", not for exact counts.

## Rules of thumb

- Graph a counter (its name ends in `_total`)? Wrap it in `rate()`.
- The range `[1m]`: at least 4 × the scrape interval (ours is 15 s).
- `rate`: per second, for graphs and alerts. `increase`: how many in the window, for people.
- `sum` throws away every label; `sum by (label)` keeps the ones you name.

Clean up: `docker compose down` in the `monitoring` folder.

Next: [Grafana dashboard for beginners](../prometheus-grafana/).
