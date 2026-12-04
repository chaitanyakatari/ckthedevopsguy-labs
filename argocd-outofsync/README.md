# Argo CD OutOfSync that never goes away: 4 causes, reproduced and fixed live

🎬 Watch the video: https://youtu.be/d_jiYm6atYA

The second video of **Argo CD, hands-on**. `argocd app sync` says `successfully synced (all tasks run)`, and right after,
`kubectl get applications` still says `OutOfSync`. This lab reproduces 4 causes of that, and fixes each one:

| # | Cause | What you see | The fix |
|---|---|---|---|
| 1 | A field Kubernetes drops (a typo) | the diff has `resource:` in Git only; live `resources={}` | `ServerSideApply=true` names it: `field not declared in schema`; fix the typo in Git |
| 2 | A controller changes it (HPA) | `replicas: 2` live, `replicas: 1` in Git | `ignoreDifferences` on `/spec/replicas`, plus `RespectIgnoreDifferences=true` |
| 3 | One resource, two apps | `ConfigMap/shop-config is part of applications argocd/worker and web` | one owner: remove it from one app's Git |
| 4 | Another tool changes it | `team: platform` live, `team: shop` in Git, OutOfSync again after a sync | `ignoreDifferences` with `managedFieldsManagers: [label-bot]` |

