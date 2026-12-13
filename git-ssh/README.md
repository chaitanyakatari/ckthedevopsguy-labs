# Git SSH keys: practice files

For the video [Git SSH keys for beginners: Permission denied (publickey) fixed live](https://youtu.be/-5xqrNS_WJc) (Git, zero to hero, video 7). Before it: [git rebase vs merge](https://youtu.be/VgqNGgZpKxA) ([lab](../git-rebase/)). Blog post: [ckthedevopsguy.com/blog/gtssh](https://ckthedevopsguy.com/blog/gtssh/).

Works the same on a Mac (Terminal), on Linux, and on Windows in **Git Bash** (it has its own `ssh` and `ssh-keygen`).

## Start

You need a project with at least one commit (for example `my-site` from [video 1](../git-first-commit/)) and an **empty** repository on GitHub. In the video the server is a test lab called `gitserver`; on GitHub use `github.com` and the address `git@github.com:YOU/REPO.git`.

## Every command from the video

```
git remote -v                                   # which address does this project use?
ls ~/.ssh                                       # any keys yet? ("No such file or directory" = none)
git push -u origin main                         # no key: Permission denied (publickey)
ssh-keygen -t ed25519 -C "you@example.com"      # make a key (Enter for the default file)
cat ~/.ssh/id_ed25519.pub                       # copy THIS line into GitHub: Settings, SSH and GPG keys, New SSH key
ssh -T git@github.com                           # first time: type yes. Then "Hi YOU! You've successfully authenticated..."
git push -u origin main                         # works, no password
```

Never paste or share `~/.ssh/id_ed25519` (no `.pub`): that's the private half.

## The errors from the video

| You see | Why | Fix |
|---|---|---|
| `Permission denied (publickey).` + `Could not read from remote repository.` | no key, or the key isn't on GitHub | make a key, add the `.pub` to GitHub, test with `ssh -T` |
| `WARNING: UNPROTECTED PRIVATE KEY FILE!` / `Permissions 0644 ... are too open` | others can read your private key, so ssh ignores it | `chmod 600 ~/.ssh/id_ed25519` |
| asked to sign in although your key works | the remote is an `https://` address: SSH keys are never used for it | `git remote set-url origin git@github.com:YOU/REPO.git` |
| `Are you sure you want to continue connecting (yes/no/[fingerprint])?` | first connection to this server | type `yes` (it's remembered in `~/.ssh/known_hosts`) |
| `REMOTE HOST IDENTIFICATION HAS CHANGED` / `Host key verification failed` | the server's fingerprint differs from the remembered one | compare with GitHub's published fingerprints, then `ssh-keygen -R github.com` |
| a key with its own name (`~/.ssh/work_key`) isn't used | ssh only tries the default names | add to `~/.ssh/config`: `Host github.com` and, indented below, `IdentityFile ~/.ssh/work_key` |

`ssh -vT git@github.com` shows which keys ssh offers, if you're stuck.

Windows' own OpenSSH (PowerShell) can also show "too open": fix the private key file's permissions in Properties, Security, so only your user can read it.
