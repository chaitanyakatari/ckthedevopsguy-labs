# YAML lists vs maps: practice files

For the video "YAML lists vs maps: the dash that changes everything (Kubernetes and Docker Compose)" (JSON and YAML, zero to hero, video 2).

Paste this into a terminal (Mac Terminal, Linux, or WSL on Windows), then press Enter. It makes a folder called `yaml-practice` in the folder you are in (from video 1? remove the old one first: `rm -r yaml-practice`) and moves you into it.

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

`ls` should show eight files: compose.yaml, extradash.yaml, inline.yaml, mix.yaml, nodash.yaml, nospace.yaml, pod.yaml, shopping.yaml.

| File | What it shows | What the tool says |
|---|---|---|
| shopping.yaml | a list: dash, space, item | yamllint: nothing (fine) |
| nospace.yaml | `-"8090:80"` (no space after the dash) | yamllint: nothing. `docker compose -f nospace.yaml config`: `services.web.ports must be a array` |
| mix.yaml | `color: red` inside a list | `5:3 error syntax error: expected <block end>, but found '?'` |
| pod.yaml | a list of maps: two containers | `kubectl apply --dry-run=server -f pod.yaml`: `pod/notes created (server dry run)` |
| nodash.yaml | containers without a dash | `cannot unmarshal object into Go struct field PodSpec.spec.containers of type []v1.Container` |
| extradash.yaml | a dash too many, before image | `spec.containers[0].image: Required value`, `spec.containers[1].name: Required value` |
| compose.yaml | environment as a list | `docker compose config` prints it back as a map |
| inline.yaml | `[milk, eggs, bread]` and `{host: db, port: 5432}` | the one-line forms |

The kubectl parts need a Kubernetes cluster: Docker Desktop's Kubernetes view, Create cluster. `--dry-run=server` asks the cluster to check the file and creates nothing. `--dry-run=client` never sends the file, so it says `created (dry run)` even for the broken ones.

Clean up when you are done:

```bash
cd ~
rm -r yaml-practice
```
