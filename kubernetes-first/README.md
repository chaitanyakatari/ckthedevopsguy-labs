# Kubernetes, zero to hero: video 1

For the video [What is Kubernetes? Pods, Deployments and Services on a real cluster, for beginners](https://youtu.be/gQ5TEMupwCA) (8:00), the first video of **Kubernetes, zero to hero** ([playlist](https://www.youtube.com/playlist?list=PLKmsqjTqfT5Q)).

No files to download: this lesson is kubectl commands only. Below is every command from the video with the output it printed. Pod names (the random part after `web-`), ages and the Service address are different on every cluster.

Recorded on a Mac against a throwaway [kind](https://kind.sigs.k8s.io/) cluster (Kubernetes v1.37.0, one node). Setting up kind and kubectl on a Mac, Windows or Linux is [the next video](../kubernetes-kind/). The kubectl commands are the same on all three.

## The words

| Word | Meaning |
|---|---|
| cluster | a group of machines (nodes) that runs your apps |
| node | one machine in the cluster |
| pod | one running copy of your app (one or more containers) |
| Deployment | says "run this image, this many copies" |
| ReplicaSet | made by the Deployment; keeps the number of pods you asked for |
| Service | one address that stays the same while pods come and go |
| namespace | a folder for things in the cluster |
| `kubectl` | the command you type to talk to the cluster |

## Delete the pods. They come back.

```
$ kubectl get pods
NAME                   READY   STATUS    RESTARTS   AGE
web-6bd469df5c-2kwqc   1/1     Running   0          73s
web-6bd469df5c-b9t8b   1/1     Running   0          73s
$ kubectl delete pod -l app=web
pod "web-6bd469df5c-2kwqc" deleted from default namespace
pod "web-6bd469df5c-b9t8b" deleted from default namespace
$ kubectl get pods
NAME                   READY   STATUS    RESTARTS   AGE
web-6bd469df5c-trkts   1/1     Running   0          7s
web-6bd469df5c-wr6ll   1/1     Running   0          7s
```

`-l app=web` picks pods by their label (a name tag). Two new pods, new names, 7 seconds old.

## Meet the cluster

```
$ kubectl get nodes
NAME                  STATUS   ROLES           AGE   VERSION
ck-kb-control-plane   Ready    control-plane   33s   v1.37.0
$ kubectl get pods
No resources found in default namespace.
```

## Run an app

```
$ kubectl create deployment web --image=nginx:alpine
deployment.apps/web created
$ kubectl get pods
NAME                   READY   STATUS    RESTARTS   AGE
web-6bd469df5c-vjwsb   1/1     Running   0          13s
$ kubectl get pods
NAME                   READY   STATUS    RESTARTS   AGE
web-6bd469df5c-vjwsb   1/1     Running   0          30s
```

Right after `create`, the first `get pods` can show `ContainerCreating` while the image starts. Wait a few seconds and ask again.

## Who brings pods back? Deployment and ReplicaSet

```
$ kubectl get deployment,replicaset,pods
NAME                  READY   UP-TO-DATE   AVAILABLE   AGE
deployment.apps/web   1/1     1            1           13s

NAME                             DESIRED   CURRENT   READY   AGE
replicaset.apps/web-6bd469df5c   1         1         1       13s

NAME                       READY   STATUS    RESTARTS   AGE
pod/web-6bd469df5c-4p2ml   1/1     Running   0          13s
$ kubectl delete pod -l app=web
pod "web-6bd469df5c-4p2ml" deleted from default namespace
$ kubectl get pods
NAME                   READY   STATUS    RESTARTS   AGE
web-6bd469df5c-kkqjr   1/1     Running   0          7s
```

One command made three things. The ReplicaSet wants 1 pod (DESIRED), so when the pod is deleted it makes a new one.

## More copies

```
$ kubectl scale deployment web --replicas=3
deployment.apps/web scaled
$ kubectl get pods
NAME                   READY   STATUS    RESTARTS   AGE
web-6bd469df5c-5rhn8   1/1     Running   0          7s
web-6bd469df5c-hxm7k   1/1     Running   0          7s
web-6bd469df5c-nsrl8   1/1     Running   0          20s
```

## A Service: one address for all the pods

```
$ kubectl expose deployment web --port=80
service/web exposed
$ kubectl get service web
NAME   TYPE        CLUSTER-IP     EXTERNAL-IP   PORT(S)   AGE
web    ClusterIP   10.96.17.191   <none>        80/TCP    15s
$ kubectl port-forward service/web 8090:80 & sleep 1
[1] 42774
Forwarding from 127.0.0.1:8090 -> 80
Forwarding from [::1]:8090 -> 80
$ curl -s localhost:8090 | head -4
Handling connection for 8090
<!DOCTYPE html>
<html>
<head>
<title>Welcome to nginx!</title>
$ kill %1
[1]  + terminated  kubectl port-forward service/web 8090:80
$ kubectl delete deployment,service web
deployment.apps "web" deleted from default namespace
service "web" deleted from default namespace
```

- A ClusterIP Service can only be reached from inside the cluster. Inside, each request to it goes to one of the three pods.
- `port-forward` connects your port 8090 to port 80 of one pod behind the Service (kubectl picks it). `&` runs it in the background; `kill %1` stops it.
- **Windows PowerShell:** `&` and `kill %1` don't work there. Run `kubectl port-forward service/web 8090:80` in a second window, use `curl.exe` in the first, and press Ctrl+C in the second to stop it. In WSL it works as shown.
- To make pods stay gone, delete the Deployment, not the pods.

## Mistake: No resources found in default namespace

```
$ kubectl get pods
No resources found in default namespace.
$ kubectl get namespaces
NAME                 STATUS   AGE
default              Active   15m
kube-node-lease      Active   15m
kube-public          Active   15m
kube-system          Active   15m
local-path-storage   Active   15m
shop                 Active   2m10s
$ kubectl get pods -n shop
NAME                      READY   STATUS    RESTARTS   AGE
orders-65f6bf8f7b-lhhdd   1/1     Running   0          2m20s
```

Nothing is broken: without `-n`, kubectl looks in the namespace you're set to, which is `default` unless you change it. (The `shop` namespace and its `orders` app were made before the recording, to play a teammate's app.)

## Cheat sheet

| Command | What |
|---|---|
| `kubectl get nodes` | the machines in the cluster |
| `kubectl create deployment web --image=nginx:alpine` | run an app |
| `kubectl get pods` | the running copies |
| `kubectl scale deployment web --replicas=3` | more copies |
| `kubectl expose deployment web --port=80` | a Service: one address |
| `kubectl port-forward service/web 8090:80` | reach it from your laptop |
| `kubectl get pods -n shop` | look in another namespace |

When a pod won't start: [CrashLoopBackOff](../crashloopbackoff/), [ImagePullBackOff](../imagepullbackoff/), [Pending](../pending/).
