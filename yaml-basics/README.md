# YAML for beginners: practice files

For the video "YAML for beginners: the indent that broke my deploy, and how to read any config file" (JSON and YAML, zero to hero, video 1).

Paste this into a terminal (Mac Terminal, Linux, or WSL on Windows), then press Enter. It makes a folder called `yaml-practice` in your home folder and moves you into it. Nothing else on your computer is touched.

```bash
cd ~
mkdir -p yaml-practice && cd yaml-practice
printf -- '---\napp: notes\nversion: 2\ndebug: false\ndatabase:\n  host: db\n  port: 5432\n' > app.yaml
printf -- '---\napp: notes\nversion:2\ndebug: false\ndatabase:\n  host: db\n  port: 5432\n' > nospace.yaml
printf -- '---\napp: notes\nversion: 2\ndebug: false\ndatabase:\n\thost: db\n  port: 5432\n' > tab.yaml
printf -- '---\napp: notes\nversion: 2\ndebug: false\ndatabase:\n  host: db\n   port: 5432\n' > indent.yaml
printf -- '---\napp: notes\nversion: 2\ndebug: false\ndatabase:\n  host: db\n  port: 5432\ndebug: true\n' > twice.yaml
printf -- '---\nservices:\n  web:\n    image: nginx:alpine\n  ports:\n    - "8090:80"\n' > compose.yaml
printf -- '---\napiVersion: v1\nkind: Pod\nmetadata:\n  name: notes\nspec:\n  containers:\n    - name: web\n      image: nginx:alpine\n      ports:\n        - containerPort: 80\n' > pod.yaml
```

`ls` should show seven files: app.yaml, compose.yaml, indent.yaml, nospace.yaml, pod.yaml, tab.yaml, twice.yaml.

Five of them are broken on purpose:

| File | The mistake | yamllint says |
|---|---|---|
| nospace.yaml | `version:2` (no space after the colon) | `4:1 error syntax error: could not find expected ':'` |
| tab.yaml | a tab before `host` | `6:1 error syntax error: found character '\t' that cannot start any token` |
| indent.yaml | three spaces before `port` | `7:8 error syntax error: mapping values are not allowed here` |
| twice.yaml | `debug` twice | `8:1 error duplication of key "debug" in mapping` |
| compose.yaml | `ports` two spaces too far left | nothing (it is valid YAML). `docker compose up -d` says `services.ports must be a mapping` |

Install yamllint: Mac `brew install yamllint` · Ubuntu, Debian, WSL `sudo apt install yamllint` · anywhere with Python `pip install --user yamllint`. Check: `yamllint --version`.

The fixed compose.yaml (http://localhost:8090 shows "Welcome to nginx!" after `docker compose up -d`):

```yaml
---
services:
  web:
    image: nginx:alpine
    ports:
      - "8090:80"
```

Clean up when you are done:

```bash
docker compose down
cd ~
rm -r yaml-practice
```
