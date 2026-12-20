# What is Helm? Install a whole app on Kubernetes with one command

For the video [What is Helm? Install a whole app on Kubernetes with one command (Helm 4, for beginners)](https://youtu.be/mFhOKe6JGnA) (Helm, zero to hero, lesson 1).

One command, and a whole app is running on Kubernetes: a Deployment, a ReplicaSet, a pod and a Service, without writing a line of YAML. This lesson adds a chart repository, installs a first release, opens the app on your laptop, and removes all of it with one command. Plus the first mistake almost everyone makes: `repo podinfo not found`.

Recorded with **Helm v4.3.2** on a throwaway [kind](https://kind.sigs.k8s.io/) cluster, with the podinfo chart 7.0.0 (podinfo is a small demo app: [github.com/stefanprodan/podinfo](https://github.com/stefanprodan/podinfo)). Every output below is from the video. Times, ages, pod names and cluster addresses will differ on yours. The Windows lines are from the docs, not run in the video.

## What you need

- A Kubernetes cluster and `kubectl`. No cluster yet? Make one with kind: [`../kubernetes-kind/`](../kubernetes-kind/).
- Helm 4 (install lines [below](#mac-windows-and-linux)). Check it:

```bash
helm version --short
```

```
v4.3.2+g8346aaa
```

If it says v3, upgrade: Helm 3 no longer gets fixes.

## Four words

| Word | What it is |
|---|---|
| chart | a package: templates for an app's Kubernetes YAML |
| repository | a place where charts are published |
| release | one install of a chart, with a name you pick |
| values | the settings you can change |

## Mistake: repo podinfo not found

On a fresh laptop, install straight away:

```bash
helm install web podinfo/podinfo --version 7.0.0
```

```
Error: INSTALLATION FAILED: repo podinfo not found
```

`podinfo/podinfo` means "the chart podinfo, from a repository called podinfo". Helm doesn't know that repository yet. Add it once, then check:

```bash
helm repo add podinfo https://stefanprodan.github.io/podinfo
helm repo list
```

```
"podinfo" has been added to your repositories
NAME    URL
podinfo https://stefanprodan.github.io/podinfo
```

## helm install: a release called web

```bash
helm install web podinfo/podinfo --version 7.0.0
```

```
NAME: web
LAST DEPLOYED: Sat Dec 19 19:12:55 2026
NAMESPACE: default
STATUS: deployed
REVISION: 1
DESCRIPTION: Install complete
NOTES:
1. Get the application URL by running these commands:
  echo "Visit http://127.0.0.1:8080 to use your application"
  kubectl -n default port-forward deploy/web-podinfo 8080:9898
```

- `web` is the release name: you pick it.
- `podinfo/podinfo` is the repository and the chart.
- `--version 7.0.0` pins the chart version, so you get the same chart every time.

What one command made:

```bash
kubectl get all
```

```
NAME                               READY   STATUS    RESTARTS   AGE
pod/web-podinfo-56d79bc799-xkwsd   0/1     Running   0          7s
...
service/web-podinfo    ClusterIP   ...   9898/TCP,9999/TCP   7s

NAME                          READY   UP-TO-DATE   AVAILABLE   AGE
deployment.apps/web-podinfo   0/1     1            0           7s

NAME                                     DESIRED   CURRENT   READY   AGE
replicaset.apps/web-podinfo-56d79bc799   1         1         0       7s
```

(This is from the video's opening run, so the pod name differs. Trimmed: the Service lines also show its cluster address, and the cluster's own `service/kubernetes`.) A pod, a Service, a Deployment and a ReplicaSet, and you wrote no YAML.

Your releases:

```bash
helm list
```

```
NAME  NAMESPACE  REVISION  UPDATED                                  STATUS    CHART          APP VERSION
web   default    1         2026-12-19 19:12:55.23398 +0000 UTC      deployed  podinfo-7.0.0  7.0.0
```

`CHART` is the chart's version, `APP VERSION` the version of the app inside it.

## Mistake: the same name twice

```bash
kubectl get pods
helm install web podinfo/podinfo --version 7.0.0
```

```
NAME                           READY   STATUS    RESTARTS   AGE
web-podinfo-56d79bc799-4tpgk   1/1     Running   0          48s
level=ERROR msg="release name check failed" error="cannot reuse a name that is still in use"
Error: INSTALLATION FAILED: release name check failed: cannot reuse a name that is still in use
```

Release names are unique in a namespace. Pick another name, or work with the one you have.

## Open the app: the chart's NOTES

```bash
helm status web
```

It shows the release again, the resources it made (the Service, the Deployment and the pod `web-podinfo-56d79bc799-4tpgk`, `1/1 Running`), and the NOTES: the chart's own instructions. Here, a port-forward:

```bash
kubectl -n default port-forward deploy/web-podinfo 8080:9898 & sleep 1
curl -s localhost:8080
```

```
Forwarding from 127.0.0.1:8080 -> 9898
Forwarding from [::1]:8080 -> 9898
Handling connection for 8080
{
  "hostname": "web-podinfo-56d79bc799-4tpgk",
  "node": "ck-hm-control-plane",
  "version": "7.0.0",
  ...
  "message": "greetings from podinfo",
  ...
}
```

The `hostname` is the pod's name: the request really reached the app inside the cluster. `&` runs the port-forward in the background; stop it with:

```bash
kill %1
```

In PowerShell, use `curl.exe`, and run the port-forward in a second window instead of `&`.

## helm uninstall: everything goes

```bash
helm uninstall web
kubectl get all
```

```
release "web" uninstalled
NAME                 TYPE        CLUSTER-IP   EXTERNAL-IP   PORT(S)   AGE
service/kubernetes   ClusterIP   ...          <none>        443/TCP   15m
```

Only the cluster's own `kubernetes` Service is left: the release and everything it made are gone.

## Mac, Windows and Linux

| Where | Install Helm |
|---|---|
| Mac | `brew install helm` |
| Windows | `winget install Helm.Helm` (or `choco install kubernetes-helm`, or `scoop install helm`). Close and reopen your terminal afterwards |
| Linux | `curl -fsSL -o get_helm.sh https://raw.githubusercontent.com/helm/helm/main/scripts/get-helm-4`, then `chmod 700 get_helm.sh` and `./get_helm.sh`. Or `sudo snap install helm --classic` on Ubuntu, or `sudo dnf install helm` on Fedora |
| WSL | the Linux commands, inside WSL |

Then `helm version` should say v4. Every helm command after that is the same on all three.

## Cheat sheet

| Command | What it does |
|---|---|
| `helm repo add podinfo <url>` | add a repository, once |
| `helm repo list` | the repositories you added |
| `helm install web podinfo/podinfo` | a release called web |
| `--version 7.0.0` | pin the chart version |
| `helm list` | the releases |
| `helm status web` | one release, and its NOTES |
| `helm uninstall web` | remove it, and everything it made |

## Your turn

1. Install the chart again under another name: `helm install demo podinfo/podinfo --version 7.0.0`.
2. Run `helm list` and find the chart version and the app version.
3. Read `helm status demo`, follow its NOTES, and open the app with `curl -s localhost:8080`.
4. `helm uninstall demo`, then `kubectl get all`: only `service/kubernetes` should be left.

## Go deeper

Want to see where Helm keeps a release inside the cluster, plus upgrade and rollback? [What Helm really does](https://youtu.be/0DscNgfqWVk), lab in [`../helm-basics/`](../helm-basics/).

Next in this course: [Find a Helm chart and pick its version](https://youtu.be/fNJACJQCGy8) (`helm search repo`, chart vs app version, `oci://`), lab in [`../helm-repo/`](../helm-repo/).
