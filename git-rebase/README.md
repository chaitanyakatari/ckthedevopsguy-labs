# git rebase vs merge: practice files

For the video [git rebase vs merge for beginners: the same branches joined both ways](https://youtu.be/VgqNGgZpKxA) (Git, zero to hero, video 6). Before it: [How to resolve a Git merge conflict](https://youtu.be/qk4PQYrF4WA) ([lab](../git-merge/)). Blog post: [ckthedevopsguy.com/blog/gtrebase](https://ckthedevopsguy.com/blog/gtrebase/).

Works the same on a Mac (Terminal), on Linux, and on Windows in **Git Bash**. No server needed.

## Start: two branches that have split

Paste this to make a `rebase-site` folder where `main` and `contact` each have commits the other doesn't. Skip the two `git config` lines if you already set your name and email.

```bash
git config --global user.name "Your Name"
git config --global user.email "you@example.com"
mkdir rebase-site && cd rebase-site
echo "# My site" > README.md && echo "<h1>My site</h1>" > index.html && echo "h1 { color: tomato; }" > style.css
git init -b main && git add . && git commit -m "First commit"
echo "Made with Git." >> README.md && git commit -am "Add a line to the README"
git switch -c contact && echo "<h1>Contact me</h1>" > contact.html && git add contact.html && git commit -m "Add contact page"
echo "<p>Email me</p>" >> contact.html && git commit -am "Add email line"
git switch main && echo "footer { color: gray; }" >> style.css && git commit -am "Grey footer"
git switch contact
git log --oneline --graph --all
```

The video tries the merge way first and then the rebase way **on the same start**. To do both, run the block above once, try the merge, then delete the folder (`cd .. && rm -rf rebase-site`) and run it again for the rebase.

## Every command from the video

```
git log --oneline --graph --all          # see every branch
git switch main && git merge contact --no-edit   # the merge way: a merge commit joins the two lines
git switch contact && git rebase main    # the rebase way: your commits replayed on top of main (new IDs)
git switch main && git merge contact     # then main fast-forwards
git branch -d contact
git add file && git rebase --continue    # after fixing a conflict (your editor opens: Vim :wq, nano Ctrl+X)
git rebase --skip                        # drop the commit that conflicted
git rebase --abort                       # cancel the whole rebase
```

## The rebase conflict, in order

```
git switch -c blue
echo "<h1>My blue site</h1>" > index.html && git commit -qam "Blue title"
git switch main
echo "<h1>My new site</h1>" > index.html && git commit -qam "New title"
git switch blue && git rebase main       # CONFLICT (content) ... error: could not apply ... Blue title
git status                               # interactive rebase in progress (shown for every rebase)
cat index.html                           # during a rebase, HEAD (top) is main's version; the bottom is your commit
git rebase --abort
git status                               # back on blue, nothing to commit
git rebase main                          # the same conflict
echo "<h1>My new blue site</h1>" > index.html && git add index.html
git rebase --continue                    # Successfully rebased and updated refs/heads/blue.
git log --oneline
```

## The golden rule

Only rebase commits nobody else has: your own branch, before you push it. Don't rebase `main`, or a branch a teammate already pulled. Shared branch and you want main's changes? `git merge main` into it instead.
