# YAML for beginners: the practice files

For the video [YAML for beginners: the indent that broke my deploy, and how to read any config file](https://youtu.be/xrnxrEqQm9c) (JSON and YAML, zero to hero, video 1).

The video reads a small YAML file, checks it with yamllint, breaks it four ways (no space after a colon, a tab, one space too many, the same key twice), then fixes a Docker Compose file that won't start because one line sits two spaces too far left. It ends by reading a real Kubernetes pod file.

## Get the practice files

Open a terminal (Mac: Terminal; Windows: the Ubuntu app, which is WSL; Linux: any terminal). Copy this whole block, paste it (Mac: Cmd+V; WSL: Ctrl+V, then **Paste anyway**; Linux: Ctrl+Shift+V) and press Enter. It makes a folder called `yaml-practice` in your home folder and moves you into it. Nothing else on your computer is touched.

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

`ls` should show seven files. The same seven files are in this folder, if you'd rather clone the repo:

- [`app.yaml`](app.yaml): a good file. `key: value`, and `database` holding `host` and `port`.
- [`nospace.yaml`](nospace.yaml): **broken on purpose**. Line 3 is `version:2`, no space after the colon.
- [`tab.yaml`](tab.yaml): **broken on purpose**. Line 6 starts with a TAB before `host: db`.
- [`indent.yaml`](indent.yaml): **broken on purpose**. Line 7 has three spaces before `port`, `host` above it has two.
- [`twice.yaml`](twice.yaml): **broken on purpose**. `debug` on line 4 and again on line 8.
- [`compose.yaml`](compose.yaml): the broken deploy. Line 5, `ports:`, is two spaces too far left.
- [`pod.yaml`](pod.yaml): a Kubernetes pod, to practise reading.

The tab is the whole point of `tab.yaml`, so [`.gitattributes`](.gitattributes) tells Git not to touch it. Don't copy it from the GitHub web page (a paste can turn a tab into spaces): use the block above, clone the repo, or use the **Download raw file** button.

## What you need

- **yamllint**, a free checker for YAML files. Mac: `brew install yamllint` (no brew? get Homebrew first, from brew.sh). Ubuntu, Debian, WSL: `sudo apt install yamllint` (it asks for your password; nothing shows while you type it, that's normal). Anywhere with Python: `pip install --user yamllint`. Check: `yamllint --version`. Any version number means it's installed.
- **Docker Desktop**, only for the Compose part. No Docker? Just watch that part: the YAML lessons work without it.
- **Windows**: right-click Start, **Terminal (Admin)** (older Windows: PowerShell, admin), run `wsl --install`, restart, then open Ubuntu from the Start menu. For Docker inside WSL: Docker Desktop, Settings, Resources, WSL integration, switch it on for Ubuntu. (From Microsoft's and Docker's docs: Windows wasn't recorded.)

## The commands, in the order of the video

```bash
yamllint --version          # yamllint 1.38.0
ls
cat app.yaml
yamllint app.yaml           # prints nothing: no output means the file is fine
```

### Mistake 1: no space after the colon

```bash
cat -n nospace.yaml         # -n adds line numbers
yamllint nospace.yaml
```

```
nospace.yaml
  4:1       error    syntax error: could not find expected ':' (syntax)
```

`4:1` is line 4, column 1. But the mistake is on line 3: without the space, `version:2` is one piece of text, and YAML gave up looking for a colon on line 4. When YAML points at a line, check the line above it too. Fix: `version: 2`.

### Mistake 2: a tab

```bash
cat -n tab.yaml             # looks fine
yamllint tab.yaml
```

```
tab.yaml
  6:1       error    syntax error: found character '\t' that cannot start any token (syntax)
```

`\t` is how programs write a tab. Make tabs visible:

```bash
cat -t tab.yaml             # line 6 shows: ^Ihost: db
```

`^I` is a tab. YAML never allows tabs in indentation: spaces only. Fix: delete the tab, type two spaces. In VS Code, click **Spaces** or **Tab Size** in the bottom bar, choose **Indent Using Spaces**, and **Convert Indentation to Spaces** fixes tabs already in the file.

### Mistake 3: one space too many

```bash
cat -n indent.yaml
yamllint indent.yaml
```

```
indent.yaml
  7:8       error    syntax error: mapping values are not allowed here (syntax)
```

Column 8 is the colon after `port`. Pushed in further than `host`, `port` reads as more of host's value (`db port: 5432`), and a value can't have colon-space in the middle. Fix: siblings line up exactly, two spaces and two spaces. Two spaces or four both work; Kubernetes and Compose files usually use 2. Pick one per file.

### Mistake 4: the same key twice

```bash
cat -n twice.yaml
yamllint twice.yaml
```

```
twice.yaml
  8:1       error    duplication of key "debug" in mapping  (key-duplicates)
```

Docker Compose refuses it too (`-f` picks the file, `config` only reads and checks it, it starts nothing):

```bash
docker compose -f twice.yaml config
```

```
yaml: construct errors: line 8: mapping key "debug" already defined at line 4
```

Python's yaml library (PyYAML 6.0.3, checked off camera) gives no error: it keeps the last one, so `debug` quietly becomes `True`. Fix: keep each key once per level.

### Fix the broken deploy

```bash
docker compose up -d        # services.ports must be a mapping
cat -n compose.yaml
yamllint compose.yaml       # prints nothing: it is valid YAML
```

yamllint checks the grammar; only Docker Compose knows what Compose expects. `ports` has two spaces, the same as `web`, so Compose reads it as a second service called `ports`, holding a list instead of settings. Fix it in nano:

```bash
nano compose.yaml
```

Down arrow four times (to line 5, `ports:`), Space twice, Down once more (the dash line), Space twice. Save with Ctrl+O, then Enter. Leave with Ctrl+X. (On a Mac, nano is really its twin pico: the keys are the same. Any editor works.) Now the file is:

```yaml
---
services:
  web:
    image: nginx:alpine
    ports:
      - "8090:80"
```

```bash
cat -n compose.yaml
docker compose up -d
```

```
 Network yaml-practice_default Created
 Container yaml-practice-web-1 Started
```

(Plus `Creating` and `Starting` lines, and the first time, lines about pulling nginx: that's the download.) Open http://localhost:8090 in a browser: **Welcome to nginx!** 8090 is the door on your computer, 80 the door inside the container. Then stop it:

```bash
docker compose down         # container removed, network removed
```

If it fails:

- `Cannot connect to the Docker daemon`: start Docker Desktop and wait until it says running.
- `port is already allocated`: something else uses 8090. Change it to `8091:80` in compose.yaml.

### How to read any YAML file

```bash
cat -n pod.yaml
```

`key: value` is one setting. Pushed in means it belongs to the line above. A dash is one item in a list (the next video). When a tool reports an error, look at that line, and the line above it.

## On your computer

- **Mac**: everything exactly as in the video.
- **Linux, WSL**: the same, `cat -n`, `cat -t` and yamllint included.
- **Windows PowerShell**: yamllint and `docker compose` work, but `cat -n`, `cat -t`, `rm` and the practice block don't: use WSL.

## Clean up

```bash
cd ~/yaml-practice
docker compose down         # only if the web container is still running
cd ..
rm -r yaml-practice         # rm deletes for good, no Trash: type the name exactly
ls yaml-practice            # ... No such file or directory
```

Docker keeps the nginx image, so it starts fast next time. That's fine to keep.

Recorded on a Mac with yamllint 1.38.0 and Docker Compose v5.7.1. Next: [YAML lists vs maps](../yaml-lists/).
