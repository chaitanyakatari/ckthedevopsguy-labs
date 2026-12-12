# Homebrew for beginners: install anything from the terminal (and what brew really did)

Lab for the video: https://youtu.be/BpJbM5E08BI
Before this: [PATH explained](https://youtu.be/A-Y2Ai6UHtI) ([lab](../terminal-path/))

Recorded on an Apple chip Mac (Homebrew 7.0.17, zsh) in `/Users/Shared/practice`. The demo tool is cowsay: it has no dependencies and macOS doesn't ship it. To keep the screen short, brew's automatic update and hints were turned off in the video; yours may print a few more lines first. Just wait for the prompt to come back. Your version numbers may differ too.

## Before you start: is Homebrew installed?
```
brew --version          # Homebrew 7.0.17 (any number means it works)
```
Command not found? Install it once:
1. Open https://brew.sh and copy the install line from there (never from a video).
2. Paste it into Terminal, press Enter.
3. `Password:` is your Mac login password. Nothing shows while you type: normal. Press Enter. `Insufficient permissions`? Your account isn't an admin: ask whoever set up the Mac.
4. In order, you'll see: `This script will install:` (a list), maybe `The Xcode Command Line Tools will be installed` (that part can take a while), then `Press RETURN/ENTER to continue`: press Enter. A `Warning: /opt/homebrew/bin is not in your PATH` is normal.
5. `Installation successful!` then `Next steps:`. Copy the lines under Next steps from your own screen, paste, press Enter. They look like this:
   ```
   echo >> ~/.zprofile
   echo 'eval "$(/opt/homebrew/bin/brew shellenv zsh)"' >> ~/.zprofile
   eval "$(/opt/homebrew/bin/brew shellenv zsh)"
   ```
6. `brew --version` again. Still not found? Close Terminal and open a new window. Still? The [PATH lab](../terminal-path/) fixes it step by step.

Intel Mac? The current installer stops on Intel Macs. Homebrew's own docs point Intel users to MacPorts. Older Intel installs live in `/usr/local`.

## Follow along, in this order
```
cowsay hi                         # command not found: cowsay  (not installed yet)
brew search cowsay                # ==> Formulae: cowsay  (terminal tools are called formulae)
brew info cowsay                  # what it is, its website, "Not installed"
brew install cowsay               # Pouring cowsay--3.8.4...  then  /opt/homebrew/Cellar/cowsay/3.8.4: 62 files
cowsay Hello from Homebrew        # a cow says it. No restart needed
```

## What brew really did
```
which cowsay                      # /opt/homebrew/bin/cowsay
readlink /opt/homebrew/bin/cowsay # ../Cellar/cowsay/3.8.4/bin/cowsay  (a link: .. means one folder up)
ls /opt/homebrew/Cellar/cowsay    # 3.8.4  (one folder per version)
```
1. Downloaded the bottle: a ready-made package.
2. Poured it into its own folder: `/opt/homebrew/Cellar/cowsay/3.8.4`.
3. Linked it into `/opt/homebrew/bin`.
4. That folder is on your PATH, so `cowsay` just works.

Nothing was scattered around your Mac. Old Intel installs use `/usr/local`, Linux uses `/home/linuxbrew/.linuxbrew`: same idea.

## List and uninstall
```
brew list --versions cowsay       # cowsay 3.8.4
brew uninstall cowsay             # Uninstalling /opt/homebrew/Cellar/cowsay/3.8.4... (62 files, 92.5KB)
which cowsay                      # cowsay not found: the Cellar folder and the link are both gone
```
`brew list` on its own lists everything brew has installed, helpers included.

## Keep it up to date
```
brew update                       # newest Homebrew and package list (brew also does this now and then before an install)
brew outdated                     # what has a newer version
brew upgrade                      # upgrade all of them  (brew upgrade name: just one)
brew autoremove                   # remove helper packages nothing needs any more
brew cleanup                      # remove old versions and old downloads
brew doctor                       # checks for problems, and tells you how to fix them
```

## Apps too: casks
```
brew install --cask firefox       # normal Mac apps are called casks
```
Already in your Applications folder? It stops and tells you. Nothing breaks. Not sure of a name? `brew search name`, or https://formulae.brew.sh.

## Common mistakes
| You see | Why | Fix |
|---|---|---|
| `command not found: cowsay` | not installed yet | `brew install cowsay` |
| `brew: command not found` after installing | the Next steps lines weren't run | run them, or open a new window; still? the [PATH lab](../terminal-path/) |
| `No available formula with the name "cowsy"` | a typo | it suggests close names (a tick means you have it). Nothing was installed: fix the name |
| `... is already installed and up-to-date` | you installed it before | harmless |
| `Insufficient permissions` during the install | your account isn't an admin | ask whoever set up the Mac |
| you typed `sudo brew ...` | brew never needs sudo | never type `sudo brew` |

## Linux and WSL
On Ubuntu, the built-in package manager is apt, and here sudo is needed:
```
sudo apt update
sudo apt install name
sudo apt remove name
```
Homebrew also runs on Linux and WSL, with the same brew commands.

## Windows: winget
Not run in the video, from Microsoft's documentation. Windows 10 and 11, in PowerShell or Windows Terminal:
```
winget search git                 # finds it and shows its ID: Git.Git
winget install --id Git.Git -e    # -e: exactly this ID
winget list                       # what's installed
winget upgrade --all              # upgrade everything
winget uninstall --id Git.Git -e
```

## Cheat sheet
| | |
|---|---|
| find | `brew search name`, `brew info name` |
| get | `brew install name`, `brew install --cask app` |
| have | `brew list`, `which name` |
| update | `brew update`, `brew upgrade` |
| remove | `brew uninstall name` |

## Cleaning up
`brew uninstall cowsay` if you still have it.

## Next
Git: your first commit.
