# CK The DevOps Guy: Labs

Manifests, configs and sample apps from the videos on **[youtube.com/@CKTheDevOpsGuy](https://www.youtube.com/@CKTheDevOpsGuy)**, one folder per video, grouped by collection below. Everything you need to follow along is here.

### 🐳 Docker, hands-on

Docker from the ground up, each concept shown live. **[Watch all 1 video in the playlist ▶](https://www.youtube.com/playlist?list=PLXY_LJu1BrMY)**

| Video | Folder |
|---|---|
| [What is a Docker container really? A Linux process, proven live](https://youtu.be/r0YqNTYSJcs) | [`docker-container/`](docker-container/) |

### ☸️ Kubernetes errors, fixed live

One Kubernetes error per video, its real causes reproduced on a real cluster and fixed live. **[Watch all 17 videos in the playlist ▶](https://www.youtube.com/playlist?list=PLdj84NbgQpm8)**

| Video | Folder |
|---|---|
| [Kubernetes Ingress 502 Bad Gateway, 503, 504 Gateway Timeout: Every Cause, Fixed Live](https://youtu.be/RBaryU1dW6o) | [`ingress/`](ingress/) |
| [Readiness Probe Failed: context deadline exceeded + Volume Node Affinity Conflict, Fixed Live](https://youtu.be/U8N-DLM4oKc) | [`fromcomments/`](fromcomments/) |
| [Kubernetes Pod Evicted: Every Cause, Reproduced and Fixed Live](https://youtu.be/HBmxbUFjAyA) | [`evicted/`](evicted/) |
| [kubectl drain Blocked by a PodDisruptionBudget: Every Cause, Fixed Live](https://youtu.be/s2DACOfRuUk) | [`pdbdrain/`](pdbdrain/) |
| [Kubernetes ImagePullBackOff: Every Cause, Reproduced and Fixed Live](https://youtu.be/Q9iivK18sqQ) | [`imagepullbackoff/`](imagepullbackoff/) |
| [Kubernetes Pod Stuck in Pending: Every Cause, Reproduced and Fixed Live](https://youtu.be/r_57sxRIfaE) | [`pending/`](pending/) |
| [Kubernetes CreateContainerConfigError: Every Cause, Reproduced and Fixed Live](https://youtu.be/bpZgjtk2178) | [`createcontainerconfigerror/`](createcontainerconfigerror/) |
| [Kubernetes Readiness Probe Failed (Running but 0/1 READY): Every Cause, Fixed Live](https://youtu.be/7SBmD49nmiE) | [`readinessprobe/`](readinessprobe/) |
| [Kubernetes Service Not Reachable: Every Cause, Reproduced and Fixed Live](https://youtu.be/FU7Ysfl8gZw) | [`servicenotreachable/`](servicenotreachable/) |
| [Kubernetes DNS Failures (Could not resolve host): Every Cause, Fixed Live](https://youtu.be/cLwmaKqMT4o) | [`dns/`](dns/) |
| [Kubernetes PVC Stuck in Pending: Every Cause, Reproduced and Fixed Live](https://youtu.be/X_J2yib00B0) | [`pvcpending/`](pvcpending/) |
| [Kubernetes Node NotReady: Every Cause, Reproduced and Fixed Live](https://youtu.be/kBOQxasTQP4) | [`nodenotready/`](nodenotready/) |
| [Kubernetes RBAC "forbidden": Every Cause, Reproduced and Fixed Live](https://youtu.be/LdSjAUdjD7M) | [`rbacforbidden/`](rbacforbidden/) |
| [Kubernetes Pod Stuck in Terminating: Every Cause, Reproduced and Fixed Live](https://youtu.be/WociR47yGRU) | [`terminating/`](terminating/) |
| [Kubernetes HPA Not Scaling (unknown targets): Every Cause, Fixed Live](https://youtu.be/X7rBvGi6ujc) | [`hpa/`](hpa/) |
| [Kubernetes CronJob Not Running: Every Cause, Reproduced and Fixed Live](https://youtu.be/UQbU7HyRkwQ) | [`cronjob/`](cronjob/) |
| [Kubernetes CrashLoopBackOff: 6 Real Causes, Broken and Fixed Live](https://youtu.be/wVieweYn-cM) | [`crashloopbackoff/`](crashloopbackoff/) |

### 🟪 Terraform errors, fixed live

One Terraform error per video, its real causes reproduced and fixed live. **[Watch all 3 videos in the playlist ▶](https://www.youtube.com/playlist?list=PLJyTNNTEWOL4)**

| Video | Folder |
|---|---|
| [Terraform Error: Cycle: 10 Causes, Fixed Live](https://youtu.be/ZVXJ-F-A3VQ) | [`terraform-cycle/`](terraform-cycle/) |
| [Terraform Invalid for_each argument / Invalid count argument: 9 Causes, Fixed Live](https://youtu.be/Bv4gVysU9J8) | [`terraform-invalidforeach/`](terraform-invalidforeach/) |
| [Terraform Error acquiring the state lock: 7 Causes on an S3 Backend, Fixed Live](https://youtu.be/gZGaUoDeQzo) | [`terraform-statelock/`](terraform-statelock/) |

### What you need

- **Docker labs:** Docker only.
- **Kubernetes labs:** a local cluster (kind recommended; Docker Desktop or minikube also work) and `kubectl`.
- **Terraform labs:** each folder's README lists its requirements (Terraform version, local S3 or providers).

Need help with Kubernetes, CI/CD or cloud costs? **[ckthedevopsguy.com](https://ckthedevopsguy.com)**
