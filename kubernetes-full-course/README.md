# Kubernetes, zero to hero: the full course

For the video [Kubernetes full course for beginners: zero to hero (pods, Services, YAML, ConfigMaps, Secrets)](https://youtu.be/mfetco9iHkQ) (50:51), part of **Kubernetes, zero to hero** ([playlist](https://www.youtube.com/playlist?list=PLKmsqjTqfT5Q)).

The six Kubernetes lessons in one video, in order, with new cards between them. Nothing was re-recorded: every command and output is the one from the lesson, run for real on a kind cluster, mistakes included. Each lesson was made as its own video, so when a lesson says "this video" it means that lesson, and its files are in that lesson's folder below.

## The six lessons

| Lesson | Starts at | What it covers | Lab folder |
|---|---|---|---|
| 1. What is Kubernetes? | [1:36](https://youtu.be/mfetco9iHkQ?t=96) | cluster, node and pod, `kubectl get nodes`, `kubectl create deployment`, who brings deleted pods back, `kubectl scale`, a Service as one address, the "No resources found" mistake | [`kubernetes-first/`](../kubernetes-first/) |
| 2. Kubernetes on your laptop with kind | [8:17](https://youtu.be/mfetco9iHkQ?t=497) | what you need, installing kind and kubectl, `kind create cluster`, which cluster kubectl is using, "node(s) already exist", "localhost:8080 refused", deleting the cluster | [`kubernetes-kind/`](../kubernetes-kind/) |
| 3. Pod vs Deployment vs ReplicaSet | [15:16](https://youtu.be/mfetco9iHkQ?t=916) | a plain pod from `kubectl run`, the three layers, labels, the mistakes of deleting or scaling the ReplicaSet, updates and rollback | [`kubernetes-pods/`](../kubernetes-pods/) |
| 4. ClusterIP vs NodePort vs LoadBalancer | [23:02](https://youtu.be/mfetco9iHkQ?t=1382) | the three Service types, a selector that matches no pods, a port on every node, EXTERNAL-IP pending on a laptop | [`kubernetes-services/`](../kubernetes-services/) |
| 5. Kubernetes YAML, line by line | [32:34](https://youtu.be/mfetco9iHkQ?t=1954) | the four parts of every file, a Deployment and a Service line by line, forgetting `kubectl apply`, two spaces wrong, apply vs create, YAML without typing it | [`kubernetes-yaml/`](../kubernetes-yaml/) |
| 6. ConfigMaps and Secrets | [41:57](https://youtu.be/mfetco9iHkQ?t=2517) | ConfigMap vs Secret, a ConfigMap in your pods, pods that miss your change, a Secret that doesn't exist, why a Secret isn't secret and what protects it | [`kubernetes-config/`](../kubernetes-config/) |

The course ends at [50:07](https://youtu.be/mfetco9iHkQ?t=3007) with a recap, then clean-up. Every lesson has its own chapters on YouTube, so you can jump straight to a mistake.

## Before lessons 3 and 4

Lesson 2 ends with `kind delete cluster`. If you deleted yours, run `kind create cluster` again before lesson 3.

## Clean up

As on the last card of the video:

```
kubectl delete deployment/web configmap/web-config secret/db
kind delete cluster
```

The second line deletes the whole cluster; only run it when you're done with it.

## When it breaks

The error videos each take one Kubernetes error and fix it live: [`crashloopbackoff/`](../crashloopbackoff/), [`imagepullbackoff/`](../imagepullbackoff/), [`servicenotreachable/`](../servicenotreachable/), [`createcontainerconfigerror/`](../createcontainerconfigerror/), [`rbacforbidden/`](../rbacforbidden/).
