# Git undo: reset vs revert vs restore: practice files

For the video [How to undo in Git: undo a commit, git add, or a changed file (reset vs revert vs restore)](https://youtu.be/DBMGUpv1XE8) (Git, zero to hero, video 2). Before it: [What is Git and GitHub? Your first commit](https://youtu.be/gydYFA07N0E) ([lab](../git-first-commit/)). Blog post: [ckthedevopsguy.com/blog/gtundo](https://ckthedevopsguy.com/blog/gtundo/).

Works the same on a Mac (Terminal), on Linux, and on Windows in **Git Bash**.

## Start: my-site from video 1

You need `my-site` as video 1 left it: `README.md`, `index.html`, `style.css`, and two commits. Go into it and check:

```bash
cd my-site
git log --oneline
```

You should see two lines, `Add a line to the README` on top and `First commit` below (your ids will differ).

### Skipped video 1, or deleted the folder?

Paste this to rebuild the same state from scratch. Put your own name and email in the first two lines (skip them if you already ran `git config` on this computer). If a `my-site` folder already exists here, delete it first with `rm -rf my-site`.

```bash
git config --global user.name "Your Name"
git config --global user.email "you@example.com"
mkdir my-site
cd my-site
echo "# My site" > README.md
echo "<h1>My site</h1>" > index.html
echo "h1 { color: tomato; }" > style.css
git init
git add .
git commit -m "First commit"
echo "Made with Git." >> README.md
git add README.md
git commit -m "Add a line to the README"
git log --oneline
```

The last line prints the two commits. If `git init` printed hint lines about `master`, your branch is called master instead of main: that's fine, everything below works the same.

The video opens with an extra commit, `Add contact page` (and a `contact.txt` file). You don't have it: watch the first minute, and start typing at "Undo changes to a file".

## Every undo from the video

```
git restore file                    # throw away an edit (gone for good: it was never committed)
git restore --staged file           # undo git add (the file stays on disk)
git reset --soft HEAD~1             # undo the last commit, keep its changes staged
git reset HEAD~1                    # undo the last commit, keep the changes in your files ("mixed")
git reset --hard HEAD~1             # undo the last commit AND its changes (dangerous)
git reflog                          # find a lost commit, then:
git reset --hard HEAD@{1}           # go back one move (PowerShell: "HEAD@{1}")
git revert HEAD                     # undo a pushed commit with a new commit (Vim: :wq and Enter)
git commit --amend -m "new message" # fix the last commit message (before you push)
```

Rule: not pushed = reset. Pushed = revert.

## Follow along, in this order

```
echo "Oops, wrong file." >> README.md
git status                          # modified: README.md
git restore README.md
cat README.md                       # # My site / Made with Git.  (oops line gone)
echo "API_KEY=abc123" > .env
git add .
git status                          # new file: .env
git restore --staged .env
git status                          # .env untracked again
echo ".env" > .gitignore            # already have a .gitignore? use >> instead
git status                          # only .gitignore untracked
git add .gitignore && git commit -m "Ignore .env"
echo "About me" > about.txt && git add about.txt && git commit -m "Add about page"
git reset HEAD~1
git status                          # about.txt untracked
git add about.txt && git commit -m "Add about page"
git reset HEAD-1                    # mistake on purpose: fatal: ambiguous argument 'HEAD-1'
git reset --hard HEAD~1             # HEAD is now at ... Ignore .env
ls                                  # no about.txt
git reflog                          # HEAD@{1}: commit: Add about page
git reset --hard HEAD@{1}           # HEAD is now at ... Add about page
ls                                  # about.txt is back
git revert HEAD                     # editor opens: :wq and Enter (nano: Ctrl+O, Enter, Ctrl+X)
git log --oneline                   # Revert "Add about page" on top, the old commit still there
ls                                  # no about.txt
echo "Hello" > hello.txt && git add hello.txt && git commit -m "Add helo page"
git commit --amend -m "Add hello page"
git log --oneline                   # Add hello page, typo gone
```

## Next

Git branches, coming soon. Keep `my-site` if you want to carry on with it.

## Clean up

From the folder that contains `my-site`:

```bash
rm -rf my-site
```

This deletes the practice files and their whole history (`.git` included). The `.env` file in it was only a fake key.
