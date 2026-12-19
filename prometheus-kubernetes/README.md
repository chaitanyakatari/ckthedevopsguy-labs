# Kubernetes monitoring with Prometheus and Grafana (kube-prometheus-stack on kind)

For the video [Kubernetes monitoring with Prometheus and Grafana](https://youtu.be/hI5OkKD1ycA) (Prometheus and Grafana, zero to hero, video 6). Before it: [Prometheus alerts for beginners](https://youtu.be/Q9lzX5EKO50) ([lab](../prometheus-alerts/)).

Tested with kind v0.33.0 (Kubernetes v1.37.0), kubectl v1.36.1, Helm v4.3.2 and the chart kube-prometheus-stack 96.8.2 (Prometheus v3.17.0, Grafana 13.4.0).

## Files

- [`app.yaml`](app.yaml): Deployment `web` (2 pods of `quay.io/brancz/prometheus-example-app`, the example app from the Prometheus Operator's guide, which serves `/metrics` on the port named `http`, 8080), Service `web` (label `app: web`), and Deployment `load` (busybox calling web twice a second).
- [`servicemonitor.yaml`](servicemonitor.yaml): tells Prometheus to scrape Services labelled `app: web` on the port named `http`. **It starts without the `release` label, on purpose**: the video shows Prometheus ignoring it, then fixes it.

## What you need

Still running the stack from videos 1 to 5? Stop it first (`docker compose down` in its folder): it uses ports 3000 and 9090.

Click each file above, then **Raw**, and save it into a new folder as `app.yaml` and `servicemonitor.yaml` (on Windows, check they didn't become `.yaml.txt`), and open the terminal there.


Docker running with at least 4 GB of memory, plus kind, kubectl and Helm:

| | Mac | Windows (PowerShell) | Linux |
|---|---|---|---|
| kind | `brew install kind` | `winget install Kubernetes.kind` | see https://kind.sigs.k8s.io/docs/user/quick-start/#installation |
| kubectl | `brew install kubectl` | `winget install Kubernetes.kubectl` | see https://kubernetes.io/docs/tasks/tools/ |
| Helm | `brew install helm` | `winget install Helm.Helm` | see https://helm.sh/docs/intro/install/ |

## Commands from the video

```bash
kind create cluster --name ck-pm
kubectl get nodes
helm repo add prometheus-community https://prometheus-community.github.io/helm-charts
helm install monitoring prometheus-community/kube-prometheus-stack -n monitoring --create-namespace
kubectl get pods -n monitoring
```

The first time, the downloads can take about five minutes: fewer than six pods, or ContainerCreating, means wait and run it again.

Grafana's admin password (Mac, Linux, Git Bash):

```bash
kubectl -n monitoring get secret monitoring-grafana -o jsonpath="{.data.admin-password}" | base64 -d; echo
```

Windows PowerShell:

```powershell
$p = kubectl -n monitoring get secret monitoring-grafana -o jsonpath="{.data.admin-password}"
[Text.Encoding]::UTF8.GetString([Convert]::FromBase64String($p))
```

Grafana (keeps running; open a new terminal for the next command, Ctrl+C to stop): `kubectl port-forward -n monitoring svc/monitoring-grafana 3000:80`, then http://localhost:3000, user `admin`.

```bash
kubectl apply -f app.yaml
kubectl get pods
kubectl apply -f servicemonitor.yaml
```

Prometheus (another terminal): `kubectl port-forward -n monitoring svc/monitoring-kube-prometheus-prometheus 9090`, then http://localhost:9090, Status, Target health.

## What it printed in the video

Pod names end in random letters, ages and the Grafana password will differ on yours.

```
$ kind create cluster --name ck-pm
Creating cluster "ck-pm" ...
 ✓ Ensuring node image (kindest/node:v1.37.0)
 ✓ Preparing nodes
 ✓ Writing configuration
 ✓ Starting control-plane
 ✓ Installing CNI
 ✓ Installing StorageClass
Set kubectl context to "kind-ck-pm"
$ kubectl get nodes
NAME                  STATUS   ROLES           AGE   VERSION
ck-pm-control-plane   Ready    control-plane   57s   v1.37.0
$ helm repo add prometheus-community https://prometheus-community.github.io/helm-charts
"prometheus-community" has been added to your repositories
$ helm install monitoring prometheus-community/kube-prometheus-stack -n monitoring --create-namespace
...
NAMESPACE: monitoring
STATUS: deployed
REVISION: 1
DESCRIPTION: Install complete
...
$ kubectl get pods -n monitoring
NAME                                                     READY   STATUS    RESTARTS   AGE
alertmanager-monitoring-kube-prometheus-alertmanager-0   2/2     Running   0          2m10s
monitoring-grafana-5bf9db79ff-b2b9t                      3/3     Running   0          2m26s
monitoring-kube-prometheus-operator-664d7698b8-shgzx     1/1     Running   0          2m26s
monitoring-kube-state-metrics-ff7ff689b-tnnhv            1/1     Running   0          2m26s
monitoring-prometheus-node-exporter-s878f                1/1     Running   0          2m26s
prometheus-monitoring-kube-prometheus-prometheus-0       2/2     Running   0          2m9s
```

The password command prints one line: a random password for the user `admin`. Grafana's Dashboards list is already full (Kubernetes / Compute Resources / Cluster and many more), with Prometheus set up as the data source.

```
$ kubectl apply -f app.yaml
deployment.apps/web created
service/web created
deployment.apps/load created
$ kubectl get pods
NAME                    READY   STATUS    RESTARTS   AGE
load-7c6588455b-flh7v   1/1     Running   0          21s
web-6b99db8d74-fmrmn    1/1     Running   0          21s
web-6b99db8d74-twzpw    1/1     Running   0          21s
$ kubectl apply -f servicemonitor.yaml
servicemonitor.monitoring.coreos.com/web created
```

## The mistake: no web target

Prometheus, Status, Target health: the chart's own ServiceMonitors are listed (`serviceMonitor/monitoring/monitoring-grafana/0` and so on), but there's nothing for `web`, and no error anywhere.

```bash
kubectl get servicemonitors -A -L release
kubectl get prometheus -n monitoring -o jsonpath="{.items[0].spec.serviceMonitorSelector}"; echo
```

In the video:

```
$ kubectl get servicemonitors -A -L release
NAMESPACE    NAME                                                 AGE     RELEASE
default      web                                                  18s
monitoring   monitoring-grafana                                   5m52s   monitoring
monitoring   monitoring-kube-prometheus-alertmanager              5m52s   monitoring
...
monitoring   monitoring-prometheus-node-exporter                  5m52s   monitoring
$ kubectl get prometheus -n monitoring -o jsonpath="{.items[0].spec.serviceMonitorSelector}"; echo
{"matchLabels":{"release":"monitoring"}}
```

Every ServiceMonitor from the chart has `release: monitoring`; yours has nothing in that column.

On Windows (PowerShell), leave off `; echo`:

```powershell
kubectl get prometheus -n monitoring -o jsonpath="{.items[0].spec.serviceMonitorSelector}"
```

The chart's Prometheus only picks up ServiceMonitors labelled `release: monitoring` (your Helm release name). The fix, in `servicemonitor.yaml`:

```yaml
metadata:
  name: web
  labels:
    release: monitoring
```

Then apply it again:

```
$ kubectl apply -f servicemonitor.yaml
servicemonitor.monitoring.coreos.com/web configured
```

After about half a minute `serviceMonitor/default/web/0` shows 2/2 up: one target per web pod, both UP. Query: `sum by (pod) (rate(http_requests_total[1m]))`. In the video it's about 1 request per second for each pod: the load pod's two calls a second, shared between the two.

## Normal on kind

Four targets are DOWN (kube-controller-manager, kube-scheduler, kube-etcd, kube-proxy): kind, like any kubeadm cluster, keeps their metrics on localhost inside the node. On your own clusters you can change that; on cloud clusters the provider runs those parts and you can't scrape them. Some alerts fire for the same reason, and `Watchdog` always fires (it's a test that alerting works).

## Clean up

```
$ helm uninstall monitoring -n monitoring
release "monitoring" uninstalled
$ kind delete cluster --name ck-pm
Deleting cluster "ck-pm" ...
Deleted nodes: ["ck-pm-control-plane"]
```

Next: [the full course](../prometheus-full-course/), all six videos in one: [watch ▶](https://youtu.be/W4zi88JsLeo).
