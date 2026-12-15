# Linux file permissions: practice files

For the video [Linux file permissions for beginners: Permission denied, rwx and chmod](https://youtu.be/3FOBmiydtE8) (Linux command line, zero to hero, video 3). Before it: [Find files and text on Linux: find and grep for beginners](https://youtu.be/khdR2h1zA4k) ([lab](../linux-find/)). Blog post: [ckthedevopsguy.com/blog/lxperms](https://ckthedevopsguy.com/blog/lxperms/).

The video reads the ten letters in `ls -l`, fixes "Permission denied" on a script with `chmod +x`, takes rights away with `chmod o-r` and `chmod g-rw`, sets them with numbers (644, 755, 600), shows what r, w and x mean on a folder, and tries three files that belong to root. Recorded on Ubuntu 24.04.4 LTS (GNU bash 5.2.21, GNU coreutils 9.4). Every output below is from the recording; your dates and names will be different.

## Files

The setup block below makes these four files (the same ones the video uses):

- [`hello.sh`](hello.sh): a two-line script, `echo "Hello from my script"`. It starts with no x, so it won't run yet.
- [`notes.txt`](notes.txt): `buy milk`
- [`secret.txt`](secret.txt): `my wifi password: sunflower` (a made-up password)
- [`private/day1.txt`](private/day1.txt): `dear diary`, inside the folder `private`

Use the block, not a download: it also sets the starting permissions the video has.

## Setup

Paste this into a Linux terminal (Ubuntu, WSL, Multipass or any Linux), then press Enter. It makes `~/lab` and moves you into it. If you still have `~/lab` from the last video, delete it first: `rm -r ~/lab`

```bash
mkdir -p ~/lab/private
cd ~/lab
printf '#!/bin/bash\necho "Hello from my script"\n' > hello.sh
printf 'buy milk\n' > notes.txt
printf 'my wifi password: sunflower\n' > secret.txt
printf 'dear diary\n' > private/day1.txt
chmod 664 hello.sh notes.txt secret.txt private/day1.txt
chmod 775 private
```

The two `chmod` lines set the same starting permissions as the video (`-rw-rw-r--` files, `drwxrwxr-x` folder). Without them, your new files may start as `-rw-r--r--`; that's a normal default too.

In WSL, practise in your Linux home folder (`cd ~`), not under `/mnt/c`: chmod may not stick on Windows drives.

## Follow along, in this order

```
cat hello.sh                    # #!/bin/bash / echo "Hello from my script"
./hello.sh                      # bash: ./hello.sh: Permission denied
ls -l                           # -rw-rw-r-- ... hello.sh, notes.txt, secret.txt, drwxrwxr-x ... private
ls -l hello.sh                  # -rw-rw-r--   no x anywhere
chmod +x hello.sh               # prints nothing: it worked
ls -l hello.sh                  # -rwxrwxr-x
./hello.sh                      # Hello from my script
ls -l secret.txt                # -rw-rw-r--   others can read it
chmod o-r secret.txt
ls -l secret.txt                # -rw-rw----
chmod g-rw secret.txt
ls -l secret.txt                # -rw-------
chmod 644 notes.txt
chmod 755 hello.sh
chmod 600 secret.txt
ls -l                           # -rw-r--r-- notes.txt, -rwxr-xr-x hello.sh, -rw------- secret.txt
chmod u-w notes.txt
echo eggs >> notes.txt          # bash: notes.txt: Permission denied
rm notes.txt                    # rm: remove write-protected regular file 'notes.txt'?   type n and Enter to keep it
chmod u+w notes.txt
chmod u-x private
cd private                      # bash: cd: private: Permission denied
ls private                      # ls: cannot access 'private/day1.txt': Permission denied, then day1.txt
cat private/day1.txt            # cat: private/day1.txt: Permission denied
chmod u+x private
cat private/day1.txt            # dear diary
chmod u-w private
touch private/day2.txt          # touch: cannot touch 'private/day2.txt': Permission denied
rm private/day1.txt             # rm: cannot remove 'private/day1.txt': Permission denied
chmod u+w private
ls -l /etc/hostname /etc/shadow # -rw-r--r-- 1 root root ... /etc/hostname, -rw-r----- 1 root shadow ... /etc/shadow
cat /etc/shadow                 # cat: /etc/shadow: Permission denied
touch /etc/test.txt             # touch: cannot touch '/etc/test.txt': Permission denied
chmod 777 /etc/hostname         # chmod: changing permissions of '/etc/hostname': Operation not permitted
```

The `/etc` commands only fail: they change nothing. The video runs no `sudo` (that's the next video).

## Cheat sheet

```
ls -l                 # -rwxr-xr-x : type, then owner, group, others
r = read, w = write (change), x = execute (run); - = not allowed
chmod +x file         # add x for everyone; then ./file
chmod o-r file        # u = owner, g = group, o = others (NOT owner), a = all three
r 4, w 2, x 1         # 644 files, 755 scripts and folders, 600 secrets
folder                # r lists the names, w creates and deletes inside, x lets you go in
```

## The mistakes in the video

| You see | Why | Fix |
|---|---|---|
| `bash: ./hello.sh: Permission denied` | the file has no x | `chmod +x hello.sh` |
| `rm: remove write-protected regular file 'notes.txt'?` | taking away w doesn't stop `rm`: deleting is decided by the folder's w | answer `n` to keep it |
| `cd: private: Permission denied`, `cat: private/day1.txt: Permission denied` | the folder has no x | `chmod u+x private`: check the folders on the way, not just the file |
| `touch: cannot touch` / `rm: cannot remove` inside `private` | the folder has no w | `chmod u+w private` |
| `Permission denied` / `Operation not permitted` in `/etc` | the files belong to root | that's Linux protecting the system. sudo is the next video. `chmod 777` is never the fix |

Mac Terminal has the same ten letters and the same `chmod` (the group is usually `staff`; an `@` or `+` after the letters is extra Mac information). On Windows itself: right-click a file, Properties, Security, or use WSL.

## Clean up

```bash
cd ~
rm -r lab
ls lab                          # ls: cannot access 'lab': No such file or directory
```
