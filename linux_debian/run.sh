#!/bin/bash
# Start-up of the "Linux Debian" add-on
set -u
OPTS=/data/options.json
log() { echo "[linux_debian] $*"; }

UTILISATEUR=$(jq -r '.utilisateur' "$OPTS")
MOT_DE_PASSE=$(jq -r '.mot_de_passe // ""' "$OPTS")
FUSEAU_OPT=$(jq -r '.fuseau_horaire // ""' "$OPTS")
LANGUE_OPT=$(jq -r '.langue // ""' "$OPTS")
EDITEUR=$(jq -r 'if .editeur_code == false then "non" else "oui" end' "$OPTS")
CAPTEURS=$(jq -r 'if .capteurs == false then "non" else "oui" end' "$OPTS")
SEUIL=$(jq -r '.notification_apres_secondes // 60' "$OPTS")
NOTIFIER=$(jq -r '.service_notification // ""' "$OPTS")
DOCKER=$(jq -r 'if .docker == true then "oui" else "non" end' "$OPTS")
mkdir -p /etc/linux-debian

api() { curl -fsS -m 10 -H "Authorization: Bearer ${SUPERVISOR_TOKEN:-}" "$1" 2>/dev/null; }

# --- Language: the "langue" option, otherwise the language of Home Assistant -------------------
# (Home Assistant may not be started yet when the add-on starts at boot: the last known language is kept.)
LANGUE_HA=$(api http://supervisor/core/api/config | jq -r '.language // empty' 2>/dev/null)
if [ -n "$LANGUE_HA" ]; then echo "$LANGUE_HA" > /data/langue-home-assistant
else LANGUE_HA=$(cat /data/langue-home-assistant 2>/dev/null || echo en); fi
LANGUE=${LANGUE_OPT:-$LANGUE_HA}
case "$LANGUE" in fr*) LD_LANGUE=fr ;; *) LD_LANGUE=en ;; esac

# System locale (dates, numbers, man pages, messages of the Debian tools): fr -> fr_FR, en-GB -> en_GB…
locale_pour() {
  local l base reg cand
  l=$(tr '[:upper:]' '[:lower:]' <<<"$1")
  case "$l" in
    en) echo en_US; return ;;
    zh-hans|zh-cn|zh) echo zh_CN; return ;;
    zh-hant|zh-tw) echo zh_TW; return ;;
    sv) echo sv_SE; return ;;
    ca) echo ca_ES; return ;;
    da) echo da_DK; return ;;
  esac
  base=${l%%-*}; reg=${l#*-}
  if [ "$reg" != "$l" ]; then cand="${base}_${reg^^}"; else cand="${base}_${base^^}"; fi
  if grep -q "^$cand.UTF-8 UTF-8" /usr/share/i18n/SUPPORTED; then echo "$cand"; return; fi
  cand=$(grep -m1 -E "^${base}_[A-Z]{2}\.UTF-8 UTF-8" /usr/share/i18n/SUPPORTED | cut -d. -f1)
  echo "${cand:-en_US}"
}
LOCALE="$(locale_pour "$LANGUE").UTF-8"
if ! locale -a 2>/dev/null | grep -qix "${LOCALE%.UTF-8}.utf8"; then
  localedef -i "${LOCALE%.UTF-8}" -f UTF-8 "$LOCALE" 2>/dev/null || { log "Locale $LOCALE unavailable, using en_US.UTF-8"; LOCALE=en_US.UTF-8; }
fi
printf 'LANG=%s\n' "$LOCALE" > /etc/default/locale
printf 'LD_LANGUE=%s\nLD_LOCALE=%s\n' "$LD_LANGUE" "$LOCALE" > /etc/linux-debian/langue.sh
chmod 644 /etc/linux-debian/langue.sh
. /usr/share/linux-debian/textes.sh
log "Language: $LANGUE (texts: $LD_LANGUE, locale: $LOCALE)"

