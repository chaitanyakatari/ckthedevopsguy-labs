# helm upgrade without losing your settings: -f, --reuse-values, --reset-then-reuse-values

For the video [helm upgrade without losing your settings: -f, --reuse-values, --reset-then-reuse-values (Helm 4)](https://youtu.be/IiJvwjJ9DRk) (Helm, zero to hero, lesson 4).

I changed one color with `helm upgrade`, and lost a pod. This lesson shows why: as soon as you pass any `--set` or `-f`, `helm upgrade` uses only those values and drops what you set last time. Then you get your settings back from an earlier revision, see `--reuse-values` break on a new chart version, fix it with `--reset-then-reuse-values`, and build the habit that avoids all of it: keep every setting in one file and pass `-f` every time.

Recorded with **Helm v4.3.2** on a throwaway [kind](https://kind.sigs.k8s.io/) cluster, with the [podinfo](https://github.com/stefanprodan/podinfo) chart 6.17.0 and 7.0.0. Every output below is from the video. Times, pod names and ages will differ on yours, so they are trimmed below.

## What you need

- A Kubernetes cluster, `kubectl` and Helm 4: see lesson 1, [`../helm-what/`](../helm-what/).
- The podinfo repository, up to date: see lesson 2, [`../helm-repo/`](../helm-repo/).
- `--set`, `-f` and `helm get values`: see lesson 3, [`../helm-values/`](../helm-values/).

## Start: a release called shop, with two copies

`shop.yaml`:

```yaml
replicaCount: 2
ui:
  message: "Shop v1"
```

```bash
helm install shop podinfo/podinfo --version 6.17.0 -f shop.yaml
```

That is revision 1: two pods, message "Shop v1". (In the video this setup is done before recording.)

## I changed a color. I lost a pod

```bash
helm upgrade shop podinfo/podinfo --version 6.17.0 --set ui.color=green
kubectl get pods
```

```
Release "shop" has been upgraded. Happy Helming!
NAME: shop
...
STATUS: deployed
REVISION: 2
...
NAME                            READY   STATUS    RESTARTS   AGE
shop-podinfo-6f97d6f974-hcz87   1/1     Running   0          7s
```

One pod. Before the upgrade, there were two.

## What helm upgrade really uses

| Part | What upgrade does with it |
|---|---|
| the chart | the version you give, and its default values |
| your values | pass any, and only **this** command's values count |
| `-f shop.yaml` every time | the simple, safe habit |
| `--reuse-values` | the old values and the **old** chart's defaults |
| `--reset-then-reuse-values` | the **new** chart's defaults, plus your old values |

## Get your settings back

`helm get values` shows what this revision has. `--revision 1` shows what an earlier one had:

```bash
helm get values shop
helm get values shop --revision 1
```

```
USER-SUPPLIED VALUES:
ui:
  color: green
USER-SUPPLIED VALUES:
replicaCount: 2
ui:
  message: Shop v1
```

Nothing is lost while the release exists. Pass the file and the new setting together:

```bash
helm upgrade shop podinfo/podinfo --version 6.17.0 -f shop.yaml --set ui.color=green
helm get values shop
kubectl get pods
```

```
Release "shop" has been upgraded. Happy Helming!
...
REVISION: 3
...
USER-SUPPLIED VALUES:
replicaCount: 2
ui:
  color: green
  message: Shop v1
NAME                            READY   STATUS    RESTARTS   AGE
shop-podinfo-56d688688-pnfp4    1/1     Running   0          19s
shop-podinfo-56d688688-t77ln    1/1     Running   0          19s
```

Two again.

## Mistake: --reuse-values and a new chart version

`--reuse-values` keeps the values you set last time, so it looks like the easy fix. Try it on a chart upgrade, 6.17.0 to 7.0.0:

```bash
helm upgrade shop podinfo/podinfo --version 7.0.0 --reuse-values
helm list
```

```
Error: UPGRADE FAILED: podinfo/templates/tests/jwt.yaml:34:28
  executing "podinfo/templates/tests/jwt.yaml" at <.Values.jwt.jwksURL>:
    nil pointer evaluating interface {}.jwksURL
NAME  NAMESPACE  REVISION  UPDATED  STATUS    CHART           APP VERSION
shop  default    3         ...      deployed  podinfo-6.17.0  6.17.0
```

`--reuse-values` also keeps the **old** chart's defaults. Chart 7.0.0 reads a setting, `jwt.jwksURL`, that the 6.17.0 defaults don't have, so the template fails. Nothing reaches the cluster: `helm list` still shows revision 3 on 6.17.0.

The fix takes the new chart's defaults, then puts your old values on top:

```bash
helm upgrade shop podinfo/podinfo --version 7.0.0 --reset-then-reuse-values
helm list
helm get values shop
```

```
Release "shop" has been upgraded. Happy Helming!
...
REVISION: 4
...
NAME  NAMESPACE  REVISION  UPDATED  STATUS    CHART          APP VERSION
shop  default    4         ...      deployed  podinfo-7.0.0  7.0.0
USER-SUPPLIED VALUES:
replicaCount: 2
ui:
  color: green
  message: Shop v1
```

`--reset-then-reuse-values` needs Helm 3.14 or newer. Check with `helm version`.

## The habit: save your values, -f every time

Write the release's values back into your file:

```bash
helm get values shop -o yaml > shop.yaml
cat shop.yaml
```

```
replicaCount: 2
ui:
  color: green
  message: Shop v1
```

`-o yaml` leaves out the `USER-SUPPLIED VALUES:` header, so the file is plain YAML. Then upgrade with `-f` every time:

```bash
helm upgrade shop podinfo/podinfo --version 7.0.0 -f shop.yaml
```

```
Release "shop" has been upgraded. Happy Helming!
...
REVISION: 5
...
```

Every setting is in the file, so nothing is dropped. Clean up:

```bash
helm uninstall shop
```

```
release "shop" uninstalled
```

## Mac, Windows and Linux

- The helm commands are the same on all three.
- In Windows PowerShell 5.1, `>` saves files as UTF-16. Use `helm get values shop -o yaml | Out-File shop.yaml -Encoding utf8` instead. PowerShell 7, Mac and Linux write UTF-8.
- `--reset-then-reuse-values` needs Helm 3.14 or newer: check with `helm version`.

## Cheat sheet

| Command | What it does |
|---|---|
| `helm upgrade shop <chart> -f shop.yaml` | every time: your file, every setting |
| `helm get values shop` | what this revision has |
| `--revision 1` | what an earlier revision had |
| `helm get values shop -o yaml > shop.yaml` | save them back into your file |
| `--reuse-values` | same chart version only |
| `--reset-then-reuse-values` | new chart version, keep your values |

## Your turn

1. Make `mine.yaml` with `replicaCount: 2` and your own `ui.message`, and install it: `helm install mine podinfo/podinfo --version 6.17.0 -f mine.yaml`.
2. `helm upgrade mine podinfo/podinfo --version 6.17.0 --set ui.color=green`, then `kubectl get pods`. How many pods now?
3. Compare `helm get values mine` with `helm get values mine --revision 1`.
4. Try `helm upgrade mine podinfo/podinfo --version 7.0.0 --reuse-values`. Then fix the values with `--version 6.17.0 -f mine.yaml --set ui.color=green`, save them with `helm get values mine -o yaml > mine.yaml`, and upgrade to 7.0.0 with `-f mine.yaml`.
5. Clean up: `helm uninstall mine`.

Previous lesson: [Change a Helm app without touching its YAML](https://youtu.be/yNyCREp5l1A), lab in [`../helm-values/`](../helm-values/). Want rollback too? [What Helm really does](https://youtu.be/0DscNgfqWVk), lab in [`../helm-basics/`](../helm-basics/). Next in this course: [Deployed doesn't mean working](https://youtu.be/QdIhX1bY0o8) (`helm test`, `--wait` and `--timeout`), lab in [`../helm-test/`](../helm-test/).
