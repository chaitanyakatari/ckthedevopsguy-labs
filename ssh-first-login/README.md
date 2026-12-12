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
