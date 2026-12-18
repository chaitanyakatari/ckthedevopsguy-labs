# Kubernetes, zero to hero: video 3

For the video [Pod vs Deployment vs ReplicaSet in Kubernetes: who owns your pods, shown on a real cluster](https://youtu.be/B6ekVSLUNlQ) (8:46), video 3 of **Kubernetes, zero to hero** ([playlist](https://www.youtube.com/playlist?list=PLKmsqjTqfT5Q)). Previous video: [Install Kubernetes on your laptop with kind](../kubernetes-kind/).

No files to download: this lesson is commands only. Below is every command from the video with the output it printed. Pod names end in five random characters, and ages are different on every machine. The replica set's code (`6bd469df5c` here) may differ on yours too.

Recorded on a Mac with kind v0.33.0, kubectl v1.36.1 and a Kubernetes v1.37.0 node.

## Before you start

Make a cluster as in the last video and check it's ready:

```bash
kind create cluster
kubectl get nodes
```

My prompt shows the cluster name (`kind-ck-kb:default`); yours won't, and that's fine.

| Layer | What it does |
|---|---|
| Pod | your container, running. Deleted, nothing makes a new one |
| ReplicaSet | keeps N copies of one pod alive |
| Deployment | owns the replica sets: updates and rollbacks |
| You | make the deployment. It makes the rest |

## Two pods deleted, one comes back

The start of the video, with one plain pod (`solo`) and a deployment (`web`) already running:

```
$ kubectl get pods
NAME                   READY   STATUS    RESTARTS   AGE
solo                   1/1     Running   0          31s
web-6bd469df5c-4s7zm   1/1     Running   0          31s
$ kubectl delete pod --all
pod "solo" deleted from default namespace
pod "web-6bd469df5c-4s7zm" deleted from default namespace
$ kubectl get pods
NAME                   READY   STATUS    RESTARTS   AGE
web-6bd469df5c-bzhdw   1/1     Running   0          8s
```

`web` came back with a new name; `solo` is gone for good. The rest of the lesson explains why.

## A plain pod: kubectl run

```
$ kubectl run solo --image=nginx:alpine
pod/solo created
$ kubectl get pods
NAME   READY   STATUS    RESTARTS   AGE
solo   1/1     Running   0          10s
$ kubectl delete pod solo
pod "solo" deleted from default namespace
$ kubectl get pods
No resources found in default namespace.
```

If it says `ContainerCreating`, wait a few seconds and run `kubectl get pods` again. Nobody watches a plain pod, so nobody makes a new one.

## A Deployment makes a ReplicaSet, which makes Pods

```
$ kubectl create deployment web --image=nginx:alpine --replicas=2
deployment.apps/web created
$ kubectl get deployment,replicaset,pods
NAME                  READY   UP-TO-DATE   AVAILABLE   AGE
deployment.apps/web   2/2     2            2           10s

NAME                             DESIRED   CURRENT   READY   AGE
replicaset.apps/web-6bd469df5c   2         2         2       10s

NAME                       READY   STATUS    RESTARTS   AGE
pod/web-6bd469df5c-drtwj   1/1     Running   0          10s
pod/web-6bd469df5c-l79tc   1/1     Running   0          10s
```

Zero of two ready? Wait a few seconds. The replica set is the deployment's name plus a code; each pod is the replica set's name plus five random characters. So a pod's name tells you its replica set and its deployment.

## How a ReplicaSet finds its pods: labels

```
$ kubectl get pods --show-labels
NAME                   READY   STATUS    RESTARTS   AGE   LABELS
web-6bd469df5c-tzmxq   1/1     Running   0          16s   app=web,pod-template-hash=6bd469df5c
web-6bd469df5c-vsjql   1/1     Running   0          16s   app=web,pod-template-hash=6bd469df5c
$ kubectl describe replicaset -l app=web | head -9
Name:         web-6bd469df5c
Namespace:    default
Selector:     app=web,pod-template-hash=6bd469df5c
Labels:       app=web
              pod-template-hash=6bd469df5c
Annotations:  deployment.kubernetes.io/desired-replicas: 2
              deployment.kubernetes.io/max-replicas: 3
              deployment.kubernetes.io/revision: 1
Controlled By:  Deployment/web
```

`app=web` comes from `create deployment`. `pod-template-hash` is a fingerprint of the deployment's pod recipe (the pod template): same recipe, same code. `-l app=web` picks objects by label. `Controlled By: Deployment/web`: the deployment owns the replica set, and the replica set owns the pods.

**PowerShell:** instead of `| head -9`, use `| select -first 9`.

## Mistake: deleting the ReplicaSet

```
$ kubectl delete replicaset -l app=web
replicaset.apps "web-6bd469df5c" deleted from default namespace
$ kubectl get replicaset,pods
NAME                             DESIRED   CURRENT   READY   AGE
replicaset.apps/web-6bd469df5c   2         2         2       9s

NAME                       READY   STATUS    RESTARTS   AGE
pod/web-6bd469df5c-dzw7x   1/1     Running   0          9s
pod/web-6bd469df5c-k5wb4   1/1     Running   0          9s
```

It's back, same name (the recipe didn't change), 9 seconds old, with two new pods. The deployment made it again. To really remove the app, delete the deployment.

