# Kubernetes, zero to hero: video 5

For the video [Kubernetes YAML for beginners: a Deployment and a Service line by line, kubectl apply vs create](https://youtu.be/HGdqWsgxYd8) (9:59), video 5 of **Kubernetes, zero to hero** ([playlist](https://www.youtube.com/playlist?list=PLKmsqjTqfT5Q)). Previous video: [ClusterIP vs NodePort vs LoadBalancer](../kubernetes-services/).

| File | What |
|---|---|
| [`web.yaml`](web.yaml) | a Deployment: 2 copies of `nginx:alpine`, labelled `app: web`, port 80 |
| [`service.yaml`](service.yaml) | a ClusterIP Service: sends port 80 to the pods labelled `app: web` |

Below is every command from the video with the output it printed. Ages and pod IPs will differ on yours. Recorded on a Mac with kind v0.33.0, kubectl v1.36.1 and a Kubernetes v1.37.0 node.

## Before you start

Make a cluster as in [video 2](../kubernetes-kind/) (`kind create cluster`), then get the two files into one folder and open a terminal there:

```bash
curl -O https://raw.githubusercontent.com/chaitanyakatari/ckthedevopsguy-labs/main/kubernetes-yaml/web.yaml
curl -O https://raw.githubusercontent.com/chaitanyakatari/ckthedevopsguy-labs/main/kubernetes-yaml/service.yaml
```

If `web` is still there from earlier videos, delete it first: `kubectl delete deployment web` and `kubectl delete service web`. My prompt shows the cluster name (`kind-ck-kb:default`); yours won't.

## Every Kubernetes YAML file has four parts

| Part | What |
|---|---|
| `apiVersion` | which version of the Kubernetes API it is written for (`apps/v1` for a Deployment, `v1` for a Service) |
| `kind` | what it is: Deployment, Service, ... |
| `metadata` | its name (and labels) |
| `spec` | what you want: the desired state. Kubernetes keeps working until the cluster matches it |

## A Deployment, line by line

```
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
$ kubectl apply -f web.yaml
deployment.apps/web created
$ kubectl rollout status deployment/web
deployment "web" successfully rolled out
```

`replicas`: how many pods. `selector.matchLabels`: which pods this Deployment owns. `template`: the pod to make, and its `labels` must match the selector. `containers`: a list (the `-`), with the `image` and the `containerPort` it listens on.

## A Service, line by line

```
$ cat service.yaml
apiVersion: v1
kind: Service
metadata:
  name: web
spec:
  selector:
    app: web
  ports:
  - port: 80
    targetPort: 80
$ kubectl apply -f service.yaml
service/web created
$ kubectl describe service web | grep Endpoints
Endpoints:                10.244.0.9:80,10.244.0.10:80
```

`selector`: the pods to send traffic to (the same `app: web` label). `port`: the Service's port. `targetPort`: the pod's port. Two endpoints: the selector matches both pods.

## Mistake: editing the file, forgetting kubectl apply

Change `replicas: 2` to `replicas: 3` in `web.yaml` and save, but don't apply:

```
$ grep replicas web.yaml
  replicas: 3
$ kubectl get deployment web
NAME   READY   UP-TO-DATE   AVAILABLE   AGE
web    2/2     2            2           57s
$ kubectl apply -f web.yaml
deployment.apps/web configured
$ kubectl rollout status deployment/web
deployment "web" successfully rolled out
$ kubectl get deployment web
NAME   READY   UP-TO-DATE   AVAILABLE   AGE
web    3/3     3            3           95s
```

The cluster never reads your files. Edit, save, `kubectl apply -f`. Every time.

## Mistake: two spaces in the wrong place

Take the two spaces off the `app: web` line under `matchLabels`, save, and apply:

```
$ kubectl apply -f web.yaml
The request is invalid: patch: Invalid value: "map[metadata:map[annotations:map[kubectl.kubernetes.io/last-applied-configuration:{\"apiVersion\":\"apps/v1\",\"kind\":\"Deployment\",\"metadata\":{\"annotations\":{},\"name\":\"web\",\"namespace\":\"default\"},\"spec\":{\"replicas\":3,\"selector\":{\"app\":\"web\",\"matchLabels\":null},\"template\":{\"metadata\":{\"labels\":{\"app\":\"web\"}},\"spec\":{\"containers\":[{\"image\":\"nginx:alpine\",\"name\":\"nginx\",\"ports\":[{\"containerPort\":80}]}]}}}}\n]] spec:map[selector:map[app:web matchLabels:<nil>]]]": strict decoding error: unknown field "spec.selector.app"
$ head -9 web.yaml
apiVersion: apps/v1
kind: Deployment
metadata:
  name: web
spec:
  replicas: 3
  selector:
    matchLabels:
    app: web
```

Read the end of the error: `unknown field "spec.selector.app"` is a path. Follow it down the file: `spec`, then `selector`, then `app`. `app: web` is lined up with `matchLabels`, so it belongs to `selector`. Put the two spaces back, and save. Use spaces, never tabs.

## kubectl apply vs kubectl create

```
$ kubectl apply -f web.yaml
deployment.apps/web unchanged
$ kubectl create -f web.yaml
Error from server (AlreadyExists): error when creating "web.yaml": deployments.apps "web" already exists
```

`create` only makes new things. `apply` makes it if it's missing, updates it if it's there, and says `unchanged` when there's nothing to do.

## Get a YAML file without typing it

```
$ kubectl create deployment api --image=nginx:alpine --dry-run=client -o yaml
apiVersion: apps/v1
kind: Deployment
metadata:
  labels:
    app: api
  name: api
spec:
  replicas: 1
  selector:
    matchLabels:
      app: api
  strategy: {}
  template:
    metadata:
      labels:
        app: api
    spec:
      containers:
      - image: nginx:alpine
        name: nginx
        resources: {}
status: {}
```

`--dry-run=client` makes nothing; `-o yaml` prints it. The empty `strategy: {}`, `resources: {}` and `status: {}` lines can go (the cluster fills in status, never you). To keep it, copy it into your editor and save it, or on a Mac or Linux add `> api.yaml` to the end of the command.

## Delete with the same files

```
$ kubectl delete -f web.yaml -f service.yaml
deployment.apps "web" deleted from default namespace
service "web" deleted from default namespace
```

## YAML rules that bite beginners

| Rule | Why |
|---|---|
| spaces | show what belongs to what. Never tabs |
| `-` dash | a list item |
| labels | the selector must match the template's labels |
| save is not apply | edit, save, `kubectl apply -f` |

## Mac, Windows and Linux

| | |
|---|---|
| Mac, Windows, Linux | the same kubectl commands and the same YAML files |
| editor | any editor works |
| VS Code YAML extension | flags tabs; with the Kubernetes schema on, it flags wrong fields too |
| `\| grep` / `head -9 web.yaml` | PowerShell: `\| findstr` / `cat web.yaml -Head 9` |
| `cat web.yaml` | PowerShell: `cat` works too (Get-Content) |

## Cheat sheet

| Command | What it does |
|---|---|
| `apiVersion` / `kind` / `metadata` / `spec` | the four parts |
| `kubectl apply -f web.yaml` | make it, or update it |
| `kubectl create -f web.yaml` | make it only: fails if it exists |
| `kubectl get deployment web` | check the cluster, not the file |
| `... --dry-run=client -o yaml` | a YAML file, without typing it |
| `kubectl delete -f web.yaml` | delete what the file made |
| `unknown field "spec.selector.app"` | follow the path: indentation |

If you mistype the image name, the pod gets stuck: [ImagePullBackOff, fixed live](https://youtu.be/Q9iivK18sqQ).

Next: [Kubernetes ConfigMaps and Secrets for beginners](../kubernetes-config/).
