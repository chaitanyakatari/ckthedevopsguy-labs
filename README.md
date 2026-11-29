# CK The DevOps Guy: Labs

Manifests and sample apps from the videos on **[youtube.com/@CKTheDevOpsGuy](https://www.youtube.com/@CKTheDevOpsGuy)**.
Error videos reproduce the real causes of one error on a real service and fix each one live; the hands-on courses (Docker, more coming) prove each concept live. Everything you need to follow along is here.

| Video | Folder |
|---|---|
| [What is a Docker container really? A Linux process, proven live](https://youtu.be/r0YqNTYSJcs) | [`docker-container/`](docker-container/) |
| [Terraform Error: Cycle: 10 causes, fixed live](https://youtu.be/ZVXJ-F-A3VQ) | [`terraform-cycle/`](terraform-cycle/) |
| [Terraform Invalid for_each / count argument: 9 causes, fixed live](https://youtu.be/Bv4gVysU9J8) | [`terraform-invalidforeach/`](terraform-invalidforeach/) |
| [Terraform Error acquiring the state lock: 7 causes on an S3 backend, fixed live](https://youtu.be/gZGaUoDeQzo) | [`terraform-statelock/`](terraform-statelock/) |
| [Kubernetes Ingress 502, 503, 504: every cause, reproduced and fixed live](https://youtu.be/RBaryU1dW6o) | [`ingress/`](ingress/) |
| [Kubernetes: 2 more causes, from the comments](https://youtu.be/U8N-DLM4oKc) | [`fromcomments/`](fromcomments/) |
| [Kubernetes Pod Evicted: every cause, reproduced and fixed live](https://youtu.be/HBmxbUFjAyA) | [`evicted/`](evicted/) |
| [kubectl drain Blocked by a PodDisruptionBudget: every cause, reproduced and fixed live](https://youtu.be/s2DACOfRuUk) | [`pdbdrain/`](pdbdrain/) |
| [Kubernetes CrashLoopBackOff: 6 real causes, broken and fixed live](https://youtu.be/wVieweYn-cM) | [`crashloopbackoff/`](crashloopbackoff/) |
| [Kubernetes ImagePullBackOff: every cause, reproduced and fixed live](https://youtu.be/Q9iivK18sqQ) | [`imagepullbackoff/`](imagepullbackoff/) |
| [Kubernetes Pod Stuck in Pending: every cause, reproduced and fixed live](https://youtu.be/r_57sxRIfaE) | [`pending/`](pending/) |
| [Kubernetes CreateContainerConfigError: every cause, reproduced and fixed live](https://youtu.be/bpZgjtk2178) | [`createcontainerconfigerror/`](createcontainerconfigerror/) |
| [Kubernetes Readiness Probe Failed: every cause, reproduced and fixed live](https://youtu.be/7SBmD49nmiE) | [`readinessprobe/`](readinessprobe/) |
| [Kubernetes Service Not Reachable: every cause, reproduced and fixed live](https://youtu.be/FU7Ysfl8gZw) | [`servicenotreachable/`](servicenotreachable/) |
| [Kubernetes DNS Failures: every cause, reproduced and fixed live](https://youtu.be/cLwmaKqMT4o) | [`dns/`](dns/) |
| [Kubernetes PVC Stuck in Pending: every cause, reproduced and fixed live](https://youtu.be/X_J2yib00B0) | [`pvcpending/`](pvcpending/) |
| [Kubernetes Node NotReady: every cause, reproduced and fixed live](https://youtu.be/kBOQxasTQP4) | [`nodenotready/`](nodenotready/) |
| [Kubernetes RBAC Forbidden: every cause, reproduced and fixed live](https://youtu.be/LdSjAUdjD7M) | [`rbacforbidden/`](rbacforbidden/) |
| [Kubernetes Pod Stuck in Terminating: every cause, reproduced and fixed live](https://youtu.be/WociR47yGRU) | [`terminating/`](terminating/) |
| [Kubernetes HPA Not Scaling: every cause, reproduced and fixed live](https://youtu.be/X7rBvGi6ujc) | [`hpa/`](hpa/) |
| [Kubernetes CronJob Not Running: every cause, reproduced and fixed live](https://youtu.be/UQbU7HyRkwQ) | [`cronjob/`](cronjob/) |

Kubernetes labs need a local cluster (kind recommended; Docker Desktop or minikube also work) and `kubectl`. Docker labs need only Docker. Terraform labs list their own requirements.

Need help with Kubernetes, CI/CD or cloud costs? **[ckthedevopsguy.com](https://ckthedevopsguy.com)**
