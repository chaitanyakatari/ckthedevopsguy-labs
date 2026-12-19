# Nothing to be done for 'all': the files, both Makefiles and requirements.txt

For the video [make: Nothing to be done for 'all'? How make decides what to rebuild](https://youtu.be/wiCJwstvEqI) (Makefile, zero to hero, video 4).

`make: Nothing to be done for 'all'.` is not an error. make compared the times the files were last modified and decided the work was already done. The video shows it with `ls -l` and `ls -lt`, changes make's mind with `touch`, hits the trap of editing a file that isn't on the list, forces a rebuild with `make -B`, then uses the same rule for a Python venv that installs its packages once, and again only when `requirements.txt` changes.

Files:

- [`app.py`](app.py), [`utils.py`](utils.py) and [`test_app.py`](test_app.py): the notes project from the last video ([`../make-norule/`](../make-norule/)).
- [`Makefile`](Makefile): the new five-line Makefile the video starts with: `all`, and a rule that packs `app.py` and `utils.py` into `dist/notes.tgz`.
- [`Makefile.venv`](Makefile.venv): the same five lines plus the two rules added for the venv part (`.venv/installed` and `test`).
- [`requirements.txt`](requirements.txt): one line, `pytest==8.3.4`.

Each indented line in both Makefiles starts with one TAB, so [`.gitattributes`](.gitattributes) tells Git not to touch them. Don't copy them from the GitHub web page (a paste can turn tabs into spaces): clone the repo or use the **Download raw file** button.

## Set up

You need make ([`../make-first/`](../make-first/) installs it). For the venv part on Ubuntu, Debian or WSL, install venv support first:

```bash
sudo apt install python3-venv
```

```bash
mkdir notes
cd notes
# save app.py, utils.py, test_app.py, Makefile, Makefile.venv and requirements.txt here
cat Makefile
```

```
all: dist/notes.tgz

dist/notes.tgz: app.py utils.py
	mkdir -p dist
	tar -czf dist/notes.tgz app.py utils.py
```

- `all`: the first target, so plain `make` runs it. No recipe, one prerequisite.
- `dist/notes.tgz`: a real file this time, a tarball (one file packing others, like a zip). Its prerequisites are `app.py` and `utils.py`.
- `mkdir -p dist`: make the `dist` folder (`-p`: no error if it's already there). `tar -czf`: create, gzip, into this file.

## Build it, then make says up to date

```bash
ls                    # Makefile  app.py  test_app.py  utils.py   (no dist yet)
make                  # mkdir -p dist / tar -czf dist/notes.tgz app.py utils.py
ls dist               # notes.tgz
make                  # make: Nothing to be done for 'all'.
make dist/notes.tgz   # make: 'dist/notes.tgz' is up to date.
```

Same meaning, different words: a target with a recipe (the tarball) says `is up to date`; a target with no recipe (`all`) says `Nothing to be done`.

## See the times

```bash
ls -l app.py utils.py dist/notes.tgz
```

The date and time on each line is when the file was last modified. The tarball is newer than every file it was built from.

How make decides:

- No target file? Build it.
- A prerequisite newer than the target? Rebuild it.
- Otherwise it's up to date: skip the recipe.

make compares file times only. It never opens the files to see what changed.

## Change a file: it rebuilds

```bash
touch utils.py                          # time = now, content unchanged
ls -lt app.py utils.py dist/notes.tgz   # -t: newest first; utils.py is on top
make                                    # rebuilds the tarball
make                                    # Nothing to be done for 'all'.
```

`touch` on a file that doesn't exist creates it, empty.

## Why didn't make rebuild? Force it

```bash
touch test_app.py
make          # Nothing to be done for 'all'.  test_app.py isn't on the tarball's list
make -B       # both commands run anyway (-B is --always-make)
rm -r dist
make          # no tarball, so make builds it
```

make only watches the files you list after the colon. If it ignores a file you changed, add the file to the list (and to the `tar` line, if it should be packed too).

## The payoff: a Python venv that installs once

```bash
cat requirements.txt          # pytest==8.3.4
cp Makefile.venv Makefile     # or add the two rules to your Makefile by hand, tabs and all
cat Makefile
```

```
all: dist/notes.tgz

dist/notes.tgz: app.py utils.py
	mkdir -p dist
	tar -czf dist/notes.tgz app.py utils.py

.venv/installed: requirements.txt
	python3 -m venv .venv
	.venv/bin/pip install -q -r requirements.txt
	touch .venv/installed

test: .venv/installed
	.venv/bin/pytest -q
```

- `.venv/installed`: an empty marker file. If it exists, the install finished.
- Its prerequisite is `requirements.txt`, so the marker goes out of date whenever the list of packages changes.
- `python3 -m venv .venv` creates the venv; the venv's own pip installs the list (`-q`: quiet); `touch` creates the marker, only if pip worked.
- `test` needs the marker, then runs pytest.

```bash
make test               # first run needs the internet: venv, pip, the marker, then the tests: 1 passed
make test               # only the tests: the marker is newer than requirements.txt
touch requirements.txt
make test               # the install runs again (quick: pytest is already there), then the tests
```

The first run may also print `[notice] A new release of pip is available` lines: ignore them.

**Errors:**

- `ensurepip is not available`: on Ubuntu, Debian or WSL run `sudo apt install python3-venv`, delete the half-made venv with `rm -rf .venv`, and run `make test` again.
- No internet: pip fails, make stops with `Error 1`, there's no marker, so the next `make test` simply tries again.

## On a Mac, and on Windows

- **Mac**: Apple's make 3.81 prints ``make: Nothing to be done for `all'.`` (a backtick and a straight quote). `is up to date`, `make -B`, `touch` and `ls -lt` work the same. The venv rule runs with Apple's own python3 (3.9); its older pip prints its own upgrade warning: ignore it.
- **Windows**: use WSL; it's the same as the video once `python3-venv` is installed. PowerShell has no `touch` (save the file again instead), and `dir` shows each file's LastWriteTime. Windows' own make runs recipes in a different shell, where `mkdir -p` and `touch` don't work, and a venv keeps its programs in `Scripts`, not `bin`: so this Makefile is for Linux, Mac and WSL. (Windows wasn't recorded: from the docs.)
- **Linux**: the same commands as the video. On Ubuntu or Debian, install `python3-venv` first.

## Cheat sheet

| | |
|---|---|
| up to date | the target is newer than all its prerequisites |
| Nothing to be done | nothing needed running (a target with no recipe) |
| see times | `ls -l`, `ls -lt` (newest first) |
| like a save | `touch file` |
| force it | `make -B`, or delete the output |
| no rebuild? | is the file you edited on the target's list? |

Practise: add `test_app.py` to the tarball (after the colon and on the `tar` line) and watch when make rebuilds.

Recorded with GNU make 4.4.1, Python 3.13 and pytest 8.3.4 on Alpine Linux (BusyBox sh); the whole Makefile was also run on a Mac (make 3.81, Python 3.9) off camera.

## Clean up

```bash
rm -rf .venv dist     # careful: rm -rf deletes without asking
cd ..
rm -r notes           # only if you're done with the project
```

Next: [What is .PHONY?](../make-phony/)
