# git push, pull and fetch: practice files

For the video [git push, pull and fetch explained: "failed to push some refs" fixed live](https://youtu.be/ucI37YCaAGY) (Git, zero to hero, video 4). Before it: [Git branches for beginners](https://youtu.be/O_r7qLlUDZI) ([lab](../git-branches/)). Blog post: [ckthedevopsguy.com/blog/gtremote](https://ckthedevopsguy.com/blog/gtremote/).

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

The video opens with the rejected push already set up. Watch the first minute, and start typing at "Push with no remote".

You also need an **empty** repository on GitHub (New repository, no README, .gitignore or licence). Copy its HTTPS address and use it wherever you see `URL` below.

## Every command from the video

```
git remote add origin URL                # connect (once)
git remote -v                            # check
git remote set-url origin URL            # fix the address
git push -u origin main                  # the first push (then plain git push / git pull)
git clone URL folder                     # copy a whole project
git fetch                                # download the news, change nothing
git status                               # ahead / behind / diverged (as of the last fetch)
git pull                                 # fetch + join the commits into your branch
git config --global pull.rebase false    # once: pull merges when both sides have commits
```

Push rejected (`! [rejected] ... (fetch first)`, `error: failed to push some refs`)? `git pull`, then `git push`. Never `git push --force` on shared work: it throws the other commits away.

## Follow along, in this order

```
git push                                 # fatal: No configured push destination.
git remote add origin URL
git remote -v                            # origin URL (fetch) / (push)
git remote add origin URL                # on purpose: error: remote origin already exists.
git push -u origin main                  # * [new branch] main -> main  (GitHub asks you to sign in: see below)
git status                               # Your branch is up to date with 'origin/main'.
cd .. && git clone URL teammate          # Cloning into 'teammate'...
cd teammate
git log --oneline
echo "Edited by my teammate." >> README.md && git commit -qam "Teammate edit"
git push
cd ../my-site
echo "<h1>Contact me</h1>" > contact.html && git add contact.html && git commit -qm "Add contact page"
git status                               # ahead by 1 commit (it doesn't know about the teammate)
git push                                 # ! [rejected] main -> main (fetch first)
git fetch
git status                               # have diverged, 1 and 1 different commits
git pull                                 # newer Git: fatal: Need to specify how to reconcile divergent branches.
git config --global pull.rebase false
git pull --no-edit                       # Merge made by the 'ort' strategy.  (without --no-edit: Vim opens, type :wq and Enter)
git log --oneline --graph
git push                                 # accepted
cd ../teammate
git fetch && git status                  # behind by 2 commits, and can be fast-forwarded.
git pull                                 # Fast-forward
cat contact.html
```

## Signing in to GitHub

On Windows a browser window opens. On Mac and Linux, Git asks for a username and password in the terminal: for the password, paste a GitHub personal access token (Settings, Developer settings, Personal access tokens), not your GitHub password. SSH keys are the other way, in a later video.
