# What Helm really does: charts, releases and revisions, shown live

🎬 Watch the video: https://youtu.be/0DscNgfqWVk

The first video of **Helm, hands-on**. I rolled a release back to revision 1, and `helm history` says revision 3. This
lab walks through why: what a chart and a release are, where Helm keeps a release (by default, one Secret per revision), what
upgrade and rollback really write, two common mistakes, and what `helm uninstall` leaves behind.

Recorded with **Helm v4.3.2** on a [kind](https://kind.sigs.k8s.io/) cluster, **Kubernetes v1.37.0**. Where Helm 4
differs from Helm 3, it says so below. Dates, ages, pod hashes and IPs change from run to run.

## What you need
- A local cluster with a default StorageClass (kind has one), `kubectl`, `helm` (v4), `jq` and `tree`
- Internet access the first time, to pull `ckthedevopsguy/orders-api:1.5.0` and `1.5.1`, `redis:7.4-alpine` and
  `busybox:1.37`

## The chart
`shop/` is a small chart: the orders-api Deployment (with an init container that waits for Redis) and its Service, plus
a Redis StatefulSet with a 64Mi volume claim template and its Service. No NOTES.txt.
```bash
tree shop
cat shop/Chart.yaml
cat shop/values.yaml
grep -oh '{{ .Values[^}]*}}' shop/templates/*.yaml
```
`version: 0.1.0` is the chart's own version. `appVersion: "1.5.0"` is a label for the app inside. The templates read
`.Values.replicas`, `.Values.image.repository`, `.Values.image.tag` and `.Values.redis.storage`. Helm fills these in,
renders plain YAML, and applies it.

## Start
Run everything from this folder. The video's kube context pointed at the lab namespace, so the commands below leave out
`-n`. This changes your current context's namespace; Clean up sets it to `default` (change that if yours was different).
```bash
kubectl create namespace ck-hm-basics
kubectl config set-context --current --namespace ck-hm-basics
```

## Install, list, status
```bash
helm install ck-hm-shop ./shop
helm list | cut -f1,3,5-
kubectl get pods
helm status ck-hm-shop | head -6
helm status ck-hm-shop | grep -A2 Deployment
```
`STATUS: deployed`, `REVISION: 1`. Give the pods about fifteen seconds to be `Running`. In Helm 4, `helm status` also
lists the release's resources (`==> v1/Deployment`); Helm 3 needed `--show-resources` for that.

## Where Helm keeps a release
```bash
kubectl get secrets
S=sh.helm.release.v1.ck-hm-shop.v1
kubectl get secret $S -o jsonpath='{.data.release}' | base64 -d > release.b64
head -c 60 release.b64; echo
base64 -d < release.b64 | gunzip > release.json
jq -r 'keys[]' release.json | paste -sd' ' -
jq -r '.info.status + " " + .apply_method' release.json
jq -r .manifest release.json | grep image:
helm get manifest ck-hm-shop | grep '^kind:'
```
One Secret, `sh.helm.release.v1.ck-hm-shop.v1`, type `helm.sh/release.v1`. Kubernetes keeps Secret data base64
encoded; Helm encoded it once more, and gzipped it (`H4sI` is how gzip data starts, in base64). Inside: JSON with
`apply_method chart info manifest name namespace version`. `deployed ssa`: Helm 4 uses server-side apply for a new
install. `helm get manifest` reads the same manifest back: two Services, a Deployment, a StatefulSet. No
PersistentVolumeClaim in that list.

## Upgrade and rollback
```bash
helm upgrade ck-hm-shop ./shop --set image.tag=1.5.1
kubectl get deploy -o jsonpath='{..containers[0].image}'; echo
helm history ck-hm-shop | cut -f1,3,5-
kubectl get secrets
helm rollback ck-hm-shop 1
kubectl get deploy -o jsonpath='{..containers[0].image}'; echo
helm history ck-hm-shop | cut -f1,3,5-
kubectl get secrets
```
Wait about fifteen seconds after the upgrade and after the rollback before checking the image. The upgrade is revision
2 (`orders-api:1.5.1`). The rollback puts the image back on `1.5.0`, but the history shows revision 3, `Rollback to 1`,
with revisions 1 and 2 `superseded`. Three revisions, three Secrets. The `APP VERSION` column stays `1.5.0`: it's the
chart's label, not the image that runs. Helm keeps up to 10 revisions per release by default (`--history-max`).

## Mistake 1: release: not found
```bash
kubectl config set-context --current --namespace default
helm status ck-hm-shop
helm list -A -f ck-hm-shop | cut -f1,2
helm status ck-hm-shop -n ck-hm-basics | head -6
```
`Error: release: not found`. The release lives in `ck-hm-basics`, and Helm looks only in the namespace you give it, or
your context's. `helm list -A` finds it. Point the context back at the lab for the rest:
```bash
kubectl config set-context --current --namespace ck-hm-basics
```

## Mistake 2: cannot reuse a name
```bash
helm install ck-hm-shop ./shop 2>&1 | fold -sw 60
helm upgrade --install ck-hm-shop ./shop
```
`Error: INSTALLATION FAILED: release name check failed: cannot reuse a name that is still in use` (Helm 3's source
spells it `cannot re-use`). `helm upgrade --install` upgrades the existing release (revision 4); on a fresh namespace
the same command installs.

## What helm uninstall leaves
```bash
kubectl get pvc -o custom-columns=NAME:.metadata.name,STATUS:.status.phase
kubectl get sts -o jsonpath='{..persistentVolumeClaimRetentionPolicy}'; echo
helm uninstall ck-hm-shop
kubectl get all,secrets
helm history ck-hm-shop
kubectl get pvc -o custom-columns=NAME:.metadata.name,STATUS:.status.phase
```
`data-ck-hm-shop-redis-0` is `Bound`. The StatefulSet created it from its volume claim template, and its retention
policy is `{"whenDeleted":"Retain","whenScaled":"Retain"}`. After the uninstall (give it about ten seconds):
`No resources found`, and `helm history` says `Error: release: not found`: the history goes with the release (keep it
with `helm uninstall --keep-history`). The claim is still `Bound`, with Redis's data in it. Helm never owned it.

## Cheat sheet
| | |
|---|---|
| install | `helm install NAME ./chart`: revision 1 |
| upgrade | `helm upgrade NAME ./chart --set key=value` |
| rollback | `helm rollback NAME 1`: a new revision |
| history | `helm history NAME` · `helm list -A -f NAME` |
| stored | Secret `sh.helm.release.v1.NAME.vN` |
| not found | `release: not found`: check the namespace |
| reuse | `cannot reuse a name`: `helm upgrade --install` |
| left | uninstall keeps StatefulSet PVCs (Retain, the default) |

## Clean up
```bash
kubectl delete pvc data-ck-hm-shop-redis-0
rm -f release.b64 release.json
kubectl config set-context --current --namespace default
kubectl delete namespace ck-hm-basics
```

Need help with Kubernetes, CI/CD or cloud costs? **[ckthedevopsguy.com](https://ckthedevopsguy.com)**
