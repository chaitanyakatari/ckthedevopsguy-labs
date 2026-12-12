# Git branches for beginners: practice files

For the video [Git branches for beginners: create, switch, rename, delete (local and remote)](https://youtu.be/O_r7qLlUDZI) (Git, zero to hero, video 3). Before it: [How to undo in Git](https://youtu.be/DBMGUpv1XE8) ([lab](../git-undo/)). Blog post: [ckthedevopsguy.com/blog/gtbranch](https://ckthedevopsguy.com/blog/gtbranch/).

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

The video opens with a quick `try-blue` branch. You don't need it: watch the first minute, and start typing at "See your branches".

## Every branch command from the video

```
git branch                       # list branches (* = the one you're on); -a: with the server's
git branch name                  # create a branch (doesn't switch)
git switch name                  # switch to it
git switch -c name               # create and switch (old way: git checkout -b name)
git branch -m old new            # rename (on the branch itself: git branch -m new)
git branch -d name               # delete (refuses if not merged)
git branch -D name               # delete anyway
git push -u origin name          # push a new branch and link it (upstream)
git push origin --delete name    # delete the branch on the server
```

## Follow along, in this order

```
git branch                       # * main
git log --oneline                # (HEAD -> main)
git branch contact
git branch                       # contact, * main  (creating doesn't switch)
git switch contact               # Switched to branch 'contact'
echo "Contact: hello" > contact.txt && git add contact.txt && git commit -m "Add contact page"
git log --oneline                # (HEAD -> contact) on the new commit, main one back
git switch main
ls                               # no contact.txt (it's on the contact branch)
git switch contact
ls                               # contact.txt is back
git switch main
git switch -c about              # Switched to a new branch 'about'
git switch contakt               # typo on purpose: fatal: invalid reference: contakt
git checkout contakt             # error: pathspec 'contakt' did not match any file(s) known to git
git switch main
echo "Work in progress" >> README.md
git switch about                 # M README.md: uncommitted edits follow you
git restore README.md
git switch main
git branch -m about about-page
git branch                       # about-page
git branch -d about-page         # Deleted branch about-page (was ...)
git branch -d contact            # error: the branch 'contact' is not fully merged
```

## On a Git server (needs a remote called origin)

The video pushes to a Git server running on the same Mac. Connecting your own project to GitHub is the next video; come back to this part then.

```
git push -u origin main          # * [new branch] main -> main
git switch contact && git push   # fatal: The current branch contact has no upstream branch.
git push -u origin contact       # * [new branch] contact -> contact
git branch -a                    # remotes/origin/contact, remotes/origin/main
git push origin --delete contact # - [deleted] contact
git branch -a                    # only remotes/origin/main left
git switch main && git branch -D contact   # Deleted branch contact (was ...)
```

Deleted a branch by mistake? `git branch name id` with the id from the `(was ...)` line brings it back, or find it in `git reflog`.
