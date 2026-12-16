# Linux Debian

Une Debian 12 complète qui tourne en permanence à côté de Home Assistant, avec un terminal
dans la barre latérale (« Debian »), un éditeur de code et un accès SSH.

## Première configuration

Dans l'onglet **Configuration** de l'application :

- **Nom d'utilisateur** : votre nom d'utilisateur Linux (`user` par défaut).
- **Mot de passe SSH** : le mot de passe pour vous connecter en SSH (facultatif si vous ajoutez une clé).
- **Clés SSH autorisées** : vos clés publiques SSH (le contenu de `id_ed25519.pub`), une par ligne. Recommandé.
- **Paquets à installer** : des paquets `apt` à installer automatiquement à chaque démarrage, par exemple `ffmpeg`.
- **Fuseau horaire** : laissez vide pour utiliser celui de Home Assistant, sinon par exemple `Europe/Paris`.
- **Langue** : laissez vide pour utiliser celle de Home Assistant, sinon un code de langue (`en`, `fr`, `de`…).
  Elle règle la langue du terminal (dates, messages, pages de manuel), de l'éditeur de code et des menus.
  Les menus et messages de l'application existent en anglais et en français ; les autres langues ont les menus en anglais.
- **Éditeur de code (VS Code)** : active l'éditeur VS Code dans le navigateur (onglet « Éditeur de code »). Environ 200 Mo de mémoire.
- **Notifier les commandes de plus de (secondes)** : durée minimale d'une commande pour être prévenu de sa fin (60 par défaut).
- **Service de notification** : en plus de la notification de Home Assistant, un service de notification, par exemple `notify.mobile_app_mon_telephone`.
- **Capteurs dans Home Assistant** : publie des capteurs dans Home Assistant (processeur, mémoire, onglets en arrière-plan, commandes en cours).

Puis **Démarrer**. Tout s'ouvre depuis la barre latérale (« Debian ») : un onglet **Terminal** et un onglet **Éditeur de code**. En SSH :

    ssh <utilisateur>@<adresse de Home Assistant> -p 2222

Vous avez tous les droits dans la Debian avec `sudo` (sans mot de passe) ; `sudo -i` ouvre une session root.

## Ce qui est conservé

Tout ce qui suit survit aux redémarrages et aux mises à jour de l'application, et fait partie des
sauvegardes de Home Assistant :

- votre dossier personnel `~` (projets dans `~/projects`, environnements Python, crontab…) ;
- `/usr/local` et `/opt` ;
- les extensions et réglages de l'éditeur de code ;
- les paquets installés à la main avec `sudo apt install` (ils sont notés et réinstallés automatiquement).

Pour garder des sauvegardes légères, ces dossiers qui se recréent tout seuls n'y sont **pas** inclus :
`node_modules`, `.venv`, `venv`, `__pycache__`, `.cache`, `.npm` et les journaux de l'éditeur.

## Accès à Home Assistant

- Fichiers : `/homeassistant` (lecture et écriture), `/share`, `/media` ; `/ssl` et `/backup` en lecture seule.
- API : la variable `$SUPERVISOR_TOKEN` et l'adresse `$HA_URL` (`http://supervisor/core`) sont prêtes. Exemple :

      ha-api "$HA_URL/api/states/sun.sun"

⚠️ Cette application donne un accès étendu à Home Assistant (configuration en écriture, API, rôle « manager »).
Protégez-la avec une clé SSH ou un mot de passe solide.

## Onglets du terminal (un par projet)

Le terminal de la barre latérale a une barre d'onglets en haut : `1 domotique │ 2 loto │ +`.

