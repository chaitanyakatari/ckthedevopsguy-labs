# What is Git and GitHub? Your first commit: practice files

For the video [What is Git and GitHub? Git for beginners: your first commit, step by step](https://youtu.be/gydYFA07N0E) (Git, zero to hero, video 1). Blog post: [ckthedevopsguy.com/blog/gtwhat](https://ckthedevopsguy.com/blog/gtwhat/).

Works the same on a Mac (Terminal), on Linux, and on Windows in **Git Bash** (comes with Git for Windows; paste with Shift+Insert or a right click, not Ctrl+V). Check Git is installed first: `git --version`.

## Make the practice folder

Paste this, then press Enter. It makes `my-site` in the folder you're in (your home folder is fine) and moves you into it:

```bash
mkdir my-site
cd my-site
echo "# My site" > README.md
echo "<h1>My site</h1>" > index.html
echo "h1 { color: tomato; }" > style.css
```

`ls` should show `README.md`, `index.html` and `style.css`. No repository yet: `git status` answers `fatal: not a git repository`, as in the video.

## Tell Git who you are (once per computer)

Use your own name and email (on GitHub later, the same email or GitHub's no-reply address):

```bash
git config --global user.name "Your Name"
git config --global user.email "you@example.com"
```

Silence means it worked. `git config --global --list` shows both.

## Follow along, in this order

```
git status                      # fatal: not a git repository
git init                        # Initialized empty Git repository in .../my-site/.git/
ls -a                           # . .. .git README.md index.html style.css
git status                      # On branch main (or master), No commits yet, 3 untracked files
git commit -m "First commit"    # nothing added to commit but untracked files present
git add index.htm               # fatal: pathspec 'index.htm' did not match any files
git add index.html              # tip: type "git add ind" and press Tab
git status                      # index.html under "Changes to be committed"
git add .
git status                      # all three are new files, staged
git commit -m "First commit"    # (root-commit) ... 3 files changed, 3 insertions(+)
git status                      # nothing to commit, working tree clean
git log                         # press q if it waits
echo "Made with Git." >> README.md
git status                      # modified: README.md
git diff                        # +Made with Git.
git add README.md
git commit                      # opens Vim: i, type "Add a line to the README", Escape, :wq, Enter
git log --oneline               # two commits
```

Stuck in Vim? Escape, then `:wq` and Enter to save, or `:q!` and Enter to cancel. Prefer nano: `git config --global core.editor nano`.

## Keep it for the next video

The next video, [Git undo](../git-undo/), starts from this `my-site` folder with its two commits (First commit, Add a line to the README). Keep it.

## Clean up (when you are done with the course)

From the folder that contains `my-site`:

```bash
rm -rf my-site
```

`-f` is needed because Git marks its stored files read-only. This deletes the files and the whole history in `.git`. The identity you set stays in your global Git settings, which is what you want for real projects.