# --- Time zone: the "fuseau_horaire" option, otherwise the one of Home Assistant ---------------
FUSEAU=${FUSEAU_OPT:-$(api http://supervisor/info | jq -r '.data.timezone // empty' 2>/dev/null)}
FUSEAU=${FUSEAU:-UTC}
if [ -f "/usr/share/zoneinfo/$FUSEAU" ]; then
  ln -sf "/usr/share/zoneinfo/$FUSEAU" /etc/localtime
  echo "$FUSEAU" > /etc/timezone
else
  log "Unknown time zone \"$FUSEAU\", using UTC"; FUSEAU=UTC
fi

# --- Permanent home folder (in /data, included in Home Assistant backups) ----------------------
mkdir -p /data/home
HOME_DIR="/data/home/$UTILISATEUR"
if ! id "$UTILISATEUR" >/dev/null 2>&1; then
  # same UID every time, to keep the rights on the files
  useradd -u 1000 -M -d "$HOME_DIR" -s /bin/bash "$UTILISATEUR" 2>/dev/null \
    || useradd -M -d "$HOME_DIR" -s /bin/bash "$UTILISATEUR"
fi
if [ ! -d "$HOME_DIR" ]; then
  mkdir -p "$HOME_DIR"
  cp -rT /etc/skel "$HOME_DIR"
fi
# Projects folder: ~/projects (older versions used ~/projets: moved, and kept as a link)
if [ -d "$HOME_DIR/projets" ] && [ ! -L "$HOME_DIR/projets" ] && [ ! -e "$HOME_DIR/projects" ]; then
  mv "$HOME_DIR/projets" "$HOME_DIR/projects" && ln -s projects "$HOME_DIR/projets"
  log "~/projets moved to ~/projects (~/projets still works)"
fi
mkdir -p "$HOME_DIR/projects"
# The home folder and its base files belong to the user (not to root)
find "$HOME_DIR" -maxdepth 1 -user root -exec chown -h "$UTILISATEUR":"$UTILISATEUR" {} +
ln -sfn "$HOME_DIR" "/home/$UTILISATEUR"

# --- All rights in Debian ------------------------------------------------------------------------
echo "$UTILISATEUR ALL=(ALL) NOPASSWD:ALL" > /etc/sudoers.d/90-utilisateur
chmod 440 /etc/sudoers.d/90-utilisateur

# Password (optional when an SSH key is given)
if [ -n "$MOT_DE_PASSE" ]; then
  echo "$UTILISATEUR:$MOT_DE_PASSE" | chpasswd
  PASSWORD_AUTH=yes
else
  passwd -l "$UTILISATEUR" >/dev/null 2>&1 || true
  PASSWORD_AUTH=no
fi

# Authorised SSH keys
mkdir -p "$HOME_DIR/.ssh"
jq -r '.cles_ssh[]?' "$OPTS" > "$HOME_DIR/.ssh/authorized_keys"
chmod 700 "$HOME_DIR/.ssh"; chmod 600 "$HOME_DIR/.ssh/authorized_keys"
chown -R "$UTILISATEUR":"$UTILISATEUR" "$HOME_DIR/.ssh"
NB_CLES=$(grep -c . "$HOME_DIR/.ssh/authorized_keys" || true)
if [ "$PASSWORD_AUTH" = "no" ] && [ "$NB_CLES" = "0" ]; then
  log "SSH: no password and no SSH key set, so SSH logins are disabled (the web terminal still works)."
fi

# SSH host keys kept (no "host key changed" warning after an update)
mkdir -p /data/ssh_host_keys
if [ -z "$(ls -A /data/ssh_host_keys 2>/dev/null)" ]; then
  ssh-keygen -A >/dev/null
  cp /etc/ssh/ssh_host_* /data/ssh_host_keys/
else
  cp /data/ssh_host_keys/ssh_host_* /etc/ssh/
fi
chmod 600 /etc/ssh/ssh_host_*_key

# The app uses the network of the machine (for the Docker ports): SSH listens on 2222
cat > /etc/ssh/sshd_config.d/addon.conf <<CONF
Port 2222
PermitRootLogin no
PasswordAuthentication $PASSWORD_AUTH
KbdInteractiveAuthentication no
PubkeyAuthentication yes
AllowUsers $UTILISATEUR
X11Forwarding no
AllowTcpForwarding yes
ClientAliveInterval 60
CONF

# Access to Home Assistant from the sessions (also over SSH)
cat > /etc/profile.d/homeassistant.sh <<PROFILE
export SUPERVISOR_TOKEN="${SUPERVISOR_TOKEN:-}"
export HA_URL="http://supervisor/core"
export HA_TOKEN="\$SUPERVISOR_TOKEN"
export TZ="$FUSEAU"
export LANG="$LOCALE" LC_ALL="$LOCALE"
export DOCKER_HOST="unix:///run/docker-vm/docker.sock"
alias ha-api='curl -s -H "Authorization: Bearer \$SUPERVISOR_TOKEN" -H "Content-Type: application/json"'
PROFILE
chmod 644 /etc/profile.d/homeassistant.sh
grep -q homeassistant.sh "$HOME_DIR/.bashrc" 2>/dev/null \
  || echo '[ -f /etc/profile.d/homeassistant.sh ] && . /etc/profile.d/homeassistant.sh' >> "$HOME_DIR/.bashrc"
grep -q linux-debian/bashrc.sh "$HOME_DIR/.bashrc" 2>/dev/null \
  || echo '[ -f /etc/linux-debian/bashrc.sh ] && . /etc/linux-debian/bashrc.sh' >> "$HOME_DIR/.bashrc"

# Settings read by the sessions (notification at the end of long commands)
[[ "$SEUIL" =~ ^[0-9]+$ ]] || SEUIL=60
[[ "$NOTIFIER" =~ ^(notify\.[a-z0-9_]+)?$ ]] || { log "service_notification ignored (expected format: notify.service_name)"; NOTIFIER=""; }
cat > /etc/linux-debian/reglages.sh <<REGLAGES
LD_SEUIL=$SEUIL
LD_NOTIFIER="$NOTIFIER"
REGLAGES
chmod 644 /etc/linux-debian/reglages.sh

# Texts of the tab bar, in the chosen language (read by /etc/tmux.conf)
cat > /etc/linux-debian/tmux-langue.conf <<TMUX
set -g status-left "#{?#{!=:#{@masques},0},#[fg=colour214#,bold] ⏸ #{@masques} $T_TMUX_FOND #[fg=colour240]│,}"
bind -n M-r command-prompt -I "#W" -p "$T_TMUX_NOM_ONGLET" "rename-window -- '%%'"
TMUX
chmod 644 /etc/linux-debian/tmux-langue.conf

# Local sockets of the terminal and the editor (never reachable from the network), nginx as the user
mkdir -p /run/ld && chown "$UTILISATEUR:$UTILISATEUR" /run/ld && chmod 700 /run/ld
sed -i "s/^user .*;/user $UTILISATEUR;/" /etc/nginx/nginx.conf

# Web page (Terminal / Code editor tabs), in the chosen language
mkdir -p /usr/share/linux-debian/www
sed -e "s|__LANG__|$LD_LANGUE|g" -e "s|__TERMINAL__|$T_WEB_TERMINAL|g" -e "s|__EDITEUR__|$T_WEB_EDITEUR|g" \
  /usr/share/linux-debian/modele-index.html > /usr/share/linux-debian/www/index.html

# /usr/local and /opt kept across updates (like on a real machine)
for d in usr_local opt; do
  cible="/${d/_//}"
  if [ ! -L "$cible" ]; then
    if [ ! -d "/data/$d" ]; then mkdir -p "/data/$d"; cp -a "$cible/." "/data/$d/" 2>/dev/null || true; fi
    rm -rf "$cible" && ln -s "/data/$d" "$cible"
  fi
done

# Reinstalls the packages installed by hand with apt (otherwise lost at each update)
if [ -s /data/paquets-installes.txt ]; then
  mapfile -t PERSO < <(comm -23 /data/paquets-installes.txt /etc/paquets-de-base.txt)
  A_INSTALLER=()
  for p in "${PERSO[@]}"; do dpkg -s "$p" >/dev/null 2>&1 || A_INSTALLER+=("$p"); done
  if [ "${#A_INSTALLER[@]}" -gt 0 ]; then
    log "Reinstalling your apt packages: ${A_INSTALLER[*]}"
    apt-get update && apt-get install -y --no-install-recommends "${A_INSTALLER[@]}" \
      || log "Some packages could not be reinstalled."
  fi
fi

# Extra packages requested in the options
mapfile -t PAQUETS < <(jq -r '.paquets[]?' "$OPTS")
if [ "${#PAQUETS[@]}" -gt 0 ]; then
  MANQUANTS=()
  for p in "${PAQUETS[@]}"; do dpkg -s "$p" >/dev/null 2>&1 || MANQUANTS+=("$p"); done
  if [ "${#MANQUANTS[@]}" -gt 0 ]; then
    log "Installing packages: ${MANQUANTS[*]}"
    apt-get update && apt-get install -y --no-install-recommends "${MANQUANTS[@]}" \
      || log "Some packages could not be installed."
  fi
fi

# Scheduled tasks (user's crontab) and start-up script (~/startup.sh, or ~/demarrage.sh in older versions)
service cron start >/dev/null 2>&1 || cron
for s in startup demarrage; do
  if [ -x "$HOME_DIR/$s.sh" ]; then
    log "Starting ~/$s.sh"
    su - "$UTILISATEUR" -c "nohup $HOME_DIR/$s.sh > $HOME_DIR/$s.log 2>&1 &"
    break
  fi
done

# Environment of the user's sessions (web terminal, editor, commands sent by Home Assistant)
UID_U=$(id -u "$UTILISATEUR"); GID_U=$(id -g "$UTILISATEUR")
ENV_U=(env -i HOME="$HOME_DIR" USER="$UTILISATEUR" LOGNAME="$UTILISATEUR" SHELL=/bin/bash
       PATH=/usr/local/bin:/usr/bin:/bin:/usr/local/sbin:/usr/sbin:/sbin
       TERM=xterm-256color LANG="$LOCALE" LC_ALL="$LOCALE" TZ="$FUSEAU"
       DOCKER_HOST="unix:///run/docker-vm/docker.sock")
en_utilisateur() { runuser -u "$UTILISATEUR" -- "${ENV_U[@]}" SUPERVISOR_TOKEN="${SUPERVISOR_TOKEN:-}" "$@"; }

# Web interface (Home Assistant sidebar, through Ingress): nginx on port 7681
#   /terminal/ : ttyd + tmux, on a local socket (session "web": tabs, commands keep running when the page is closed;
#                -D: the last page opened takes over)
#   /code/     : VS Code editor (code-server)
# Each service is restarted automatically if it stops.
(
  while true; do
    rm -f /run/ld/ttyd.sock
    ttyd --interface /run/ld/ttyd.sock --socket-owner "$UTILISATEUR:$UTILISATEUR" --base-path /terminal --writable \
      --uid "$UID_U" --gid "$GID_U" --cwd "$HOME_DIR" \
      -t titleFixed=Debian -t fontSize=15 -t disableLeaveAlert=true \
      "${ENV_U[@]}" /usr/bin/tmux new -A -D -s web
    log "Web terminal stopped, restarting in 2 s"
    sleep 2
  done
) &

if [ "$EDITEUR" = "oui" ]; then
  CS_DIR="$HOME_DIR/.local/share/code-server"
  if [ ! -f "$CS_DIR/User/settings.json" ]; then
    mkdir -p "$CS_DIR/User"
    cat > "$CS_DIR/User/settings.json" <<'REGLAGES_CODE'
{
  "workbench.colorTheme": "Default Dark Modern",
  "workbench.startupEditor": "none",
  "security.workspace.trust.enabled": false,
  "telemetry.telemetryLevel": "off",
  "update.mode": "none",
  "terminal.integrated.defaultProfile.linux": "bash",
  "files.exclude": { "**/node_modules": true, "**/__pycache__": true, "**/.venv": true },
  "git.confirmSync": false,
  "chat.disableAIFeatures": true,
  "workbench.secondarySideBar.defaultVisibility": "hidden"
}
REGLAGES_CODE
    chown -R "$UTILISATEUR":"$UTILISATEUR" "$HOME_DIR/.local"
  fi
  # Language of the editor: the official VS Code language packs (none needed for English)
  case "$(tr '[:upper:]' '[:lower:]' <<<"$LANGUE")" in
    fr*) PACK=fr; VS_LOCALE=fr ;;           de*) PACK=de; VS_LOCALE=de ;;
    es*) PACK=es; VS_LOCALE=es ;;           it*) PACK=it; VS_LOCALE=it ;;
    ja*) PACK=ja; VS_LOCALE=ja ;;           ko*) PACK=ko; VS_LOCALE=ko ;;
    pl*) PACK=pl; VS_LOCALE=pl ;;           ru*) PACK=ru; VS_LOCALE=ru ;;
    tr*) PACK=tr; VS_LOCALE=tr ;;           cs*) PACK=cs; VS_LOCALE=cs ;;
    pt*) PACK=pt-BR; VS_LOCALE=pt-br ;;
    zh-hant*|zh-tw*) PACK=zh-hant; VS_LOCALE=zh-tw ;;
    zh*) PACK=zh-hans; VS_LOCALE=zh-cn ;;
    *) PACK=""; VS_LOCALE=en ;;
  esac
  printf '{\n  "locale": "%s"\n}\n' "$VS_LOCALE" > "$CS_DIR/User/argv.json"
  chown "$UTILISATEUR":"$UTILISATEUR" "$CS_DIR/User/argv.json"
  (
    VERSION_CODE=$(code-server --version 2>/dev/null | sed -n 's/.*with Code \([0-9]*\.[0-9]*\).*/\1/p' | head -1)
    if [ -n "$PACK" ] && [ -n "$VERSION_CODE" ]; then
      NOM_PACK="vscode-language-pack-$(tr '[:upper:]' '[:lower:]' <<<"$PACK")"
      # The pack must have the same version as the editor, otherwise it is ignored
      if ! ls "$CS_DIR/extensions" 2>/dev/null | grep -qi "^ms-ceintl\.$NOM_PACK-$VERSION_CODE\."; then
        en_utilisateur code-server --user-data-dir "$CS_DIR" --extensions-dir "$CS_DIR/extensions" \
          --uninstall-extension "MS-CEINTL.vscode-language-pack-$PACK" >/dev/null 2>&1 || true
        rm -rf "$CS_DIR"/extensions/ms-ceintl."$NOM_PACK"-* "$CS_DIR/languagepacks.json" "$CS_DIR/CachedProfilesData"
        en_utilisateur code-server --user-data-dir "$CS_DIR" --extensions-dir "$CS_DIR/extensions" --force \
          --install-extension "MS-CEINTL.vscode-language-pack-$PACK@$VERSION_CODE.0" >/dev/null 2>&1 \
          || log "Language pack $PACK $VERSION_CODE of the editor could not be installed (the editor stays in English)."
      fi
      # Index of the language packs, which only the editor's own interface knows how to create
      DOSSIER_PACK=$(ls -d "$CS_DIR"/extensions/ms-ceintl."$NOM_PACK"-"$VERSION_CODE".* 2>/dev/null | head -1)
      if [ -n "$DOSSIER_PACK" ] && ! jq -e --arg l "$VS_LOCALE" 'has($l)' "$CS_DIR/languagepacks.json" >/dev/null 2>&1; then
        en_utilisateur /usr/lib/code-server/lib/node /usr/share/linux-debian/index-langue.js \
          "$DOSSIER_PACK" "$CS_DIR/languagepacks.json" \
          || log "The index of the editor's language pack could not be created."
      fi
    fi
    while true; do
      rm -f /run/ld/code.sock
      en_utilisateur code-server --socket /run/ld/code.sock --socket-mode 600 --auth none --locale "$VS_LOCALE" \
        --disable-telemetry --disable-update-check --disable-workspace-trust \
        --user-data-dir "$CS_DIR" --extensions-dir "$CS_DIR/extensions" \
        "$HOME_DIR/projects" >> /tmp/code-server.log 2>&1
      log "Code editor stopped, restarting in 5 s"
      sleep 5
    done
  ) &