- `project loto` (ou `projet loto`) : ouvre l'onglet « loto » dans `~/projects/loto` (crée le dossier si besoin), ou y retourne s'il existe déjà. `project` seul liste les projets ; la touche Tab complète les noms.
- Changer d'onglet : clic sur l'onglet, ou `Alt+1` … `Alt+9`.
- Nouvel onglet : clic sur `+` ou `Alt+t`. Renommer : `Alt+r`.
- Double-clic sur un onglet : menu (aller, renommer, fermer, partager l'écran, nouvel onglet, onglets en arrière-plan).
- Les menus se pilotent à la souris ou au clavier (lettre entre parenthèses, flèches, Entrée, Échap).
- Écran partagé : `Alt+v` (côte à côte) ou `Alt+h` (haut / bas), aussi dans le menu de l'onglet. Clic pour changer de côté, glisser la bordure pour redimensionner, `exit` pour refermer un côté.
- Molette : remonter dans l'historique. Pour sélectionner du texte à copier, maintenez `Maj` en glissant.

### Fermer un onglet

`Alt+w` (ou double-clic sur l'onglet › « Fermer… ») ferme l'onglet. Si une commande y tourne encore, l'application demande :

- **Garder en arrière-plan** : l'onglet disparaît de la barre mais la commande continue. La barre affiche
  alors `⏸ 1 en arrière-plan` : cliquez dessus (ou `Alt+b`) pour rouvrir l'onglet. `project <nom>` le ramène aussi.
- **Arrêter et fermer l'onglet** : la commande est arrêtée et l'onglet fermé.
- **Annuler**.

Un onglet où rien ne tourne se ferme directement, tout comme avec `exit`.

### Être prévenu à la fin d'une longue commande

Quand une commande de plus de 60 secondes (réglable) se termine dans un onglet que vous ne regardez pas
(autre onglet, onglet en arrière-plan ou page fermée) :

- l'onglet affiche `✓` (réussie) ou `✗` (en erreur) jusqu'à ce que vous l'ouvriez ;
- Home Assistant affiche une notification, et votre téléphone aussi si vous avez rempli **Service de notification**.

Fermer la page n'arrête rien : tous les onglets continuent de tourner et vous les retrouvez à la réouverture.
Si le terminal est ouvert sur deux appareils, la dernière page ouverte prend la main (l'autre affiche « [detached] » : rechargez-la pour la reprendre).
Depuis SSH, `project <nom>` rejoint aussi ces onglets.

## Éditeur de code

L'onglet **Éditeur de code** ouvre VS Code (code-server) sur `~/projects`, avec son propre terminal, dans la langue de Home Assistant
(quand VS Code a un pack de langue officiel pour elle). Les extensions s'installent depuis la boutique Open VSX et sont conservées.

## Outils de développement

- `config-github` : configure git (nom, e-mail), crée votre clé SSH et connecte l'outil `gh` à votre compte GitHub.
- `gh` (GitHub), `node` / `npm` (Node.js LTS ; `npm install -g` installe dans `~/.npm-global`), `uv` / `uvx` (Python).
- L'invite de commande affiche la branche git du dossier : `~/projects/loto (main *)$`.

## Lancer une commande depuis une automatisation

Avec l'action **hassio.addon_stdin** :

```yaml
action: hassio.addon_stdin
data:
  addon: local_linux_debian   # installée depuis GitHub : xxxxxxxx_linux_debian (voir l'adresse de sa page)
  input:
    name: sauvegarde
    command: ~/projects/x/sauvegarde.sh
```

La commande s'exécute dans un onglet en arrière-plan nommé « sauvegarde » (visible avec `⏸`), avec une
notification à la fin. `input` peut aussi être simplement la commande.

## Capteurs

`sensor.debian_cpu`, `sensor.debian_memory`, `sensor.debian_background_tabs`,
`sensor.debian_running_commands` (mis à jour chaque minute, désactivables avec l'option **Capteurs**).

## Faire tourner un projet en permanence

- `~/startup.sh` (rendu exécutable avec `chmod +x`) est lancé à chaque démarrage de l'application ; journal dans `~/startup.log`.
- `crontab -e` pour les tâches planifiées.
- `tmux` pour une session qui continue après la déconnexion (le terminal de la barre latérale l'utilise déjà).

## Docker (machine virtuelle isolée)

Activez l'option **Docker**, puis redémarrez l'application. Docker tourne alors dans une petite machine virtuelle
séparée, avec son propre noyau Linux (virtualisation matérielle, KVM) : vos conteneurs ne peuvent ni voir ni toucher
Home Assistant, ses fichiers ou ses autres applications. Dans le terminal, `docker` et `docker compose` fonctionnent normalement.

- **Premier démarrage** : l'application télécharge l'image cloud officielle de Debian (environ 400 Mo, somme de contrôle
  vérifiée) et installe Docker depuis le dépôt officiel de Docker. Cela prend quelques minutes ; `docker-vm` affiche l'avancement.
- **Ressources** : options **mémoire**, **cœurs** et **disque** (1 Go, 1 cœur et 15 Go par défaut). Le disque n'occupe
  que la place réellement utilisée ; il peut être agrandi plus tard, pas réduit.
- **Ports** : seuls les ports indiqués dans **Docker : ports ouverts sur le réseau** sont joignables depuis votre réseau
  local, à l'adresse de Home Assistant. `8080` ouvre le même port ; `8081:80` ouvre le port 8081 vers le port 80 de la
  machine virtuelle. Publiez le conteneur sur ce port comme d'habitude (`docker run -p 8080:80 …`). Tous les autres ports
  restent fermés. Les ports utilisés par Home Assistant (8123, 2222…) sont refusés.
- `docker-vm` affiche l'état ; `docker-vm log` la console de la machine virtuelle ; `docker-vm ssh` ouvre un shell
  à l'intérieur ; `docker-vm reset` l'efface (tous les conteneurs, images et volumes) au prochain démarrage.
- **Sauvegardes** : le disque de la machine virtuelle n'est pas inclus dans les sauvegardes de Home Assistant (il est
  volumineux et se reconstruit). Gardez vos fichiers `docker-compose.yml` et les données importantes dans `~/projects`, qui est sauvegardé.
- Le réseau interne de Home Assistant (Supervisor, autres applications) est fermé à la machine virtuelle et à ses
  conteneurs ; Internet et votre réseau local restent joignables, comme pour n'importe quel appareil du réseau.
- À l'arrêt de l'application, la machine virtuelle est éteinte proprement.
- Nécessite une machine avec virtualisation matérielle (Raspberry Pi 4/5, la plupart des PC ; à activer dans le BIOS si besoin).

## Limites (propres aux applications)

- Pas de `systemd` / `systemctl` : utilisez `~/startup.sh` ou `crontab` (`@reboot`).
- Docker uniquement dans sa machine virtuelle isolée (voir plus haut).
- Pas d'interface graphique.

## Logiciels tiers

Cette application ne contient le code d'aucun autre projet : elle assemble, au moment de la construction,
des logiciels téléchargés depuis leurs sources officielles, chacun sous sa propre licence.

| Logiciel | Rôle | Source | Licence |
|---|---|---|---|
| Debian 12 et ses paquets (OpenSSH, tmux, git, Python…) | système | image officielle `debian:bookworm` et dépôts Debian (tmux depuis `bookworm-backports`) | licences libres de chaque paquet (voir `/usr/share/doc/*/copyright`) |
| [ttyd](https://github.com/tsl0922/ttyd) 1.7.7 | terminal web | version publiée sur GitHub, empreinte SHA-256 vérifiée | MIT |
| [code-server](https://github.com/coder/code-server) 4.131.0 | éditeur VS Code | version publiée sur GitHub, empreinte SHA-256 vérifiée | MIT |
| [QEMU](https://www.qemu.org) | machine virtuelle Docker | paquets Debian | GPL-2.0 |
| [Docker](https://www.docker.com) CLI, Compose, Buildx | commande `docker` | download.docker.com, clé de signature du dépôt vérifiée | Apache-2.0 |
| Image cloud Debian 12, Docker Engine | dans la machine virtuelle Docker (téléchargés au premier démarrage) | cloud.debian.org (SHA512 vérifié), download.docker.com | licences DFSG, Apache-2.0 |
| [Node.js](https://nodejs.org) 26 LTS | JavaScript | nodejs.org, empreinte SHASUMS256 vérifiée | MIT |
| [uv](https://github.com/astral-sh/uv) 0.13.15 | Python | version publiée sur GitHub, empreinte SHA-256 vérifiée | MIT / Apache-2.0 |
| [GitHub CLI](https://github.com/cli/cli) 2.107.0 | GitHub | version publiée sur GitHub, empreinte SHA-256 vérifiée | MIT |
| Packs de langue de VS Code | traduction de l'éditeur | Open VSX, installés au démarrage dans la langue de Home Assistant | MIT |
| nginx | serveur web interne | dépôts Debian | BSD-2-Clause |