## Mistake: scaling the ReplicaSet

```
$ kubectl scale replicaset -l app=web --replicas=5
replicaset.apps/web-6bd469df5c scaled
$ kubectl get replicaset
NAME             DESIRED   CURRENT   READY   AGE
web-6bd469df5c   2         2         2       52s
$ kubectl scale deployment web --replicas=3
deployment.apps/web scaled
$ kubectl get replicaset
NAME             DESIRED   CURRENT   READY   AGE
web-6bd469df5c   3         3         3       80s
```

Kubectl said "scaled", but the deployment wants two and set the replica set straight back. Change the deployment, never the replica set.

## Why Deployments: updates and rollback

Before this part, set `web` back to two copies: `kubectl scale deployment web --replicas=2`.

```
$ kubectl set env deployment/web COLOR=blue
deployment.apps/web env updated
$ kubectl rollout status deployment/web
deployment "web" successfully rolled out
$ kubectl get replicaset
NAME             DESIRED   CURRENT   READY   AGE
web-5c989f7994   2         2         2       24s
web-6bd469df5c   0         0         0       46s
$ kubectl rollout history deployment/web
deployment.apps/web
REVISION  CHANGE-CAUSE
1         <none>
2         <none>

$ kubectl rollout undo deployment/web
deployment.apps/web rolled back
$ kubectl rollout status deployment/web
deployment "web" successfully rolled out
$ kubectl get replicaset
NAME             DESIRED   CURRENT   READY   AGE
web-5c989f7994   0         0         0       71s
web-6bd469df5c   2         2         2       93s
```

Usually the change is a new image; here it's an environment variable. A new recipe gets a new code (`5c989f7994`): the new replica set runs the pods and the old one is kept at zero, so you can go back. If the update is still going, `rollout status` prints a waiting line each time it checks. `CHANGE-CAUSE` empty is normal. After `rollout undo`, the old replica set has the pods again. A replica set on its own can't do this.

## Which one should you use?

| Use | When |
|---|---|
| Deployment | your apps: almost always this |
| ReplicaSet | almost never by hand: the deployment makes it |
| Pod (`kubectl run`) | a quick test, then delete it |

## Mac, Windows and Linux

Every kubectl command here is the same on all three. The one difference: `| head -9` is for Mac, Linux and WSL; in PowerShell use `| select -first 9`.

## Cheat sheet

| Command | What |
|---|---|
| `kubectl run solo --image=nginx:alpine` | one plain pod |
| `kubectl create deployment web --image=nginx:alpine` | an app that stays up |
| `kubectl get deployment,replicaset,pods` | all three layers |
| `kubectl get pods --show-labels` | the tags |
| `kubectl scale deployment web --replicas=3` | more copies (scale the deployment, never the replica set) |
| `kubectl rollout status deployment/web` | watch an update |
| `kubectl rollout undo deployment/web` | go back a version |

## Clean up

```bash
kubectl delete deployment web
```

Next: [ClusterIP vs NodePort vs LoadBalancer in Kubernetes](../kubernetes-services/).
