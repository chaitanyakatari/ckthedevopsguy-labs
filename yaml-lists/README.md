# YAML lists vs maps: the practice files

For the video [YAML lists vs maps: the dash that changes everything (Kubernetes and Docker Compose)](https://youtu.be/8CuvwOYRj5M) (JSON and YAML, zero to hero, video 2).

The video shows a list (dash, space, item) next to a map (`key: value`), a list of maps (Kubernetes containers), and the dash mistakes that break Kubernetes and Docker Compose files. It checks them with yamllint, `docker compose config` and `kubectl apply --dry-run`. Builds on [video 1](../yaml-basics/): key: value, indentation, yamllint.

## Get the practice files

Still have `yaml-practice` from video 1? Remove it first, from the folder you made it in (your home folder): `cd ~` then `rm -r yaml-practice`.

Copy this whole block, paste it into your terminal (Mac: Cmd+V; WSL: Ctrl+V, then **Paste anyway**; Linux: Ctrl+Shift+V) and press Enter. It makes a folder called `yaml-practice` in your home folder and moves you into it.

```bash
cd ~
mkdir -p yaml-practice && cd yaml-practice
printf -- '---\nshopping:\n  - milk\n  - eggs\n  - bread\n' > shopping.yaml
printf -- '---\nshopping: [milk, eggs, bread]\ndatabase: {host: db, port: 5432}\n' > inline.yaml
printf -- '---\nshopping:\n  - milk\n  - eggs\n  color: red\n' > mix.yaml
printf -- '---\nservices:\n  web:\n    image: nginx:alpine\n    ports:\n      - "8090:80"\n    environment:\n      - APP_NAME=notes\n      - LOG_LEVEL=debug\n' > compose.yaml
printf -- '---\nservices:\n  web:\n    image: nginx:alpine\n    ports:\n      -"8090:80"\n' > nospace.yaml
printf -- '---\napiVersion: v1\nkind: Pod\nmetadata:\n  name: notes\nspec:\n  containers:\n    - name: web\n      image: nginx:alpine\n    - name: helper\n      image: busybox\n' > pod.yaml
printf -- '---\napiVersion: v1\nkind: Pod\nmetadata:\n  name: notes\nspec:\n  containers:\n    name: web\n    image: nginx:alpine\n' > nodash.yaml
printf -- '---\napiVersion: v1\nkind: Pod\nmetadata:\n  name: notes\nspec:\n  containers:\n    - name: web\n    - image: nginx:alpine\n' > extradash.yaml
```

`ls` should show eight files, from compose.yaml to shopping.yaml. The same files are in this folder:

- [`shopping.yaml`](shopping.yaml): a list. Dash, space, one item.
- [`nospace.yaml`](nospace.yaml): **broken on purpose**. `-"8090:80"`, no space after the dash.
- [`mix.yaml`](mix.yaml): **broken on purpose**. `color: red` lined up with the dashes of a list.
- [`pod.yaml`](pod.yaml): a list of maps: a pod with two containers.
- [`nodash.yaml`](nodash.yaml): **broken on purpose**. `containers:` with no dash: a map, not a list.
- [`extradash.yaml`](extradash.yaml): **broken on purpose**. A second dash, in front of `image`.
- [`compose.yaml`](compose.yaml): Compose `environment` written as a list.
- [`inline.yaml`](inline.yaml): a list and a map on one line.

## What you need

- yamllint, from video 1 (`yamllint --version`).
- Docker Desktop, for the Compose part. Windows: WSL, with Docker's WSL integration switched on, as in video 1.
- For the Kubernetes parts, a small cluster: Docker Desktop's **Kubernetes** view, **Create cluster** (it takes a few minutes). `kubectl` comes with Docker Desktop on Mac and Windows. On Linux, Docker Engine has no built-in Kubernetes: install kubectl and a small cluster from the Kubernetes website, or just watch those parts. If kubectl says connection refused, the cluster is off or still starting: wait and try again. No cluster? Just watch: the YAML is the same.

## The commands, in the order of the video

```bash
ls
kubectl config current-context    # docker-desktop. Says something else? Ask whoever set it up before you go on.
cat shopping.yaml
```

### Mistake: a dash with no space

```bash
cat -n nospace.yaml
yamllint nospace.yaml             # prints nothing: valid YAML, but ports is one string, not a list
docker compose -f nospace.yaml config
```

```
validating .../nospace.yaml: services.web.ports must be a array
```

(The `...` is the full path to your folder.) Compose calls a list an array. Fix: a space after the dash, `- "8090:80"`.

### Mistake: a key inside a list

```bash
cat -n mix.yaml
yamllint mix.yaml
```

```
mix.yaml
  5:3       error    syntax error: expected <block end>, but found '?' (syntax)
```

YAML is in the middle of a list, and suddenly there's a key. Fix: move `color: red` to the left edge, so it's a setting next to `shopping`, not inside the list.

### A list of maps, and the dry runs

```bash
cat -n pod.yaml
kubectl apply --dry-run=server -f pod.yaml     # pod/notes created (server dry run)
kubectl apply --dry-run=client -f nodash.yaml  # pod/notes created (dry run)
```

Only the first line of each item gets a dash: `- name: web`, then `image` lines up with `name`, so it belongs to the same container. One dash, one container.

`--dry-run=server` asks the cluster to check the file, and creates nothing. `--dry-run=client` never sends the file to the cluster, so it says yes even to the broken `nodash.yaml`. To really check a file, use server.

### Mistake: the missing dash

```bash
cat -n nodash.yaml
kubectl apply --dry-run=server -f nodash.yaml
```

```
Error from server (BadRequest): error when creating "nodash.yaml": Pod in version "v1" cannot be handled as a Pod: json: cannot unmarshal object into Go struct field PodSpec.spec.containers of type []v1.Container
```

Without the dash, `containers` holds one map, not a list. Object means map, unmarshal means read in, and `[]v1.Container` (square brackets) means a list of containers. That's your clue: add a dash. With the dashes, it's exactly `pod.yaml`.

### Mistake: one dash too many

```bash
cat -n extradash.yaml
kubectl apply --dry-run=server -f extradash.yaml
```

```
The Pod "notes" is invalid:
* spec.containers[0].image: Required value
* spec.containers[1].name: Required value
```

Two dashes make two containers: the first has a name but no image, the second an image but no name. Counting starts at 0. Fix: remove the second dash, so `image` belongs to the same container as `name`.

yamllint says all three pod files are fine, because it only checks YAML. Only Kubernetes knows what a pod needs:

```bash
yamllint pod.yaml nodash.yaml extradash.yaml   # prints nothing
kubectl apply --dry-run=server -f pod.yaml     # pod/notes created (server dry run)
```

So: yamllint first, then the tool's own check.

### Compose environment: list or map

```bash
cat -n compose.yaml
docker compose config             # without -f, Compose reads compose.yaml in this folder
```

In the output, `environment` comes back as a map:

```
    environment:
      APP_NAME: notes
      LOG_LEVEL: debug
```

Both forms are fine in Compose: a list `- APP_NAME=notes`, or a map `APP_NAME: notes`. But not a dash and a colon together (`- APP_NAME: notes`, a list of maps): Compose refuses it with `services.web.environment.[0]: unexpected type map[string]interface {}` (checked off camera).

### Lists and maps on one line

```bash
cat inline.yaml
```

`[milk, eggs, bread]` is a list on one line, `{host: db, port: 5432}` a map on one line. Same meaning as the long form, and almost exactly JSON.

## Clean up

```bash
cd ~
rm -r yaml-practice
ls yaml-practice                  # ... No such file or directory
```

The dry runs created nothing in Kubernetes, and `docker compose config` only read files, so nothing is running. To free memory, you can stop the cluster in Docker Desktop's Kubernetes view.

Recorded on a Mac with yamllint 1.38.0, Docker Compose v5.7.1 and kubectl against Docker Desktop's Kubernetes. Previous: [YAML for beginners](../yaml-basics/). Next: [YAML strings and quotes](../yaml-strings/).
