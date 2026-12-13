# SSH for beginners: log in to a real server (a container on your laptop) with a key

For the video [SSH for beginners: log in to a server with a key, not a password](https://youtu.be/ePiMCSEu0mU) (SSH, zero to hero, video 1). Blog post with the real output: [ckthedevopsguy.com/blog/ssfirst/](https://ckthedevopsguy.com/blog/ssfirst/)

The practice server is a small Debian Linux with OpenSSH, running in Docker on your own
computer. It has one user, `ck`, with the practice password `practice`. Never use a password like that on a real server.

## What you need

- A terminal: Terminal on a Mac, PowerShell on Windows, any terminal on Linux.
- Docker Desktop (Mac, Windows) or Docker Engine (Linux), running.
- `ssh` is already built in on Mac, Windows 10 and 11, and Linux. Check with `ssh -V`.
  On Windows, if `ssh` is not recognised: Settings, System, Optional features, add **OpenSSH Client**.

## 1. Build the practice server (once)

Make a new folder, save the [`Dockerfile`](Dockerfile) from this folder in it (on Windows, make sure the name is
`Dockerfile`, not `Dockerfile.txt`), open your terminal in that folder, then:

```
docker build -t ssh-server .
```

## 2. Start it

```
docker run -d --name server --hostname server -p 127.0.0.1:2222:22 ssh-server
```

Port 2222 on your computer goes to port 22 (SSH) inside the container. `127.0.0.1:` means only your own computer can reach it, not others on your Wi-Fi. Check it's listening:

```
docker logs server
```

## 3. Log in with the password

```
ssh -p 2222 ck@localhost
```

The first time, check the fingerprint and type the whole word `yes`. To see the server's fingerprint:

```
docker exec server ssh-keygen -lf /etc/ssh/ssh_host_ed25519_key.pub
```

The password is `practice`. Nothing shows while you type it: that's normal. Leave with `exit` (or Ctrl+D).

## 4. Make a key and put it on the server

```
ssh-keygen -t ed25519
```

Press Enter three times (default file, no passphrase for this practice). If it says `Overwrite (y/n)?`, you already
have a key: type `n` and use the one you have.

Mac and Linux:

```
ssh-copy-id -p 2222 ck@localhost
```

Windows PowerShell (there is no `ssh-copy-id`), one line:

```
type $env:USERPROFILE\.ssh\id_ed25519.pub | ssh -p 2222 ck@localhost "mkdir -p .ssh && cat >> .ssh/authorized_keys"
```

Then log in again: no password.

```
ssh -p 2222 ck@localhost
```

## Stop, start, clean up

```
docker stop server      # done for today: your key stays on it
docker start server     # tomorrow
docker rm -f server     # gone for good
ssh-keygen -R "[localhost]:2222"   # forget its fingerprint, so the next server on 2222 doesn't trigger a warning
```

Your own key in `~/.ssh` (Windows: `C:\Users\<you>\.ssh`) stays: you'll use it for the rest of the course.

## Video 2: the config file, so `ssh server` works

For [SSH config file explained: stop typing ssh -p 2222 user@host](https://youtu.be/4OEfMkQZ1zE) (video 2). Blog post: [ckthedevopsguy.com/blog/ssconfig/](https://ckthedevopsguy.com/blog/ssconfig/)

Put this in `~/.ssh/config` (Windows: `C:\Users\<you>\.ssh\config`), indented with spaces:

```
Host server
    HostName localhost
    Port 2222
    User ck
```

Now `ssh server` does what `ssh -p 2222 ck@localhost` did. The name after `Host` is case-sensitive. If ssh says
`Bad owner or permissions`, run `chmod 600 ~/.ssh/config` (Mac, Linux).

A second key, with a passphrase, and a block that uses only that key:

```
ssh-keygen -t ed25519 -f ~/.ssh/work
ssh-copy-id -i ~/.ssh/work.pub server
```

```
Host work
    HostName localhost
    Port 2222
    User ck
    IdentityFile ~/.ssh/work
    IdentitiesOnly yes
```

Type the passphrase once per session with the agent: `eval "$(ssh-agent)"` then `ssh-add ~/.ssh/work` (Mac, Linux).

## Video 3: copy files with scp and rsync

For [scp and rsync for beginners: copy files to and from a server](https://youtu.be/72v-zrUlHOc) (video 3). Blog post: [ckthedevopsguy.com/blog/sscopy/](https://ckthedevopsguy.com/blog/sscopy/)

It uses the `Host server` block from video 2. Make the practice files in the folder you'll work in (bash, zsh and PowerShell):

```
mkdir notes
echo "Q4 report: all good" | tee report.txt
echo milk | tee notes/shop.txt
echo "call the dentist" | tee notes/todo.txt
ssh server "echo 12:00 app started | tee app.log"
```

```
scp report.txt server:              # up: the colon means "on the server"
scp server:app.log .                # down: the dot means "here"
scp -r notes server:                # a folder needs -r
rsync -av notes/ server:backup2     # the trailing slash copies what's inside notes
rsync -av --delete --dry-run notes/ server:backup2   # preview before --delete removes anything
```
