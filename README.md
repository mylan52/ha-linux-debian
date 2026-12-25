<p align="center">
  <img src="linux_debian/logo.png" alt="Linux Debian for Home Assistant" width="250">
</p>

<p align="center">
  A real, full and persistent Debian next to Home Assistant:<br>
  tabbed terminal in the sidebar, VS Code editor, SSH, <code>sudo</code>, <code>apt</code>, git, Python, Node.js…
</p>

<p align="center">
  <img src="https://img.shields.io/badge/version-1.7.0-blue" alt="Version 1.7.0">
  <img src="https://img.shields.io/badge/Raspberry%20Pi%204%2F5-aarch64-green" alt="aarch64">
  <img src="https://img.shields.io/badge/Home%20Assistant%20OS-app-41BDF5" alt="Home Assistant app">
</p>

<p align="center"><b>English</b> · <a href="README.fr.md">Français</a></p>

![The tabbed terminal of Linux Debian](images/en/terminal.png)

## Contents

1. [What this app does](#1-what-this-app-does)
2. [Before you start](#2-before-you-start)
3. [Installation](#3-installation)
4. [Configuration](#4-configuration)
5. [First steps](#5-first-steps)
6. [Going further](#6-going-further)
7. [Updating, backing up, uninstalling](#7-updating-backing-up-uninstalling)
8. [Troubleshooting](#8-troubleshooting)
9. [Software used](#9-software-used)

---

## 1. What this app does

Home Assistant OS is a closed system: you cannot install your own tools on it.
**Linux Debian** adds a full Debian 12 that runs permanently next to it, where you have every right.

- **Terminal in the sidebar**, with one tab per project. Commands keep running when you close the page.
- **Code editor** (VS Code in the browser).
- **SSH access** from your computer, on port 2222.
- **Full rights**: password-less `sudo`, `apt install` of any Debian package.
- **Developer tools ready to use**: git, GitHub CLI, Python with `uv`, Node.js LTS.
- **Access to Home Assistant**: its configuration (`/homeassistant`, read and write) and its API.
- **Docker**, isolated in a small virtual machine with its own kernel: your containers cannot touch Home Assistant.
- **Notifications** when long commands finish, **sensors** in Home Assistant, commands started by **automations**.
- **Follows your Home Assistant**: same language (terminal, editor, menus) and same time zone, automatically.
- **Nothing gets lost**: your home folder, packages and settings survive restarts and updates, and are part of Home Assistant backups.

## 2. Before you start

| | |
|---|---|
| **Home Assistant** | Home Assistant OS or Supervised (you need the **Settings › Apps** menu). "Container" and "Core" installations cannot install apps. |
| **Hardware** | Raspberry Pi 4 or 5 (or another 64-bit ARM machine). 64-bit PCs (amd64) are supported but not tested yet. |
| **Disk space** | about 3 GB |
| **Memory** | about 200 MB, plus 200 MB while the code editor is open, plus what you give Docker if you turn it on (1 GB by default) |

## 3. Installation

### Step 1: add the repository

The easiest way: click this button, it opens the right page of your Home Assistant.

[![Add the repository to my Home Assistant](https://my.home-assistant.io/badges/supervisor_add_addon_repository.svg)](https://my.home-assistant.io/redirect/supervisor_add_addon_repository/?repository_url=https%3A%2F%2Fgithub.com%2Fmylan52%2Fha-linux-debian)

Or by hand:

1. In Home Assistant, go to **Settings › Apps**.
2. Click **Install app** (bottom right).
3. Open the **⋮** menu (top right), then **Repositories**.

   ![⋮ menu › Repositories](images/en/menu-repositories.png)

4. Click **Add**, paste the address below, then **Add**:

   ```
   https://github.com/mylan52/ha-linux-debian
   ```

   ![Adding the repository](images/en/add-repository.png)

5. Close the repositories window and reload the page.

### Step 2: install the app

1. In the list of apps, look for **Linux Debian** and open it.
2. Click **Install**.

> ⏳ **Be patient**: installing takes 5 to 15 minutes, because the app is built on your machine.
> The button keeps spinning the whole time, this is normal. Do not reload the page or shut Home Assistant down.

## 4. Configuration

Before starting the app, open its **Configuration** tab.

![Configuration tab](images/en/configuration.png)

| Option | What it does | Tip |
|---|---|---|
| **Username** | your Linux account in Debian | your first name in lowercase, e.g. alex |
| **SSH password** | to log in over SSH from your computer | optional if you add an SSH key |
| **Authorized SSH keys** | your public keys (content of id_ed25519.pub) | the safest way |
| **Packages to install** | apt packages installed at every start | rarely needed: sudo apt install is already kept |
| **Time zone** | the time of Debian | leave empty to use the one of Home Assistant |
| **Language** | language of the terminal, the editor and the menus | leave empty to use the one of Home Assistant |
| **Code editor (VS Code)** | adds the "Code editor" tab | turn it off on a machine with little memory |
| **Notify commands longer than (seconds)** | from which duration you are told that a command has finished | 60 by default |
| **Notification service** | also notifies your phone, on top of the Home Assistant notification | e.g. notify.mobile_app_my_phone |
| **Sensors in Home Assistant** | creates sensors (CPU, memory, tabs…) | |
| **Docker (isolated virtual machine)** | turns Docker on (see [Going further](#6-going-further)) | off by default |
| **Docker: memory, cores, disk** | resources of the Docker virtual machine | 1 GB, 1 core and 15 GB by default |
| **Docker: ports open on the network** | ports of your containers reachable from your home network | 8080, or 8081:80 for port 8081 → port 80 |

> 🔒 If you only use the terminal in the sidebar, you need neither a password nor a key: access goes through your Home Assistant login.
> The password or the key are only used for SSH.

Click **Save**, then go back to the **Info** tab:

1. Turn on **Show in sidebar**.
2. Click **Start**.
3. Wait a few seconds, then click **Open Web UI** (or **Debian** in the sidebar).

![The app, started](images/en/info.png)

## 5. First steps

### The terminal

The **Debian** entry of the sidebar opens the terminal. You are logged in with your username, in your home folder.

Try:

```bash
sudo apt update          # you have every right with sudo (no password)
ls /homeassistant        # the configuration of Home Assistant
project home             # creates and opens the "home" tab in ~/projects/home
```

**Tabs.** Each project has its own tab, at the top. What runs in a tab keeps running when you switch tabs or close the page.

| To… | Do… |
|---|---|
| open a project (or go back to it) | **project** *name*; **project** alone lists your projects |
| switch tab | click the tab, or <kbd>Alt</kbd>+<kbd>1</kbd> … <kbd>Alt</kbd>+<kbd>9</kbd> |
| new tab | click **+**, or <kbd>Alt</kbd>+<kbd>t</kbd> |
| rename the tab | <kbd>Alt</kbd>+<kbd>r</kbd> |
| close the tab | <kbd>Alt</kbd>+<kbd>w</kbd>, or type exit |
| split the screen | <kbd>Alt</kbd>+<kbd>v</kbd> (side by side) or <kbd>Alt</kbd>+<kbd>h</kbd> (top / bottom) |
| every option | double-click a tab |

![Tab menu](images/en/tab-menu.png)

**Closing a tab where a command is still running.** The app asks what you want to do:
- **Keep it running in the background**: the tab disappears but the command goes on. `⏸ 1 in the background` shows up at the top left: click it (or `Alt+b`) to reopen the tab.
- **Stop it and close the tab**.

**When long commands finish.** When a command of more than a minute finishes in a tab you are not looking at, the tab shows **✓** (success) or **✗** (error), and Home Assistant sends you a notification.

> 💡 To select text with the mouse for copying, hold `Shift` while selecting.

### The code editor

The **Code editor** tab, at the top of the page, opens VS Code on your `~/projects` folder.
Extensions are installed from the Open VSX marketplace and are kept.

![The code editor](images/en/editor.png)

### Logging in over SSH from your computer

If you set a password or an SSH key in the configuration:

```bash
ssh <your-username>@<home-assistant-address> -p 2222
```

For example `ssh alex@homeassistant.local -p 2222`.

### Connecting GitHub

```bash
config-github
```

This command sets your name and e-mail for git, creates your SSH key and connects the `gh` command to your GitHub account.
When it offers to connect `gh`, answer **y**: it shows a code, to enter at https://github.com/login/device from your computer.

## 6. Going further

<details>
<summary><b>Running a command from an automation</b></summary>

```yaml
action: hassio.addon_stdin
data:
  addon: <app identifier>   # shown in the address of its page, e.g. xxxxxxxx_linux_debian
  input:
    name: backup
    command: ~/projects/backup/run.sh
```

The command runs in a background tab named "backup", and you get a notification when it finishes.
</details>

<details>
<summary><b>Sensors</b></summary>

`sensor.debian_cpu`, `sensor.debian_memory`, `sensor.debian_background_tabs` and `sensor.debian_running_commands`, updated every minute.
Turn them off with the **Sensors in Home Assistant** option.
</details>

<details>
<summary><b>Docker</b></summary>

Turn on the **Docker** option and restart the app. Docker runs in a small separate virtual machine with its own Linux kernel:
containers can neither see nor touch Home Assistant, its files or its internal network. Internet and your home network stay reachable.

- The first start downloads Debian (about 400 MB) and installs Docker: a few minutes. `docker-vm` shows the progress.
- Then `docker` and `docker compose` work as usual in the terminal.
- To reach a container from your network, add its port to **Docker: ports open on the network** (e.g. `8080`), then publish it: `docker run -p 8080:80 nginx`. Other ports stay closed.
- `docker-vm` (state), `docker-vm log` (console), `docker-vm ssh` (shell in the virtual machine), `docker-vm reset` (erases everything).
- The disk of the virtual machine is not part of Home Assistant backups: keep your `docker-compose.yml` files in `~/projects`.
- Needs hardware virtualization (Raspberry Pi 4/5, most PCs).
</details>

<details>
<summary><b>Running a program permanently</b></summary>

- `~/startup.sh` (make it executable with `chmod +x ~/startup.sh`) is started every time the app starts; its log is in `~/startup.log`.
- `crontab -e` for scheduled tasks (`@reboot` works too).
</details>

<details>
<summary><b>Using the Home Assistant API</b></summary>

The `$SUPERVISOR_TOKEN` and `$HA_URL` variables are ready in the terminal:

```bash
curl -s -H "Authorization: Bearer $SUPERVISOR_TOKEN" "$HA_URL/api/states/sun.sun"
```
</details>

The full documentation is also in the **Documentation** tab of the app.

## 7. Updating, backing up, uninstalling

- **Updating**: when a new version is out, Home Assistant offers it in **Settings**. The update rebuilds the app (a few minutes). Your home folder, packages and settings are kept.
- **Backing up**: the app is part of Home Assistant backups. Folders that rebuild themselves (`node_modules`, `.venv`, caches, the Docker virtual machine) are left out, to keep backups small.
- **Uninstalling**: ⚠️ uninstalling **erases your home folder**, with all your projects. Make a backup first, or copy your projects elsewhere (for example to `/share`).

## 8. Troubleshooting

| Problem | Solution |
|---|---|
| The installation seems stuck | It takes 5 to 15 minutes. Follow it in **Settings › System › Logs**, choosing "Supervisor". |
| The terminal shows "detached" | The terminal was opened on another device or in another browser tab. Reload the page to take it back. |
| The code editor is not in your language | Reload the editor page (F5 key). Languages without an official VS Code language pack stay in English. |
| The su command refuses the password | This is normal: type sudo before your command, or sudo -i to become root. |
| The systemctl command does not work | There is no systemd in a Home Assistant app: use the startup.sh file or crontab instead (see above). |
| Docker says that it is turned off or starting | Turn on the **Docker** option and restart the app. At the first start, wait a few minutes: the docker-vm command shows the progress. |
| You need a graphical interface | Not possible inside a Home Assistant app. |
| Something else | Open an issue in the [Issues](https://github.com/mylan52/ha-linux-debian/issues) tab, with the log of the app (**Log** tab). |

> ⚠️ **Security**: this app has wide access to Home Assistant (configuration in write mode, API).
> If you turn SSH on, protect it with an SSH key or a strong password.

## 9. Software used

This app contains the code of no other project. When it is installed, it downloads the following software from its official sources,
checking its checksum, each under its own licence:
Debian 12 and its packages, [ttyd](https://github.com/tsl0922/ttyd) (MIT), [code-server](https://github.com/coder/code-server) (MIT),
[Node.js](https://nodejs.org) (MIT), [QEMU](https://www.qemu.org) (GPL-2.0), [Docker](https://www.docker.com) (Apache-2.0, in the virtual machine and its client), [uv](https://github.com/astral-sh/uv) (MIT / Apache-2.0) and [GitHub CLI](https://github.com/cli/cli) (MIT).
Details are in the [documentation](linux_debian/DOCS.md#third-party-software).

## License

This repository is licensed under the **PolyForm Noncommercial License 1.0.0**. Use, modification and redistribution are permitted only under the conditions of that license. Commercial use is not granted. See [LICENSE](LICENSE) or https://polyformproject.org/licenses/noncommercial/1.0.0.

Copyright (c) 2026 mylan52.
