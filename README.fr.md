<p align="center">
  <img src="linux_debian/logo.png" alt="Linux Debian pour Home Assistant" width="250">
</p>

<p align="center">
  Une vraie Debian, complète et permanente, à côté de Home Assistant :<br>
  terminal à onglets dans la barre latérale, éditeur VS Code, SSH, <code>sudo</code>, <code>apt</code>, git, Python, Node.js…
</p>

<p align="center">
  <img src="https://img.shields.io/badge/version-1.7.0-blue" alt="Version 1.7.0">
  <img src="https://img.shields.io/badge/Raspberry%20Pi%204%2F5-aarch64-green" alt="aarch64">
  <img src="https://img.shields.io/badge/Home%20Assistant%20OS-application-41BDF5" alt="Application Home Assistant">
</p>

<p align="center"><a href="README.md">English</a> · <b>Français</b></p>

![Le terminal à onglets de Linux Debian](images/fr/terminal.png)

## Sommaire

1. [Ce que fait cette application](#1-ce-que-fait-cette-application)
2. [Ce qu'il faut avant de commencer](#2-ce-quil-faut-avant-de-commencer)
3. [Installation](#3-installation)
4. [Configuration](#4-configuration)
5. [Premiers pas](#5-premiers-pas)
6. [Aller plus loin](#6-aller-plus-loin)
7. [Mettre à jour, sauvegarder, désinstaller](#7-mettre-à-jour-sauvegarder-désinstaller)
8. [En cas de problème](#8-en-cas-de-problème)
9. [Logiciels utilisés](#9-logiciels-utilisés)

---

## 1. Ce que fait cette application

Home Assistant OS est un système fermé : on ne peut pas y installer ses propres outils.
**Linux Debian** ajoute une Debian 12 complète qui tourne en permanence à côté, dans laquelle vous avez tous les droits.

- **Terminal dans la barre latérale**, avec un onglet par projet. Les commandes continuent même si vous fermez la page.
- **Éditeur de code** (VS Code dans le navigateur).
- **Accès SSH** depuis votre ordinateur, sur le port 2222.
- **Tous les droits** : `sudo` sans mot de passe, `apt install` de n'importe quel paquet Debian.
- **Outils de développement prêts** : git, GitHub CLI, Python et `uv`, Node.js LTS.
- **Accès à Home Assistant** : la configuration (`/homeassistant`) en lecture et écriture, et l'API.
- **Docker**, isolé dans une petite machine virtuelle avec son propre noyau : vos conteneurs ne peuvent pas toucher Home Assistant.
- **Notifications** à la fin des longues commandes, **capteurs** dans Home Assistant, commandes lancées par les **automatisations**.
- **Suit votre Home Assistant** : même langue (terminal, éditeur, menus) et même fuseau horaire, automatiquement.
- **Rien ne se perd** : votre dossier personnel, vos paquets et vos réglages sont conservés aux redémarrages et aux mises à jour, et inclus dans les sauvegardes de Home Assistant.

## 2. Ce qu'il faut avant de commencer

| | |
|---|---|
| **Home Assistant** | Home Assistant OS ou Supervised (il faut le menu **Paramètres › Applications**). Les installations « Container » et « Core » ne peuvent pas installer d'applications. |
| **Matériel** | Raspberry Pi 4 ou 5 (ou autre machine ARM 64 bits). Les PC 64 bits (amd64) sont prévus mais pas encore testés. |
| **Espace disque** | environ 3 Go |
| **Mémoire** | environ 200 Mo, et 200 Mo de plus quand l'éditeur de code est ouvert, plus ce que vous donnez à Docker si vous l'activez (1 Go par défaut) |

## 3. Installation

### Étape 1 : ajouter le dépôt

Le plus simple : cliquez sur ce bouton, il ouvre directement la bonne page de votre Home Assistant.

[![Ajouter le dépôt à mon Home Assistant](https://my.home-assistant.io/badges/supervisor_add_addon_repository.svg)](https://my.home-assistant.io/redirect/supervisor_add_addon_repository/?repository_url=https%3A%2F%2Fgithub.com%2Fmylan52%2Fha-linux-debian)

Ou à la main :

1. Dans Home Assistant, allez dans **Paramètres › Applications**.
2. Cliquez sur **Installer une application** (en bas à droite).
3. Ouvrez le menu **⋮** (en haut à droite), puis **Dépôts**.

   ![Menu ⋮ › Dépôts](images/fr/menu-depots.png)

4. Cliquez sur **Ajouter**, collez l'adresse ci-dessous, puis **Ajouter** :

   ```
   https://github.com/mylan52/ha-linux-debian
   ```

   ![Ajouter le dépôt](images/fr/ajout-depot.png)

5. Fermez la fenêtre des dépôts et rechargez la page.

### Étape 2 : installer l'application

1. Dans la liste des applications, cherchez **Linux Debian** et ouvrez-la.
2. Cliquez sur **Installer**.

> ⏳ **Soyez patient** : l'installation prend de 5 à 15 minutes, car l'application est construite sur votre machine.
> Le bouton tourne pendant tout ce temps, c'est normal. Ne rechargez pas la page et n'éteignez pas Home Assistant.

## 4. Configuration

Avant de démarrer l'application, ouvrez son onglet **Configuration**.

![Onglet Configuration](images/fr/configuration.png)

| Option | À quoi ça sert | Conseil |
|---|---|---|
| **Nom d'utilisateur** | votre compte Linux dans la Debian | votre prénom en minuscules, par exemple marie |
| **Mot de passe SSH** | pour vous connecter en SSH depuis votre ordinateur | facultatif si vous ajoutez une clé SSH |
| **Clés SSH autorisées** | vos clés publiques (contenu de id_ed25519.pub) | la méthode la plus sûre |
| **Paquets à installer** | paquets apt installés à chaque démarrage | rarement utile : sudo apt install est déjà conservé |
| **Fuseau horaire** | l'heure de la Debian | laissez vide pour utiliser celui de Home Assistant |
| **Langue** | langue du terminal, de l'éditeur et des menus | laissez vide pour utiliser celle de Home Assistant |
| **Éditeur de code (VS Code)** | ajoute l'onglet « Éditeur de code » | à couper sur une machine avec peu de mémoire |
| **Notifier les commandes de plus de (secondes)** | durée à partir de laquelle vous êtes prévenu de la fin d'une commande | 60 par défaut |
| **Service de notification** | en plus de la notification de Home Assistant, prévient votre téléphone | par exemple notify.mobile_app_mon_telephone |
| **Capteurs dans Home Assistant** | crée des capteurs (processeur, mémoire, onglets…) | |
| **Docker (machine virtuelle isolée)** | active Docker (voir [Aller plus loin](#6-aller-plus-loin)) | désactivé par défaut |
| **Docker : mémoire, cœurs, disque** | ressources de la machine virtuelle Docker | 1 Go, 1 cœur et 15 Go par défaut |
| **Docker : ports ouverts sur le réseau** | ports de vos conteneurs joignables depuis votre réseau local | 8080, ou 8081:80 pour le port 8081 → port 80 |

> 🔒 Si vous n'utilisez que le terminal de la barre latérale, pas besoin de mot de passe ni de clé : l'accès passe par votre connexion à Home Assistant.
> Le mot de passe ou la clé ne servent que pour le SSH.

Cliquez sur **Enregistrer**, puis retournez dans l'onglet **Info** :

1. Activez **Afficher dans la barre latérale**.
2. Cliquez sur **Démarrer**.
3. Attendez quelques secondes, puis cliquez sur **Ouvrir l'interface utilisateur web** (ou sur **Debian** dans la barre latérale).

![L'application démarrée](images/fr/fiche.png)

## 5. Premiers pas

### Le terminal

L'entrée **Debian** de la barre latérale ouvre le terminal. Vous êtes connecté avec votre nom d'utilisateur, dans votre dossier personnel.

Essayez :

```bash
sudo apt update          # vous avez tous les droits avec sudo (sans mot de passe)
ls /homeassistant        # la configuration de Home Assistant
project domotique        # crée et ouvre l'onglet « domotique » dans ~/projects/domotique
```

**Les onglets.** Chaque projet a son onglet, en haut. Ce qui tourne dans un onglet continue quand vous changez d'onglet ou que vous fermez la page.

| Pour… | Faites… |
|---|---|
| ouvrir un projet (ou y revenir) | **project** *nom* (ou **projet** *nom*) ; **project** seul liste vos projets |
| changer d'onglet | clic sur l'onglet, ou <kbd>Alt</kbd>+<kbd>1</kbd> … <kbd>Alt</kbd>+<kbd>9</kbd> |
| nouvel onglet | clic sur **+**, ou <kbd>Alt</kbd>+<kbd>t</kbd> |
| renommer l'onglet | <kbd>Alt</kbd>+<kbd>r</kbd> |
| fermer l'onglet | <kbd>Alt</kbd>+<kbd>w</kbd>, ou tapez exit |
| partager l'écran | <kbd>Alt</kbd>+<kbd>v</kbd> (côte à côte) ou <kbd>Alt</kbd>+<kbd>h</kbd> (haut / bas) |
| tous les choix | double-clic sur un onglet |

![Menu d'un onglet](images/fr/menu-onglet.png)

**Fermer un onglet où une commande tourne encore.** L'application vous demande ce que vous voulez faire :
- **Garder en arrière-plan** : l'onglet disparaît mais la commande continue. `⏸ 1 en arrière-plan` s'affiche en haut à gauche : cliquez dessus (ou `Alt+b`) pour le rouvrir.
- **Arrêter et fermer** : la commande est arrêtée.

**La fin des longues commandes.** Quand une commande de plus d'une minute se termine dans un onglet que vous ne regardez pas, l'onglet affiche **✓** (réussie) ou **✗** (erreur), et Home Assistant vous envoie une notification.

> 💡 Pour copier du texte avec la souris, maintenez `Maj` en sélectionnant.

### L'éditeur de code

L'onglet **Éditeur de code**, en haut de la page, ouvre VS Code sur votre dossier `~/projects`, dans la langue de votre Home Assistant.
Les extensions s'installent depuis la boutique Open VSX et sont conservées.

![L'éditeur de code](images/fr/editeur.png)

### Se connecter en SSH depuis votre ordinateur

Si vous avez rempli un mot de passe ou une clé SSH dans la configuration :

```bash
ssh <votre-nom-d-utilisateur>@<adresse-de-home-assistant> -p 2222
```

Par exemple `ssh marie@homeassistant.local -p 2222`.

### Relier GitHub

```bash
config-github
```

Cette commande règle votre nom et votre e-mail pour git, crée votre clé SSH et connecte la commande `gh` à votre compte GitHub.
Quand elle vous propose de connecter `gh`, répondez **o** : elle affiche un code, à saisir sur https://github.com/login/device depuis votre ordinateur.

## 6. Aller plus loin

<details>
<summary><b>Lancer une commande depuis une automatisation</b></summary>

```yaml
action: hassio.addon_stdin
data:
  addon: <identifiant de l'application>   # visible dans l'adresse de sa page, par exemple xxxxxxxx_linux_debian
  input:
    name: sauvegarde
    command: ~/projects/sauvegarde/lancer.sh
```

La commande tourne dans un onglet en arrière-plan nommé « sauvegarde », et vous recevez une notification à la fin.
</details>

<details>
<summary><b>Les capteurs</b></summary>

`sensor.debian_cpu`, `sensor.debian_memory`, `sensor.debian_background_tabs` et `sensor.debian_running_commands`, mis à jour chaque minute.
Ils se désactivent avec l'option **Capteurs dans Home Assistant**.
</details>

<details>
<summary><b>Docker</b></summary>

Activez l'option **Docker** et redémarrez l'application. Docker tourne dans une petite machine virtuelle séparée, avec son propre noyau Linux :
les conteneurs ne peuvent ni voir ni toucher Home Assistant, ses fichiers ou son réseau interne. Internet et votre réseau local restent joignables.

- Le premier démarrage télécharge Debian (environ 400 Mo) et installe Docker : quelques minutes. `docker-vm` affiche l'avancement.
- Ensuite, `docker` et `docker compose` s'utilisent normalement dans le terminal.
- Pour joindre un conteneur depuis votre réseau, ajoutez son port dans **Docker : ports ouverts sur le réseau** (ex. `8080`), puis publiez-le : `docker run -p 8080:80 nginx`. Les autres ports restent fermés.
- `docker-vm` (état), `docker-vm log` (console), `docker-vm ssh` (shell dans la machine virtuelle), `docker-vm reset` (efface tout).
- Le disque de la machine virtuelle n'est pas inclus dans les sauvegardes de Home Assistant : gardez vos fichiers `docker-compose.yml` dans `~/projects`.
- Nécessite la virtualisation matérielle (Raspberry Pi 4/5, la plupart des PC).
</details>

<details>
<summary><b>Faire tourner un programme en permanence</b></summary>

- `~/startup.sh` (rendez-le exécutable avec `chmod +x ~/startup.sh`) est lancé à chaque démarrage de l'application ; son journal est dans `~/startup.log`.
- `crontab -e` pour les tâches planifiées (`@reboot` fonctionne aussi).
</details>

<details>
<summary><b>Utiliser l'API de Home Assistant</b></summary>

Les variables `$SUPERVISOR_TOKEN` et `$HA_URL` sont prêtes dans le terminal :

```bash
curl -s -H "Authorization: Bearer $SUPERVISOR_TOKEN" "$HA_URL/api/states/sun.sun"
```
</details>

La documentation complète se trouve aussi dans l'onglet **Documentation** de l'application (en anglais) et dans [DOCS.fr.md](linux_debian/DOCS.fr.md) (en français).

## 7. Mettre à jour, sauvegarder, désinstaller

- **Mettre à jour** : quand une nouvelle version sort, Home Assistant la propose dans **Paramètres**. La mise à jour reconstruit l'application (quelques minutes). Votre dossier personnel, vos paquets et vos réglages sont conservés.
- **Sauvegarder** : l'application fait partie des sauvegardes de Home Assistant. Les dossiers qui se recréent tout seuls (`node_modules`, `.venv`, caches, la machine virtuelle Docker) n'y sont pas inclus, pour garder des sauvegardes légères.
- **Désinstaller** : ⚠️ la désinstallation **efface votre dossier personnel**, avec tous vos projets. Faites une sauvegarde avant, ou copiez vos projets ailleurs (par exemple dans `/share`).

## 8. En cas de problème

| Problème | Solution |
|---|---|
| L'installation semble bloquée | Elle prend de 5 à 15 minutes. Suivez-la dans **Paramètres › Système › Journaux**, en choisissant « Supervisor ». |
| Le terminal affiche « detached » | Le terminal a été ouvert sur un autre appareil ou un autre onglet du navigateur. Rechargez la page pour le reprendre. |
| L'éditeur de code n'est pas dans votre langue | Rechargez la page de l'éditeur (touche F5). Les langues sans pack de langue officiel de VS Code restent en anglais. |
| La commande su refuse le mot de passe | C'est normal : tapez sudo devant votre commande, ou sudo -i pour devenir root. |
| La commande systemctl ne marche pas | Il n'y a pas de systemd dans une application Home Assistant : utilisez plutôt le fichier startup.sh ou crontab (voir plus haut). |
| Docker indique qu'il est désactivé ou en démarrage | Activez l'option **Docker** et redémarrez l'application. Au premier démarrage, patientez quelques minutes : la commande docker-vm affiche l'avancement. |
| Vous avez besoin d'une interface graphique | Ce n'est pas possible dans une application Home Assistant. |
| Un autre problème | Ouvrez un ticket dans l'onglet [Issues](https://github.com/mylan52/ha-linux-debian/issues), avec le journal de l'application (onglet **Journal**). |

> ⚠️ **Sécurité** : cette application a un accès étendu à Home Assistant (configuration en écriture, API).
> Si vous activez le SSH, protégez-le avec une clé SSH ou un mot de passe solide.

## 9. Logiciels utilisés

Cette application ne contient le code d'aucun autre projet. À l'installation, elle télécharge depuis leurs sources officielles,
en vérifiant leur empreinte, les logiciels suivants, chacun sous sa propre licence :
Debian 12 et ses paquets, [ttyd](https://github.com/tsl0922/ttyd) (MIT), [code-server](https://github.com/coder/code-server) (MIT),
[Node.js](https://nodejs.org) (MIT), [QEMU](https://www.qemu.org) (GPL-2.0), [Docker](https://www.docker.com) (Apache-2.0, dans la machine virtuelle et son client), [uv](https://github.com/astral-sh/uv) (MIT / Apache-2.0) et [GitHub CLI](https://github.com/cli/cli) (MIT).
Le détail est dans la [documentation](linux_debian/DOCS.fr.md#logiciels-tiers).

## Licence

Ce dépôt est distribué sous la **licence PolyForm Noncommercial 1.0.0**. L'utilisation, la modification et la redistribution sont autorisées uniquement dans les conditions prévues par cette licence. L'utilisation commerciale n'est pas accordée. Consulter [LICENSE](LICENSE) ou https://polyformproject.org/licenses/noncommercial/1.0.0.

Copyright (c) 2026 mylan52.
