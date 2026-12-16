#!/bin/bash
# Démarrage de l'add-on « Linux Debian »
set -u
OPTS=/data/options.json
log() { echo "[linux_debian] $*"; }

UTILISATEUR=$(jq -r '.utilisateur' "$OPTS")
MOT_DE_PASSE=$(jq -r '.mot_de_passe // ""' "$OPTS")
FUSEAU=$(jq -r '.fuseau_horaire // "Europe/Paris"' "$OPTS")
EDITEUR=$(jq -r 'if .editeur_code == false then "non" else "oui" end' "$OPTS")
CAPTEURS=$(jq -r 'if .capteurs == false then "non" else "oui" end' "$OPTS")
SEUIL=$(jq -r '.notification_apres_secondes // 60' "$OPTS")
NOTIFIER=$(jq -r '.service_notification // ""' "$OPTS")

# Fuseau horaire
if [ -f "/usr/share/zoneinfo/$FUSEAU" ]; then
  ln -sf "/usr/share/zoneinfo/$FUSEAU" /etc/localtime
  echo "$FUSEAU" > /etc/timezone
fi

# Dossier personnel permanent (dans /data, inclus dans les sauvegardes)
mkdir -p /data/home
HOME_DIR="/data/home/$UTILISATEUR"
if ! id "$UTILISATEUR" >/dev/null 2>&1; then
  # même UID d'une fois sur l'autre pour garder les droits sur les fichiers
  useradd -u 1000 -M -d "$HOME_DIR" -s /bin/bash "$UTILISATEUR" 2>/dev/null \
    || useradd -M -d "$HOME_DIR" -s /bin/bash "$UTILISATEUR"
fi
if [ ! -d "$HOME_DIR" ]; then
  mkdir -p "$HOME_DIR"
  cp -rT /etc/skel "$HOME_DIR"
  mkdir -p "$HOME_DIR/projets"
fi
mkdir -p "$HOME_DIR/projets"
# Le dossier personnel et ses fichiers de base appartiennent à l'utilisateur (pas à root)
find "$HOME_DIR" -maxdepth 1 -user root -exec chown "$UTILISATEUR":"$UTILISATEUR" {} +
ln -sfn "$HOME_DIR" "/home/$UTILISATEUR"

# Tous les droits dans la Debian
echo "$UTILISATEUR ALL=(ALL) NOPASSWD:ALL" > /etc/sudoers.d/90-utilisateur
chmod 440 /etc/sudoers.d/90-utilisateur

# Mot de passe (facultatif si une clé SSH est fournie)
if [ -n "$MOT_DE_PASSE" ]; then
  echo "$UTILISATEUR:$MOT_DE_PASSE" | chpasswd
  PASSWORD_AUTH=yes
else
  passwd -l "$UTILISATEUR" >/dev/null 2>&1 || true
  PASSWORD_AUTH=no
fi

# Clés SSH autorisées
mkdir -p "$HOME_DIR/.ssh"
jq -r '.cles_ssh[]?' "$OPTS" > "$HOME_DIR/.ssh/authorized_keys"
chmod 700 "$HOME_DIR/.ssh"; chmod 600 "$HOME_DIR/.ssh/authorized_keys"
chown -R "$UTILISATEUR":"$UTILISATEUR" "$HOME_DIR/.ssh"
NB_CLES=$(grep -c . "$HOME_DIR/.ssh/authorized_keys" || true)
if [ "$PASSWORD_AUTH" = "no" ] && [ "$NB_CLES" = "0" ]; then
  log "ATTENTION : ni mot de passe ni clé SSH configurés : impossible de se connecter."
  log "Renseigne « mot_de_passe » ou « cles_ssh » dans la configuration de l'add-on, puis redémarre-le."
fi

# Clés d'hôte SSH conservées (pas d'alerte « l'hôte a changé » après une mise à jour)
mkdir -p /data/ssh_host_keys
if [ -z "$(ls -A /data/ssh_host_keys 2>/dev/null)" ]; then
  ssh-keygen -A >/dev/null
  cp /etc/ssh/ssh_host_* /data/ssh_host_keys/
else
  cp /data/ssh_host_keys/ssh_host_* /etc/ssh/
fi
chmod 600 /etc/ssh/ssh_host_*_key

