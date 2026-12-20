# One Helm chart, dev and prod: values files, namespaces and --rollback-on-failure

For the video [One Helm chart, dev and prod: values files, namespaces and --rollback-on-failure (Helm 4)](https://youtu.be/XaIiyvMF-v8) (Helm, zero to hero, lesson 6, the last one).

A broken upgrade hit prod, and prod never went down. This lesson runs one chart in dev and in prod, each with its own values file and namespace, shows what a failed upgrade leaves behind, puts the last good revision back with `helm rollback`, and then makes Helm do it by itself with `--rollback-on-failure`.

Recorded with **Helm v4.3.2** on a throwaway [kind](https://kind.sigs.k8s.io/) cluster, with the [podinfo](https://github.com/stefanprodan/podinfo) chart 7.0.0 and its built-in faults. Every output below is from the video. Times, pod names and ages will differ on yours.

## What you need

- A Kubernetes cluster, `kubectl` and Helm 4: see lesson 1, [`../helm-what/`](../helm-what/).
- Values files and `-f`: see lessons 3 and 4, [`../helm-values/`](../helm-values/) and [`../helm-keep/`](../helm-keep/).
- `--wait` and `--timeout`: see lesson 5, [`../helm-test/`](../helm-test/).

## One chart, two settings files

Write both files in any text editor. Indent with spaces, never tabs.

```bash
head -20 values-dev.yaml values-prod.yaml
```

```
==> values-dev.yaml <==
replicaCount: 1
ui:
  color: "#b8860b"
  message: "DEV: try anything"
logLevel: debug

==> values-prod.yaml <==
replicaCount: 3
ui:
  color: "#17694f"
  message: "PROD: handle with care"
resources:
  requests:
    cpu: 10m
    memory: 16Mi
```

| File | What it sets |
|---|---|
| `values-dev.yaml` | 1 copy, debug logs, try anything |
| `values-prod.yaml` | 3 copies, CPU and memory requests |

## Install dev and prod with -n

```bash
helm install shop podinfo/podinfo --version 7.0.0 -f values-dev.yaml -n dev --create-namespace
helm install shop podinfo/podinfo --version 7.0.0 -f values-prod.yaml -n prod --create-namespace --wait
helm list -A
kubectl get pods -n prod
kubectl get pods -n dev
```

```
NAME: shop
...
NAMESPACE: dev
STATUS: deployed
REVISION: 1
...
NAME: shop
LAST DEPLOYED: Sun Dec 20 07:25:36 2026
NAMESPACE: prod
STATUS: deployed
REVISION: 1
...
NAME  NAMESPACE  REVISION  UPDATED                                STATUS    CHART          APP VERSION
shop  dev        1         2026-12-20 07:25:18.058258 +0000 UTC   deployed  podinfo-7.0.0  7.0.0
shop  prod       1         2026-12-20 07:25:36.346072 +0000 UTC   deployed  podinfo-7.0.0  7.0.0
NAME                           READY   STATUS    RESTARTS   AGE
shop-podinfo-6fccddb558-24fl9  1/1     Running   0          35s
shop-podinfo-6fccddb558-2dzvm  1/1     Running   0          35s
shop-podinfo-6fccddb558-rmgwc  1/1     Running   0          35s
NAME                           READY   STATUS    RESTARTS   AGE
shop-podinfo-7c6d9bbbfd-spwx2  1/1     Running   0          62s
```

- `-n dev` and `-n prod` put each release in its own namespace, so both can be called `shop`.
- `--create-namespace` makes the namespace the first time.
- `helm list -A` shows releases in every namespace.

## A failed upgrade, and helm rollback

A broken upgrade to prod: `faults.unready=true` keeps the new pods from ever getting ready, and `--wait --timeout 30s` gives up on them. (In the video this upgrade runs before the scene starts.)

```bash
helm upgrade shop podinfo/podinfo --version 7.0.0 -f values-prod.yaml --set faults.unready=true -n prod --timeout 30s --wait
```

What it leaves behind:

```bash
helm history shop -n prod
kubectl get pods -n prod
```

```
REVISION  UPDATED                   STATUS    CHART          APP VERSION  DESCRIPTION
1         Sun Dec 20 07:25:36 2026  deployed  podinfo-7.0.0  7.0.0        Install complete
2         Sun Dec 20 07:27:54 2026  failed    podinfo-7.0.0  7.0.0        Upgrade "shop" failed: resource Deployment/prod/shop-podinfo not ready. status: InProgress, message: Updated: ...
NAME                           READY   STATUS    RESTARTS   AGE
shop-podinfo-59d55f6954-fx2t8  0/1     Running   0          73s
shop-podinfo-59d55f6954-rjttk  0/1     Running   0          73s
shop-podinfo-6fccddb558-24fl9  1/1     Running   0          3m32s
shop-podinfo-6fccddb558-rmgwc  1/1     Running   0          3m32s
```

The failed upgrade became the latest revision, marked `failed`. Revision 1 is still marked deployed. Two new pods are stuck at `0/1`, and two old ones still serve. Put the last good revision back:

```bash
helm rollback shop -n prod
```

```
Rollback was a success! Happy Helming!
```

`helm rollback` goes back to the revision before (or give it a number). It never deletes history: it adds a new revision, 3, "Rollback to 1", with the old settings.

## --rollback-on-failure: undo it automatically

```bash
helm upgrade shop podinfo/podinfo --version 7.0.0 -f values-prod.yaml --set faults.unready=true -n prod --rollback-on-failure --timeout 30s
helm history shop -n prod
```

```
level=WARN msg="upgrade failed" name=shop error="resource Deployment/prod/shop-podinfo not ready. status: InProgress, message: Updated: 2/3\ncontext deadline exceeded"
Error: UPGRADE FAILED: release shop failed, and has been rolled back due to rollback-on-failure being set: resource Deployment/prod/shop-podinfo not ready. status: InProgress, message: Updated: 2/3
context deadline exceeded
REVISION  UPDATED                   STATUS      CHART          APP VERSION  DESCRIPTION
1         Sun Dec 20 07:25:36 2026  superseded  podinfo-7.0.0  7.0.0        Install complete
2         Sun Dec 20 07:27:54 2026  failed      podinfo-7.0.0  7.0.0        Upgrade "shop" failed: ...
3         Sun Dec 20 07:29:32 2026  superseded  podinfo-7.0.0  7.0.0        Rollback to 1
4         Sun Dec 20 07:31:35 2026  failed      podinfo-7.0.0  7.0.0        Upgrade "shop" failed: ...
5         Sun Dec 20 07:32:05 2026  deployed    podinfo-7.0.0  7.0.0        Rollback to 3
```

`--rollback-on-failure` turns `--wait` on, and when the upgrade fails, rolls back to the last good revision by itself: revision 5, "Rollback to 3". On `helm install`, the same flag uninstalls a failed install. Older guides use `--atomic`: Helm 4 still accepts it, with a deprecation warning.

In the video's opening (a separate run, so the pod names differ), right after this upgrade, prod still has three ready pods. All three carry the good revision's pod-template hash, `6fccddb558`; one is just younger than the others:

```
NAME                           READY   STATUS    RESTARTS   AGE
shop-podinfo-6fccddb558-k2d5d  1/1     Running   0          96s
shop-podinfo-6fccddb558-l5pbf  1/1     Running   0          96s
shop-podinfo-6fccddb558-r6dxk  1/1     Running   0          21s
```

## Clean up

```bash
helm uninstall shop -n dev; helm uninstall shop -n prod
kubectl delete namespace dev prod
```

```
release "shop" uninstalled
release "shop" uninstalled
namespace "dev" deleted
namespace "prod" deleted
```

`helm uninstall` leaves the namespace behind: `kubectl delete namespace` removes it.

## Mac, Windows and Linux

- The helm and kubectl commands are the same on all three.
- PowerShell has no `head`: `Get-Content values-dev.yaml` prints a file.

## Cheat sheet

| Command | What it does |
|---|---|
| `-f values-prod.yaml -n prod` | prod settings, prod namespace |
| `--create-namespace` | make the namespace if it's missing |
| `helm list -A` | releases in every namespace |
| `helm history shop -n prod` | every revision and its status |
| `helm rollback shop -n prod` | back to the revision before, or give a number |
| `--rollback-on-failure` | undo a failed upgrade by itself |

## Your turn

1. Make your own `values-dev.yaml` and `values-prod.yaml` and install `shop` into `dev` and `prod`. Check with `helm list -A`.
2. Break prod with `--set faults.unready=true --wait --timeout 30s`, then read `helm history shop -n prod`.
3. `helm rollback shop -n prod`, and read the history again. Which revision is deployed now?
4. Break it again with `--rollback-on-failure --timeout 30s`. How many new revisions did that add?
5. Clean up: uninstall both releases, then `kubectl delete namespace dev prod`.

## You finished Helm, zero to hero

| Lessons | What you can do |
|---|---|
| 1-2 | install a chart, find it, pick a version |
| 3-4 | values, and upgrades that keep them |
| 5-6 | test it, wait for it, dev and prod |

Previous lesson: [Deployed doesn't mean working](https://youtu.be/QdIhX1bY0o8), lab in [`../helm-test/`](../helm-test/). That's the whole course: **[watch all six lessons in the playlist ▶](https://www.youtube.com/playlist?list=PLSEVImkXRW8o)**. Want to see where Helm keeps each revision inside the cluster? [What Helm really does](https://youtu.be/0DscNgfqWVk), lab in [`../helm-basics/`](../helm-basics/).
