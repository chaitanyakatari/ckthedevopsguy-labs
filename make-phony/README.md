# What is .PHONY? The files and all three Makefiles

For the video [What is .PHONY in a Makefile? The day make test did nothing](https://youtu.be/-OlJ-JkJoDc) (Makefile, zero to hero, video 5).

`make test` printed `make: 'test' is up to date.`, not one test ran, and the exit code was 0, so a build server would have gone green. The cause was a folder called `test`: make reads every target name as a file name, and a target with no prerequisites whose file exists is always up to date. The video shows it, then the same trap with a file called `clean`, fixes both with one line, `.PHONY: test clean`, and shows the opposite mistake: marking a real file phony, so make rebuilds it every time.

Recorded in a Linux container (Alpine Linux, BusyBox sh) with GNU make 4.4.1. Every output below is from the video. Times and dates will differ on yours.

Files:

- [`app.py`](app.py), [`utils.py`](utils.py) and [`test_app.py`](test_app.py): the notes project from the earlier videos ([`../make-uptodate/`](../make-uptodate/)).
- [`Makefile`](Makefile): the eight-line Makefile the video starts with: `hello`, `test` and `clean`, no `.PHONY`.
- [`Makefile.fixed`](Makefile.fixed): the same with `.PHONY: test clean` and a blank line at the top (ten lines).
- [`Makefile.mistake`](Makefile.mistake): the tarball Makefile from the last video with `.PHONY: all dist/notes.tgz`, the mistake from the end of the video. Run it with `make -f Makefile.mistake`.

Each indented line starts with one TAB, so [`.gitattributes`](.gitattributes) tells Git not to touch them. Don't copy them from the GitHub web page (a paste can turn tabs into spaces): clone the repo or use the **Download raw file** button.

## Set up

You need make and Python 3 ([`../make-first/`](../make-first/) installs make).

```bash
mkdir notes
cd notes
# save app.py, utils.py, test_app.py and the three Makefiles here
cat Makefile
```

```
hello:
	@echo "Hello from make"

test:
	python3 -m unittest

clean:
	rm -rf __pycache__ dist
```

## It works, until a folder called test appears

```
$ make test
python3 -m unittest
.
----------------------------------------------------------------------
Ran 1 test in 0.000s

OK
$ mkdir test
$ make test
make: 'test' is up to date.
$ echo $?
0
$ ls -ld test
drwxr-xr-x    2 root     root          4096 Dec 19 07:13 test
```

The `d` at the start means a directory. To make, `test:` means "how to make a file called test". Something called `test` now exists, and with no prerequisites nothing can be newer than it, so make skips the recipe and exits with 0.

## clean has the same problem

```
$ touch clean
$ python3 -m unittest
.
----------------------------------------------------------------------
Ran 1 test in 0.000s

OK
$ ls
Makefile     app.py       test         utils.py
__pycache__  clean        test_app.py
$ make clean
make: 'clean' is up to date.
```

`__pycache__` is still there afterwards: nothing was deleted.

## The fix: .PHONY

Add one line and a blank line at the very top of the Makefile (that is [`Makefile.fixed`](Makefile.fixed); in the video it's typed in `nano`, which says "Wrote 10 lines"):

```
.PHONY: test clean
```

No TAB in front, and capitals matter: a lowercase `.phony` is just another target. Then, with the folder and the file still there:

```
$ make test
python3 -m unittest
.
----------------------------------------------------------------------
Ran 1 test in 0.000s

OK
$ make clean
rm -rf __pycache__ dist
$ ls
Makefile     clean        test_app.py
app.py       test         utils.py
$ make
Hello from make
```

`__pycache__` is gone; your `test` folder and `clean` file stay. Plain `make` still runs `hello`: `.PHONY` is never the default goal, so make still starts at the first real target.

`.PHONY` means: these names are actions, not files. make doesn't look for a file with that name and runs the recipe every time you ask. The line can go anywhere in the Makefile, and you can write it more than once; make adds them up.

## Not on every target: real files

`Makefile.mistake` marks the tarball phony. The video just shows this one; you don't need to type it.

```
$ cat Makefile
.PHONY: all dist/notes.tgz
all: dist/notes.tgz

dist/notes.tgz: app.py utils.py
	mkdir -p dist
	tar -czf dist/notes.tgz app.py utils.py
$ make
mkdir -p dist
tar -czf dist/notes.tgz app.py utils.py
$ make
mkdir -p dist
tar -czf dist/notes.tgz app.py utils.py
```

The tarball was already built and nothing had changed, yet make rebuilt it on every run. `all` being phony is fine (no recipe makes a file called `all`); the tarball is the mistake. Without `.PHONY` on it, make said `Nothing to be done for 'all'.` (see [`../make-uptodate/`](../make-uptodate/)).

Here the file is called `Makefile.mistake`, so run `make -f Makefile.mistake` twice to see the same.

## Mac, Windows, Linux

| Where | What to know |
|---|---|
| Mac | Apple's make 3.81 prints ``make: `test' is up to date.`` (a backtick and a straight quote). The exit code is 0 there too, and the `.PHONY` fix works the same. Checked off camera. |
| Windows | use WSL: the same commands and messages as the video. `rm -rf` in `clean` needs a Unix-style shell. Not recorded; from the docs. |
| Linux | the same commands as the video. |

## Cheat sheet

| | |
|---|---|
| is up to date? | a file or folder has the target's name |
| exit code 0 | nothing ran, and nothing failed either |
| the fix | `.PHONY: test clean` |
| mark | names of actions: test, clean, run, all |
| never | a real file a recipe builds |
| quick check | `ls`: is there a file with that name? |

## Practise

Add a `run` rule (`run:`, then a TAB and `python3 app.py`). Make an empty file called `run`, watch `make run` go quiet, then add `run` to the `.PHONY` line.

## Clean up

```bash
rm -rf test clean __pycache__ dist
```

Next: [Makefile variables](../make-vars/). Before this: [`../make-uptodate/`](../make-uptodate/).