cat > /etc/ssh/sshd_config.d/addon.conf <<CONF
Port 22
PermitRootLogin no
PasswordAuthentication $PASSWORD_AUTH
KbdInteractiveAuthentication no
PubkeyAuthentication yes
AllowUsers $UTILISATEUR
X11Forwarding no
AllowTcpForwarding yes
ClientAliveInterval 60
CONF

# Accès à Home Assistant depuis les sessions SSH
cat > /etc/profile.d/homeassistant.sh <<PROFILE
export SUPERVISOR_TOKEN="${SUPERVISOR_TOKEN:-}"
export HA_URL="http://supervisor/core"
export HA_TOKEN="\$SUPERVISOR_TOKEN"
export TZ="$FUSEAU"
export LANG=fr_FR.UTF-8 LC_ALL=fr_FR.UTF-8
alias ha-api='curl -s -H "Authorization: Bearer \$SUPERVISOR_TOKEN" -H "Content-Type: application/json"'
PROFILE
chmod 644 /etc/profile.d/homeassistant.sh
grep -q homeassistant.sh "$HOME_DIR/.bashrc" 2>/dev/null \
  || echo '[ -f /etc/profile.d/homeassistant.sh ] && . /etc/profile.d/homeassistant.sh' >> "$HOME_DIR/.bashrc"
grep -q linux-debian/bashrc.sh "$HOME_DIR/.bashrc" 2>/dev/null \
  || echo '[ -f /etc/linux-debian/bashrc.sh ] && . /etc/linux-debian/bashrc.sh' >> "$HOME_DIR/.bashrc"

# Réglages lus par les sessions (notification de fin des longues commandes)
[[ "$SEUIL" =~ ^[0-9]+$ ]] || SEUIL=60
[[ "$NOTIFIER" =~ ^(notify\.[a-z0-9_]+)?$ ]] || { log "service_notification ignoré (format attendu : notify.nom_du_service)"; NOTIFIER=""; }
cat > /etc/linux-debian/reglages.sh <<REGLAGES
LD_SEUIL=$SEUIL
LD_NOTIFIER="$NOTIFIER"
REGLAGES
chmod 644 /etc/linux-debian/reglages.sh

# /usr/local et /opt conservés entre les mises à jour (comme sur une vraie machine)
for d in usr_local opt; do
  cible="/${d/_//}"
  if [ ! -L "$cible" ]; then
    if [ ! -d "/data/$d" ]; then mkdir -p "/data/$d"; cp -a "$cible/." "/data/$d/" 2>/dev/null || true; fi
    rm -rf "$cible" && ln -s "/data/$d" "$cible"
  fi
done

# Réinstalle les paquets installés à la main avec apt (perdus sinon à chaque mise à jour)
if [ -s /data/paquets-installes.txt ]; then
  mapfile -t PERSO < <(comm -23 /data/paquets-installes.txt /etc/paquets-de-base.txt)
  A_INSTALLER=()
  for p in "${PERSO[@]}"; do dpkg -s "$p" >/dev/null 2>&1 || A_INSTALLER+=("$p"); done
  if [ "${#A_INSTALLER[@]}" -gt 0 ]; then
    log "Réinstallation de tes paquets apt : ${A_INSTALLER[*]}"
    apt-get update && apt-get install -y --no-install-recommends "${A_INSTALLER[@]}" \
      || log "Certains paquets n'ont pas pu être réinstallés."
  fi
fi

# Paquets supplémentaires demandés dans les options
mapfile -t PAQUETS < <(jq -r '.paquets[]?' "$OPTS")
if [ "${#PAQUETS[@]}" -gt 0 ]; then
  MANQUANTS=()
  for p in "${PAQUETS[@]}"; do dpkg -s "$p" >/dev/null 2>&1 || MANQUANTS+=("$p"); done
  if [ "${#MANQUANTS[@]}" -gt 0 ]; then
    log "Installation des paquets : ${MANQUANTS[*]}"
    apt-get update && apt-get install -y --no-install-recommends "${MANQUANTS[@]}" \
      || log "Certains paquets n'ont pas pu être installés."
  fi
fi

