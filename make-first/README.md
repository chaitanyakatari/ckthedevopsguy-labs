# Your first Makefile: the project files

For the video [Makefile for beginners: one word to build, test and run your project](https://youtu.be/paeepMmHOgc) (Makefile, zero to hero, video 1). Blog post with the real screens: [ckthedevopsguy.com/blog/mkfirst/](https://ckthedevopsguy.com/blog/mkfirst/)

Files:

- [`app.py`](app.py) and [`test_app.py`](test_app.py): the tiny Python project the video starts from. Save them into a folder called `notes`.
- [`Makefile`](Makefile): the finished Makefile from the end of the video (`hello`, `test` and `run`). Better: write it yourself in nano as the video does, that's the point. Each indented line starts with one TAB, not spaces.

```bash
mkdir notes
cd notes
# save app.py and test_app.py here
python3 app.py
python3 -m unittest
make --version     # make: not found? Install it first (below)
make hello
make test
make run
```

Install make:

- **Linux**: Ubuntu, Debian and WSL `sudo apt install make`; Alpine `apk add make`; Fedora `sudo dnf install make`.
- **Mac**: `xcode-select --install` gives you make 3.81. It runs everything in this folder.
- **Windows**: use WSL (the Ubuntu app) and the Linux line above.

The video uses GNU make 4.4.1 and Python 3.13. Check yours with `make --version` and `python3 --version`.

**Errors from the video:** `make: not found`: make isn't installed. `No targets specified and no makefile found`: there is no file called `Makefile` in this folder. `missing separator`: a recipe line starts with spaces, not a TAB.

## Clean up

```bash
cd ..
rm -r notes
```
