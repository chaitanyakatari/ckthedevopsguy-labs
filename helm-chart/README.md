# Your first Helm chart: templates, values, and 4 template mistakes fixed live

🎬 Watch the video: https://youtu.be/pEWNP3D-6C0

The second video of **Helm, hands-on** (start with the first, What Helm really does, if releases and revisions are new
to you). `helm lint` says the chart is fine, `--dry-run=server` says `Dry run complete`, and the install fails. This lab
builds a first chart from `helm create`, shows how templates read values, and breaks it four ways.

Recorded with **Helm v4.3.2** on a [kind](https://kind.sigs.k8s.io/) cluster, **Kubernetes v1.37.0**. Other Helm
versions can generate a different `helm create` scaffold, and Helm 3 doesn't warn about a plain `--dry-run`. Dates,
ages and IPs change from run to run.

## What you need
- A local cluster, `kubectl`, `helm` (v4) and `tree`
- Internet access the first time, to pull `busybox:1.37`

## The files
| Folder | What's in it |
|---|---|
| `files/` | `Chart.yaml`, `values.yaml` and three templates (configmap, deployment, service) to copy into the generated chart. The deployment has mistake 2 in it: `value: {{ $value }}` |
| `fixed/` | `deployment.yaml` with `value: {{ $value \| quote }}`, and `values.yaml` |
| `broken/nindent/` | `deployment.yaml` with `nindent 8` on the resources line (mistake 3) |
| `broken/image-string/` | `values.yaml` with `image: busybox:1.37`, one string (mistake 4) |

The app is tiny on purpose: busybox's web server on port 8080, serving one page (`.Values.message`) from a ConfigMap.

## Start
Work in a `lab` folder next to `files/`, so the `../files` and `../fixed` paths match the video. The video's kube
context pointed at the lab namespace, so the commands leave out `-n`. This changes your current context's namespace;
Clean up sets it to `default` (change that if yours was different).
```bash
mkdir lab && cd lab
kubectl create namespace ck-hm-chart
kubectl config set-context --current --namespace ck-hm-chart
```

## helm create
```bash
helm create web
tree -L 1 web
ls web/templates
grep -E '^[a-z]' web/Chart.yaml
wc -l web/values.yaml web/templates/deployment.yaml
grep define web/templates/_helpers.tpl
```
In the video: `Chart.yaml`, an empty `charts` folder, `templates`, and a 161-line `values.yaml`. Templates: NOTES.txt,
`_helpers.tpl` with six named templates, a 78-line deployment, hpa, httproute, ingress, service, serviceaccount and a
`tests` folder. Great as a reference, a lot for a first chart.

## Strip it down, and mistake 1: nil pointer
```bash
rm -r web/charts web/templates/tests
rm web/templates/{hpa,httproute,ingress,serviceaccount}.yaml
cp ../files/Chart.yaml ../files/values.yaml web/
cp ../files/templates/* web/templates/
ls web web/templates
helm template ck-hm-web ./web
head -3 web/templates/NOTES.txt
```
`nil pointer evaluating interface {}.enabled`: the generated NOTES.txt reads `.Values.httpRoute.enabled`, and our
values have no `httpRoute`. The parent key the template reads through is missing. Two ways out: add the values it
reads, or drop the file. This chart doesn't need notes:
```bash
rm web/templates/NOTES.txt
helm template ck-hm-web ./web | grep '^kind:'
```
A ConfigMap, a Service, a Deployment.

## Templates and values
```bash
sed -n 1,8p web/templates/deployment.yaml
sed -n 20,30p web/templates/deployment.yaml
grep -A7 'define "web.labels"' web/templates/_helpers.tpl
helm template ck-hm-web ./web -s templates/configmap.yaml | sed -n 6,14p
helm template ck-hm-web ./web -s templates/deployment.yaml | grep -A5 resources:
helm lint ./web
```
`include "web.fullname"` and `include "web.labels" . | nindent 4` call helpers from `_helpers.tpl`; `range` loops over
`.Values.env`; `toYaml .Values.resources | nindent 12` writes the resources map on a new line, twelve spaces in
(`toYaml` sorts the keys, so `limits` comes before `requests`). `-s` renders one template. The name is just
`ck-hm-web`: the full name helper uses the release name alone when it already contains the chart name. Lint: `1
chart(s) linted, 0 chart(s) failed`, with one `[INFO]`: an icon is recommended.

## Dry runs, and mistake 2: a number where a string belongs
```bash
helm install ck-hm-web ./web --dry-run 2>&1 | fold -sw 76 | head -2
helm install ck-hm-web ./web --dry-run=server | head -7
helm install ck-hm-web ./web 2>&1 | fold -sw 76
```
In Helm 4 a plain `--dry-run` warns: `--dry-run is deprecated and should be replaced with '--dry-run=client'`.
`--dry-run=server` also runs any `lookup` in the chart against the cluster, and says `Dry run complete`, but nothing is
applied. The real install fails:
`expected string, got &value.valueUnstructured{Value:4}` for `env[name="WORKERS"].value`. Only the real install, the
cluster's server-side apply, checked the types.
```bash
helm list | cut -f1,3,5-
kubectl get cm,svc,deploy
helm template ck-hm-web ./web -s templates/deployment.yaml | grep -A4 env:
diff web/templates/deployment.yaml ../fixed/deployment.yaml
cp ../fixed/deployment.yaml web/templates/
helm upgrade ck-hm-web ./web
kubectl exec deploy/ck-hm-web -- wget -qO- localhost:8080; echo
```
The failed install still left a release (revision 1, `failed`), the ConfigMap and the Service; no Deployment.
`WORKERS: 4` renders as `value: 4`, a YAML integer, and an environment variable's value must be a string. The Helm docs
say not to quote integers, except env values. Fix: `| quote`. `helm install` again would be refused (the name is taken
by the failed release), so upgrade: revision 2, deployed. Wait about ten seconds, then the pod serves `Hello from Helm`.

## Mistake 3: did not find expected '-' indicator
```bash
cp ../broken/nindent/deployment.yaml web/templates/
helm template ck-hm-web ./web 2>&1 | fold -sw 76
grep -n nindent web/templates/deployment.yaml
diff web/templates/deployment.yaml ../fixed/deployment.yaml
cp ../fixed/deployment.yaml web/templates/
helm template ck-hm-web ./web -s templates/deployment.yaml | grep -A5 resources:
helm upgrade ck-hm-web ./web
```
`YAML parse error on web/templates/deployment.yaml: error converting YAML to JSON: yaml: line 35: did not find expected
'-' indicator`. The template ran, the YAML it produced is broken: the `resources` key sits ten spaces in, so what goes
under it must sit deeper than 10: `nindent 12` in this 2-space file, not 8. Fixed: revision 3.

## Mistake 4: can't evaluate field
```bash
cp ../broken/image-string/values.yaml web/
helm template ck-hm-web ./web
grep -n -A2 image: web/values.yaml
diff web/values.yaml ../fixed/values.yaml
cp ../fixed/values.yaml web/
helm template ck-hm-web ./web -s templates/deployment.yaml | grep image:
```
`can't evaluate field repository in type interface {}`: `image` is one string now, and the template reads
`.Values.image.repository`. A string has no fields. Nil pointer meant a parent key was missing; can't evaluate field
means the key is there, with the wrong shape. Back to a map: `image: busybox:1.37` renders again.

## Cheat sheet
| | |
|---|---|
| create | `helm create NAME`, then delete what you don't use |
| render | `helm template REL ./chart -s templates/x.yaml` |
| lint | `helm lint ./chart` |
| dry-run | `--dry-run=server`: lookups, but no apply |
| nil | nil pointer: a parent key is missing from values |
| field | can't evaluate field: the value has the wrong shape |
| indent | `toYaml .Values.x \| nindent N`, N = the key's indent + 2 (in 2-space YAML) |
| quote | env values: `{{ $value \| quote }}` |

## Clean up
```bash
helm uninstall ck-hm-web
kubectl config set-context --current --namespace default
kubectl delete namespace ck-hm-chart
cd .. && rm -r lab
```

Need help with Kubernetes, CI/CD or cloud costs? **[ckthedevopsguy.com](https://ckthedevopsguy.com)**
