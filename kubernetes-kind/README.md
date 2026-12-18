# Kubernetes, zero to hero: video 2

For the video [Install Kubernetes on your laptop with kind: your first cluster, and localhost:8080 refused fixed](https://youtu.be/KN_nE2V2RSM) (7:26), the second video of **Kubernetes, zero to hero** ([playlist](https://www.youtube.com/playlist?list=PLKmsqjTqfT5Q)). Previous video: [What is Kubernetes?](../kubernetes-first/).

No files to download: this lesson is commands only. Below is every command from the video with the output it printed. Ports, ages and times are different on every machine. The emoji kind prints after each step are left out here.

Recorded on a Mac with Docker Desktop 4.100.1, kind v0.33.0, kubectl v1.36.1 and a Kubernetes v1.37.0 node.

## What you need

| Tool | Why |
|---|---|
| Docker, running | kind's nodes are Docker containers: no Docker, no cluster |
| kind | makes and deletes clusters on your machine |
| kubectl | talks to a cluster, any cluster |

## Check your tools

```
$ docker version
...
Server: Docker Desktop 4.100.1 (247138)
 Engine:
  Version:          29.9.3
...
$ kind version
kind v0.33.0 go1.27.1 darwin/arm64
$ kubectl version --client
Client Version: v1.36.1
Kustomize Version: v5.8.1
```

Look for the `Server` part of `docker version`. If you only see the client, Docker isn't running: start Docker Desktop, or on Linux the Docker service. `--client` asks only for kubectl's own version, so it needs no cluster. If a command says `command not found`, install it:

| Where | Install |
|---|---|
| Mac ([Homebrew](https://brew.sh)) | `brew install kind`, plus `brew install kubectl` if `kubectl version --client` says command not found |
| Windows (PowerShell) | `winget install Kubernetes.kind` and `winget install Kubernetes.kubectl` |
| Linux | [kind](https://kind.sigs.k8s.io/docs/user/quick-start/#installation) and [kubectl](https://kubernetes.io/docs/tasks/tools/install-kubectl-linux/) |
| Docker | Docker Desktop on Mac and Windows (Linux containers mode); Docker Engine is enough on Linux |

Inside WSL, use the Linux installs. Open a new terminal after installing, and check the versions again.

## kind create cluster

```
$ kind create cluster --name ck-kb-first
Creating cluster "ck-kb-first" ...
 ✓ Ensuring node image (kindest/node:v1.37.0)
 ✓ Preparing nodes
 ✓ Writing configuration
 ✓ Starting control-plane
 ✓ Installing CNI
 ✓ Installing StorageClass
Set kubectl context to "kind-ck-kb-first"
You can now use your cluster with:

kubectl cluster-info --context kind-ck-kb-first

Not sure what to do next?   Check out https://kind.sigs.k8s.io/docs/user/quick-start/
$ kubectl get nodes
NAME                        STATUS     ROLES           AGE   VERSION
ck-kb-first-control-plane   NotReady   control-plane   15s   v1.37.0
$ kubectl get nodes
NAME                        STATUS   ROLES           AGE   VERSION
ck-kb-first-control-plane   Ready    control-plane   29s   v1.37.0
```

Without `--name`, kind calls the cluster `kind`. The very first create downloads the node image, which can take a few minutes; after that it takes seconds. A new node is `NotReady` for its first seconds, until its network is up. If it stays NotReady: [NodeNotReady](../nodenotready/).

## Which cluster is kubectl talking to?

```
$ kubectl config get-contexts
CURRENT   NAME               CLUSTER            AUTHINFO           NAMESPACE
*         kind-ck-kb-first   kind-ck-kb-first   kind-ck-kb-first
$ kubectl cluster-info
Kubernetes control plane is running at https://127.0.0.1:58704
CoreDNS is running at https://127.0.0.1:58704/api/v1/namespaces/kube-system/services/kube-dns:dns/proxy

To further debug and diagnose cluster problems, use 'kubectl cluster-info dump'.
```

kubectl reaches each cluster it knows through a context; the `*` marks the current one. `127.0.0.1` is your own laptop, on a port kind picked, which Docker forwards into the node container.

## Mistake: node(s) already exist

```
$ kind create cluster --name ck-kb-first
ERROR: failed to create cluster: node(s) already exist for a cluster with the name "ck-kb-first"
$ kind get clusters
ck-kb-first
```

Two clusters can't share a name. Use the one you have, pick another name, or delete it first. The name is free again once the cluster is deleted.

## Mistake: localhost:8080 was refused

```
$ kind delete cluster --name ck-kb-first
Deleting cluster "ck-kb-first" ...
Deleted nodes: ["ck-kb-first-control-plane"]
$ kubectl get nodes
E1218 15:56:26.479716   58597 memcache.go:265] "Unhandled Error" err="couldn't get current server API group list: Get \"http://localhost:8080/api?timeout=32s\": dial tcp [::1]:8080: connect: connection refused"
... (the same E line four more times)
The connection to the server localhost:8080 was refused - did you specify the right host or port?
$ kubectl config get-contexts
CURRENT   NAME   CLUSTER   AUTHINFO   NAMESPACE
```

Skip the lines that start with `E` and read the last one. Deleting the cluster also removed its context, so kubectl has no cluster to talk to and falls back to `localhost:8080`, where nothing listens. The fix: create the cluster again, or, if you have another one, switch to it with `kubectl config use-context <name from the list>`.

```
$ kind create cluster --name ck-kb-first
Creating cluster "ck-kb-first" ...
...
Set kubectl context to "kind-ck-kb-first"
$ kubectl get nodes
NAME                        STATUS     ROLES           AGE   VERSION
ck-kb-first-control-plane   NotReady   control-plane   14s   v1.37.0
```

It answers again: no more 8080.

## Delete it when you're done

```
$ kind delete cluster --name ck-kb-first
Deleting cluster "ck-kb-first" ...
Deleted nodes: ["ck-kb-first-control-plane"]
$ kind get clusters
No kind clusters found.
```

This frees the memory and CPU the node container was using.

## Cheat sheet

| Command | What |
|---|---|
| `kind create cluster --name ck-kb-first` | make a cluster and point kubectl at it |
| `kind get clusters` | the clusters kind has made |
| `kubectl get nodes` | the machines in the cluster |
| `kubectl config get-contexts` | the clusters kubectl knows; `*` is the current one |
| `kubectl config use-context <name>` | switch cluster |
| `kubectl cluster-info` | where the cluster runs |
| `kind delete cluster --name ck-kb-first` | delete it |

Next: [Pod vs Deployment vs ReplicaSet](../kubernetes-pods/).
