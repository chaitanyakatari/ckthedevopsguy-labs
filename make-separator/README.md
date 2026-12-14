# missing separator: the broken Makefile and the fix

For the video [Makefile:2: \*\*\* missing separator. Stop. Tabs vs spaces, fixed for good](https://youtu.be/RtQKID4FrsM) (Makefile, zero to hero, video 2). Blog post with the real screens: [ckthedevopsguy.com/blog/mkseparator/](https://ckthedevopsguy.com/blog/mkseparator/)

Files:

- [`Makefile`](Makefile): **broken on purpose**, as in the video. Line 2 (`@echo "Hello from make"`) is indented with 4 spaces instead of a TAB.
- [`Makefile.fixed`](Makefile.fixed): the same file with a real TAB on line 2 (identical to [`../make-first/Makefile`](../make-first/Makefile)).

The whitespace is the whole point, so [`.gitattributes`](.gitattributes) tells Git not to touch either file. Don't copy them from the GitHub web page (a paste can turn tabs into spaces): clone the repo or use the **Download raw file** button.

## See the error

```bash
cd make-separator
make               # Makefile:2: *** missing separator.  Stop.
make test          # the same: make reads the whole file before it runs anything
echo $?            # 2
make -f Makefile.fixed hello   # Hello from make
```

`make run` and `make test` with the fixed file also need `app.py` and `test_app.py`: copy them from [`../make-first/`](../make-first/).

## See tabs and spaces

```bash
cat -A Makefile    # Linux and WSL
cat -et Makefile   # Mac (its cat has no -A); also works on Linux
```

`^I` is a TAB, `$` is the end of a line. In the broken file, line 2 has no `^I`:

```
hello:$
    @echo "Hello from make"$
$
test:$
^Ipython3 -m unittest$
```

In `Makefile.fixed`, line 2 reads `^I@echo "Hello from make"$`.

If every indented line already starts with `^I` and you still get the error, check that each target line has its colon: `hello` without `:` gives the same `missing separator`.

## Fix it

Delete the spaces at the start of the line make names, and type one TAB. In vim:

1. `vim Makefile`, then `:set list` and Enter to see `^I` and `$`.
2. Go to line 2 (`:2` and Enter), press `x` four times.
3. `i`, Tab, Escape. Still no `^I`? Your vim has `expandtab` on: check with `:set expandtab?`. Press `u`, run `:set noexpandtab`, then `i`, Tab, Escape again.
4. `:wq`, then `make`: `Hello from make`.

Stuck in vim? Escape, then `:q!` and Enter quits without saving.

## Stop it coming back

**vim.** If `~/.vimrc` has `set expandtab` (a common Python setup), keep it and add one line, so vim's Makefile settings switch `expandtab` off in Makefiles only:

```bash
cp ~/.vimrc ~/.vimrc.bak                          # optional backup
echo 'filetype plugin indent on' >> ~/.vimrc      # two > signs: append, don't overwrite
```

Open a Makefile and `:set expandtab?` now says `noexpandtab`; Python files keep `expandtab`. No `~/.vimrc`, or no `expandtab` in it? Leave it alone: your vim already types tabs in Makefiles.

**VS Code.** New Makefiles get real tabs. If the file already has space-indented lines, VS Code follows them: click **Spaces** in the status bar and choose **Convert Indentation to Tabs**.

**nano.** Tab types a real TAB, unless your `nanorc` has `set tabstospaces` (or nano was started with `-E`).

**Windows.** In WSL everything above is the same. In Notepad++, View, Show Symbol, Show All Characters shows tabs as arrows and spaces as dots.

**Copy-paste** from web pages and chats often turns tabs into spaces. Run `cat -A` (Mac: `cat -et`) after every paste.

## The cousin error

`Makefile:1: *** recipe commences before first target.  Stop.` (Mac make 3.81: `commands commence before first target`) means a TAB line sits above every target: usually the target line above it was deleted. Put `hello:` back at the left edge, above the recipe line.

Recorded with GNU make 4.4.1 and vim 9.2 on Alpine Linux; the Mac (make 3.81, vim 9.1) was checked off camera. With 8 or more spaces, make adds a hint: `did you mean TAB instead of 8 spaces?`.
