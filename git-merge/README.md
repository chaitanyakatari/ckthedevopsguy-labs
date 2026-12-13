# git merge and merge conflicts: practice files

For the video [How to resolve a Git merge conflict (and git merge --abort), for beginners](https://youtu.be/qk4PQYrF4WA) (Git, zero to hero, video 5). Before it: [git push, pull and fetch](https://youtu.be/ucI37YCaAGY) ([lab](../git-remote/)). Blog post: [ckthedevopsguy.com/blog/gtmerge](https://ckthedevopsguy.com/blog/gtmerge/).

Works the same on a Mac (Terminal), on Linux, and on Windows in **Git Bash**. No server needed: everything happens in one folder.

## Start: a folder with two commits on main

Any project with two commits on `main` works, such as `my-site` from video 1. To start fresh, paste this (it makes a new `merge-site` folder). Skip the two `git config` lines if you already set your name and email on this computer.

```bash
git config --global user.name "Your Name"
git config --global user.email "you@example.com"
mkdir merge-site && cd merge-site
echo "# My site" > README.md && echo "<h1>My site</h1>" > index.html && echo "h1 { color: tomato; }" > style.css
git init -b main && git add . && git commit -m "First commit"
echo "Made with Git." >> README.md && git commit -am "Add a line to the README"
git log --oneline
```

The last line prints two commits. (`git init -b` needs Git 2.28 or newer; on an older Git, drop `-b main` and use `master` wherever this page says `main`.)

## Every command from the video

```
git switch main                          # stand on the branch that receives the merge
git merge branch-name                    # merge (add --no-edit to skip the message editor)
git log --oneline --graph                # see the result
git status                               # during a conflict: which files are both modified
git add file && git commit --no-edit     # finish after fixing the file
git merge --abort                        # cancel the merge, back to before it
git branch -d branch-name                # tidy up a merged branch
```

## Follow along, in this order

```
git switch -c about
echo "<h1>About me</h1>" > about.html && git add about.html && git commit -qm "Add about page"
git switch main
git merge about                          # Fast-forward
git branch -d about                      # Deleted branch about

git switch -c footer
echo "footer { color: gray; }" >> style.css && git commit -qam "Grey footer"
git switch main
echo "Hello from main." >> README.md && git commit -qam "Say hello"
git merge footer --no-edit               # Merge made by the 'ort' strategy.  (without --no-edit: in Vim type :wq and Enter; in nano Ctrl+X)
git log --oneline --graph                # two lines joined by Merge branch 'footer'

git switch -c blue
echo "<h1>My blue site</h1>" > index.html && git commit -qam "Blue title"
git switch main
echo "<h1>My new site</h1>" > index.html && git commit -qam "New title"
git merge blue                           # CONFLICT (content): Merge conflict in index.html
git status                               # You have unmerged paths. / both modified: index.html
cat index.html                           # the conflict markers
git commit                               # error: Committing is not possible because you have unmerged files.
git merge --abort
git status                               # nothing to commit, working tree clean

git merge blue                           # the same conflict again
echo "<h1>My new blue site</h1>" > index.html
git add index.html
git status                               # All conflicts fixed but you are still merging.
git commit --no-edit                     # Merge branch 'blue'
git log --oneline --graph
git branch -d blue footer
```

## Reading the markers

```
<<<<<<< HEAD
<h1>My new site</h1>          <- your branch (main)
=======
<h1>My blue site</h1>         <- the other branch (blue)
>>>>>>> blue
```

Keep the text you want (one side, the other, or a mix) and delete all three marker lines. In VS Code, the Accept Current / Accept Incoming / Accept Both buttons above the conflict do this for you.

## Other merge errors

- `error: Your local changes to the following files would be overwritten by merge:`: commit (or undo) your changes first, then merge.
- `merge: bleu - not something we can merge`: a typo in the branch name. Check with `git branch`.
- `error: Merging is not possible because you have unmerged files.`: a conflict is still open. Fix and commit, or `git merge --abort`.
- `fatal: There is no merge to abort (MERGE_HEAD missing).`: no merge is in progress.
