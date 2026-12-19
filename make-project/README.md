# make help: the whole project, Makefile, Dockerfile and compose file

For the video [make help: a self-documenting Makefile for a Python and Docker project](https://youtu.be/wgPB9TtQ4yU) (Makefile, zero to hero, video 7, the last lesson).

Type plain `make` in this project and it lists every target with one line of help. The video reads the 29-line Makefile, shows `make -n` (print the commands, run none), a failing test that stops make before `docker build`, `$(MAKE)` for a target that runs make again, and `make up` / `make down` with Docker Compose.

Recorded in a Linux container (Alpine Linux, BusyBox sh) with GNU make 4.4.1, and the Docker part on a Mac with Apple's make 3.81 and Docker Desktop. Every output below is from the video; image IDs, dates and times will differ on yours.

Files:

- [`app.py`](app.py), [`utils.py`](utils.py) and [`test_app.py`](test_app.py): the notes project from the earlier videos.
- [`Makefile`](Makefile): the 29-line project Makefile. It replaces the earlier ones.
- [`Dockerfile`](Dockerfile): `python:3.13-alpine`, copies `app.py` and `utils.py`, serves the folder with `python3 -m http.server 8000`.
- [`compose.yaml`](compose.yaml): one service, `web`, from the image `ck-mk-project`, port 8080 here to 8000 inside the container.

Each recipe line in the Makefile starts with one TAB, so [`.gitattributes`](.gitattributes) tells Git not to touch it. Don't copy it from the GitHub web page (a paste can turn tabs into spaces): clone the repo or use the **Download raw file** button.

You need make ([`../make-first/`](../make-first/) installs it) and Python 3. For the Docker part, Docker Desktop (or Docker on Linux) must be running; everything before it works without Docker.

## Plain make lists every target

```
$ make
  help           list the targets
  test           run the tests
  run            serve the app on PORT
  check          clean, then test
  docker-build   build the Docker image, tests first
  up             start it with Compose
  down           stop it with Compose
  clean          delete Python's cache
```

## The help target

```
$ head -n 13 Makefile
IMAGE ?= ck-mk-project
PORT ?= 8000

.PHONY: help test run check docker-build up down clean

help: ## list the targets
	@grep -E '^[a-z-]+:.*## ' Makefile | awk -F ':.*## ' '{printf "  %-14s %s\n", $$1, $$2}'

test: ## run the tests
	python3 -m unittest

run: ## serve the app on PORT
	python3 -m http.server $(PORT)
```

- `help` is the first target, so plain `make` runs it.
- `## list the targets` is a comment to make: everything after `#` is ignored.
- `grep` finds every line with a target name (small letters and dashes), a colon and `## `. `awk` splits each one there and prints the name, then the text. `$$1` and `$$2` are awk's `$1` and `$2`: `$$` passes one real dollar on (see [`../make-vars/`](../make-vars/)).
- The recipe is one long line with a TAB in front, even if your screen wraps it.

Add a target with a `## ` comment on its line and it shows up in the list.

## Targets that need targets

```
$ tail -n 15 Makefile
check: ## clean, then test
	$(MAKE) --no-print-directory clean
	$(MAKE) --no-print-directory test

docker-build: test ## build the Docker image, tests first
	docker build -q -t $(IMAGE) .

up: docker-build ## start it with Compose
	docker compose up -d

down: ## stop it with Compose
	docker compose down

clean: ## delete Python's cache
	rm -rf __pycache__
```

`docker-build: test`: the tests run before the image is built. `up: docker-build`: tests, image, then Compose, always in that order.

## make -n: see it before it runs

```
$ make -n up
python3 -m unittest
docker build -q -t ck-mk-project .
docker compose up -d
```

`-n` prints every command make would run and runs none of them. The video's container has no Docker at all, and nothing failed, because nothing ran.

## A failing test stops make

In the video `utils.py` was changed to `return text.strip().title()`, so the test fails. The end of the output:

```
$ make docker-build
...
First differing element 0:
'Buy Milk'
'buy milk'

- ['Buy Milk']
?   ^   ^

+ ['buy milk']
?   ^   ^

----------------------------------------------------------------------
Ran 1 test in 0.001s

FAILED (failures=1)
make: *** [Makefile:10: test] Error 1
$ echo $?
2
```

`docker build` never ran. `Error 1` is the test command's own exit code; make itself exits with 2. Not 0, so a build server would stop here. To try it, add `.title()` after `strip()` in `utils.py`, run `make docker-build`, then remove it again.

## $(MAKE): a target that runs make

```
$ make check
make --no-print-directory clean
rm -rf __pycache__
make --no-print-directory test
python3 -m unittest
.
----------------------------------------------------------------------
Ran 1 test in 0.000s

OK
```

`$(MAKE)` is the make you're running now: it keeps your options and command-line variables, and its line runs even under `make -n`, so `make -n check` shows what the inner make would do. `--no-print-directory` hides the "Entering directory" and "Leaving directory" lines. On a Mac, `$(MAKE)` prints the full path of Apple's make instead of `make`. Here `check: clean test` would work too; `$(MAKE)` is for when the order must be exact, or for another folder's Makefile.

## make up, then make down

On a Mac with Docker Desktop:

```
$ make up
python3 -m unittest
.
----------------------------------------------------------------------
Ran 1 test in 0.000s

OK
docker build -q -t ck-mk-project .
sha256:8e8a177ec9744e6fd934384b6f9c26337861474d11a1938b7282903269f0d553
docker compose up -d
 Network ck-mk-project_default Creating
 Network ck-mk-project_default Created
 Container ck-mk-project-web-1 Creating
 Container ck-mk-project-web-1 Created
 Container ck-mk-project-web-1 Starting
 Container ck-mk-project-web-1 Started
$ curl -sI localhost:8080
HTTP/1.0 200 OK
Server: SimpleHTTP/0.6 Python/3.13.18
Date: Sat, 19 Dec 2026 09:02:21 GMT
Content-type: text/html; charset=utf-8
Content-Length: 265

$ make down
docker compose down
 Container ck-mk-project-web-1 Stopping
 Container ck-mk-project-web-1 Stopped
 Container ck-mk-project-web-1 Removing
 Container ck-mk-project-web-1 Removed
 Network ck-mk-project_default Removing
 Network ck-mk-project_default Removed
$ docker image rm ck-mk-project
Untagged: ck-mk-project:latest
Deleted: sha256:8e8a177ec9744e6fd934384b6f9c26337861474d11a1938b7282903269f0d553
```

The first time, `docker build -q` downloads Python's image and prints nothing while it does: give it a minute. "Cannot connect to the Docker daemon" means Docker Desktop isn't running.

## Mac, Windows, Linux

| Where | What to know |
|---|---|
| Mac | the Docker part of the video. `make` and `make -n` print the same list and commands. A failing test prints `make: *** [test] Error 1`, without the line number. |
| Windows | use WSL and turn on Docker Desktop's WSL integration; then it's as in the video. Without WSL, `help`, `clean` and `check` won't work: grep, awk and rm aren't part of Windows. Not recorded; from the docs. |
| Linux | the same commands as the video, with Docker installed. |

## Cheat sheet

| | |
|---|---|
| help | the first target, `## ` comments, grep + awk |
| make -n up | print the commands, run none |
| test first | `docker-build: test` |
| fails? | Error 1, make stops, exit code 2 |
| $(MAKE) | a recipe that runs make again |
| Docker | `make up`, `make down`, `docker image rm` |

## Practise

Add a `lint` target with a `## ` comment, whose recipe (after a TAB) is `python3 -m py_compile app.py`. Add `lint` to `.PHONY`, then type `make` and watch it appear in the list.

That's the Makefile course: seven lessons. All seven in one video: [the full course](../makefile-full-course/) (1:26:31).

Next: Python for DevOps, starting with a venv: [`../python-venv/`](../python-venv/). Before this: [`../make-vars/`](../make-vars/).