fi

nginx || log "nginx could not start: the web interface is unavailable."

# Commands sent by Home Assistant (action hassio.addon_stdin):
#   "~/projects/x/backup.sh"  or  {"command": "…", "name": "backup"}   (French keys "commande"/"nom" also accepted)
# Each one runs in a background tab, with a notification at the end.
(
  while IFS= read -r ligne; do
    [ -n "$ligne" ] || continue
    nom="auto"; cmd="$ligne"
    case "$ligne" in
      \{*) cmd=$(jq -r '.command // .commande // empty' <<<"$ligne" 2>/dev/null)
           nom=$(jq -r '.name // .nom // "auto"' <<<"$ligne" 2>/dev/null) ;;
      \"*) cmd=$(jq -r '.' <<<"$ligne" 2>/dev/null) ;;
    esac
    nom=$(tr -c 'A-Za-z0-9._-' '_' <<<"$nom" | cut -c1-30); nom=${nom%_}
    [ -n "$cmd" ] || continue
    log "Command received from Home Assistant (tab \"$nom\"): $cmd"
    en_utilisateur /usr/bin/onglets lancer "${nom:-auto}" "$cmd" || log "The command could not be started."
  done
) <&0 &   # "<&0": otherwise bash connects the input of a background job to /dev/null

# Sensors in Home Assistant (updated every minute)
if [ "$CAPTEURS" = "oui" ]; then
  (
    publier() {
      curl -fsS -m 10 -X POST -H "Authorization: Bearer $SUPERVISOR_TOKEN" -H "Content-Type: application/json" \
        -d "$2" "http://supervisor/core/api/states/$1" >/dev/null 2>&1 || true
    }
    capteur() {  # entity, state, name, icon, unit, device class
      publier "$1" "$(jq -nc --arg s "$2" --arg n "$3" --arg i "$4" --arg u "$5" --arg d "$6" \
        '{state: $s, attributes: ({friendly_name: $n, icon: $i, state_class: "measurement"}
          + (if $u != "" then {unit_of_measurement: $u} else {} end)
          + (if $d != "" then {device_class: $d} else {} end))}')"
    }
    sleep 30
    while true; do
      stats=$(api http://supervisor/addons/self/stats || true)
      if [ -n "$stats" ]; then
        cpu=$(jq -r '.data.cpu_percent // 0 | . * 10 | round / 10' <<<"$stats")
        mem=$(jq -r '.data.memory_usage // 0 | . / 1048576 | round' <<<"$stats")
        capteur sensor.debian_cpu "$cpu" "$T_CAPTEUR_CPU" mdi:cpu-64-bit % ""
        capteur sensor.debian_memory "$mem" "$T_CAPTEUR_MEMOIRE" mdi:memory MB data_size
      fi
      fond=$(runuser -u "$UTILISATEUR" -- tmux list-windows -t "=arriere-plan" 2>/dev/null | wc -l)
      encours=$(runuser -u "$UTILISATEUR" -- tmux list-panes -a -F '#{pane_current_command}' 2>/dev/null \
                | grep -cvE '^(bash|sh|dash|zsh|fish)$' || true)
      capteur sensor.debian_background_tabs "$fond" "$T_CAPTEUR_FOND" mdi:tab "" ""
      capteur sensor.debian_running_commands "${encours:-0}" "$T_CAPTEUR_EN_COURS" mdi:console "" ""
      sleep 60
    done
  ) &
