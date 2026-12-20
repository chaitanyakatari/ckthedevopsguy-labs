# Find a Helm chart and pick its version: helm repo, search, --version, OCI

For the video [Find a Helm chart and pick its version: helm repo, search, --version, OCI (Helm 4, for beginners)](https://youtu.be/fNJACJQCGy8) (Helm, zero to hero, lesson 2).

Version 7.0.0 of the chart is out, and Helm says it doesn't exist. This lesson shows why, fixes it with one command, and covers where charts come from: repositories, the index on your laptop, Artifact Hub and OCI registries. You find every version of a chart, tell the chart version from the app version, avoid the `--version` trap, and install a chart straight from a registry with no `repo add`.

Recorded with **Helm v4.3.2** on a throwaway [kind](https://kind.sigs.k8s.io/) cluster, with the [podinfo](https://github.com/stefanprodan/podinfo) chart. Every output below is from the video. Times and newer chart versions will differ on yours.

## What you need

- A Kubernetes cluster, `kubectl` and Helm 4: see lesson 1, [`../helm-what/`](../helm-what/).
- The podinfo repository, added once:

```bash
helm repo add podinfo https://stefanprodan.github.io/podinfo
```

## Where charts come from

| Word | What it is |
|---|---|
| repository | a web address with an index: the list of every chart and version there |
| `helm repo add` | saves the address, and a copy of that index on your laptop |
| `helm repo update` | downloads a fresh copy of the index |
| OCI registry | charts stored like container images: `oci://`, no `repo add` |

## Mistake: an old index

```bash
helm install latest podinfo/podinfo --version 7.0.0
```

```
Error: INSTALLATION FAILED: chart "podinfo" matching 7.0.0 not found in podinfo index
 (try 'helm repo update'): no chart version found for podinfo-7.0.0
```

The repository is there, but your copy of its index is from before 7.0.0 came out:

```bash
helm repo list
helm search repo podinfo
```

```
NAME    URL
podinfo https://stefanprodan.github.io/podinfo
NAME             CHART VERSION   APP VERSION   DESCRIPTION
podinfo/podinfo  6.17.0          6.17.0        Podinfo Helm chart for Kubernetes
```

Download the index again, and search again:

```bash
helm repo update
helm search repo podinfo
```

```
Hang tight while we grab the latest from your chart repositories...
...Successfully got an update from the "podinfo" chart repository
Update Complete. ⎈Happy Helming!⎈
NAME             CHART VERSION   APP VERSION   DESCRIPTION
podinfo/podinfo  7.0.0           7.0.0         Podinfo Helm chart for Kubernetes
```

Now the install works:

```bash
helm install latest podinfo/podinfo --version 7.0.0
helm uninstall latest
```

```
NAME: latest
...
STATUS: deployed
...
release "latest" uninstalled
```

If you added podinfo recently, your copy is fresh and the first install just works. Uninstall `latest` and follow along.

## helm search repo: every version

`helm search repo` shows only the newest version. Add `--versions` for all of them (`| head -6` keeps the first 6 lines):

```bash
helm search repo podinfo --versions | head -6
```

```
NAME             CHART VERSION   APP VERSION   DESCRIPTION
podinfo/podinfo  7.0.0           7.0.0         Podinfo Helm chart for Kubernetes
podinfo/podinfo  6.17.0          6.17.0        Podinfo Helm chart for Kubernetes
podinfo/podinfo  6.16.0          6.16.0        Podinfo Helm chart for Kubernetes
podinfo/podinfo  6.15.0          6.15.0        Podinfo Helm chart for Kubernetes
podinfo/podinfo  6.14.1          6.14.1        Podinfo Helm chart for Kubernetes
```

- **CHART VERSION** is the version of the chart, the package. `--version` on install picks this one.
- **APP VERSION** is the version of the app inside.

For podinfo the two numbers match. For many charts they don't.

`search repo` only searches the repositories you added:

```bash
helm search repo nginx
```

```
No results found
```

## helm search hub, show chart and show values

`helm search hub` searches [Artifact Hub](https://artifacthub.io) on the internet, across many repositories:

```bash
helm search hub podinfo
```

```
URL                                                  CHART VERSION   APP VERSION   DESCRIPTION
https://artifacthub.io/packages/helm/podinfo/po...   7.0.0           7.0.0         Podinfo Helm chart for Kubernetes
https://artifacthub.io/packages/helm/flagger/po...   6.1.4           6.1.3         Flagger canary deployment demo applic
                                                                                   ation
```

The second one is Flagger's podinfo chart: a different chart with the same name, and there the two numbers differ.

Look inside a chart before you install it:

```bash
helm show chart podinfo/podinfo --version 6.17.0
```

```
apiVersion: v1
appVersion: 6.17.0
description: Podinfo Helm chart for Kubernetes
home: https://github.com/stefanprodan/podinfo
kubeVersion: '>=1.23.0-0'
...
name: podinfo
...
version: 6.17.0
```

`version` is the chart version, `appVersion` the app version, and `kubeVersion` the Kubernetes versions the chart works with. (Trimmed: the maintainers and sources lines.)

```bash
helm show values podinfo/podinfo | head -20
```

```
# Default values for podinfo.
...
replicaCount: 1 # @schema type:[integer, string];minimum:0
logLevel: info # @schema enum:[debug, info, warn, error, fatal, panic]
...
image:
  repository: ghcr.io/stefanprodan/podinfo
  tag: 7.0.0 # @schema type:[string, number]
```

These are the settings you can change. With no `--version`, it shows the newest chart, 7.0.0, and the image tag is the app version. The `@schema` comments describe what each value may be.

## Mistake: --version 6 is not 6.0.0

```bash
helm install old podinfo/podinfo --version 6
helm list
```

```
level=WARN msg="unable to find exact version requested; falling back to closest available version" chart=podinfo requested=6 selected=6.17.0
NAME: old
...
STATUS: deployed
...
NAME  NAMESPACE  REVISION  UPDATED                                  STATUS    CHART           APP VERSION
old   default    1         2026-12-20 02:02:57.094533 +0000 UTC     deployed  podinfo-6.17.0  6.17.0
```

`--version 6` is a range: Helm picks the newest 6.x and only prints a warning. Give all three numbers (major.minor.patch), like `--version 6.17.0`.

## OCI: install with no repo add

```bash
helm install new oci://ghcr.io/stefanprodan/charts/podinfo --version 7.0.0
helm list
```

```
Pulled: ghcr.io/stefanprodan/charts/podinfo:7.0.0
Digest: sha256:775196d6177d75492492af6146b3c34c6d34de730f26365391047ee29294a6bd
NAME: new
...
STATUS: deployed
...
NAME  NAMESPACE  REVISION  UPDATED                                  STATUS    CHART           APP VERSION
new   default    1         2026-12-20 02:04:45.393253 +0000 UTC     deployed  podinfo-7.0.0   7.0.0
old   default    1         2026-12-20 02:02:57.094533 +0000 UTC     deployed  podinfo-6.17.0  6.17.0
```

OCI registries store charts like container images. No `helm repo add`, no `helm repo update`: Helm pulls the chart straight from the address. Private registries need `helm registry login` first; public charts like podinfo don't.

Clean up both at once:

```bash
helm uninstall old new
```

```
release "old" uninstalled
release "new" uninstalled
```

## Mac, Windows and Linux

- Every helm command here is the same on Mac, Windows and Linux, `oci://` charts included.
- Windows PowerShell has no `head`: use `| Select-Object -First 20` instead. In WSL, `head` works as shown.

## Cheat sheet

| Command | What it does |
|---|---|
| `helm repo update` | refresh your copy of every index |
| `helm search repo podinfo` | search the repositories you added |
| `--versions` | every version, not just the newest |
| `helm search hub podinfo` | search Artifact Hub |
| `helm show chart` / `helm show values` | look before you install |
| `--version 6.17.0` | all three numbers, every time |
| `helm install new oci://...` | no repo add needed |

## Your turn

1. Run `helm repo update`, then `helm search repo podinfo --versions | head -6`. Is anything newer than 7.0.0 out now?
2. `helm show values podinfo/podinfo --version 6.17.0 | head -20`: which image tag does that chart use?
3. Install `helm install mine podinfo/podinfo --version 6.16`. Read the warning: which version did Helm pick? Check with `helm list`.
4. Install the same chart from the registry under another name: `helm install mine2 oci://ghcr.io/stefanprodan/charts/podinfo --version 6.17.0`.
5. Clean up both at once: `helm uninstall mine mine2`.

Previous lesson: [What is Helm?](https://youtu.be/mFhOKe6JGnA), lab in [`../helm-what/`](../helm-what/). Next in this course: [Change a Helm app without touching its YAML](https://youtu.be/yNyCREp5l1A) (`--set`, values files and `helm get values`), lab in [`../helm-values/`](../helm-values/).
