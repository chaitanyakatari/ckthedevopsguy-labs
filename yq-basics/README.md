# yq for beginners: the practice files

For the video [Edit YAML from the terminal with yq (and why it dropped my quotes)](https://youtu.be/K-e5JUwHhpk) (JSON and YAML, zero to hero, video 6).

yq is jq's twin, for YAML. The video reads values from a Docker Compose file, finds the [video 1](../yaml-basics/) bug in one command, changes the file without opening an editor (and keeps the comments), adds a port to a list, puts back the quotes yq dropped, and turns YAML into JSON and back. Builds on [video 5](../jq-basics/): filters in single quotes.

## What you need

Mike Farah's yq, version 4. There are two tools called yq: this is the one.

- **Mac**: `brew install yq` (Homebrew is at brew.sh).
- **Ubuntu, or WSL on Windows**: `sudo snap install yq`. Snap needs systemd: older WSL setups don't have it. The snap can only read files in your home folder, not `/mnt/c`, so keep your files in your home folder.
- **If snap doesn't work**, download yq in one line (Linux or WSL on a normal PC):

```bash
sudo wget https://github.com/mikefarah/yq/releases/latest/download/yq_linux_amd64 -O /usr/local/bin/yq && sudo chmod +x /usr/local/bin/yq
```

On a 64-bit ARM computer, use `yq_linux_arm64` instead of `yq_linux_amd64`.

**Not** `sudo apt install yq`. That is a different tool with the same name: most commands in the video fail with it, and the rest print something different. If you already have it: `sudo apt remove yq`.

Check with `yq --version`. It should say `mikefarah`. Any version 4 is fine: yours may show a different number.

**Windows**: use WSL, as in video 1.

## Get the practice files

Copy this whole block, paste it into your terminal (Mac: Cmd+V; WSL: Ctrl+V, then **Paste anyway**; Linux: Ctrl+Shift+V) and press Enter. It makes a folder called `yq-practice` in your home folder and moves you into it.

```bash
cd ~
mkdir -p yq-practice && cd yq-practice
printf -- '---\n# my app\nservices:\n  web:\n    image: nginx:alpine  # the web server\n    ports:\n      - "8090:80"\n    environment:\n      APP_NAME: notes\n' > compose.yaml
printf -- '---\nservices:\n  web:\n    image: nginx:alpine\n  ports:\n    - "8090:80"\n' > broken.yaml
printf -- '---\ntitle: Note: read me\n' > colon.yaml
printf '{"name": "notes", "tags": ["web", "db"], "database": {"host": "db", "port": 5432}}\n' > app.json
```

`ls` should show four files. The same files are in this folder:

- [`compose.yaml`](compose.yaml): a Compose file with two comments, `# my app` and `# the web server`. The video changes this one.
- [`broken.yaml`](broken.yaml): **broken on purpose**. The video 1 bug: `ports` two spaces too far left.
- [`colon.yaml`](colon.yaml): **broken on purpose**. `title: Note: read me`, from video 3.
- [`app.json`](app.json): a small JSON file, to turn into YAML.

Always put the yq filter in single quotes. Text values inside it need double quotes: `yq -i '.services.web.image = "nginx:1.27"' compose.yaml`.

## The commands, in the order of the video

The video opens with `yq -i '.services.web.ports += ["8091:80"]' compose.yaml` as a teaser, then starts again from a fresh compose.yaml. If you typed it along, paste the block again before you go on, so your output matches.

### Read a value

```bash
yq --version                                   # yq (https://github.com/mikefarah/yq/) version v4.54.3
cat -n compose.yaml
yq '.services.web.image' compose.yaml          # nginx:alpine
yq '.services.web.ports[0]' compose.yaml       # 8090:80
yq '.services.web | keys' compose.yaml
```

```
- image
- ports
- environment
```

yq prints plain text by default: no quotes, so there's no need for jq's `-r`. The single quotes also keep the Mac's shell away from the square brackets, as in video 5.

### Find the video 1 bug

```bash
cat -n broken.yaml
yq '.services | keys' broken.yaml
```

```
- web
- ports
```

`ports` is a service. That's exactly why Compose said `services.ports must be a mapping` in video 1. yq shows you how a file is really read.

### Change a value: =

```bash
yq '.services.web.image = "nginx:1.27"' compose.yaml    # prints the whole file, with the new image
grep image compose.yaml                                 # still nginx:alpine: without -i, yq only prints
yq -i '.services.web.image = "nginx:1.27"' compose.yaml # no output: the file changed
cat -n compose.yaml
```

```
     1	---
     2	# my app
     3	services:
     4	  web:
     5	    image: nginx:1.27 # the web server
     6	    ports:
     7	      - "8090:80"
     8	    environment:
     9	      APP_NAME: notes
```

Both comments are still there. yq keeps your comments, and may tidy the spacing: the two spaces before `# the web server` became one. Trying a change without `-i` first is a safe habit.

### Mistake: a value without quotes

```bash
yq -i '.services.web.image = nginx:1.27' compose.yaml
```

```
Error: 1:23: lexer: invalid input text "nginx:1.27"
```

The lexer is the part of yq that reads your command: it saw `nginx` as a word it doesn't know. Fix: double quotes around the value, inside the single quotes. And the file?

```bash
grep image compose.yaml     # still nginx:1.27, from before: on an error, yq doesn't touch the file
```

### Add to a list, and keep the quotes

```bash
yq -i '.services.web.ports += ["8091:80"]' compose.yaml
cat -n compose.yaml         # line 8:       - 8091:80
```

The new port has no quotes. yq keeps quotes that were already there; new text it writes gets none. Put them back:

```bash
yq -i '.services.web.ports[] style="double"' compose.yaml
cat -n compose.yaml
```

```
     6	    ports:
     7	      - "8090:80"
     8	      - "8091:80"
```

Why quote ports at all? A colon between numbers can be read as a number, not text (video 3). Docker's Compose docs say ports should always be written as a quoted string: https://docs.docker.com/reference/compose-file/workload-spec/

### YAML to JSON, and back

```bash
yq -o=json . compose.yaml
```

```
{
  "services": {
    "web": {
      "image": "nginx:1.27",
      "ports": [
        "8090:80",
        "8091:80"
      ],
      "environment": {
        "APP_NAME": "notes"
      }
    }
  }
}
```

`-o=json` means output as JSON, and `.` alone means the whole file. The comments are gone: JSON has no comments (video 4). And back, with `-p=json` (the input is JSON):

```bash
yq -p=json -o=yaml . app.json
```

```
name: notes
tags:
  - web
  - db
database:
  host: db
  port: 5432
```

### Broken YAML

```bash
cat -n colon.yaml
yq . colon.yaml
```

```
Error: bad file 'colon.yaml': go-yaml load error in scanner at L2.C12: mapping values are not allowed in this context
```

Line 2, column 12: a colon and a space inside text, as in video 3. yq won't touch a broken file, even with `-i`. Fix: `title: "Note: read me"`.

### jq or yq?

jq for JSON (API responses; built into macOS 15 and newer). yq for YAML (Compose, Kubernetes, GitHub Actions), and `yq -o=json` / `yq -p=json` to convert. With both: the filter in single quotes, always.

## Clean up

```bash
cd ~
rm -r yq-practice
ls yq-practice              # ... No such file or directory
```

Recorded on a Mac in zsh with yq v4.54.3 (mikefarah, Homebrew). That's the whole course: [the full playlist](https://www.youtube.com/playlist?list=PLEXpq24IeeY4). Previous: [jq for beginners](../jq-basics/). New here? Start with [YAML for beginners](../yaml-basics/).