# Tâches planifiées (crontab de l'utilisateur) et script de démarrage
service cron start >/dev/null 2>&1 || cron
if [ -x "$HOME_DIR/demarrage.sh" ]; then
  log "Lancement de ~/demarrage.sh"
  su - "$UTILISATEUR" -c "nohup $HOME_DIR/demarrage.sh > $HOME_DIR/demarrage.log 2>&1 &"
fi

# Environnement des sessions de l'utilisateur (terminal web, éditeur, commandes lancées par HA)
UID_U=$(id -u "$UTILISATEUR"); GID_U=$(id -g "$UTILISATEUR")
ENV_U=(env -i HOME="$HOME_DIR" USER="$UTILISATEUR" LOGNAME="$UTILISATEUR" SHELL=/bin/bash
       PATH=/usr/local/bin:/usr/bin:/bin:/usr/local/sbin:/usr/sbin:/sbin
       TERM=xterm-256color LANG=fr_FR.UTF-8 LC_ALL=fr_FR.UTF-8 TZ="$FUSEAU")
en_utilisateur() { runuser -u "$UTILISATEUR" -- "${ENV_U[@]}" SUPERVISOR_TOKEN="${SUPERVISOR_TOKEN:-}" "$@"; }

# Interface web (barre latérale de Home Assistant, via Ingress) : nginx sur le port 7681
#   /terminal/ : ttyd + tmux (session « web » : onglets, garde les commandes si on ferme la page ;
#                -D : la dernière page ouverte prend la main)
#   /code/     : éditeur VS Code (code-server)
# Chaque service est relancé automatiquement s'il s'arrête.
(
  while true; do
    ttyd --port 7682 --interface lo --base-path /terminal --writable \
      --uid "$UID_U" --gid "$GID_U" --cwd "$HOME_DIR" \
      -t titleFixed=Debian -t fontSize=15 -t disableLeaveAlert=true \
      "${ENV_U[@]}" /usr/bin/tmux new -A -D -s web
    log "Terminal web arrêté, redémarrage dans 2 s"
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
    printf '{\n  "locale": "fr"\n}\n' > "$CS_DIR/User/argv.json"
    chown -R "$UTILISATEUR":"$UTILISATEUR" "$HOME_DIR/.local"
  fi
  (
    # Pack de langue française de la même version que l'éditeur (sinon il est ignoré)
    VERSION_CODE=$(code-server --version 2>/dev/null | sed -n 's/.*with Code \([0-9]*\.[0-9]*\).*/\1/p' | head -1)
    if [ -n "$VERSION_CODE" ] && ! ls "$CS_DIR/extensions" 2>/dev/null | grep -qi "vscode-language-pack-fr-$VERSION_CODE\."; then
      # Retire d'abord les packs d'une autre version, qui empêchent la traduction
      en_utilisateur code-server --user-data-dir "$CS_DIR" --extensions-dir "$CS_DIR/extensions" \
        --uninstall-extension MS-CEINTL.vscode-language-pack-fr >/dev/null 2>&1 || true
      rm -rf "$CS_DIR"/extensions/ms-ceintl.vscode-language-pack-fr-* "$CS_DIR/languagepacks.json" "$CS_DIR/CachedProfilesData"
      en_utilisateur code-server --user-data-dir "$CS_DIR" --extensions-dir "$CS_DIR/extensions" --force \
        --install-extension "MS-CEINTL.vscode-language-pack-fr@$VERSION_CODE.0" >/dev/null 2>&1 \
        || log "Le pack de langue française $VERSION_CODE de l'éditeur n'a pas pu être installé."
    fi
    # Index des packs de langue, que seule l'interface de l'éditeur sait créer
    PACK_FR=$(ls -d "$CS_DIR"/extensions/ms-ceintl.vscode-language-pack-fr-"$VERSION_CODE".* 2>/dev/null | head -1)
    if [ -n "$PACK_FR" ] && [ ! -s "$CS_DIR/languagepacks.json" ]; then
      en_utilisateur /usr/lib/code-server/lib/node /usr/share/linux-debian/index-langue.js \
        "$PACK_FR" "$CS_DIR/languagepacks.json" \
        || log "L'index du pack de langue française de l'éditeur n'a pas pu être créé."
    fi
    while true; do
      en_utilisateur code-server --bind-addr 127.0.0.1:7683 --auth none --locale fr \
        --disable-telemetry --disable-update-check --disable-workspace-trust \
        --user-data-dir "$CS_DIR" --extensions-dir "$CS_DIR/extensions" \
        "$HOME_DIR/projets" >> /tmp/code-server.log 2>&1
      log "Éditeur de code arrêté, redémarrage dans 5 s"
      sleep 5
    done
  ) &
fi

nginx || log "nginx n'a pas pu démarrer : l'interface web est indisponible."

# Commandes envoyées par Home Assistant (service hassio.addon_stdin) :
#   "~/projets/x/sauvegarde.sh"  ou  {"commande": "…", "nom": "sauvegarde"}
# Chacune s'exécute dans un onglet en arrière-plan, avec une notification à la fin.
(
  while IFS= read -r ligne; do
    [ -n "$ligne" ] || continue
    nom="auto"; cmd="$ligne"
    case "$ligne" in
      \{*) cmd=$(jq -r '.commande // empty' <<<"$ligne" 2>/dev/null)
           nom=$(jq -r '.nom // "auto"' <<<"$ligne" 2>/dev/null) ;;
      \"*) cmd=$(jq -r '.' <<<"$ligne" 2>/dev/null) ;;
    esac
    nom=$(tr -c 'A-Za-z0-9._-' '_' <<<"$nom" | cut -c1-30); nom=${nom%_}
    [ -n "$cmd" ] || continue
    log "Commande reçue de Home Assistant (onglet « $nom ») : $cmd"
    en_utilisateur /usr/bin/onglets lancer "${nom:-auto}" "$cmd" || log "La commande n'a pas pu être lancée."
  done
) <&0 &   # « <&0 » : sinon bash relie l'entrée d'une tâche de fond à /dev/null

# Capteurs dans Home Assistant (mis à jour chaque minute)
if [ "$CAPTEURS" = "oui" ]; then
  (
    publier() {
      curl -fsS -m 10 -X POST -H "Authorization: Bearer $SUPERVISOR_TOKEN" -H "Content-Type: application/json" \
        -d "$2" "http://supervisor/core/api/states/$1" >/dev/null 2>&1 || true
    }
    sleep 30
    while true; do
      stats=$(curl -fsS -m 10 -H "Authorization: Bearer $SUPERVISOR_TOKEN" http://supervisor/addons/self/stats 2>/dev/null || true)
      if [ -n "$stats" ]; then
        cpu=$(jq -r '.data.cpu_percent // 0 | . * 10 | round / 10' <<<"$stats")
        mem=$(jq -r '.data.memory_usage // 0 | . / 1048576 | round' <<<"$stats")
        publier sensor.debian_processeur "$(jq -nc --arg s "$cpu" '{state: $s, attributes: {friendly_name: "Debian - Processeur", unit_of_measurement: "%", icon: "mdi:cpu-64-bit", state_class: "measurement"}}')"
        publier sensor.debian_memoire "$(jq -nc --arg s "$mem" '{state: $s, attributes: {friendly_name: "Debian - Mémoire", unit_of_measurement: "MB", device_class: "data_size", icon: "mdi:memory", state_class: "measurement"}}')"
      fi
      fond=$(runuser -u "$UTILISATEUR" -- tmux list-windows -t "=arriere-plan" 2>/dev/null | wc -l)
      encours=$(runuser -u "$UTILISATEUR" -- tmux list-panes -a -F '#{pane_current_command}' 2>/dev/null \
                | grep -cvE '^(bash|sh|dash|zsh|fish)$' || true)
      publier sensor.debian_onglets_arriere_plan "$(jq -nc --arg s "$fond" '{state: $s, attributes: {friendly_name: "Debian - Onglets en arrière-plan", icon: "mdi:tab", state_class: "measurement"}}')"
      publier sensor.debian_commandes_en_cours "$(jq -nc --arg s "${encours:-0}" '{state: $s, attributes: {friendly_name: "Debian - Commandes en cours", icon: "mdi:console", state_class: "measurement"}}')"
      sleep 60
    done
  ) &
fi

log "Interface web prête (barre latérale : Debian)"

log "Prêt : ssh $UTILISATEUR@<adresse de Home Assistant> -p 2222"
exec /usr/sbin/sshd -D -e