fi

# Docker, isolated in a small virtual machine (see docker-vm)
mkdir -p /run/docker-vm && chown "$UTILISATEUR:$UTILISATEUR" /run/docker-vm && chmod 750 /run/docker-vm
cat > /etc/linux-debian/docker.conf <<DOCKERCONF
DOCKER_ACTIF=$DOCKER
DOCKER_UTILISATEUR=$UTILISATEUR
DOCKER_MEMOIRE=$(jq -r '.docker_memoire // 1024' "$OPTS")
DOCKER_PROCESSEURS=$(jq -r '.docker_processeurs // 1' "$OPTS")
DOCKER_DISQUE=$(jq -r '.docker_disque // 15' "$OPTS")
DOCKER_PORTS="$(jq -r '[.docker_ports[]? | tostring | gsub("[^0-9:]"; "")] | join(" ")' "$OPTS")"
DOCKER_FUSEAU=$FUSEAU
DOCKERCONF
chmod 644 /etc/linux-debian/docker.conf
if [ "$DOCKER" = "oui" ]; then
  /usr/bin/docker-vm start &
  ( sleep 20; en_utilisateur /usr/bin/docker-vm tunnel ) &
fi

log "Web interface ready (sidebar: Debian)"
log "Ready: ssh $UTILISATEUR@<Home Assistant address> -p 2222"
/usr/sbin/sshd -D -e &
SSHD=$!

# Clean stop: the Docker virtual machine is shut down properly before the app stops
arret() {
  log "Stopping"
  [ "$DOCKER" = "oui" ] && /usr/bin/docker-vm stop
  kill "$SSHD" 2>/dev/null
  nginx -s quit 2>/dev/null
  exit 0
}
trap arret TERM INT
wait "$SSHD"
