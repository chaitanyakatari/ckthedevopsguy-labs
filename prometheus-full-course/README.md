# Prometheus and Grafana, zero to hero: the full course

For the video [Prometheus and Grafana full course for beginners (PromQL, dashboards, alerts, Kubernetes)](https://youtu.be/W4zi88JsLeo) (1:10:53), part of **Prometheus and Grafana, zero to hero** ([playlist](https://www.youtube.com/playlist?list=PLfphyIH3yrac)).

The six Prometheus and Grafana lessons in one video, in order, with new cards between them. Nothing was re-recorded: every command and output is the one from the lesson, run for real in Docker Compose on a Mac and on a kind cluster (Prometheus 3.17, Grafana 13.4, Alertmanager 0.35, kube-prometheus-stack 96.8.2), mistakes included, with Windows and Linux covered in every lesson. Each lesson was made as its own video, so "this video" means that lesson and "video one" means lesson 1. When a lesson says "linked below", "the lab page" or "the description", its files are in its folder below.

## The six lessons

| Lesson | Starts at | What it covers | Lab folder |
|---|---|---|---|
| 1. Running in 10 minutes | [1:32](https://youtu.be/W4zi88JsLeo?t=92) | what Prometheus, Grafana and an exporter do, the two files, `docker compose up -d`, your first query, the Targets page, connecting Grafana, your first graph | [`prometheus-first/`](../prometheus-first/) |
| 2. Target DOWN | [13:46](https://youtu.be/W4zi88JsLeo?t=826) | how scraping works, the scrape config, and five real mistakes: localhost:9100, not restarted, a typo (no such host), context deadline exceeded, one space too many | [`prometheus-scrape/`](../prometheus-scrape/) |
| 3. PromQL | [26:50](https://youtu.be/W4zi88JsLeo?t=1610) | counters and gauges, why a raw counter graph is useless, `rate` and `increase`, a window that's too small, a plain `sum`, CPU in percent | [`prometheus-promql/`](../prometheus-promql/) |
| 4. Grafana dashboards | [37:34](https://youtu.be/W4zi88JsLeo?t=2254) | localhost in Grafana and the service-name fix, your first panel with a title and unit, the wrong time range, saving, importing Node Exporter Full | [`prometheus-grafana/`](../prometheus-grafana/) |
| 5. Alerts | [47:14](https://youtu.be/W4zi88JsLeo?t=2834) | an alert rule, Alertmanager and a receiver, pending then firing, firing but nobody told (the `alerting:` block), RESOLVED, the timings | [`prometheus-alerts/`](../prometheus-alerts/) |
| 6. Kubernetes monitoring | [57:17](https://youtu.be/W4zi88JsLeo?t=3437) | kube-prometheus-stack with one Helm install on kind, the ready dashboards, a ServiceMonitor for your own app, the missing release label, the targets that are DOWN on kind | [`prometheus-kubernetes/`](../prometheus-kubernetes/) |

The course ends at [1:09:55](https://youtu.be/W4zi88JsLeo?t=4195) with a recap card. All 95 chapters are on YouTube, so you can jump straight to a mistake.

## The mistakes, with their times

- Lesson 2, DOWN targets: localhost:9100 at [17:28](https://youtu.be/W4zi88JsLeo?t=1048), not restarted then connection refused at [17:56](https://youtu.be/W4zi88JsLeo?t=1076), no such host at [19:37](https://youtu.be/W4zi88JsLeo?t=1177), context deadline exceeded at [21:07](https://youtu.be/W4zi88JsLeo?t=1267), one space too many at [23:26](https://youtu.be/W4zi88JsLeo?t=1406).
- Lesson 3, PromQL: graphing a raw counter at [29:31](https://youtu.be/W4zi88JsLeo?t=1771), a window that's too small at [30:32](https://youtu.be/W4zi88JsLeo?t=1832), a plain sum at [34:12](https://youtu.be/W4zi88JsLeo?t=2052).
- Lesson 4, Grafana: localhost in Grafana at [39:23](https://youtu.be/W4zi88JsLeo?t=2363), the wrong time range at [42:27](https://youtu.be/W4zi88JsLeo?t=2547).
- Lesson 5, alerts: firing, but nobody told at [53:09](https://youtu.be/W4zi88JsLeo?t=3189).
- Lesson 6, Kubernetes: no web target at [1:05:19](https://youtu.be/W4zi88JsLeo?t=3919), targets DOWN that are normal on kind at [1:07:45](https://youtu.be/W4zi88JsLeo?t=4065).

## Between lessons

You need Docker for every lesson; lesson 6 also needs kind, kubectl and Helm. In PowerShell, type `curl.exe` instead of `curl`.

- Lessons 1 to 5 share one `monitoring` folder. Each lesson starts with `docker compose up -d` and ends with `docker compose down`.
- Grafana starts fresh each time; lesson 4 shows how to keep your dashboards.
- After lesson 2, take the stuck app lines out of both files, so they're back to lesson 1's.
- Lesson 5 adds three files and changes two: copy them from [`prometheus-alerts/`](../prometheus-alerts/) first.
- Lesson 6 uses a new folder, not `monitoring`. Run `docker compose down` after lesson 5 to free ports 3000 and 9090.

## More

New to Kubernetes? The Kubernetes full course: [`kubernetes-full-course/`](../kubernetes-full-course/).
