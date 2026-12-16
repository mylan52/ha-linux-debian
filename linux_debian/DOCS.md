# Linux Debian

Une Debian 12 complète qui tourne en permanence à côté de Home Assistant, avec un terminal
dans la barre latérale (« Debian ») et un accès SSH.

## Première configuration

Dans l'onglet **Configuration** de l'add-on :

- **utilisateur** : ton nom d'utilisateur Linux (par défaut `utilisateur`).
- **mot_de_passe** : le mot de passe pour te connecter en SSH (facultatif si tu ajoutes une clé).
- **cles_ssh** : tes clés publiques SSH (le contenu de `id_ed25519.pub`), une par ligne. Recommandé.
- **paquets** : des paquets `apt` à installer automatiquement à chaque démarrage, par exemple `nodejs`, `npm`, `ffmpeg`.
- **fuseau_horaire** : par exemple `Europe/Paris`.
- **editeur_code** : active l'éditeur VS Code dans le navigateur (onglet « Éditeur de code »). Environ 200 Mo de mémoire.
- **notification_apres_secondes** : durée minimale d'une commande pour être prévenu de sa fin (60 par défaut).
- **service_notification** : en plus de la notification Home Assistant, un service de notification, par exemple `notify.mobile_app_mon_telephone`.
- **capteurs** : publie des capteurs dans Home Assistant (processeur, mémoire, onglets en arrière-plan, commandes en cours).

Puis **Démarrer**. Tout s'ouvre depuis la barre latérale (« Debian ») : un onglet **Terminal** et un onglet **Éditeur de code**. En SSH :

    ssh <utilisateur>@<adresse de Home Assistant> -p 2222

Tu as tous les droits dans la Debian avec `sudo` (sans mot de passe) ; `sudo -i` ouvre une session root.

## Ce qui est conservé

Tout ce qui suit survit aux redémarrages et aux mises à jour de l'add-on, et fait partie des
sauvegardes de Home Assistant :

- ton dossier personnel `~` (projets dans `~/projets`, environnements Python, crontab…) ;
- `/usr/local` et `/opt` ;
- les extensions et réglages de l'éditeur de code ;
- les paquets installés à la main avec `sudo apt install` (ils sont notés et réinstallés automatiquement).

Pour garder des sauvegardes légères, ces dossiers qui se recréent tout seuls n'y sont **pas** inclus :
`node_modules`, `.venv`, `venv`, `__pycache__`, `.cache`, `.npm` et les journaux de l'éditeur.

## Accès à Home Assistant

- Fichiers : `/homeassistant` (lecture et écriture), `/share`, `/media` ; `/ssl` et `/backup` en lecture seule.
- API : la variable `$SUPERVISOR_TOKEN` et l'adresse `$HA_URL` (`http://supervisor/core`) sont prêtes. Exemple :

      ha-api "$HA_URL/api/states/sun.sun"

⚠️ Cet add-on donne un accès étendu à Home Assistant (configuration en écriture, API, rôle « manager »).
Protège-le avec une clé SSH ou un mot de passe solide.

## Onglets du terminal (un par projet)

Le terminal de la barre latérale a une barre d'onglets en haut : `1 domotique │ 2 loto │ +`.

- `projet loto` : ouvre l'onglet « loto » dans `~/projets/loto` (crée le dossier si besoin), ou y retourne s'il existe déjà. `projet` seul liste les projets ; la touche Tab complète les noms.
- Changer d'onglet : clic sur l'onglet, ou `Alt+1` … `Alt+9`.
- Nouvel onglet : clic sur `+` ou `Alt+t`. Renommer : `Alt+r`.
- Double-clic sur un onglet : menu (aller, renommer, fermer, nouvel onglet, onglets en arrière-plan).
- Les menus se pilotent à la souris ou au clavier (lettre entre parenthèses, flèches, Entrée, Échap).
- Écran partagé : `Alt+v` (côte à côte) ou `Alt+h` (haut / bas), aussi dans le menu de l'onglet. Clic pour changer de côté, glisser la bordure pour redimensionner, `exit` pour refermer un côté.
- Molette : remonter dans l'historique. Pour sélectionner du texte à copier, maintiens `Maj` en glissant.

### Fermer un onglet

