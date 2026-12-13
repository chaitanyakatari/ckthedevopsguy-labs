# yq for beginners: practice files

For the video "Edit YAML from the terminal with yq (and why it dropped my quotes)" (JSON and YAML, zero to hero, video 6).

You need Mike Farah's yq, version 4.

- Mac: `brew install yq` (Homebrew is at brew.sh).
- Ubuntu, or WSL on Windows: `sudo snap install yq`. Snap needs systemd. Older WSL setups don't have it. The snap can only read files in your home folder, not `/mnt/c`, so keep your files in your home folder.
- If snap doesn't work, download yq in one line (Linux or WSL on a normal PC):

```bash
sudo wget https://github.com/mikefarah/yq/releases/latest/download/yq_linux_amd64 -O /usr/local/bin/yq && sudo chmod +x /usr/local/bin/yq
```

On a 64-bit ARM computer, use `yq_linux_arm64` instead of `yq_linux_amd64`.

Warning: do not use `sudo apt install yq`. That is a different tool with the same name. Most commands in the video fail with it. If you already have it: `sudo apt remove yq`.

Check with `yq --version`. It should say `mikefarah`. Any version 4 is fine. Yours may show a different number.

Paste this into a terminal (Mac Terminal, Linux, or WSL on Windows), then press Enter. It makes a folder called `yq-practice` in your home folder and moves you into it.

```bash
cd ~
mkdir -p yq-practice && cd yq-practice
printf -- '---\n# my app\nservices:\n  web:\n    image: nginx:alpine  # the web server\n    ports:\n      - "8090:80"\n    environment:\n      APP_NAME: notes\n' > compose.yaml
printf -- '---\nservices:\n  web:\n    image: nginx:alpine\n  ports:\n    - "8090:80"\n' > broken.yaml
printf -- '---\ntitle: Note: read me\n' > colon.yaml
printf '{"name": "notes", "tags": ["web", "db"], "database": {"host": "db", "port": 5432}}\n' > app.json
```

`ls` should show four files: app.json, broken.yaml, colon.yaml, compose.yaml.

Always put the yq filter in single quotes. Text values inside it need double quotes: `yq -i '.services.web.image = "nginx:1.27"' compose.yaml`.

| File | What it shows | What the tool says |
|---|---|---|
| compose.yaml | read one value | `yq '.services.web.image' compose.yaml`: `nginx:alpine` |
| compose.yaml | the first item of a list | `yq '.services.web.ports[0]' compose.yaml`: `8090:80` |
| compose.yaml | the names inside web | `yq '.services.web \| keys' compose.yaml`: `- image`, `- ports`, `- environment` |
| compose.yaml | change, without -i | `yq '.services.web.image = "nginx:1.27"' compose.yaml` prints the changed file. compose.yaml itself is not changed |
| compose.yaml | change, with -i | `yq -i '.services.web.image = "nginx:1.27"' compose.yaml` prints nothing. Line 5 is now `image: nginx:1.27 # the web server`: the comment stays |
| compose.yaml | a value without double quotes | `yq -i '.services.web.image = nginx:1.27' compose.yaml`: `Error: 1:23: lexer: invalid input text "nginx:1.27"`. The file is not changed |
| compose.yaml | add to a list | `yq -i '.services.web.ports += ["8091:80"]' compose.yaml` adds `- 8091:80`, without quotes |
| compose.yaml | put the quotes back | `yq -i '.services.web.ports[] style="double"' compose.yaml`: both ports in double quotes |
| compose.yaml | YAML to JSON | `yq -o=json . compose.yaml` prints the file as JSON, with `"APP_NAME": "notes"`. The comments are gone |
| broken.yaml | ports two spaces too far left (the video 1 bug) | `yq '.services \| keys' broken.yaml`: `- web`, `- ports`. ports is read as a service |
| colon.yaml | a colon inside text | `yq . colon.yaml`: `Error: bad file 'colon.yaml': go-yaml load error in scanner at L2.C12: mapping values are not allowed in this context` |
| app.json | JSON to YAML | `yq -p=json -o=yaml . app.json`: `name: notes`, a `tags` list, and `database:` with `host: db` and `port: 5432` |

These are from yq v4.54.3 (mikefarah). With `-i`, yq keeps your comments and may tidy the spacing: two spaces before `# the web server` became one. On an error, yq does not touch the file.

Why quote ports? Docker's Compose docs say ports should always be written as a quoted string: https://docs.docker.com/reference/compose-file/workload-spec/

Clean up when you are done:

```bash
cd ~
rm -r yq-practice
```
