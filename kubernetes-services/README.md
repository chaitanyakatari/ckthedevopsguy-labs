# Kubernetes, zero to hero: video 4

For the video [ClusterIP vs NodePort vs LoadBalancer in Kubernetes: shown live, and EXTERNAL-IP pending explained](https://youtu.be/IxbfeeDznAc) (10:23), video 4 of **Kubernetes, zero to hero** ([playlist](https://www.youtube.com/playlist?list=PLKmsqjTqfT5Q)). Previous video: [Pod vs Deployment vs ReplicaSet](../kubernetes-pods/).

No files to download: this lesson is commands only. Below is every command from the video with the output it printed. Cluster IPs, pod IPs, pod names, ages and the LoadBalancer's node port are random, so yours will be different.

Recorded on a Mac with kind v0.33.0, kubectl v1.36.1 and a Kubernetes v1.37.0 node.

## Before you start

Make a cluster as in [video 2](../kubernetes-kind/) and check it's ready:

```bash
kind create cluster
kubectl get nodes
```

My prompt shows the cluster name (`kind-ck-kb:default`); yours won't, and that's fine. If you still have `web` from the last video, delete it first: `kubectl delete deployment web`.

| Type | What it adds |
|---|---|
| ClusterIP | an address inside the cluster only. The default |
| NodePort | ClusterIP, plus a port from 30000 to 32767 on every node |
| LoadBalancer | NodePort, plus a load balancer from your cloud |
| All three | send traffic to the pods their selector matches |

## Where this ends up: three Services, one pending forever

```
$ kubectl get services
NAME         TYPE           CLUSTER-IP      EXTERNAL-IP   PORT(S)        AGE
kubernetes   ClusterIP      10.96.0.1       <none>        443/TCP        91s
web          ClusterIP      10.96.100.115   <none>        80/TCP         71s
web-lb       LoadBalancer   10.96.67.181    <pending>     80:30765/TCP   71s
web-np       NodePort       10.96.69.172    <none>        80:30080/TCP   71s
```

`kubernetes` comes with every cluster: it's how pods talk to Kubernetes itself. Leave it alone.

## ClusterIP: inside the cluster only

```
$ kubectl create deployment web --image=nginx:alpine --replicas=2
deployment.apps/web created
$ kubectl rollout status deployment/web
deployment "web" successfully rolled out
$ kubectl expose deployment web --port=80
service/web exposed
$ kubectl get service web
NAME   TYPE        CLUSTER-IP     EXTERNAL-IP   PORT(S)   AGE
web    ClusterIP   10.96.184.17   <none>        80/TCP    10s
$ kubectl describe service web
Name:                     web
Namespace:                default
Labels:                   app=web
Annotations:              <none>
Selector:                 app=web
Type:                     ClusterIP
IP Family Policy:         SingleStack
IP Families:              IPv4
IP:                       10.96.184.17
IPs:                      10.96.184.17
Port:                     <unset>  80/TCP
TargetPort:               80/TCP
Endpoints:                10.244.0.8:80,10.244.0.7:80
Session Affinity:         None
Internal Traffic Policy:  Cluster
Events:                   <none>
$ kubectl exec deploy/web -- wget -qO- web | grep title
<title>Welcome to nginx!</title>
```

No type given, so `expose` made a ClusterIP. `Selector: app=web` was copied from the deployment, and `Endpoints` lists the two pods it sends traffic to. Inside the cluster, the Service's name (`web`) works as an address. From your laptop, the cluster IP goes nowhere: use `kubectl port-forward` (video 1) to test.

## Mistake: a selector that matches no pods

```
$ kubectl create service clusterip website --tcp=80:80
service/website created
$ kubectl describe service website
Name:                     website
Namespace:                default
Labels:                   app=website
Annotations:              <none>
Selector:                 app=website
Type:                     ClusterIP
IP Family Policy:         SingleStack
IP Families:              IPv4
IP:                       10.96.164.77
IPs:                      10.96.164.77
Port:                     80-80  80/TCP
TargetPort:               80/TCP
Endpoints:
Session Affinity:         None
Internal Traffic Policy:  Cluster
Events:                   <none>
```

`Endpoints` is empty. `kubectl create service` uses the Service's name as the selector (`app=website`), and no pod has that label. No error, no warning. Compare with the pods' labels and fix it:

```
$ kubectl get pods --show-labels
NAME                   READY   STATUS    RESTARTS   AGE   LABELS
web-6bd469df5c-qnpmn   1/1     Running   0          48s   app=web,pod-template-hash=6bd469df5c
web-6bd469df5c-x7mnk   1/1     Running   0          48s   app=web,pod-template-hash=6bd469df5c
$ kubectl set selector service website app=web
service/website selector updated
$ kubectl describe service website
...
Selector:                 app=web
...
Endpoints:                10.244.0.10:80,10.244.0.9:80
...
```

(The second `describe` prints the same lines as the first; only `Selector` and `Endpoints` changed.)

## NodePort: a port on every node

```
$ kubectl delete service web website
service "web" deleted from default namespace
service "website" deleted from default namespace
$ kubectl create service nodeport web --tcp=80:80 --node-port=30080
service/web created
$ kubectl get service web
NAME   TYPE       CLUSTER-IP     EXTERNAL-IP   PORT(S)        AGE
web    NodePort   10.96.45.194   <none>        80:30080/TCP   12s
$ curl localhost:30080
curl: (7) Failed to connect to localhost port 30080 after 0 ms: Couldn't connect to server
$ docker exec ck-kb-control-plane curl -sS localhost:30080 | grep title
<title>Welcome to nginx!</title>
```

Deleting a Service never touches its pods. Leave out `--node-port` and Kubernetes picks a free one from 30000 up. `80:30080` means port 80 inside the cluster, 30080 on every node. With kind, the node is a Docker container, so the port isn't open on your laptop; run curl inside the node instead. My node is `ck-kb-control-plane`; yours is `kind-control-plane`. If it prints nothing, wait a few seconds and run it again.

## LoadBalancer: why EXTERNAL-IP stays pending

```
$ kubectl expose deployment web --type=LoadBalancer --port=80 --name=web-lb
service/web-lb exposed
$ kubectl get service web-lb
NAME     TYPE           CLUSTER-IP      EXTERNAL-IP   PORT(S)        AGE
web-lb   LoadBalancer   10.96.230.110   <pending>     80:30925/TCP   8s
$ kubectl describe service web-lb
Name:                     web-lb
Namespace:                default
Labels:                   app=web
Annotations:              <none>
Selector:                 app=web
Type:                     LoadBalancer
IP Family Policy:         SingleStack
IP Families:              IPv4
IP:                       10.96.230.110
IPs:                      10.96.230.110
Port:                     <unset>  80/TCP
TargetPort:               80/TCP
NodePort:                 <unset>  30925/TCP
Endpoints:                10.244.0.14:80,10.244.0.13:80
Session Affinity:         None
External Traffic Policy:  Cluster
Internal Traffic Policy:  Cluster
Events:                   <none>
$ kubectl get service web-lb
NAME     TYPE           CLUSTER-IP      EXTERNAL-IP   PORT(S)        AGE
web-lb   LoadBalancer   10.96.230.110   <pending>     80:30925/TCP   38s
```

A LoadBalancer is a NodePort plus one thing: a load balancer outside the cluster. Kubernetes doesn't make it; it asks your cloud. On AWS, Google Cloud or Azure the address usually shows up within a few minutes. kind has no cloud, so `<pending>` stays forever. Nothing is broken.

To fill it in on kind, run [cloud-provider-kind](https://github.com/kubernetes-sigs/cloud-provider-kind) next to your cluster. Or, to test on your laptop, use `kubectl port-forward`: it works with any Service type.

## Which one should you use?

| Type | Use it for |
|---|---|
| ClusterIP | apps that talk to each other inside the cluster: most services |
| NodePort | quick tests, or your own load balancer in front |
| LoadBalancer | one app open to the internet, on a cloud |
| Many web apps | one Ingress or Gateway, behind one load balancer |

## Mac, Windows and Linux

| | |
|---|---|
| Mac, Windows, Linux | the same kubectl commands |
| `\| grep title` | PowerShell: `\| findstr title` |
| `curl` | PowerShell: `curl.exe` |
| kind NodePort, Linux with Docker Engine | the node's address (`kubectl get nodes -o wide`) works |
| kind NodePort, Docker Desktop | `docker exec`, or `kubectl port-forward` |

## Cheat sheet

| Command | What it does |
|---|---|
| `kubectl create deployment web --image=nginx:alpine` | the app to point at |
| `kubectl expose deployment web --port=80` | a ClusterIP service |
| `kubectl get service web` | type, address, ports |
| `kubectl describe service web` | selector and endpoints |
| `kubectl get pods --show-labels` | the labels to match |
| `kubectl set selector service web app=web` | fix the selector |
| `kubectl create service nodeport web --tcp=80:80` | a NodePort service |
| `kubectl expose ... --type=LoadBalancer` | the same, as a LoadBalancer |
| `EXTERNAL-IP <pending>` | no cloud to answer |

If your Service still can't be reached: [Kubernetes Service Not Reachable, 8 causes fixed live](https://youtu.be/FU7Ysfl8gZw).

## Clean up

```bash
kubectl delete service web web-lb
kubectl delete deployment web
```

Next: [Kubernetes YAML for beginners: a Deployment and a Service line by line](../kubernetes-yaml/).
