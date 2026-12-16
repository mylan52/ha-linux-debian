# Linux Debian

A full Debian 12 that runs permanently next to Home Assistant, with a terminal in the sidebar ("Debian"),
a code editor and SSH access. 🇫🇷 [Documentation en français](https://github.com/mylan52/ha-linux-debian/blob/main/linux_debian/DOCS.fr.md)

## First setup

In the **Configuration** tab of the app:

- **Username**: your Linux username (`user` by default).
- **SSH password**: the password to log in over SSH (optional if you add a key).
- **Authorized SSH keys**: your public SSH keys (the content of `id_ed25519.pub`), one per line. Recommended.
- **Packages to install**: `apt` packages installed automatically at every start, e.g. `ffmpeg`.
- **Time zone**: leave empty to use the one of Home Assistant, otherwise e.g. `America/New_York`.
- **Language**: leave empty to use the one of Home Assistant, otherwise a language code (`en`, `fr`, `de`…).
  It sets the language of the terminal (dates, messages, man pages), of the code editor and of the menus.
  The menus and messages of the app exist in English and French; other languages get English menus.
- **Code editor (VS Code)**: turns on the VS Code editor in the browser ("Code editor" tab). About 200 MB of memory.
- **Notify commands longer than (seconds)**: minimum duration of a command for you to be told when it finishes (60 by default).
- **Notification service**: on top of the Home Assistant notification, a notification service, e.g. `notify.mobile_app_my_phone`.
- **Sensors in Home Assistant**: publishes sensors in Home Assistant (CPU, memory, background tabs, running commands).

Then **Start**. Everything opens from the sidebar ("Debian"): a **Terminal** tab and a **Code editor** tab. Over SSH:

    ssh <username>@<Home Assistant address> -p 2222

You have every right in Debian with `sudo` (no password); `sudo -i` opens a root session.

## What is kept

All of the following survives restarts and updates of the app, and is part of Home Assistant backups:

- your home folder `~` (projects in `~/projects`, Python environments, crontab…);
- `/usr/local` and `/opt`;
- the extensions and settings of the code editor;
- the packages you installed by hand with `sudo apt install` (they are recorded and reinstalled automatically).

To keep backups small, these folders that rebuild themselves are **not** included:
`node_modules`, `.venv`, `venv`, `__pycache__`, `.cache`, `.npm` and the editor logs.

## Access to Home Assistant

- Files: `/homeassistant` (read and write), `/share`, `/media`; `/ssl` and `/backup` read-only.
- API: the `$SUPERVISOR_TOKEN` variable and the `$HA_URL` address (`http://supervisor/core`) are ready. Example:

      ha-api "$HA_URL/api/states/sun.sun"

⚠️ This app gives wide access to Home Assistant (configuration in write mode, API, "manager" role).
Protect it with an SSH key or a strong password.

## Terminal tabs (one per project)

The terminal of the sidebar has a tab bar at the top: `1 home │ 2 website │ +`.

- `project website`: opens the "website" tab in `~/projects/website` (creates the folder if needed), or goes back to it if it already exists. `project` alone lists the projects; the Tab key completes names. (`projet` is the same command.)
- Switch tab: click the tab, or `Alt+1` … `Alt+9`.
- New tab: click `+` or `Alt+t`. Rename: `Alt+r`.
- Double-click a tab: menu (go to, rename, close, split, new tab, background tabs).
- Menus can be used with the mouse or the keyboard (letter in brackets, arrows, Enter, Esc).
- Split screen: `Alt+v` (side by side) or `Alt+h` (top / bottom), also in the tab menu. Click to change side, drag the border to resize, `exit` to close a side.
- Mouse wheel: scroll back. To select text to copy, hold `Shift` while dragging.

### Closing a tab

`Alt+w` (or double-click the tab › "Close…") closes the tab. If a command is still running in it, the app asks:

- **Keep it running in the background**: the tab disappears from the bar but the command goes on. The bar then shows
  `⏸ 1 in the background`: click it (or `Alt+b`) to reopen the tab. `project <name>` brings it back too.
- **Stop it and close the tab**: the command is stopped and the tab closed.
- **Cancel**.

A tab where nothing runs closes straight away, as with `exit`.

### Being told when a long command finishes

When a command of more than 60 seconds (adjustable) finishes in a tab you are not looking at
(another tab, a background tab or a closed page):

- the tab shows `✓` (success) or `✗` (error) until you open it;
- Home Assistant shows a notification, and so does your phone if you filled in **Notification service**.

Closing the page stops nothing: every tab keeps running and you find them again when you reopen it.
If the terminal is open on two devices, the last page opened takes over (the other shows "[detached]": reload it to take it back).
From SSH, `project <name>` joins these tabs as well.

## Code editor

The **Code editor** tab opens VS Code (code-server) on `~/projects`, with its own terminal, in the language of Home Assistant
(when VS Code has an official language pack for it). Extensions are installed from the Open VSX marketplace and are kept.

## Developer tools

- `config-github`: sets up git (name, e-mail), creates your SSH key and connects the `gh` tool to your GitHub account.
- `gh` (GitHub), `node` / `npm` (Node.js LTS; `npm install -g` installs into `~/.npm-global`), `uv` / `uvx` (Python).
- The prompt shows the git branch of the folder: `~/projects/website (main *)$`.

## Running a command from an automation

With the **hassio.addon_stdin** action:

```yaml
action: hassio.addon_stdin
data:
  addon: local_linux_debian   # installed from GitHub: xxxxxxxx_linux_debian (see the address of its page)
  input:
    name: backup
    command: ~/projects/x/backup.sh
```

The command runs in a background tab named "backup" (visible with `⏸`), with a notification when it ends.
`input` can also simply be the command.

## Sensors

`sensor.debian_cpu`, `sensor.debian_memory`, `sensor.debian_background_tabs`,
`sensor.debian_running_commands` (updated every minute, can be turned off with the **Sensors** option).

## Running a project permanently

- `~/startup.sh` (made executable with `chmod +x`) is started every time the app starts; its log is in `~/startup.log`.
- `crontab -e` for scheduled tasks.
- `tmux` for a session that goes on after you log out (the terminal of the sidebar already uses it).

## Docker (isolated virtual machine)

Turn on the **Docker** option, then restart the app. Docker then runs in a small separate virtual machine
with its own Linux kernel (hardware virtualization, KVM): your containers can neither see nor touch
Home Assistant, its files or its other apps. In the terminal, `docker` and `docker compose` work as usual.

- **First start**: the app downloads the official Debian cloud image (about 400 MB, checksum verified)
  and installs Docker from the official Docker repository. This takes a few minutes; `docker-vm` shows the progress.
- **Resources**: the **memory**, **cores** and **disk** options (1 GB, 1 core and 15 GB by default). The disk only takes
  the space really used; it can be made larger later, not smaller.
- **Ports**: only the ports listed in **Docker: ports open on the network** are reachable from your home network,
  at the address of Home Assistant. `8080` opens the same port; `8081:80` opens port 8081 for port 80 of the virtual
  machine. Publish the container on that port as usual (`docker run -p 8080:80 …`). Every other port stays closed.
  Ports used by Home Assistant (8123, 2222…) are refused.
- `docker-vm` shows the state; `docker-vm log` the console of the virtual machine; `docker-vm ssh` opens a shell
  inside it; `docker-vm reset` erases it (all containers, images and volumes) at the next start.
- **Backups**: the disk of the virtual machine is not included in Home Assistant backups (it is large and rebuilds
  itself). Keep your `docker-compose.yml` files and data you care about in `~/projects`, which is backed up.
- The internal network of Home Assistant (Supervisor, other apps) is closed to the virtual machine and its
  containers; Internet and your home network stay reachable, as for any device on your network.
- When the app stops, the virtual machine is shut down cleanly.
- Needs a machine with hardware virtualization (Raspberry Pi 4/5, most PCs; turn it on in the BIOS if needed).

## Limits (inherent to apps)

- No `systemd` / `systemctl`: use `~/startup.sh` or `crontab` (`@reboot`).
- Docker only in its isolated virtual machine (see above).
- No graphical interface.

## Third-party software

This app contains the code of no other project: when it is built, it puts together
software downloaded from its official sources, each under its own licence.

| Software | Role | Source | Licence |
|---|---|---|---|
| Debian 12 and its packages (OpenSSH, tmux, git, Python…) | system | official `debian:bookworm` image and Debian repositories (tmux from `bookworm-backports`) | free licences of each package (see `/usr/share/doc/*/copyright`) |
| [ttyd](https://github.com/tsl0922/ttyd) 1.7.7 | web terminal | release published on GitHub, SHA-256 checksum verified | MIT |
| [code-server](https://github.com/coder/code-server) 4.131.0 | VS Code editor | release published on GitHub, SHA-256 checksum verified | MIT |
| [QEMU](https://www.qemu.org) | Docker virtual machine | Debian packages | GPL-2.0 |
| [Docker](https://www.docker.com) CLI, Compose, Buildx | `docker` command | download.docker.com, repository signing key verified | Apache-2.0 |
| Debian 12 cloud image, Docker Engine | inside the Docker virtual machine (downloaded at the first start) | cloud.debian.org (SHA512 verified), download.docker.com | DFSG licences, Apache-2.0 |
| [Node.js](https://nodejs.org) 26 LTS | JavaScript | nodejs.org, SHASUMS256 checksum verified | MIT |
| [uv](https://github.com/astral-sh/uv) 0.13.15 | Python | release published on GitHub, SHA-256 checksum verified | MIT / Apache-2.0 |
| [GitHub CLI](https://github.com/cli/cli) 2.107.0 | GitHub | release published on GitHub, SHA-256 checksum verified | MIT |
| VS Code language packs | translation of the editor | Open VSX, installed at start-up in the language of Home Assistant | MIT |
| nginx | internal web server | Debian repositories | BSD-2-Clause |
