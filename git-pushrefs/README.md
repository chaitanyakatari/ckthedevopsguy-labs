# git push rejected: failed to push some refs, practice files

For the video [git push rejected (non-fast-forward)? The word in brackets tells you why: 5 causes, fixed live](https://youtu.be/wERxdqBJtF0) (Git, zero to hero, video 9). Before it: [Git detached HEAD explained](https://youtu.be/eOPRkDH6SRc) ([lab](../git-detached/)). The basics of push, pull and fetch: [video 4](https://youtu.be/ucI37YCaAGY) ([lab](../git-remote/)).

`error: failed to push some refs` has several causes, and the word in brackets tells you which one you have. The video makes five of them happen and fixes each: `(fetch first)`, `(non-fast-forward)` after an amend, `(stale info)` from `--force-with-lease`, `[remote rejected]` on a protected branch, and `src refspec main does not match any`. Recorded on a Mac with Git 2.54.0, against a practice Git server (Gitea). GitHub prints the same messages.

Works the same on a Mac (Terminal), on Linux, and on Windows in **Git Bash**.

## Setup: a practice server on your own computer

You don't need GitHub or an account for this one. A **bare repository** is a Git server in a folder: you push to it and pull from it like you would with GitHub, and everything stays in `~/push-practice`. No passwords and no SSH keys are involved.

Put your own name and email in the first two lines (skip them if you already ran `git config` on this computer). If `~/push-practice` already exists, delete it first with `rm -rf ~/push-practice`.

```bash
git config --global user.name "Your Name"
git config --global user.email "you@example.com"
mkdir ~/push-practice && cd ~/push-practice
git init --bare -b main push-site.git
git init --bare -b main old-site.git
mkdir push-site && cd push-site
echo "# My site" > README.md && echo "<h1>My site</h1>" > index.html && echo "h1 { color: tomato; }" > style.css
git init -b main && git add . && git commit -m "First commit"
echo "Made with Git." >> README.md && git commit -am "Add a line to the README"
git remote add origin ~/push-practice/push-site.git
git push -u origin main
cd ..
mkdir old-site && cd old-site
echo "# Old site" > README.md
git init -b master
git remote add origin ~/push-practice/old-site.git
cd ../push-site
```

You end up in `push-site`: two commits, pushed to the practice server `push-site.git`, the same start as the video. `old-site` has a README, **no commits**, a branch called `master`, and its own empty server `old-site.git`: that's for cause 5. `git init -b` needs Git 2.28 or newer.

Where the video's server says `To http://localhost:3006/...`, yours says `To` and the path of the `.git` folder. The rejections, brackets and hints are the same.

The video opens with cause 2 already set up. Watch the first minute, and start typing at "(fetch first)".

### Using GitHub instead

Use a project that's already on GitHub, pushed once, and in the clone command below put its address instead of `~/push-practice/push-site.git`. For cause 4, protect `main` in the repository's Settings, Branches (GitHub then says `protected branch update failed`). For cause 5, use a new empty GitHub repository.

## Follow along, in this order

**1. (fetch first): the server has commits you don't**

```
git log --oneline                          # (HEAD -> main, origin/main) Add a line to the README
cd .. && git clone ~/push-practice/push-site.git push-teammate    # Cloning into 'push-teammate'...  (the teammate's laptop)
cd push-teammate
echo "Edited by my teammate." >> README.md && git commit -qam "Teammate edit" && git push -q
cd ../push-site
echo "<h1>Contact me</h1>" > contact.html && git add contact.html && git commit -qm "Add contact page"
git push                                   # ! [rejected]        main -> main (fetch first)
                                           # error: failed to push some refs to ...
git pull --rebase                          # Successfully rebased and updated refs/heads/main.
git push                                   # main -> main
```

**2. (non-fast-forward): you rewrote a commit you had already pushed**

```
git switch -c about                        # Switched to a new branch 'about'
echo "<h1>About me</h1>" > about.html && git add about.html && git commit -qm "Add about pge"
git push -u origin about                   # * [new branch]      about -> about
git commit --amend -m "Add about page"     # a new commit replaces the one with the typo
git push                                   # ! [rejected]        about -> about (non-fast-forward)
git status                                 # Your branch and 'origin/about' have diverged, and have 1 and 1 different commits each
git push --force-with-lease                # + ... about -> about (forced update)   (only on your own branch, never on main)
```

**3. (stale info): someone pushed since you last looked**

```
cd ../push-teammate
git pull -q && git switch about            # Switched to a new branch 'about'
echo "<p>Hi</p>" >> about.html && git commit -qam "Add a greeting" && git push -q
cd ../push-site
git commit --amend -m "Add the about page"
git push --force-with-lease                # ! [rejected]        about -> about (stale info)
git pull --rebase                          # warning: skipped previously applied commit ... / Successfully rebased and updated refs/heads/about.
git log --oneline -3                       # Add a greeting on top: the teammate's work is safe
```

Plain `git push --force` would have deleted the teammate's greeting without a word. Ignore the two `hint:` lines after "skipped previously applied commit": they're just advice.

**4. [remote rejected]: a protected branch**

The video's server has a "protect main" setting. On your practice server, a small **pre-receive hook** does the same job: a script the server runs before it accepts a push. This one refuses every push to `main`. Paste it from the `push-site` folder:

```bash
cat > ~/push-practice/push-site.git/hooks/pre-receive <<'HOOK'
#!/bin/sh
# Practice "protected branch": refuse every push to main
while read old new ref; do
  if [ "$ref" = "refs/heads/main" ]; then
    echo "error: Not allowed to push to protected branch main"
    exit 1
  fi
done
HOOK
chmod +x ~/push-practice/push-site.git/hooks/pre-receive
```

Then:

```
git switch main
echo "h1 { color: grey; }" > style.css && git commit -qam "Grey title"
git push                                   # remote: error: Not allowed to push to protected branch main
                                           # ! [remote rejected] main -> main (pre-receive hook declined)
git switch -c grey-title && git push -u origin grey-title    # * [new branch]      grey-title -> grey-title
```

On GitHub you would now open a pull request from `grey-title` (the video's server prints a "Create a new pull request" link; a bare repository doesn't). Pulling won't fix a `[remote rejected]`.

**5. src refspec main does not match any: nothing called main to send**

```
cd ../old-site
git push -u origin main                    # error: src refspec main does not match any
git status                                 # On branch master / No commits yet
git add . && git commit -qm "First commit"
git branch -M main                         # rename master to main
git push -u origin main                    # * [new branch]      main -> main
```

## Cheat sheet: read the word in brackets

| You see | Why | Fix |
|---|---|---|
| `! [rejected] ... (fetch first)` | the server has commits you don't | `git pull --rebase`, then `git push` |
| `! [rejected] ... (non-fast-forward)` | usually you rewrote commits you had already pushed (amend, rebase) | on your own branch: `git push --force-with-lease` |
| `! [rejected] ... (stale info)` | `--force-with-lease` stopped you: someone pushed since you last fetched | `git pull --rebase`, then `--force-with-lease` again. Never plain `--force` |
| `! [remote rejected] ... (pre-receive hook declined)` | a server rule, like a protected `main` (GitHub: `protected branch update failed`) | push a new branch and open a pull request |
| `error: src refspec main does not match any` | no branch called `main` in your folder: no commits yet, or it's still called `master` | commit first, then `git branch -M main` |

Other messages from the video: `403` (that account can't write to the project: check the account, and that you were added), a file over 100 MB (GitHub rejects the whole push: remove it from every commit that has it, use Git LFS for big files), `(already exists)` for a tag (pick a new tag name), and `Everything up-to-date` (not an error: nothing new to push, usually you forgot to commit).

## Clean up

```bash
cd ~
rm -rf ~/push-practice
```

This deletes the practice server, both projects and the teammate's copy.
