# GitOps and Argo CD from zero: install, sync, drift, self-heal and prune, shown live

🎬 Watch the video: https://youtu.be/prA3uvN72Nk

The first video of **Argo CD, hands-on**. I scaled a Deployment to 5 replicas by hand, and a few seconds later it was back
at 2: Argo CD put it back, because Git says 2. This lab goes from no Argo CD at all to that point: the core install, a
first Application, a change in Git, drift and self-heal, and prune.

Recorded with **Argo CD v3.6.3** (the core install) and the `argocd` CLI v3.6.3 on a [kind](https://kind.sigs.k8s.io/)
cluster, **Kubernetes v1.37.0**. Dates, ages, pod hashes and commit hashes change from run to run.

## What you need
- A local cluster (kind recommended), `kubectl`, `git` and `curl`
- The `argocd` CLI v3.6.3, from the [v3.6.3 release](https://github.com/argoproj/argo-cd/releases/tag/v3.6.3)
- A Git repository Argo CD can read from inside your cluster, with a `main` branch. In the video it's a small Git server
  running in the cluster (`http://git.ck-ac-git.svc.cluster.local/gitops.git`). Any empty repo works, for example a
  public repo of your own on GitHub (a private one needs repo credentials in Argo CD, not covered here).
- Internet access the first time, to pull the Argo CD images, `ckthedevopsguy/orders-api:1.5.0` and `1.5.1`, and
  `redis:7.4-alpine`

## What's here
```
gitops/apps/shop.yaml          the Argo CD Application (manual sync)
gitops/shop/feature-flags.yaml a ConfigMap
gitops/shop/orders-api.yaml    orders-api 1.5.0, 2 replicas
gitops/shop/redis.yaml         Redis and its Service
changes/orders-api.yaml        orders-api 1.5.1 (Step 2)
changes/shop-selfheal.yaml     + automated, selfHeal: true (Step 3)
changes/shop-prune.yaml        + prune: true (Step 4)
```
`gitops/` is the content of the Git repo Argo CD reads. `apps/shop.yaml` points at the `shop` folder, branch `main`, and
deploys it to the namespace `ck-ac-shop` (`CreateNamespace=true`).

## Set up
The video runs from a clone of the Git repo, with the install manifest and `changes/` one folder up. To get the same
layout, run this from this folder (put your own repo URL in `REPO`):
```bash
REPO=https://github.com/YOUR_NAME/gitops.git
mkdir work && cd work
curl -sSLo core-install.yaml https://raw.githubusercontent.com/argoproj/argo-cd/v3.6.3/manifests/core-install.yaml
cp -R ../changes changes
git clone "$REPO" gitops
cp -R ../gitops/. gitops/
sed -i.bak "s#http://git.ck-ac-git.svc.cluster.local/gitops.git#$REPO#" gitops/apps/shop.yaml changes/shop-*.yaml
rm -f gitops/apps/shop.yaml.bak changes/*.bak
cd gitops
git add -A && git commit -m "shop: orders-api and redis"
git branch -M main && git push -u origin main
```
Run everything below from `work/gitops`.

## Install Argo CD (core)
```bash
git ls-files
kubectl create namespace argocd
kubectl config set-context --current --namespace=argocd
kubectl apply --server-side --force-conflicts -f ../core-install.yaml | grep apps/
```
The docs ask for `argocd` as kubectl's default namespace. `--server-side` because some Argo CD CRDs (like ApplicationSet)
exceed the 262KB annotation size limit. The core install runs four workloads: the application controller, the repo
server, Redis and the ApplicationSet controller. No API server, no web UI, no single sign-on: the docs call it headless
mode. This changes your current context's namespace; Clean up sets it back to `default`.

Give it about forty seconds, then:
```bash
kubectl get pods
kubectl get sts argocd-application-controller -o jsonpath='{..image}'; echo
kubectl get crd | grep argoproj
kubectl get appprojects
```
Four pods `Running`, the image `quay.io/argoproj/argocd:v3.6.3`, three CRDs (applications, applicationsets,
appprojects), and `No resources found in argocd namespace.`: no AppProject yet.

## The CLI in core mode
```bash
argocd login --core
argocd version --short
kubectl get appprojects
```
`Context 'kubernetes' updated`: no server address, no password, the CLI uses your kubeconfig and its namespace. `argocd
version --short` shows `argocd-server: v3.6.3+b4accc4`, and there's no server pod: in core mode the CLI spawns a local API
server process to handle each command. After that command, the AppProject `default` is there. The Application uses it.

## Step 1: Your first Application
```bash
cat apps/shop.yaml
kubectl apply -f apps/shop.yaml
kubectl get applications
kubectl get all -n ck-ac-shop
argocd app sync shop | grep -E '^(Phase|Message):'
```
`OutOfSync`, `Missing`, and `No resources found in ck-ac-shop namespace.`: without automated sync, Argo CD reports the
difference and waits. The sync: `Phase: Succeeded`, `successfully synced (all tasks run)`. Give the pods about fifteen
seconds, then:
```bash
kubectl get applications
kubectl get pods -n ck-ac-shop
S='sync: {.status.sync.status}, health: {.status.health.status}{"\n"}'
kubectl get app shop -o jsonpath="$S"
```
`Synced`, `Healthy`: two orders-api pods and Redis, running. The two status columns come from `.status.sync.status` and
`.status.health.status`, the fields a script or a pipeline can check.

## Step 2: Change Git
```bash
cp ../changes/orders-api.yaml shop/
git diff
git commit -am "orders-api: 1.5.1"
git push
kubectl get applications
```
One line changes: `orders-api:1.5.0` to `orders-api:1.5.1`. Right after the push, the app is still `Synced`: Argo CD
hasn't looked at Git yet. By default it polls Git on a timer, 120 seconds plus up to 60 seconds of jitter, so up to
about 3 minutes. Don't wait:
```bash
argocd app diff shop --refresh
kubectl get applications
argocd app sync shop | grep -E '^(Phase|Message):'
```
The diff shows the image, `1.5.0` live and `1.5.1` in Git. `OutOfSync`, still `Healthy`: the old version runs fine,
it's just not what Git says. About fifteen seconds after the sync:
```bash
kubectl get deploy orders-api -n ck-ac-shop -o jsonpath='{..image}'; echo
kubectl get app shop -o jsonpath="$S"
```
`ckthedevopsguy/orders-api:1.5.1`, `sync: Synced, health: Healthy`.

## Step 3: Drift
```bash
kubectl scale deploy orders-api -n ck-ac-shop --replicas 4
kubectl get applications
argocd app diff shop
kubectl describe deploy orders-api -n ck-ac-shop | grep Replicas:
```
`OutOfSync` right away, no refresh needed: the application controller keeps comparing the live state with the target
state. The diff: `replicas: 4` live, `replicas: 2` in Git. And it stays at 4: with a manual sync policy, Argo CD reports
drift, it doesn't fix it. By default, changes made to the live cluster don't trigger automated sync. Turn on automated
sync with self-heal:
```bash
diff --color=always apps/shop.yaml ../changes/shop-selfheal.yaml
cp ../changes/shop-selfheal.yaml apps/shop.yaml
kubectl apply -f apps/shop.yaml
kubectl annotate app shop argocd.argoproj.io/refresh=normal
```
The annotation asks Argo CD to compare now instead of waiting for the next poll (the controller removes it once the
refresh is done). A few seconds later:
```bash
kubectl describe deploy orders-api -n ck-ac-shop | grep Replicas:
git commit -qam "shop: automated sync, self-heal" && git push -q
kubectl scale deploy orders-api -n ck-ac-shop --replicas 4
kubectl describe deploy orders-api -n ck-ac-shop | grep Replicas:
kubectl get applications
```
`2 desired`. The commit keeps Git in line with what you applied. Scale to 4 again, and describe already says
`2 desired`. `Synced`, `Healthy`.

## Step 4: Prune
```bash
git rm shop/feature-flags.yaml
git commit -qm "shop: drop feature-flags" && git push -q
kubectl annotate app shop argocd.argoproj.io/refresh=normal
```
A few seconds later:
```bash
kubectl get applications
kubectl get configmaps -n ck-ac-shop
kubectl logs argocd-application-controller-0 --since=1m | grep -om1 'need to [^"]*'
```
`OutOfSync`, and `feature-flags` is still in the cluster. The controller's log says why:
`need to prune extra resources only but automated prune is disabled`. By default, as a safety mechanism, automated sync
doesn't delete resources that are no longer defined in Git. Turn prune on:
```bash
diff --color=always apps/shop.yaml ../changes/shop-prune.yaml
cp ../changes/shop-prune.yaml apps/shop.yaml
kubectl apply -f apps/shop.yaml
kubectl annotate app shop argocd.argoproj.io/refresh=normal
```
A few seconds later:
```bash
kubectl get configmaps -n ck-ac-shop
git commit -qam "shop: automated prune" && git push -q
kubectl get applications
```
`feature-flags` is gone. `kube-root-ca.crt` stays: Kubernetes publishes that one to the namespace, it isn't from Git.
`Synced`, `Healthy`.

## Cheat sheet
| | |
|---|---|
| install | `kubectl apply --server-side --force-conflicts -f core-install.yaml` |
| cli | `argocd login --core` (kube namespace `argocd`) |
| status | `kubectl get applications`: sync status, health status |
| fields | `.status.sync.status` · `.status.health.status` |
| now | `argocd app diff --refresh` · `argocd app sync` |
| poll | Git polled on a timer: 120 s + up to 60 s of jitter |
| auto | `automated:` with `selfHeal: true`, `prune: true` |

## Clean up
From `work/gitops`:
```bash
kubectl delete application shop
kubectl delete namespace ck-ac-shop
kubectl delete -f ../core-install.yaml
kubectl delete namespace argocd
kubectl config set-context --current --namespace=default
argocd logout kubernetes
```
The Application has no finalizer here, so deleting it leaves the app's resources; the namespace delete removes them.
Delete `work/` and your Git repo when you're done.

Need help with Kubernetes, CI/CD or cloud costs? **[ckthedevopsguy.com](https://ckthedevopsguy.com)** · More videos:
**[youtube.com/@CKTheDevOpsGuy](https://www.youtube.com/@CKTheDevOpsGuy?sub_confirmation=1)**