Recorded with **Argo CD v3.6.3** (the core install) and the `argocd` CLI v3.6.3 on a [kind](https://kind.sigs.k8s.io/)
cluster, **Kubernetes v1.37.0**. Both Applications use manual sync, so you see each step. Dates, ages, pod names and
commit hashes change from run to run.

## What you need
- Everything from the first lab, [`argocd-basics/`](../argocd-basics/): a local cluster (kind recommended), `kubectl`,
  `git`, `curl`, the `argocd` CLI v3.6.3, Argo CD v3.6.3 installed (core install, kube namespace `argocd`,
  `argocd login --core`), and a Git repository Argo CD can read from inside your cluster, with a `main` branch.
  In the video it's a small Git server running in the cluster (`http://git.ck-ac-git.svc.cluster.local/gitops.git`).
- metrics-server, so the HPA in cause 2 gets CPU numbers (kind doesn't include it). For a kind cluster:
  `kubectl apply -f ../hpa/k8s/metrics-server.yaml`. While the HPA has no CPU numbers for a pod (`cpu: <unknown>/80%`),
  Argo CD reported web as `Degraded` in the lab.
- Internet access the first time, to pull `busybox:1.37` and `curlimages/curl:8.11.1`

## What's here
```
gitops/apps/web.yaml             Application web (manual sync), path web
gitops/apps/worker.yaml          Application worker (manual sync), path worker
gitops/web/web.yaml              Deployment web, replicas: 1
gitops/web/hpa.yaml              HPA for web: minReplicas 2, maxReplicas 4, CPU 80%
gitops/worker/worker.yaml        Deployment worker, label team: shop, with the typo resource: (cause 1, broken)
changes/worker-ssa.yaml          worker + ServerSideApply=true (cause 1)
changes/worker.yaml              worker with resources: (cause 1, fixed)
changes/web-ignore.yaml          web + ignoreDifferences /spec/replicas (cause 2, first try)
changes/web-respect.yaml         web + RespectIgnoreDifferences=true (cause 2, fixed)
changes/shop-config-web.yaml     ConfigMap shop-config, LOG_LEVEL: debug (cause 3, broken: copy in web/)
changes/shop-config-worker.yaml  ConfigMap shop-config, LOG_LEVEL: info (cause 3: copy in worker/)
changes/worker-bot.yaml          worker + ignoreDifferences managedFieldsManagers: label-bot (cause 4, fixed)
tools/label-bot.yaml             a stand-in "other tool": sets the label team=platform on worker every 10 s
```
`gitops/` is the content of the Git repo Argo CD reads. Both Applications deploy to the namespace `ck-ac-shop`
(`CreateNamespace=true`). `label-bot` runs in its own namespace, `ck-ac-tools`, with a Role that can only patch
Deployments in `ck-ac-shop`.

## Set up
The video runs from a clone of the Git repo, with `changes/` and `tools/` one folder up. To get the same layout, run this
from this folder (put your own repo URL in `REPO`):
```bash
REPO=https://github.com/YOUR_NAME/gitops.git
mkdir work && cd work
cp -R ../changes changes
cp -R ../tools tools
git clone "$REPO" gitops
cp -R ../gitops/. gitops/
sed -i.bak "s#http://git.ck-ac-git.svc.cluster.local/gitops.git#$REPO#" gitops/apps/*.yaml changes/web-*.yaml changes/worker-*.yaml
rm -f gitops/apps/*.bak changes/*.bak
cd gitops
git add -A && git commit -m "web and worker"
git branch -M main && git push -u origin main
```
Run everything below from `work/gitops`. Create both apps and sync them once:
```bash
kubectl apply -f apps/web.yaml -f apps/worker.yaml
argocd app sync worker | grep -E '^(Phase|Message):'
argocd app sync web | grep -E '^(Phase|Message):'
```
Give the HPA a minute to raise web to 2 replicas and get CPU numbers, then:
```bash
kubectl get applications
```
Both `OutOfSync`, `Healthy`. Sync worker again, and it still says `OutOfSync`.

## Cause 1: A field Kubernetes drops
```bash
argocd app diff worker
kubectl get deploy worker -n ck-ac-shop -o jsonpath='resources={..resources}'; echo
grep -n -A3 resource worker/worker.yaml
```
The diff has a `resource:` block in Git only, and the live Deployment has `resources={}`. Line 21 says `resource:`,
without an S: the field is `resources`. Kubernetes drops the unknown field, so the sync sends it and it never shows up
live. Argo CD doesn't complain. Server-side apply does, and with it Argo CD uses Server-Side Diff (a dry-run apply):
```bash
diff --color=always apps/worker.yaml ../changes/worker-ssa.yaml
cp ../changes/worker-ssa.yaml apps/worker.yaml
kubectl apply -f apps/worker.yaml
kubectl annotate app worker argocd.argoproj.io/refresh=normal
```
Changing an Application with `kubectl apply` didn't start a comparison by itself in the lab, so the annotation asks for a
refresh now. A few seconds later:
```bash
kubectl get applications
argocd app get worker | grep -o '[^ ]*: field not declared in schema'
```
worker's sync status is `Unknown`, and the error names the field:
`.spec.template.spec.containers[name="worker"].resource: field not declared in schema`. Fix it in Git:
```bash
cp ../changes/worker.yaml worker/
git diff worker/
git commit -qam "worker: resources, not resource" && git push -q
argocd app sync worker | grep -E '^(Phase|Message):'
```
`argocd app sync` uses the latest commit on `main`. A few seconds later:
```bash
kubectl get applications
kubectl get deploy worker -n ck-ac-shop -o jsonpath='resources={..resources}'; echo
```
worker is `Synced`, and the limits and requests are live.

## Cause 2: A controller changes it
```bash
argocd app diff web
kubectl get hpa -n ck-ac-shop
```
`replicas: 2` live, `replicas: 1` in Git. The HPA keeps web at its minimum, 2 pods. Tell Argo CD to ignore replicas
on Deployments:
```bash
diff --color=always apps/web.yaml ../changes/web-ignore.yaml
cp ../changes/web-ignore.yaml apps/web.yaml && kubectl apply -f apps/web.yaml
kubectl annotate app web argocd.argoproj.io/refresh=normal
```
A few seconds later, `kubectl get applications` says both `Synced`. Now sync web:
```bash
argocd app sync web | grep -E '^(Phase|Message):'
kubectl get pods -n ck-ac-shop -l app=web
kubectl describe hpa web -n ck-ac-shop | grep -o 'New size.*'
```
A new pod seconds old and one `Terminating`: the sync set replicas to 1, the value in Git, and the HPA scaled it back:
`New size: 2; reason: Current number of replicas below Spec.MinReplicas`. `ignoreDifferences` is only used for the diff;
during a sync, the desired state is applied as it is. The sync option `RespectIgnoreDifferences=true` changes that:
```bash
diff --color=always apps/web.yaml ../changes/web-respect.yaml
cp ../changes/web-respect.yaml apps/web.yaml && kubectl apply -f apps/web.yaml
```
Wait about twenty seconds, then:
```bash
argocd app sync web | grep -E '^(Phase|Message):'
kubectl get pods -n ck-ac-shop -l app=web
kubectl describe deploy web -n ck-ac-shop | grep Replicas:
git commit -qam "web: ignore replicas, the HPA owns them" && git push -q
```
Two pods running, nothing terminating, nothing new: `2 desired`. The Kubernetes HPA docs go further and recommend
removing `spec.replicas` from the manifest when an HPA manages the Deployment.

## Cause 3: One resource, two apps
Set it up: the same ConfigMap in both apps, then sync worker first and web second.
```bash
cp ../changes/shop-config-web.yaml web/shop-config.yaml
cp ../changes/shop-config-worker.yaml worker/shop-config.yaml
git add -A && git commit -qm "shop-config in web and worker" && git push -q
argocd app sync worker | grep -E '^(Phase|Message):'
argocd app sync web | grep -E '^(Phase|Message):'
kubectl annotate app worker argocd.argoproj.io/refresh=normal
```
A few seconds later:
```bash
git log --oneline -1 --stat
diff --color=always web/shop-config.yaml worker/shop-config.yaml
kubectl get applications
kubectl get app worker -o jsonpath='{.status.conditions[*].message}'; echo
kubectl get cm shop-config -n ck-ac-shop -o yaml | grep 'tracking-id: '
```
Same name, different `LOG_LEVEL`. worker is `OutOfSync`, with the condition
`ConfigMap/shop-config is part of applications argocd/worker and web` (the order of the two names can vary). The
tracking annotation says `web`: by default Argo CD tracks resources with `argocd.argoproj.io/tracking-id`, and web synced
last. Sync worker:
```bash
argocd app sync worker | grep -E '^(Phase|Message):'
kubectl get applications
```
Now web is `OutOfSync` and worker is `Synced`: whoever syncs last wins. The fix is one owner. worker keeps it:
```bash
git rm -q web/shop-config.yaml
git commit -qm "web: shop-config belongs to worker" && git push -q
kubectl annotate app web argocd.argoproj.io/refresh=normal
```
A few seconds later:
```bash
kubectl get applications
kubectl get app worker -o jsonpath='{.status.conditions[*].message}'; echo
```
Both `Synced`, and the condition is gone.

## Cause 4: Another tool changes it
First, what doesn't cause it: a label that isn't in Git.
```bash
kubectl label deploy worker -n ck-ac-shop scanned=yes
kubectl get applications
```
worker is still `Synced`. But worker does set one label in Git, `team: shop`. Start a stand-in for a real tool that sets
`team=platform` every 10 seconds:
```bash
grep -E 'team|fieldManager|sleep' ../tools/label-bot.yaml | tr -s ' '
kubectl apply -f ../tools/label-bot.yaml
```
About twenty seconds later:
```bash
kubectl get applications
argocd app diff worker
argocd app sync worker | grep -E '^(Phase|Message):'
```
`OutOfSync`, the diff says `team: platform` live and `team: shop` in Git. Sync it, and about twelve seconds later
`kubectl get applications` says `OutOfSync` again: the bot had put `platform` back. Who writes to worker?
```bash
kubectl get deploy worker -n ck-ac-shop --show-managed-fields -o yaml | grep manager
```
`argocd-controller`, `kube-controller-manager`, `kubectl-label` and `label-bot`: Kubernetes records who owns which field.
Ignore what `label-bot` owns:
```bash
diff --color=always apps/worker.yaml ../changes/worker-bot.yaml
cp ../changes/worker-bot.yaml apps/worker.yaml && kubectl apply -f apps/worker.yaml
kubectl annotate app worker argocd.argoproj.io/refresh=normal
```
About fifteen seconds later, with the bot still running:
```bash
kubectl get applications
git commit -qam "worker: ignore what label-bot owns" && git push -q
```
worker is `Synced`. This hides the diff only: a sync still writes `team: shop` back until the tool patches it
again. If the other tool's value is the one you want, the other way out is to stop setting that field in Git.

## Cheat sheet
| | |
|---|---|
| 1 dropped | unknown field: Git has it, live never does. Fix it in Git; `ServerSideApply=true` names it |
| 2 controller | HPA replicas: `ignoreDifferences` `/spec/replicas` + `RespectIgnoreDifferences=true` |
| 3 shared | `is part of applications`: one owner in Git |
| 4 other tool | `ignoreDifferences` `managedFieldsManagers: [the tool]` |
| check | `argocd app diff` · `.status.conditions` |

## Clean up
From `work/gitops`:
```bash
kubectl delete -f ../tools/label-bot.yaml --ignore-not-found
kubectl delete application web worker
kubectl delete namespace ck-ac-shop
```
The Applications have no finalizer here, so deleting them leaves the app's resources; the namespace delete removes them.
To remove Argo CD too, follow Clean up in [`argocd-basics/`](../argocd-basics/). Delete `work/` and your Git repo when
you're done.

Need help with Kubernetes, CI/CD or cloud costs? **[ckthedevopsguy.com](https://ckthedevopsguy.com)** · More videos:
**[youtube.com/@CKTheDevOpsGuy](https://www.youtube.com/@CKTheDevOpsGuy?sub_confirmation=1)**
