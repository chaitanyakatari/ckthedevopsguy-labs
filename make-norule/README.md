# No rule to make target: the files, with the typo on purpose

For the video [make: \*\*\* No rule to make target: what it means, and every common cause](https://youtu.be/HDeM8HO3dNs) (Makefile, zero to hero, video 3).

The video reads the error `No rule to make target 'utlis.py', needed by 'test'.` piece by piece, shows where the name comes from (the prerequisites after the colon on the `test` line), then breaks and fixes its five usual causes.

Files:

- [`Makefile`](Makefile): **broken on purpose**, as in the video. The `test` line says `utlis.py` (two letters swapped) instead of `utils.py`. Each indented line starts with one TAB.
- [`app.py`](app.py) and [`test_app.py`](test_app.py): the notes project from the earlier videos. `app.py` now imports `tidy()` from `utils.py`.
- [`utils.py`](utils.py): the one new file.

The tabs in the Makefile matter, so [`.gitattributes`](.gitattributes) tells Git not to touch it. Don't copy it from the GitHub web page (a paste can turn tabs into spaces): clone the repo or use the **Download raw file** button.

## Set up

You need make: [`../make-first/`](../make-first/) shows how to install it on Linux, Mac and Windows (WSL).

```bash
mkdir notes
cd notes
# save Makefile, app.py, utils.py and test_app.py here
ls
```

## The error

```bash
make test
```

```
make: *** No rule to make target 'utlis.py', needed by 'test'.  Stop.
```

```bash
make         # Hello from make: plain make runs hello, which has no prerequisites
cat Makefile # the test line: test: app.py utlis.py test_app.py
ls           # app.py  test_app.py  utils.py   (utils, not utlis)
```

How to read it:

- `'utlis.py'`: the thing make couldn't find, or build.
- `needed by 'test'`: who wanted it. The file is on the `test` line, after the colon.
- `No rule`: there's no file with that name here, and no recipe in the Makefile that could make it.
- No `needed by` part? Then it's usually the name you typed yourself, after `make`.
- `Stop.`: make gave up right there.

The names after the colon are the target's **prerequisites**: what it needs before its recipe runs. A file that's there is fine. The name of another target makes make run that target first. Neither: `No rule to make target`. Fix the name, don't delete the list: the next video uses it to decide what to rebuild.

## Cause 1: a misspelt file name (fix it in nano)

```bash
nano Makefile
```

1. Ctrl+W (Control, even on a Mac; newer nano shows it as `^F` at the bottom: both keys search), type `utlis`, Enter.
2. Ctrl+D five times deletes the five letters under the cursor.
3. Type `utils`.
4. Ctrl+O, Enter saves (`Wrote 10 lines`). Ctrl+X closes nano.

Made a mess? Ctrl+X, then N, leaves without saving.

```bash
make test    # python3 -m unittest ... Ran 1 test ... OK
```

## Cause 2: a typo or the wrong capitals in the target you typed

```bash
make tset    # make: *** No rule to make target 'tset'.  Stop.
make Test    # make: *** No rule to make target 'Test'.  Stop.
```

No `needed by`: nothing in the Makefile asked for it, you did. Target names are case sensitive. Type it exactly as the Makefile spells it. Every name at the left edge of the Makefile, before a colon, is a target you can run.

## Cause 3: the wrong folder

```bash
cd ..
make test            # make: *** No rule to make target 'test'.  Stop.
ls                   # no Makefile here, only the notes folder
make -C notes test   # make goes into notes, runs the tests, comes back
cd notes
```

`make -C notes test` prints `make: Entering directory '.../notes'` before the tests and `make: Leaving directory '.../notes'` after. Plain `make` in a folder with no Makefile says `make: *** No targets specified and no makefile found.  Stop.`: the same cause, the same fix.

## Cause 4: Makefile.txt and other wrong names

```bash
mv Makefile Makefile.txt        # break it on purpose, the way Notepad saves it
make test                       # make: *** No rule to make target 'test'.  Stop.
ls                              # Makefile.txt
make -f Makefile.txt test       # works, but you'd type -f every time
mv Makefile.txt Makefile        # the real fix
make test
```

make looks for exactly three names: `GNUmakefile`, `makefile` and `Makefile`. `MakeFile` (capital F) isn't found either, not even on a Mac.

## Cause 5: a file that was renamed or deleted

Rename `utils.py` and update the import, as a teammate might:

```bash
mv utils.py helpers.py
sed -i 's/^from utils import/from helpers import/' app.py     # Mac: sed -i '' 's/^from utils import/from helpers import/' app.py
make test       # make: *** No rule to make target 'utils.py', needed by 'test'.  Stop.
ls              # helpers.py, no utils.py
```

(Or open `app.py` in nano and change `from utils import tidy` to `from helpers import tidy` by hand.)

Fix the Makefile: `nano Makefile`, Ctrl+W, `utils`, Enter, Ctrl+D five times, type `helpers`, Ctrl+O, Enter, Ctrl+X. The test line now reads `test: app.py helpers.py test_app.py`.

```bash
make test       # OK
```

Deleted by mistake instead? Bring the file back (for example with `git restore`). Whenever you rename or delete a file, search the Makefile for its old name.

## The same error in a C project

With a rule like `foo.o: foo.c foo.h`, a missing or misspelt `foo.c` gives `No rule to make target 'foo.c', needed by 'foo.o'.`, and a missing header gives the same with `foo.h`. If your build writes those header lists into `.d` files, delete them (or `make clean`) and build again. Sources in a folder? Write the path in the rule: `src/foo.c`. (Shown on a card in the video, checked off camera.)

## On a Mac, and on Windows

- **Mac**: Apple's make 3.81 prints the name between a backtick and a straight quote: ``make: *** No rule to make target `utlis.py', needed by `test'.  Stop.`` Otherwise the messages are the same, word for word. `make -C` works, without the `Entering directory` lines. `MakeFile` isn't found there either.
- **Windows**: in WSL, everything is the same as in the video. In Notepad, set **Save as type** to **All files**, or it adds `.txt`. To see file name extensions: Windows 11 File Explorer, View, Show, File name extensions; Windows 10, a tick box on the View tab. (Windows wasn't recorded: from the docs.)
- **Linux**: the same commands and messages as the video.

## Cheat sheet

| You see | Do this |
|---|---|
| `needed by 'X'` | a file on X's line is misspelt or missing |
| no `needed by` | check what you typed, or `cat Makefile` |
| wrong folder | `cd` to the Makefile, or `make -C folder target` |
| `Makefile.txt` | rename it to `Makefile` (or `make -f`) |
| renamed file | put the new name in the Makefile |
| first check | `ls`: is the file really there, with exactly that name? |

Recorded with GNU make 4.4.1 and nano 9.3 on Alpine Linux (BusyBox sh) with Python 3.13; every case was also run on a Mac (make 3.81) off camera.

## Clean up

```bash
cd ..
rm -r notes
```

Keep it if you're going on to the next video: [`../make-uptodate/`](../make-uptodate/) uses the same project.
