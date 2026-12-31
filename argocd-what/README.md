# Argo CD for beginners: change one line in Git and watch your app update itself

🎬 Watch the video: [Argo CD for beginners: change one line in Git and watch your app update itself](https://youtu.be/3cWbQnITwNs)

Lesson 1 of **Argo CD, zero to hero**. A kind cluster on your laptop, Argo CD's full install (with the web UI),
one Application on automated sync, and one line changed in Git: the app updates by itself. Then the classic
mistake: committed, but not pushed.

Recorded with **Argo CD v3.6.7** and the `argocd` CLI v3.6.7, kind v0.33.0, **Kubernetes v1.37.0**, on a Mac.
Pod names, ages, passwords and commit hashes change from run to run.

## What you need
- Docker (Docker Desktop on Mac or Windows, Docker on Linux), running. `docker ps` should print a table.
- `kind`, `kubectl`, `argocd`, `git` and `curl`:
  - Mac: `brew install kind kubectl argocd`
  - Windows: `choco install kind` (administrator PowerShell, with Chocolatey), `winget install -e --id Kubernetes.kubectl`,
    and `argocd-windows-amd64.exe` from the [v3.6.7 release](https://github.com/argoproj/argo-cd/releases/tag/v3.6.7),
    saved as `argocd.exe` in a folder on your Path. Install Git for Windows; use `curl.exe`.
  - Linux: [kind](https://kind.sigs.k8s.io/docs/user/quick-start/#installation),
    [kubectl](https://kubernetes.io/docs/tasks/tools/install-kubectl-linux/), and argocd:
    ```
    curl -sSL -o argocd-linux-amd64 https://github.com/argoproj/argo-cd/releases/download/v3.6.7/argocd-linux-amd64
    sudo install -m 555 argocd-linux-amd64 /usr/local/bin/argocd
    rm argocd-linux-amd64
    ```
    (on an ARM machine, use `argocd-linux-arm64`)
- A public GitHub repository named `hello`, with this folder's `web/` in it (the video's "Use your own GitHub repo" card).

## What's here
```
kind.yaml               a one-node kind cluster; host port 30080 reaches the app
web/deployment.yaml     Deployment hello: 2 replicas of hashicorp/http-echo, text "Hello from Git! Version 1"
web/service.yaml        Service hello: NodePort 30080 to the pods' port 5678
```

## The commands
```
kind create cluster --name ck-ac-what --config kind.yaml
kubectl create namespace argocd
curl -sSL -o install.yaml https://raw.githubusercontent.com/argoproj/argo-cd/v3.6.7/manifests/install.yaml
kubectl apply -n argocd --server-side --force-conflicts -f install.yaml
kubectl get pods -n argocd
argocd admin initial-password -n argocd
kubectl port-forward svc/argocd-server -n argocd 8080:443      # its own terminal window; https://localhost:8080
argocd login localhost:8080                                     # y to the certificate question, user admin

argocd app create hello --repo https://github.com/YOUR-NAME/hello.git --path web --dest-server https://kubernetes.default.svc --dest-namespace hello --sync-policy automated --sync-option CreateNamespace=true
argocd app get hello
curl localhost:30080

# change Version 1 to Version 2 in web/deployment.yaml, then:
git commit -am "Version 2"
git push
# Argo CD checks Git about every 3 minutes; to check now:
argocd app get hello --refresh

kind delete cluster --name ck-ac-what
```

First commit on this computer? Tell Git who you are, once:
```
git config --global user.name "Your Name"
git config --global user.email "you@example.com"
```

Self-heal and prune: see the first Argo CD video, [`argocd-basics/`](../argocd-basics/).
