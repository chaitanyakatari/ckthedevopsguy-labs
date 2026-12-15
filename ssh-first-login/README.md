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

## Video 4: Permission denied (publickey), every cause

For [ssh Permission denied (publickey): every cause, broken and fixed live (beginners)](https://youtu.be/7ZhwzMrfOsM) (video 4).

It uses the practice server with your key on it (video 1) and the `Host server` block (video 2). No config file? Type
`ssh -p 2222 ck@localhost` wherever it says `ssh server`. `(publickey)` in the error is the list of ways in the server
still accepts: here only keys.

Switch passwords off, like a cloud server (type it exactly, quotes and all), then restart the server:

```
docker exec server sh -c 'echo PasswordAuthentication no > /etc/ssh/sshd_config.d/nopass.conf'
docker restart server
ssh -o PubkeyAuthentication=no server   # password only: ck@localhost: Permission denied (publickey).
ssh server hostname                     # with the key: server
```

`Connection closed by 127.0.0.1 port 2222` instead of Permission denied? OpenSSH 9.8 and later pause an address after
several failed logins in a row. Wait a minute or two, or `docker restart server`.

**Cause 1, the wrong user.** Read `user@host` at the start of the error.

```
ssh -p 2222 ubuntu@localhost   # ubuntu@localhost: Permission denied (publickey).
ssh -p 2222 root@localhost     # root@localhost: Permission denied (publickey).
ssh -p 2222 ck@localhost       # the right user: you're in
```

**Cause 2, the private key file is too open** (chmod: 600 = only you may read and write it).

```
chmod 644 ~/.ssh/id_ed25519
ssh server hostname
```

```
WARNING: UNPROTECTED PRIVATE KEY FILE!
Permissions 0644 for '.../.ssh/id_ed25519' are too open.
It is required that your private key files are NOT accessible by others.
This private key will be ignored.
```

then `Permission denied (publickey).` The fix: `chmod 600 ~/.ssh/id_ed25519`, and `ssh server hostname` prints `server`.

**Cause 3, a key the server doesn't have.** Make a new throwaway key (Enter twice: no passphrase for practice) and offer
only that one with `-i`:

```
ssh-keygen -t ed25519 -f ~/.ssh/work_key
ssh -i ~/.ssh/work_key server        # Permission denied (publickey).
ssh -v -i ~/.ssh/work_key server     # verbose: read the last lines
```

In the `-v` output: `Offering public key: .../.ssh/work_key ED25519 SHA256:...` (the key ssh showed the server), then
`Authentications that can continue: publickey` (the server said no) and `No more authentication methods to try.`
Keys loaded in an ssh agent are offered too.

The fix: put the key on the server (it logs in with your old key, which still works), then compare fingerprints:

```
ssh-copy-id -i ~/.ssh/work_key server         # Number of key(s) added: 1
ssh -i ~/.ssh/work_key server hostname        # server
ssh server ssh-keygen -lf .ssh/authorized_keys   # one line per key the server trusts
ssh-keygen -lf ~/.ssh/work_key.pub            # the same SHA256:... as one of those lines = the same key
```

Locked out with no key that works and passwords off? `ssh-copy-id` can't help: it has to log in first. Use the provider's
web or serial console (here: `docker exec`) and add the line from your `.pub` file to `~/.ssh/authorized_keys`.

**Cause 4, wrong permissions on the server.** Break it from Docker, then read the server's log (the laptop only ever sees
Permission denied):

```
docker exec server chmod 777 /home/ck
ssh server hostname                          # Permission denied (publickey).
docker logs server 2>&1 | grep refused       # PowerShell: Select-String instead of grep
```

```
Authentication refused: bad ownership or modes for directory /home/ck
```

```
docker exec server chmod 755 /home/ck
ssh server hostname                          # server
```

Safe on the server: home folder 755 (or 700), `chmod 700 ~/.ssh`, `chmod 600 ~/.ssh/authorized_keys` (644 works too),
all owned by you (`chown -R you:you ~/.ssh`). On a real Ubuntu server the log is `sudo journalctl -u ssh` (Amazon
Linux: `-u sshd`).

Windows PowerShell (not recorded on Windows: check before you rely on it): use `$HOME\.ssh\work_key` instead of
`~/.ssh/work_key`; no `ssh-copy-id`, so use the one-liner from step 4 above with `work_key.pub`. No chmod: fix
`UNPROTECTED PRIVATE KEY FILE` with these, one line at a time (the last one shows the result: only your user should be listed):

```
icacls "$env:USERPROFILE\.ssh\id_ed25519" /reset
icacls "$env:USERPROFILE\.ssh\id_ed25519" /inheritance:r /grant:r "${env:USERNAME}:(R)"
icacls "$env:USERPROFILE\.ssh\id_ed25519"
```

Passwords back on your practice server:

```
docker exec server rm /etc/ssh/sshd_config.d/nopass.conf
docker restart server
```

## Video 5: REMOTE HOST IDENTIFICATION HAS CHANGED

