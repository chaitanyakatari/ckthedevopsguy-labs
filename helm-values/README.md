# Change a Helm app without touching its YAML: --set, values files and helm get values

For the video [Change a Helm app without touching its YAML: --set, values files and helm get values (Helm 4)](https://youtu.be/yNyCREp5l1A) (Helm, zero to hero, lesson 3).

Same chart, your own message, and you never open a YAML file. This lesson changes a chart's settings with `--set`, keeps them in a values file with `-f`, and shows exactly what a release uses with `helm get values`. Plus two mistakes: a misspelt setting that Helm quietly accepts, and what happens when `-f` and `--set` disagree.

Recorded with **Helm v4.3.2** on a throwaway [kind](https://kind.sigs.k8s.io/) cluster, with the [podinfo](https://github.com/stefanprodan/podinfo) chart 7.0.0. Every output below is from the video. Times, pod names and ages will differ on yours.

## What you need

- A Kubernetes cluster, `kubectl` and Helm 4: see lesson 1, [`../helm-what/`](../helm-what/).
- The podinfo repository, added and up to date: see lesson 2, [`../helm-repo/`](../helm-repo/).

## Where a setting comes from

| Source | What it is |
|---|---|
| the chart's `values.yaml` | the defaults: `helm show values` |
| `-f my-values.yaml` | your file: overrides the defaults |
| `--set key=value` | one setting: overrides both |

## Values: the chart's settings

```bash
helm show values podinfo/podinfo --version 7.0.0 | grep -A4 '^ui:'
```

```
ui:
  # the background color, blue is "#1f4e8c" and green is "#17694f"
  color: "#1f4e8c" # @schema type:[string, number, boolean]
  message: "" # @schema type:[string, number, boolean]
  logo: ""
```

`grep -A4 '^ui:'` prints the `ui:` line and the 4 lines after it. `message` sits indented under `ui`, so its full name is `ui.message`.

## --set: change one setting

```bash
helm install hello podinfo/podinfo --version 7.0.0 --set ui.message='Hello from Helm'
helm get values hello
```

```
NAME: hello
...
STATUS: deployed
...
USER-SUPPLIED VALUES:
ui:
  message: Hello from Helm
```

The dot in `ui.message` stands for the indent in the YAML. `helm get values` shows only what you set on the release. Now look at the app:

```bash
kubectl port-forward deploy/hello-podinfo 8080:9898 >/dev/null & sleep 3
curl -s localhost:8080 | grep -E 'color|message'
kill %1
```

```
[1] 7822
  "color": "#1f4e8c",
  "message": "Hello from Helm",
```

`[1]` is the job number of the background port-forward, so `kill %1` stops it. The color is still `#1f4e8c`, the default blue: you only changed the message.

## Mistake: a typo Helm happily accepts

```bash
helm install typo podinfo/podinfo --version 7.0.0 --set replicacount=3
kubectl get pods
helm get values typo
```

```
NAME: typo
...
STATUS: deployed
...
NAME                            READY   STATUS    RESTARTS   AGE
hello-podinfo-7ddc6d4d6-5c9gv   1/1     Running   0          3m20s
typo-podinfo-7cddb54f75-vtxfc   1/1     Running   0          7s
USER-SUPPLIED VALUES:
replicacount: 3
```

No error, no warning, and still one `typo` pod. Setting names are case sensitive, and the chart's setting is `replicaCount`, with a capital C. At the top level this chart doesn't reject names it doesn't know, and many charts don't check at all. Copy names from `helm show values`:

```bash
helm show values podinfo/podinfo --version 7.0.0 | grep -i replica
```

```
replicaCount: 1 # @schema type:[integer, string];minimum:0
  maxReplicas: 10 # @schema minimum:1
# Disruption budget will be configured only when the replicaCount is greater than 1
```

Clean up both at once:

```bash
helm uninstall typo hello
```

```
release "typo" uninstalled
release "hello" uninstalled
```

## A values file: your settings, saved

Write `my-values.yaml` in any text editor. Indent with spaces, never tabs:

```yaml
replicaCount: 2
ui:
  color: "#17694f"
  message: "Hello from a values file"
```

```bash
helm install green podinfo/podinfo --version 7.0.0 -f my-values.yaml
kubectl get pods
helm get values green
```

```
NAME: green
...
STATUS: deployed
...
NAME                             READY   STATUS    RESTARTS   AGE
green-podinfo-564584b57d-g2cxs   0/1     Running   0          7s
green-podinfo-564584b57d-zlhz2   0/1     Running   0          7s
USER-SUPPLIED VALUES:
replicaCount: 2
ui:
  color: '#17694f'
  message: Hello from a values file
```

Two pods this time (0/1 means they're still starting; give them a few seconds). Helm stores your values with the release, so `helm get values` gives them back. Add `--all` to see every value the release uses, defaults included:

```bash
helm get values green --all | grep -A4 '^ui:'
```

```
ui:
  color: '#17694f'
  logo: ""
  message: Hello from a values file
```

## Gotcha: -f and --set disagree. Who wins?

```bash
helm install loud podinfo/podinfo --version 7.0.0 --set ui.message='From --set' -f my-values.yaml
helm get values loud
```

```
NAME: loud
...
STATUS: deployed
...
USER-SUPPLIED VALUES:
replicaCount: 2
ui:
  color: '#17694f'
  message: From --set
```

`--set` beats `-f`, wherever it is on the line. The file's other settings still apply. With two `-f` files, the one further right wins.

```bash
helm uninstall green loud
```

```
release "green" uninstalled
release "loud" uninstalled
```

## Mac, Windows and Linux

- The helm commands are the same on all three.
- Quotes: `--set ui.message='Hi there'` works the same on Mac, Linux and PowerShell. The old Command Prompt (cmd.exe) needs double quotes: `"Hi there"`.
- PowerShell has no `grep`: use `Select-String '^ui:' -Context 0,4`. Run the port-forward in a second window (stop it with Ctrl+C) instead of `& sleep 3 ... kill %1`, and use `curl.exe`.
- In WSL, everything works as shown.

## Cheat sheet

| Command | What it does |
|---|---|
| `helm show values podinfo/podinfo` | the chart's defaults, and the names |
| `--set ui.message='Hi'` | one setting; the dot is the indent |
| `-f my-values.yaml` | your settings, in a file |
| `helm get values hello` | what you set on a release |
| `helm get values hello --all` | everything the release uses |
| `--set` beats `-f` | and the last `-f` beats earlier ones |
| names are case sensitive | a misspelt name may be ignored |

## Your turn

1. `helm install mine podinfo/podinfo --version 7.0.0 --set ui.message='My first value'`, then `helm get values mine`.
2. Port-forward and `curl -s localhost:8080 | grep message`: is your message there?
3. Make `my-values.yaml` with `replicaCount: 2` and your own `ui.message`. Install it as `filed` with `-f`, and count the pods with `kubectl get pods`.
4. Install `both` with the same file plus `--set replicaCount=1`. Which wins? Check with `helm get values both` and `kubectl get pods`.
5. Clean up: `helm uninstall mine filed both`.

Previous lesson: [Find a Helm chart and pick its version](https://youtu.be/fNJACJQCGy8), lab in [`../helm-repo/`](../helm-repo/). Next in this course: [helm upgrade without losing your settings](https://youtu.be/IiJvwjJ9DRk) (the trap that quietly resets your values, and `--reuse-values`), lab in [`../helm-keep/`](../helm-keep/).
