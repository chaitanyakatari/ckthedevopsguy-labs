# Python Docker SDK and Kubernetes client: list and restart containers, list pods

For the video [Python Docker SDK and Kubernetes client for beginners: list and restart containers, list pods](https://youtu.be/naOwg1vwaKg) (Python for DevOps, video 5).

A container stops, and a few lines of Python start it again. With the official Docker SDK (`docker`) and the official Kubernetes client (`kubernetes`), the video lists containers, restarts the stopped ones and lists every pod in a cluster, all from Python. It also makes two beginner mistakes on purpose: a script called `docker.py`, and no kubeconfig.

Recorded on a Mac with Python 3.15, docker 7.2.0 and kubernetes 37.0.3, against a kind cluster (Kubernetes v1.36.1). Linux uses the same commands; the Windows lines are from the Docker SDK's and Microsoft's docs (not run in the video).

Files:

- [`list_containers.py`](list_containers.py): prints every container, running or stopped, with its status.
- [`restart_stopped.py`](restart_stopped.py): finds the stopped (`exited`) containers and starts each one.
- [`list_pods.py`](list_pods.py): prints every pod in the cluster your kubeconfig points at, with its namespace and phase.

## Get set up

You need Docker running (Docker Desktop on Mac or Windows, Docker on Linux) and Python 3.10 or newer. For the pods part, any Kubernetes cluster works, for example one made with kind. No cluster? Skip that part.

Make a new folder, save the three scripts in it, then:

```bash
python3 -m venv .venv          # Windows: py -m venv .venv
source .venv/bin/activate      # Windows: .venv\Scripts\Activate.ps1
pip install -q docker kubernetes
pip list | grep -E 'docker|kubernetes'    # Windows: pip show docker kubernetes
```

```
docker             7.2.0
kubernetes         37.0.3
```

`-q` means quiet: pip prints nothing when it works. These are Python libraries; they don't install Docker or Kubernetes themselves. New to venvs? See [`../python-venv/`](../python-venv/).

## Two containers to practise on

```bash
docker run -d --name web1 nginx:alpine
docker run -d --name web2 nginx:alpine
docker ps --format '{{.Names}} {{.Status}}'
```

```
224a722515e0e58d1297c6055dec64c83fd0a9ea1bacbe2269869e2605f39b8c
19804455ae5d8e59118af826d463fcb36c1b50dbe943b0be3381bef1faceb1c7
web2 Up 16 seconds
web1 Up 43 seconds
```

Each `docker run` prints the new container's ID (yours will be different). Your first run downloads the `nginx:alpine` image first, so you'll see a few download lines before the ID.

## List containers

```python
import docker

client = docker.from_env()

for c in client.containers.list(all=True):
    print(c.name, c.status)
```

- `docker.from_env()` connects to Docker the same way the `docker` command does. Docker not running? It fails with `Error while fetching server API version`: start Docker and run it again.
- `containers.list(all=True)` returns every container, running or stopped. Without `all=True` you only get running ones, like `docker ps` without `-a`.

```bash
python3 list_containers.py
```

```
web2 running
web1 running
```

## Mistake: a script called docker.py

```bash
cp list_containers.py docker.py
python3 docker.py
```

The last line of the error:

```
AttributeError: module 'docker' has no attribute 'from_env' (consider renaming '.../docker.py' if it has the same name as a library you intended to import)
```

Python looks in your folder first, so `import docker` loaded your own `docker.py`, not the library. (Python 3.13 and newer add the "consider renaming" hint.) The fix: never name a script after a library.

```bash
rm docker.py                   # Windows: Remove-Item docker.py
python3 list_containers.py     # works again
```

## A stopped container

```bash
docker stop web2
python3 list_containers.py
```

```
web2
web2 exited
web1 running
```

`docker stop` prints the name. `exited` is Docker's word for stopped.

## Restart the stopped ones

```python
import docker

client = docker.from_env()

for c in client.containers.list(all=True, filters={"status": "exited"}):
    print("starting", c.name)
    c.start()
```

```bash
python3 restart_stopped.py
python3 list_containers.py
python3 restart_stopped.py
```

```
starting web2
web2 running
web1 running
```

- `filters={"status": "exited"}` returns only stopped containers. Keep `all=True` next to it: without it Docker only looks at running containers and never finds a stopped one.
- `c.start()` is the same as `docker start`. There are also `c.stop()` and `c.restart()`.
- The second run prints nothing: nothing is stopped.

## Kubernetes: list pods

```python
from kubernetes import client, config

config.load_kube_config()
v1 = client.CoreV1Api()

for pod in v1.list_pod_for_all_namespaces().items:
    print(pod.metadata.namespace, pod.metadata.name, pod.status.phase)
```

- `config.load_kube_config()` reads the same file `kubectl` uses: `~/.kube/config` (Windows: `%USERPROFILE%\.kube\config`), or the file in `KUBECONFIG`. It says which cluster and how to log in.
- `client.CoreV1Api()` is the part of the Kubernetes API that has pods.
- `.items` is the list inside the answer. `pod.status.phase` is the pod's status.

```bash
python3 list_pods.py
```

```
kube-system coredns-589f44dc88-kjhc2 Running
kube-system coredns-589f44dc88-vqq9t Running
kube-system etcd-ck-py-control-plane Running
kube-system kindnet-msd6d Running
kube-system kube-apiserver-ck-py-control-plane Running
kube-system kube-controller-manager-ck-py-control-plane Running
kube-system kube-proxy-vwrr9 Running
kube-system kube-scheduler-ck-py-control-plane Running
local-path-storage local-path-provisioner-855c7b7774-ng425 Running
```

These are a fresh kind cluster's own system pods. Your pod names will be different. It's the same list as `kubectl get pods -A`.

## Mistake: no kubeconfig

```bash
KUBECONFIG=nothing python3 list_pods.py
```

PowerShell:

```powershell
$env:KUBECONFIG="nothing"; python list_pods.py; Remove-Item Env:KUBECONFIG
```

The last line of the error:

```
kubernetes.config.config_exception.ConfigException: Invalid kube-config file. No configuration found.
```

`KUBECONFIG` points at a file called `nothing`, which doesn't exist, so there is no cluster to talk to. `kubectl` would fail the same way. Create a cluster first (for example with kind), or point `KUBECONFIG` at a real file.

## Clean up

```bash
docker rm -f web1 web2
```

```
web1
web2
```

`-f` removes them even while running. If you made a kind cluster just for this: `kind delete cluster` (add `--name` if you gave it one).

## On Windows and Linux

| Where | What to know |
|---|---|
| Windows | Docker Desktop running, then PowerShell |
| venv | `py -m venv .venv` · `.venv\Scripts\Activate.ps1` |
| blocked? | `Set-ExecutionPolicy -Scope CurrentUser RemoteSigned` |
| scripts | the same three files: `python list_containers.py` |
| Linux | the same commands as the Mac |
| permission denied? | Linux: `sudo usermod -aG docker $USER`, then log in again. The docker group is root-level access |
| kubeconfig | the same `~/.kube/config` · Windows: `%USERPROFILE%\.kube\config` |

## Cheat sheet

| Do | How |
|---|---|
| install | `pip install docker kubernetes` (in a venv) |
| connect | `client = docker.from_env()` |
| list | `client.containers.list(all=True)` |
| filter | `list(all=True, filters={"status": "exited"})` |
| act | `c.start()` · `c.stop()` · `c.restart()` · `c.name`, `c.status` |
| Kubernetes | `config.load_kube_config()` then `client.CoreV1Api()` |
| pods | `v1.list_pod_for_all_namespaces().items` |
| never | name your script `docker.py` or `kubernetes.py` |

Before this: [`../python-script/`](../python-script/), a Python health check script.

All five lessons in one video: [the full course](https://youtu.be/DsKXvhwyNqo), with start times in [`python-full-course/`](../python-full-course/).