For [WARNING: REMOTE HOST IDENTIFICATION HAS CHANGED: what it means, and the safe fix](https://youtu.be/kCrx5CR0cA4) (video 5).

A host key is the server's ID card. Your laptop saved it in `~/.ssh/known_hosts` when you typed `yes`, and checks it on
every login. Rebuild the server and it gets a new one (this wipes your key on it, the files from video 3 and the
passwords-off setting from video 4):

```
ssh server hostname     # today: server
docker rm -f server
docker run -d --name server --hostname server -p 127.0.0.1:2222:22 ssh-server
ssh server hostname
```

Image gone too? Build it again in the folder with the [`Dockerfile`](Dockerfile): `docker build -t ssh-server .`

The warning (shortened; ssh prints your full home folder path where you see `...`):

```
@    WARNING: REMOTE HOST IDENTIFICATION HAS CHANGED!     @
IT IS POSSIBLE THAT SOMEONE IS DOING SOMETHING NASTY!
Someone could be eavesdropping on you right now (man-in-the-middle attack)!
It is also possible that a host key has just been changed.
The fingerprint for the ED25519 key sent by the remote host is
SHA256:...
Offending ECDSA key in .../.ssh/known_hosts:<line>
  remove with:
  ssh-keygen -f '.../.ssh/known_hosts' -R '[localhost]:2222'
Host key verification failed.
```

`Host key verification failed.`: ssh stopped before the login started, nothing about you was sent. Did you expect a
change (rebuild, reinstall, new server on that address)? If not: stop, don't type yes, ask whoever runs the server.

Check the new fingerprint through a way that doesn't go through SSH (on a cloud server: your provider's console):

```
docker exec server ssh-keygen -lf /etc/ssh/ssh_host_ed25519_key.pub   # 256 SHA256:... root@server (ED25519)
```

Same as the warning's `SHA256:` line, all of it? Then remove only this server's old entries (the name exactly as the
warning prints it, in single quotes; `-f` and the path can be left out, it's the normal file):

```
ssh-keygen -R '[localhost]:2222'
```

```
# Host [localhost]:2222 found: line 1
.../.ssh/known_hosts updated.
Original contents retained as .../.ssh/known_hosts.old
```

Two or three `found` lines (one per key type) are normal. Connect again: the first-time question from video 1, with the
same fingerprint. Type `yes` (`Permanently added`). The new server takes the practice password again and doesn't have your
key, so press Ctrl+C at the password question and copy the key (password `practice`; Windows: the one-liner from step 4):

```
ssh server hostname     # Are you sure you want to continue connecting ... yes, then Ctrl+C
ssh-copy-id server      # Number of key(s) added: 1
ssh server hostname     # server: no warning, no password
```

Never: delete `known_hosts` (forgets every server), or `StrictHostKeyChecking no` (warns, then connects anyway).

Three other errors, and how far ssh got:

```
ssh srever                            # ssh: Could not resolve hostname srever: Name or service not known  (the name is wrong)
docker stop server
ssh server hostname                   # Connection refused  (the computer answered, nothing listens on 2222)
ssh -o ConnectTimeout=5 ck@192.0.2.1  # Connection timed out  (no answer at all; 192.0.2.1 is an example address)
docker start server
ssh server hostname                   # server: a restart keeps the host key, only a rebuild makes a new one
```

On a Mac a few words differ (`Operation timed out`). Windows: the same warning and the same `ssh-keygen -R` line, quotes
included; the file is `C:\Users\<you>\.ssh\known_hosts`.

## Video 6: port forwarding, reach an app on the server

For [SSH port forwarding explained: reach an app that isn't on the internet (ssh -L)](https://youtu.be/qjy2B_RJLhc) (video 6).

Start a small web app on the server: Python's built-in web server (already in the practice server's
[`Dockerfile`](Dockerfile), no file needed), on port 8080, listening on the server itself only:

```
docker exec -d -u ck server python3 -m http.server 8080 --bind 127.0.0.1
curl -I localhost:8080
```

```
curl: (7) Failed to connect to localhost port 8080 after 0 ms: Could not connect to server
```

`localhost` on your laptop is your laptop. (An answer here means another program on your computer uses 8080: use 9090
as the first number below.) Open the tunnel: your port 8080, then where to go as seen from the server:

```
ssh -L 8080:localhost:8080 server     # a normal login plus the tunnel; exit closes both
ssh -N -L 8080:localhost:8080 server &   # -N: no shell, just the tunnel; &: in the background ([1] and a number)
curl -I localhost:8080
```

```
HTTP/1.0 200 OK
Server: SimpleHTTP/0.6 Python/3.13.5
```

The same tunnel twice (your earlier tunnel already holds 8080):

```
ssh -N -L 8080:localhost:8080 server &
```

```
bind [127.0.0.1]:8080: Address already in use
channel_setup_fwd_listener_tcpip: cannot listen to port: 8080
Could not request local forwarding.
```

```
jobs                                  # two jobs: the second ssh holds no tunnel
kill %2
ssh -N -L 9090:localhost:8080 server &   # the first number is yours to pick
curl -I localhost:9090                # HTTP/1.0 200 OK
```

The app down, the tunnel fine:

```
ssh server pkill -f http.server
curl -I localhost:8080
```

```
channel 2: open failed: connect failed: Connection refused
curl: (56) Recv failure: Connection reset by peer
```

```
kill %1 %3
```

In a browser: start the app again (the `docker exec` line), open the tunnel, go to http://localhost:8080 (http, not
https): a `Directory listing for /`. Every day? Under `Host server` in `~/.ssh/config` (a space after the first 8080,
not a colon):

```
    LocalForward 8080 localhost:8080
```

Then `ssh server` opens the tunnel too (a second `ssh server` or `scp` meanwhile says `Address already in use`:
harmless). `-L` reaches an app on the server side; `-R` (e.g. `ssh -R 9000:localhost:3000 server`) lets the server reach
one on your side.

Windows PowerShell (not recorded on Windows: check before you rely on it): leave the `&` off.
`ssh -N -L 8080:localhost:8080 server` then runs in its own window and prints nothing (normal); Ctrl+C stops it. In a
second window: `curl.exe -I localhost:8080`. Linux says `curl: command not found`? `sudo apt install curl`.

Finished with the course? `docker stop server`