`Alt+w` (ou double-clic sur l'onglet › « Fermer… ») ferme l'onglet. Si une commande y tourne encore, l'add-on demande :

- **Garder en arrière-plan** : l'onglet disparaît de la barre mais la commande continue. La barre affiche
  alors `⏸ 1 en arrière-plan` : clique dessus (ou `Alt+b`) pour rouvrir l'onglet. `projet <nom>` le ramène aussi.
- **Arrêter et fermer** : la commande est arrêtée et l'onglet fermé.
- **Annuler**.

Un onglet où rien ne tourne se ferme directement, tout comme avec `exit`.

### Être prévenu à la fin d'une longue commande

Quand une commande de plus de 60 secondes (réglable) se termine dans un onglet que tu ne regardes pas
(autre onglet, onglet en arrière-plan ou page fermée) :

- l'onglet affiche `✓` (réussie) ou `✗` (en erreur) jusqu'à ce que tu l'ouvres ;
- Home Assistant affiche une notification, et ton téléphone aussi si tu as rempli **service_notification**.

Fermer la page n'arrête rien : tous les onglets continuent de tourner et tu les retrouves à la réouverture.
Si le terminal est ouvert sur deux appareils, la dernière page ouverte prend la main (l'autre affiche « [detached] » : recharge-la pour la reprendre).
Depuis SSH, `projet <nom>` rejoint aussi ces onglets.

## Éditeur de code

L'onglet **Éditeur de code** ouvre VS Code (code-server) sur `~/projets`, en français, avec son propre terminal.
Les extensions s'installent depuis la boutique Open VSX et sont conservées.

## Outils de développement

- `config-github` : configure git (nom, e-mail), crée ta clé SSH et connecte l'outil `gh` à ton compte GitHub.
- `gh` (GitHub), `node` / `npm` (Node.js LTS ; `npm install -g` installe dans `~/.npm-global`), `uv` / `uvx` (Python).
- L'invite de commande affiche la branche git du dossier : `~/projets/loto (main *)$`.

## Lancer une commande depuis une automatisation

Avec l'action **hassio.addon_stdin** :

```yaml
action: hassio.addon_stdin
data:
  addon: local_linux_debian
  input:
    nom: sauvegarde
    commande: ~/projets/x/sauvegarde.sh
```

La commande s'exécute dans un onglet en arrière-plan nommé « sauvegarde » (visible avec `⏸`), avec une
notification à la fin. `input` peut aussi être simplement la commande.

## Capteurs

`sensor.debian_processeur`, `sensor.debian_memoire`, `sensor.debian_onglets_arriere_plan`,
`sensor.debian_commandes_en_cours` (mis à jour chaque minute, désactivables avec l'option **capteurs**).

## Faire tourner un projet en permanence

- `~/demarrage.sh` (rendu exécutable avec `chmod +x`) est lancé à chaque démarrage de l'add-on ; journal dans `~/demarrage.log`.
- `crontab -e` pour les tâches planifiées.
- `tmux` pour une session qui continue après la déconnexion (le terminal de la barre latérale l'utilise déjà).

## Limites (propres aux add-ons)

- Pas de `systemd` / `systemctl` : utilise `~/demarrage.sh` ou `crontab` (`@reboot`).
- Pas de Docker à l'intérieur de la Debian.
- Pas d'interface graphique.

## Logiciels tiers

Cet add-on ne contient le code d'aucun autre projet : il assemble, au moment de la construction,
des logiciels téléchargés depuis leurs sources officielles, chacun sous sa propre licence.

| Logiciel | Rôle | Source | Licence |
|---|---|---|---|
| Debian 12 et ses paquets (OpenSSH, tmux, git, Python…) | système | image officielle `debian:bookworm` et dépôts Debian (tmux depuis `bookworm-backports`) | licences libres de chaque paquet (voir `/usr/share/doc/*/copyright`) |
| [ttyd](https://github.com/tsl0922/ttyd) 1.7.7 | terminal web | version publiée sur GitHub, empreinte SHA-256 vérifiée | MIT |
| [code-server](https://github.com/coder/code-server) 4.131.0 | éditeur VS Code | version publiée sur GitHub, empreinte SHA-256 vérifiée | MIT |
| [Node.js](https://nodejs.org) 26 LTS | JavaScript | nodejs.org, empreinte SHASUMS256 vérifiée | MIT |
| [uv](https://github.com/astral-sh/uv) 0.13.15 | Python | version publiée sur GitHub, empreinte SHA-256 vérifiée | MIT / Apache-2.0 |
| [GitHub CLI](https://github.com/cli/cli) 2.107.0 | GitHub | version publiée sur GitHub, empreinte SHA-256 vérifiée | MIT |
| nginx | serveur web interne | dépôts Debian | BSD-2-Clause |
