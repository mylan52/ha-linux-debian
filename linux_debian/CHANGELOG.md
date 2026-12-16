# Changelog

## 1.8.0
- **Docker**, isolated in a small virtual machine with its own kernel (KVM): containers cannot see or touch
  Home Assistant. New options for memory, cores, disk and the ports open on the home network.
  `docker`, `docker compose` and `docker buildx` in the terminal; `docker-vm` command (state, console, shell, reset).
- The app now uses the network of the machine (needed for the Docker ports). SSH still on port 2222; the terminal
  and the code editor now only listen on local sockets.

## 1.7.0
- **International**: the app follows the language and the time zone of Home Assistant (terminal, code editor,
  menus, notifications, messages), with new **Language** and **Time zone** options to override them.
  Menus and messages exist in English and French; the code editor uses the official VS Code language packs.
- Projects folder renamed `~/projects` (an existing `~/projets` is moved, and kept as a link).
  `project` command (`projet` still works). Start-up script: `~/startup.sh` (`~/demarrage.sh` still works).
- Sensors renamed: `sensor.debian_cpu`, `sensor.debian_memory`, `sensor.debian_background_tabs`, `sensor.debian_running_commands`.
- Commands from automations: `name` / `command` keys (`nom` / `commande` still work).
- Clear names and descriptions for every configuration option (English and French).
- `config-github`: no more false warning when the SSH key has a passphrase.
- Code editor pinned to code-server 4.131 (matching language packs). Icon and logo.

## 1.6.0
- VS Code editor in the browser ("Code editor" tab).
- Notification (Home Assistant and phone) and ✓ / ✗ mark when a long command finishes out of sight.
- Split screen (`Alt+v`, `Alt+h`).
- `config-github` command (git, SSH key, `gh` login).
- Node.js LTS, `uv` and GitHub CLI installed; git branch in the prompt.
- Sensors in Home Assistant (CPU, memory, tabs, running commands).
- Commands started from automations (`hassio.addon_stdin`).
- Lighter backups (`node_modules`, `.venv`, caches excluded).

## 1.5.0
- Menus usable with the mouse (tmux 3.5).
- Closing a tab offers to keep its command running in the background, or to stop it.

## 1.4.0
- Terminal tabs, one per project.

## 1.3.0
- ttyd web terminal, display fixed inside Home Assistant.

## 1.2.0
- Installed packages, `/usr/local` and `/opt` kept across updates; man pages.

## 1.0.0
- First version: Debian 12, SSH, `sudo`, access to Home Assistant.
