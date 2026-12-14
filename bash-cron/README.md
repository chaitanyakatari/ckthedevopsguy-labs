# Cron jobs for beginners: the commands

For the video [Cron job not running? crontab -e explained, with the log, PATH and % fixes](https://youtu.be/T8nOJRPX-nc) (Bash scripting, zero to hero, video 6). Blog post with the real screens: [ckthedevopsguy.com/blog/shcron/](https://ckthedevopsguy.com/blog/shcron/)

**Cron job not running?** Is cron running (`sudo service cron status`)? End the line with `>> $HOME/cron.log 2>&1` and read the log. `not found`: full path to the script. `cannot stat` only in cron: `cd` into the right folder in the script. Output gone: `\%` instead of `%`. Not in `crontab -l`: it's in root's crontab (`sudo crontab -l`).

Files:

- [`backup.sh`](backup.sh): the finished backup script, with `cd $HOME/scripts` on line 2 so it works from cron. Put it in `~/scripts`.

Where to type along: Linux (Ubuntu, Debian), or WSL with Ubuntu on Windows. On a Mac, see step 8. The video uses cron 3.0pl1 on Debian 13; clock times are UTC.

## 1. Is cron running?

```bash
sudo service cron status     # cron is not running ... failed!
sudo service cron start      # Starting periodic command scheduler: cron.
sudo service cron status     # cron is running.
```

`unrecognized service`: cron isn't installed, `sudo apt install cron`. On Ubuntu the status says `active (running)`; press Q if it ends with END.

## 2. The script to schedule

```bash
cd ~/scripts
echo "buy milk" > notes.txt
mkdir backups
nano backup.sh
```

```bash
#!/bin/bash
cp notes.txt backups/
echo "Backed up at $(date +%T)"
```

```bash
chmod +x backup.sh
./backup.sh            # Backed up at 04:56:50
ls backups             # notes.txt
```

## 3. The five time fields

```
minute  hour  day-of-month  month  day-of-week   command
```

| Line | Runs |
|---|---|
| `* * * * *` | every minute |
| `*/5 * * * *` | every five minutes, on the clock |
| `0 2 * * *` | every day at 02:00 |
| `30 8 * * 1-5` | 08:30, Monday to Friday |
| `* 2 * * *` | sixty times: every minute from 02:00 to 02:59 |

## 4. Your first job

```bash
echo $HOME          # /home/<you>
crontab -l          # no crontab for <you>
crontab -e          # nano opens (first time on Ubuntu: pick nano)
```

On the empty last line (Ctrl+V or Page Down; in Windows Terminal use Page Down, Ctrl+V pastes):

```
* * * * * echo "Hello from cron" >> $HOME/cron.log
```

Ctrl+O, Enter, Ctrl+X: `crontab: installing new crontab`. Then, after the next minute starts:

```bash
crontab -l
tail -f ~/cron.log      # Hello from cron, once a minute. Ctrl+C stops tail
```

## 5. The mistakes, in order

```bash
export PATH="$PATH:$HOME/scripts"     # backup.sh now runs by name, in this terminal only
```

| Crontab line | What happens | Fix |
|---|---|---|
| `* * * * * backup.sh >> $HOME/cron.log` | log stays empty; syslog: `No MTA installed, discarding output` | add `2>&1` |
| `* * * * * backup.sh >> $HOME/cron.log 2>&1` | `/bin/sh: 1: backup.sh: not found` | full path |
| `* * * * * $HOME/scripts/backup.sh >> $HOME/cron.log 2>&1` | `cp: cannot stat 'notes.txt'` then `Backed up at` | `cd $HOME/scripts` in the script ([`backup.sh`](backup.sh)) |
| `* * * * * date +%T >> $HOME/cron.log 2>&1` | nothing at all; syslog: `CMD (date +)` | `date +\%T` |

Start the log fresh before each test, and read cron's own log:

```bash
echo "new log" > ~/cron.log
tail -f ~/cron.log
grep CRON /var/log/syslog | tail -n 3     # Permission denied: sudo grep ...; no file: sudo journalctl -u cron
```

Test a script the way cron runs it, from your home folder:

```bash
cd
scripts/backup.sh
```

Cron's world: `PATH=/usr/bin:/bin` (Debian), the line runs in `/bin/sh`, and the job starts in your home folder.

## 6. sudo crontab -e: the wrong user

```bash
sudo crontab -e              # root's crontab, not yours
crontab -l                   # doesn't show the new job
sudo crontab -l              # does
sudo cat /root/cron.log      # /bin/sh: 1: /root/scripts/backup.sh: not found  ($HOME is /root)
sudo crontab -r              # removes root's whole crontab, no question asked
sudo rm /root/cron.log
```

## 7. Checklist

1. Cron running? `sudo service cron status`
2. Job in your own crontab, not a comment? `crontab -l`
3. Output and errors to a log? `>> $HOME/cron.log 2>&1`
4. Cron's log: `grep CRON /var/log/syslog`, or `sudo journalctl -u cron`
5. Works from your home folder with its full path?
6. Full paths, and `\%` for every `%`
7. Time zone: cron uses the computer's clock (`date`). Restart cron after changing it.

## 8. On a Mac, and on Windows

| Mac | |
|---|---|
| `crontab -e` opens vi | `EDITOR=nano crontab -e`. Stuck in vi: Esc, `:q!`, Enter |
| output not redirected | mailed on the Mac: `You have mail` |
| Documents, Desktop, Downloads | `Operation not permitted` until cron has Full Disk Access (from Mac users) |
| Mac asleep | cron skips the job |

Windows: use WSL with Ubuntu. `sudo service cron start` if it isn't running. WSL stops a few seconds after the last WSL terminal closes, and cron with it. For Windows programs, use Task Scheduler (from Microsoft's docs, not recorded).

## Clean up

```bash
crontab -r          # removes ALL your jobs; had your own? use crontab -e and Ctrl+K instead
crontab -l          # no crontab for <you>
rm ~/cron.log
cd ~/scripts
rm -r backups backup.sh notes.txt
```

The `PATH` change goes away when you close the terminal.
