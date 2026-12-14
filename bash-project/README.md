# A Bash script for DevOps: health check and backup

For the video [Bash script for DevOps: a health check and backup script, written live](https://youtu.be/8bxcVV3U6IU) (Bash scripting, zero to hero, video 7, the last lesson). Blog post with the real screens: [ckthedevopsguy.com/blog/shproject/](https://ckthedevopsguy.com/blog/shproject/)

**What it does:** checks that a website answers (`curl -fsS`), and if it does, backs up the site's folder into a dated `.tar.gz` (`tar -czf`). Every step goes into `check-backup.log` with the date and time (`tee -a`). Site down: it logs FAIL, makes no backup and exits 1.

Files:

- [`check-backup.sh`](check-backup.sh): the finished 22-line script from the video. Better: write it yourself in nano as the video does, then compare. Put it in `~/scripts`.

Where to type along: Linux (Ubuntu, Debian), or WSL with Ubuntu on Windows. On a Mac, type `bash` first (differences in step 7). The video uses GNU bash 5.2, curl 8.14.1, GNU tar 1.35 and Python 3.13 on Debian 13.

## 1. Check the tools

```bash
cd ~/scripts             # no folder? mkdir scripts, then cd scripts
which curl tar python3   # one path each; missing one: sudo apt install <name>
```

## 2. A practice website

```bash
mkdir site
echo "my site is up" > site/index.html
python3 -m http.server 8000 -b localhost -d site > /dev/null 2>&1 &
jobs                     # [1]+  Running ...
curl http://localhost:8000    # my site is up
```

`jobs` says `Exit 1`: port 8000 is taken, use 8080 here and in every URL below. Closed the terminal? `cd ~/scripts` and start it again with the same line. `-b localhost`: only this computer can open it.

## 3. curl's exit codes

```bash
curl http://localhost:8001            # curl: (7) Failed to connect ...
echo $?                               # 7
curl http://localhost:8000/nope       # an HTML page with Error code: 404
echo $?                               # 0  <- the trap: any answer counts as success
curl -f http://localhost:8000/nope    # curl: (22) The requested URL returned error: 404
echo $?                               # 22
curl -fsS http://localhost:8000 > /dev/null
echo $?                               # 0, and nothing printed
```

| Option | Means |
|---|---|
| `-f` | an error page (404, 500) is a failure, exit code 22 |
| `-s` | silent: no progress meter |
| `-S` | but still show the error |
| `> /dev/null` | throw the page away |

## 4. tar and tee

```bash
mkdir -p backups
tar -czf backups/site.tar.gz site     # create, gzip, file name after f
ls backups                            # site.tar.gz
tar -tzf backups/site.tar.gz          # site/  site/index.html
date +%F-%H%M                         # 2026-12-13-0837: a date for file names
date '+%F %T'                         # 2026-12-13 08:37:58: a date for log lines
echo "$(date '+%F %T') hello" | tee -a test.log
cat test.log
rm test.log
```

Unpack a backup with `tar -xzf <file>` (it overwrites files with the same names).

## 5. The script

```bash
nano check-backup.sh       # type it in, or copy check-backup.sh from this folder
chmod +x check-backup.sh
./check-backup.sh                          # Usage: ./check-backup.sh URL   (exit 1)
./check-backup.sh http://localhost:8000    # OK ... is up, Backup saved: backups/site-<date>.tar.gz   (exit 0)
echo $?
ls backups
fg                                         # then Ctrl+C: the website stops
./check-backup.sh http://localhost:8000    # curl: (7) ..., FAIL ... is down, no backup   (exit 1)
echo $?
cat check-backup.log                       # every run, with its time
```

Why curl's failure doesn't stop the script under `set -e`: it is the test of an `if`. A failed test only picks the `else` branch.

## 6. Every night with cron

`crontab -e`, then one line at the end:

```
0 2 * * * $HOME/scripts/check-backup.sh http://localhost:8000 >> $HOME/cron.log 2>&1
```

The practice website only runs while its terminal is open, so tonight's run would log FAIL. Cron doesn't act on the exit code: read the log, or let a monitoring tool or pipeline run the script.

For a real server: your own `https://` address, `--max-time 10` on the curl line, and delete old backups now and then.

## 7. On a Mac, and on Windows

| Mac | |
|---|---|
| `tar` | bsdtar: `-czf` and `-tzf` work the same |
| `python3` | the first run may install the developer tools |
| curl's error | `Couldn't connect to server`, same exit code 7 |
| the script | same lines and exit codes in the Mac's bash 3.2 (checked off camera) |

Windows: WSL with Ubuntu runs everything here. Git Bash has curl and tar (Python is extra, and is called `python`). Windows 10 and 11 ship `curl.exe` and `tar.exe`; in Windows PowerShell 5.1, plain `curl` is Invoke-WebRequest, so type `curl.exe`. From Microsoft's and Git for Windows' docs, not recorded.

## Clean up

```bash
fg                    # then Ctrl+C, if the website still runs
rm -r site backups check-backup.sh check-backup.log
```

Gone for good, including older files in `backups`. Added the cron line? Delete it with `crontab -e`.
