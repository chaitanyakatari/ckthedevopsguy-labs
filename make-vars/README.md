# Makefile variables: the files and every Makefile

For the video [Makefile variables: make run PORT=8080, = vs ?= vs :=, and why cd doesn't stick](https://youtu.be/8KR-gMEMLZw) (Makefile, zero to hero, video 6).

`make run` starts Python's built-in web server on port 8000, and `make run PORT=8080` moves it to 8080 without touching the file. The video shows the ways to set a variable and which one wins (the command line, a plain `=` in the Makefile, the environment, and `?=`), prints one with `$(info)`, shows the difference between `=` and `:=`, why `echo $HOME` in a recipe prints `OME`, the automatic variables `$@` and `$^`, and why a `cd` on one recipe line is forgotten by the next.

Recorded in a Linux container (Alpine Linux, BusyBox sh) with GNU make 4.4.1. Every output below is from the video. Each `make run` keeps serving until you press Ctrl+C.

Files:

- [`app.py`](app.py), [`utils.py`](utils.py) and [`test_app.py`](test_app.py): the notes project from the earlier videos.
- [`Makefile`](Makefile): `PORT ?= 8000` and a `run` target, the first Makefile in the video.
- The others, one per part of the video. In the video each one replaces `Makefile`; here run them with `make -f`:
  - [`Makefile.equals`](Makefile.equals): the same with a plain `PORT = 8000`.
  - [`Makefile.info`](Makefile.info): `?=` again, plus `$(info PORT is $(PORT))`.
  - [`Makefile.assign`](Makefile.assign): `=` vs `:=`.
  - [`Makefile.home`](Makefile.home): `$HOME` vs `$$HOME`.
  - [`Makefile.auto`](Makefile.auto): the tarball rule with `$@` and `$^`.
  - [`Makefile.cd`](Makefile.cd): `cd` on its own line vs `cd dist && ls`.

Each indented line starts with one TAB, so [`.gitattributes`](.gitattributes) tells Git not to touch them. Don't copy them from the GitHub web page (a paste can turn tabs into spaces): clone the repo or use the **Download raw file** button.

## A variable: PORT ?= 8000

```
$ cat Makefile
PORT ?= 8000

.PHONY: run
run:
	python3 -m http.server $(PORT)
$ make run
python3 -m http.server 8000
Serving HTTP on 0.0.0.0 port 8000 (http://0.0.0.0:8000/) ...
^C
Keyboard interrupt received, exiting.

$ make run PORT=8080
python3 -m http.server 8080
Serving HTTP on 0.0.0.0 port 8080 (http://0.0.0.0:8080/) ...
^C
Keyboard interrupt received, exiting.
```

`$(PORT)` is replaced by the value before the command runs. On the command line there are no spaces around `=`: `PORT=8080` is one word. On your own computer, open http://localhost:8080 while it runs to see the folder's files.

## From the environment: what ?= does

```
$ PORT=9000 make run
python3 -m http.server 9000
Serving HTTP on 0.0.0.0 port 9000 (http://0.0.0.0:9000/) ...
^C
Keyboard interrupt received, exiting.
```

`PORT=9000` before the command sets an environment variable for that one command. `?=` only sets `PORT` if it isn't set already, and the environment had set it.

## Plain = ignores the environment

`Makefile.equals` has `PORT = 8000` (no question mark). In the video:

```
$ PORT=9000 make run
python3 -m http.server 8000
Serving HTTP on 0.0.0.0 port 8000 (http://0.0.0.0:8000/) ...
^C
Keyboard interrupt received, exiting.

$ make run PORT=8080
python3 -m http.server 8080
Serving HTTP on 0.0.0.0 port 8080 (http://0.0.0.0:8080/) ...
```

Here: `PORT=9000 make -f Makefile.equals run` and `make -f Makefile.equals run PORT=8080`.

Who wins: the command line, then a plain `=` in the Makefile, then the environment. `?=` only sets a variable if nothing else has, so use it for a default anyone can change.

## Print a variable: $(info)

```
$ cat Makefile
PORT ?= 8000
$(info PORT is $(PORT))

.PHONY: run
run:
	python3 -m http.server $(PORT)
$ make run PORT=8080
PORT is 8080
python3 -m http.server 8080
Serving HTTP on 0.0.0.0 port 8080 (http://0.0.0.0:8080/) ...
^C
Keyboard interrupt received, exiting.
```

`$(info)` prints while make reads the Makefile, before anything runs. It isn't in a recipe, so no TAB. Here: `make -f Makefile.info run PORT=8080`.

## = vs :=

```
$ cat Makefile
A = $(B)
C := $(B)
B = hello

.PHONY: show
show:
	@echo A is $(A)
	@echo C is $(C)
$ make
A is hello
C is
```

`=` remembers the text `$(B)` and looks `B` up each time `A` is used. `:=` works the value out once, right there, and `B` wasn't set yet. Set variables at the top, before you use them, and either kind gives the same answer. Here: `make -f Makefile.assign`.

## $HOME in a recipe: use $$

```
$ cat Makefile
.PHONY: home
home:
	echo $HOME
	echo $$HOME
$ make
echo OME
OME
echo $HOME
/root
```

Without brackets make takes one letter after `$`: `$H`, an empty make variable, leaving `OME`. `$$` passes one real dollar to the shell. Yours prints your own home folder; the video's is `/root` in the container. Here: `make -f Makefile.home`.

## $@ and $^

```
$ rm -rf dist
$ cat Makefile
dist/notes.tgz: app.py utils.py
	mkdir -p dist
	tar -czf $@ $^
	@echo built $@
$ make
mkdir -p dist
tar -czf dist/notes.tgz app.py utils.py
built dist/notes.tgz
```

`$@` is the target, `$^` all the prerequisites, and `$<` (on the cheat sheet) the first one. Here: `make -f Makefile.auto`.

## Why cd doesn't stick

```
$ cat Makefile
.PHONY: where fixed
where:
	cd dist
	ls

fixed:
	cd dist && ls
$ make where
cd dist
ls
Makefile     app.py       dist         test_app.py  utils.py
$ make fixed
cd dist && ls
notes.tgz
```

Each recipe line runs in its own new shell, so the `cd` ends with its line. Join the commands with `&&`, which also stops `ls` running in the wrong place if the `cd` fails. Here: `make -f Makefile.cd where` (your list also shows the other Makefiles) and `make -f Makefile.cd fixed`.

## Mac, Windows, Linux

| Where | What to know |
|---|---|
| Mac | Apple's make 3.81 gives the same results for all of it. Checked off camera. |
| Windows | use WSL: the same as the video. `make run PORT=8080` works with any make. Outside WSL, set the environment in PowerShell with `$env:PORT=9000`, in cmd with `set PORT=9000`, then `make run`; both stay set until you close that window. Not recorded; from the docs. |
| Linux | the same commands as the video. |

## Cheat sheet

| | |
|---|---|
| use a variable | `$(PORT)` |
| command line | `make run PORT=8080`: beats the Makefile |
| a default | `PORT ?= 8000` |
| print one | `$(info PORT is $(PORT))` |
| a shell variable | `$$HOME` |
| automatic | `$@` the target, `$^` all prerequisites, `$<` the first |
| cd | only lasts to the end of its line: `cd dist && ls` |

## Practise

Add a second variable, `HOST ?= 127.0.0.1`, and pass it to the server: `python3 -m http.server $(PORT) --bind $(HOST)`.

## Clean up

```bash
rm -rf dist
```

Next: one Makefile for a whole Python and Docker project, with `make help`: [`../make-project/`](../make-project/). Before this: [`../make-phony/`](../make-phony/).
