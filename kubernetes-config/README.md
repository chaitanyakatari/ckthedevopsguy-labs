# Kubernetes, zero to hero: video 6

For the video [Kubernetes ConfigMaps and Secrets for beginners: env vars, restarts, and why a Secret isn't secret](https://youtu.be/WHiHilpkf_8) (9:13), video 6 of **Kubernetes, zero to hero** ([playlist](https://www.youtube.com/playlist?list=PLKmsqjTqfT5Q)). Previous video: [Kubernetes YAML, line by line](../kubernetes-yaml/).

| File | What |
|---|---|
| [`configmap.yaml`](configmap.yaml) | a ConfigMap called `web-config` with one setting, `COLOR: blue` |
| [`web.yaml`](web.yaml) | the `web` Deployment from the last video, plus `envFrom` / `configMapRef`: every key in `web-config` becomes an environment variable |
| [`web-with-secret.yaml`](web-with-secret.yaml) | the same file with the six `env` / `secretKeyRef` lines added at the end, as `web.yaml` looks in the Secret part of the video |

Below is every command from the video with the output it printed. Pod names, ages, timestamps and uids will differ on yours. The password `demo-password` is a made-up demo value. Recorded on a Mac with kind v0.33.0, kubectl v1.36.1 and a Kubernetes v1.37.0 node.

## Before you start

Use a kind cluster as in [video 2](../kubernetes-kind/) (`kind create cluster` if you deleted yours). Save the files in a new folder and open your terminal there:

```bash
curl -O https://raw.githubusercontent.com/chaitanyakatari/ckthedevopsguy-labs/main/kubernetes-config/configmap.yaml
curl -O https://raw.githubusercontent.com/chaitanyakatari/ckthedevopsguy-labs/main/kubernetes-config/web.yaml
curl -O https://raw.githubusercontent.com/chaitanyakatari/ckthedevopsguy-labs/main/kubernetes-config/web-with-secret.yaml
```

If `web` is still running from the last video, delete it first: `kubectl delete deployment web` and `kubectl delete service web`. My prompt shows the cluster name (`kind-ck-kb:default`); yours won't.

## A Secret, decoded with one command

The video opens with the Secret you'll make later on:

```
$ kubectl get secret db -o yaml
apiVersion: v1
data:
  password: ZGVtby1wYXNzd29yZA==
kind: Secret
metadata:
  creationTimestamp: "2026-12-19T00:53:59Z"
  name: db
  namespace: default
  resourceVersion: "470"
  uid: 56944982-8e0c-4a06-9181-6841433ba4d6
type: Opaque
$ echo ZGVtby1wYXNzd29yZA== | base64 -d; echo
demo-password
```

One command, no key: anyone who can read the Secret can read the password.

## ConfigMap vs Secret

| | |
|---|---|
| ConfigMap | settings: a color, a URL, a log level |
| Secret | passwords and keys. Shown as base64, which is an encoding, not encryption |
| into a pod | as environment variables, or as files |
| env vars | read once, when the container starts |

## A ConfigMap, into your pods

```
$ cat configmap.yaml
apiVersion: v1
kind: ConfigMap
metadata:
  name: web-config
data:
  COLOR: blue
$ kubectl apply -f configmap.yaml
configmap/web-config created
$ cat web.yaml
apiVersion: apps/v1
kind: Deployment
metadata:
  name: web
spec:
  replicas: 2
  selector:
    matchLabels:
      app: web
  template:
    metadata:
      labels:
        app: web
    spec:
      containers:
      - name: nginx
        image: nginx:alpine
        ports:
        - containerPort: 80
        envFrom:
        - configMapRef:
            name: web-config
$ kubectl apply -f web.yaml
deployment.apps/web created
$ kubectl rollout status deployment/web
deployment "web" successfully rolled out
$ kubectl exec deploy/web -- printenv COLOR
blue
```

`envFrom` lines up with `ports`. `printenv` prints one environment variable: the setting came from the ConfigMap, not from the image.

## Mistake: the pods never see your change

Change `blue` to `green` in `configmap.yaml`, save, and apply:

```
$ kubectl apply -f configmap.yaml
configmap/web-config configured
$ kubectl exec deploy/web -- printenv COLOR
blue
$ kubectl rollout restart deployment/web
deployment.apps/web restarted
$ kubectl rollout status deployment/web
deployment "web" successfully rolled out
$ kubectl exec deploy/web -- printenv COLOR
green
```

Still blue, with no error and no warning: the container read its environment once, when it started. `rollout restart` replaces the pods one at a time, so the app stays up. Mounted as files, ConfigMaps and Secrets do update by themselves after a minute or so, but your app still has to read the file again.

## Mistake: a pod that needs a Secret that doesn't exist

Add these six lines to the end of `web.yaml` (`env` lines up with `envFrom`), or copy `web-with-secret.yaml` over `web.yaml`:

```
$ tail -6 web.yaml
        env:
        - name: DB_PASSWORD
          valueFrom:
            secretKeyRef:
              name: db
              key: password
$ kubectl apply -f web.yaml
deployment.apps/web configured
$ kubectl get pods
NAME                   READY   STATUS                       RESTARTS   AGE
web-6449d8dbc8-nzzd5   1/1     Running                      0          63s
web-6449d8dbc8-x8nt8   1/1     Running                      0          63s
web-7dd567785f-6jlzj   0/1     CreateContainerConfigError   0          7s
$ kubectl get events | grep 'not found'
3s          Warning   Failed                       pod/web-7dd567785f-6jlzj    Error: secret "db" not found
$ kubectl create secret generic db --from-literal=password=demo-password
secret/db created
$ kubectl rollout status deployment/web
deployment "web" successfully rolled out
$ kubectl exec deploy/web -- printenv DB_PASSWORD
demo-password
```

The two old pods keep running until the new ones work. Nothing was restarted: Kubernetes kept retrying, and a few seconds after the Secret existed, the new pods started. Make the Secret first, then the pods that use it. Don't type a real password like this on a shared computer: it stays in your shell history.

## Why a Secret isn't secret

```
$ kubectl describe secret db
Name:         db
Namespace:    default
Labels:       <none>
Annotations:  <none>

Type:  Opaque

Data
====
password:  13 bytes
$ kubectl get secret db -o yaml
apiVersion: v1
data:
  password: ZGVtby1wYXNzd29yZA==
kind: Secret
metadata:
  creationTimestamp: "2026-12-19T01:09:32Z"
  name: db
  namespace: default
  resourceVersion: "2151"
  uid: aa94c319-a26f-4231-a1ee-ec08efbc5a44
type: Opaque
```

`describe` hides the value; `get -o yaml` shows it as base64, which decodes with one command. What protects a Secret:

| | |
|---|---|
| RBAC | who can read Secrets: Kubernetes' permissions |
| encryption at rest | off on kind until an admin turns it on; most clouds do it |
| not in Git | make Secrets with a command, not a committed file |

## Clean up

```bash
kubectl delete deployment web
kubectl delete configmap web-config
kubectl delete secret db
```

## Rules

| | |
|---|---|
| settings | a ConfigMap; passwords and keys: a Secret |
| changed it? | `kubectl rollout restart`, for env vars |
| order | make the ConfigMap or Secret first, then the pods |
| Secret YAML | never in Git: base64 is not encryption |

## Mac, Windows and Linux

The kubectl commands and YAML files are the same everywhere. In PowerShell:

| | |
|---|---|
| `tail -6 web.yaml` | `cat web.yaml -Tail 6` |
| `\| grep 'not found'` | `\| findstr /c:"not found"` |
| `base64 -d` | PowerShell has no base64 command. Windows PowerShell (from Microsoft's docs, not shown in the video): `[Text.Encoding]::UTF8.GetString([Convert]::FromBase64String("ZGVtby1wYXNzd29yZA=="))` |

## Cheat sheet

| Command | What it does |
|---|---|
| `kubectl apply -f configmap.yaml` | make or change a ConfigMap |
| `envFrom: - configMapRef:` | every key becomes an env var |
| `kubectl exec deploy/web -- printenv COLOR` | what the pod sees |
| `kubectl rollout restart deployment/web` | pods read the change |
| `kubectl create secret generic db --from-literal=...` | make a Secret |
| `secretKeyRef: name, key` | one Secret key as an env var |
| `kubectl get events \| grep 'not found'` | why CreateContainerConfigError |

If a pod still says CreateContainerConfigError: [CreateContainerConfigError, 7 causes fixed live](https://youtu.be/bpZgjtk2178).

Next: [the full course](../kubernetes-full-course/), all six lessons in one video (50:51).
