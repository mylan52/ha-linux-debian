# Texts shown by the add-on, in English (default) and French.
# The language is chosen at start-up by run.sh (same as Home Assistant, or the "langue" option)
# and written to /etc/linux-debian/langue.sh. Any language other than French uses English.
[ -r /etc/linux-debian/langue.sh ] && . /etc/linux-debian/langue.sh

if [ "${LD_LANGUE:-en}" = fr ]; then
  # --- onglets (tabs) ---
  T_NOTIF_OK="Debian : commande terminée ✓"
  T_NOTIF_ERREUR="Debian : commande en échec ✗ (code %s)"
  T_NOTIF_MESSAGE="« %s » dans l'onglet « %s » — %s"
  T_LANCEE_PAR_HA="(lancée par Home Assistant le %s)"
  T_FORMAT_DATE="%d/%m à %H:%M"
  T_TERMINE="Terminé (code %s) en %s"
  T_FERMER_TITRE="Fermer l'onglet « #{window_name} »"
  T_GARDER="Garder « #{pane_current_command} » en arrière-plan";  K_GARDER=g
  T_ARRETER="Arrêter « #{pane_current_command} » et fermer l'onglet"; K_ARRETER=a
  T_ANNULER="Annuler"
  T_GARDE_MESSAGE="Onglet gardé en arrière-plan (Alt+b ou clic sur ⏸ pour le retrouver)"
  T_ETAT_OK="terminé ✓"; T_ETAT_ERREUR="erreur ✗"; T_ETAT_FINI="terminé"; T_ETAT_EN_COURS="%s en cours"
  T_AUCUN_FOND="Aucun onglet en arrière-plan"
  T_ONGLETS_FOND="Onglets en arrière-plan"
  T_ALLER="Aller à cet onglet";                K_ALLER=a
  T_RENOMMER="Renommer…";                      K_RENOMMER=r
  T_NOUVEAU_NOM="Nouveau nom :"
  T_FERMER="Fermer…";                          K_FERMER=f
  T_COTE_A_COTE="Partager l'écran côte à côte"; K_COTE_A_COTE=v
  T_HAUT_BAS="Partager l'écran haut / bas";    K_HAUT_BAS=h
  T_NOUVEL_ONGLET="Nouvel onglet";             K_NOUVEL_ONGLET=n
  T_ONGLETS_FOND_MENU="Onglets en arrière-plan…"; K_ONGLETS_FOND=b
  # --- project ---
  T_PROJETS_DANS="Projets dans %s :"
  T_PROJET_USAGE="Utilisation : project <nom>   (crée le dossier s'il n'existe pas)"
  T_PROJET_INVALIDE="Nom de projet invalide : « %s » (lettres, chiffres, . _ - ; pas d'espace)"
  T_PROJET_IMPOSSIBLE="Impossible de créer %s"
  T_PROJET_NOUVEAU="Nouveau projet : %s"
  # --- capteurs (sensors) ---
  T_CAPTEUR_CPU="Debian - Processeur"
  T_CAPTEUR_MEMOIRE="Debian - Mémoire"
  T_CAPTEUR_FOND="Debian - Onglets en arrière-plan"
  T_CAPTEUR_EN_COURS="Debian - Commandes en cours"
  # --- page web, barre d'onglets ---
  T_WEB_TERMINAL="Terminal"
  T_WEB_EDITEUR="Éditeur de code"
  T_TMUX_FOND="en arrière-plan"
  T_TMUX_NOM_ONGLET="Nom de l'onglet :"
  # --- config-github ---
  T_GH_TITRE="=== Configuration de git et GitHub ==="
  T_GH_NOM="Votre nom (affiché dans vos commits) : "
  T_GH_EMAIL="Votre e-mail GitHub : "
  T_GH_CREATION_CLE="Création de votre clé SSH. Vous pouvez lui donner une phrase de passe, ou appuyer sur Entrée pour ne pas en mettre."
  T_GH_CLE_PRESENTE="✓ Clé SSH déjà présente (~/.ssh/id_ed25519)"
  T_GH_CLE_PUBLIQUE="Votre clé publique :"
  T_GH_DEJA_CONNECTE="✓ gh est déjà connecté à GitHub"
  T_GH_QUESTION="Connecter maintenant gh à votre compte GitHub (il ajoutera la clé pour vous) ? [o/N] "
  T_GH_OUI="^[oOyY]"
  T_GH_A_LA_MAIN="Pour ajouter la clé à la main : https://github.com/settings/ssh/new (collez la clé ci-dessus)."
  T_GH_TEST="Test de la connexion SSH à GitHub…"
  T_GH_REUSSI="✓ Connexion à GitHub réussie : vous pouvez faire « git clone git@github.com:compte/depot.git »"
  T_GH_PHRASE="✓ Votre clé est bien enregistrée sur GitHub. Sa phrase de passe vous sera demandée à chaque envoi (git push)."
  T_GH_ECHEC="✗ GitHub ne reconnaît pas encore votre clé. Ajoutez-la sur https://github.com/settings/ssh/new puis relancez config-github."
  # --- docker-vm ---
  T_DVM_DESACTIVE="Docker est désactivé : activez l'option « Docker » de l'application, puis redémarrez-la."
  T_DVM_PAS_KVM="Docker a besoin de la virtualisation matérielle (/dev/kvm), que cette machine ne propose pas."
  T_DVM_TELECHARGEMENT="Docker : téléchargement de Debian pour la machine virtuelle (environ 400 Mo, au premier démarrage seulement)"
  T_DVM_INSTALLATION="Docker : installation de Docker dans la machine virtuelle (quelques minutes, au premier démarrage seulement)"
  T_DVM_DEMARRAGE="Docker : démarrage de la machine virtuelle"
  T_DVM_PRET="Docker est prêt"
  T_DVM_ARRET="Arrêt propre de la machine virtuelle Docker"
  T_DVM_ARRETE="Docker : machine virtuelle arrêtée"
  T_DVM_ERREUR="Docker : erreur (voir le journal de l'application, ou docker-vm log)"
  T_DVM_RESUME="Machine virtuelle Docker : %s Mo de mémoire, %s cœur(s), %s Go de disque ; ports ouverts : %s"
  T_DVM_AUCUN_PORT="aucun"
  T_DVM_REINIT_CONFIRMER="Cela efface la machine virtuelle avec TOUS vos conteneurs, images et volumes. Tapez « oui » pour confirmer : "
  T_DVM_OUI="oui"
  T_DVM_REINIT_FAIT="La machine virtuelle sera effacée au prochain démarrage de l'application : redémarrez-la."
else
  # --- tabs ---
  T_NOTIF_OK="Debian: command finished ✓"
  T_NOTIF_ERREUR="Debian: command failed ✗ (exit code %s)"
  T_NOTIF_MESSAGE="\"%s\" in tab \"%s\" — %s"
  T_LANCEE_PAR_HA="(started by Home Assistant on %s)"
  T_FORMAT_DATE="%Y-%m-%d at %H:%M"
  T_TERMINE="Finished (exit code %s) in %s"
  T_FERMER_TITRE="Close tab \"#{window_name}\""
  T_GARDER="Keep \"#{pane_current_command}\" running in the background"; K_GARDER=k
  T_ARRETER="Stop \"#{pane_current_command}\" and close the tab";        K_ARRETER=s
  T_ANNULER="Cancel"
  T_GARDE_MESSAGE="Tab kept in the background (Alt+b or click ⏸ to bring it back)"
  T_ETAT_OK="finished ✓"; T_ETAT_ERREUR="error ✗"; T_ETAT_FINI="finished"; T_ETAT_EN_COURS="%s running"
  T_AUCUN_FOND="No tabs in the background"
  T_ONGLETS_FOND="Background tabs"
  T_ALLER="Go to this tab";         K_ALLER=g
  T_RENOMMER="Rename…";             K_RENOMMER=r
  T_NOUVEAU_NOM="New name:"
  T_FERMER="Close…";                K_FERMER=c
  T_COTE_A_COTE="Split side by side"; K_COTE_A_COTE=v
  T_HAUT_BAS="Split top / bottom";  K_HAUT_BAS=h
  T_NOUVEL_ONGLET="New tab";        K_NOUVEL_ONGLET=n
  T_ONGLETS_FOND_MENU="Background tabs…"; K_ONGLETS_FOND=b
  # --- project ---
  T_PROJETS_DANS="Projects in %s:"
  T_PROJET_USAGE="Usage: project <name>   (creates the folder if it does not exist)"
  T_PROJET_INVALIDE="Invalid project name: \"%s\" (letters, digits, . _ - ; no spaces)"
  T_PROJET_IMPOSSIBLE="Cannot create %s"
  T_PROJET_NOUVEAU="New project: %s"
  # --- sensors ---
  T_CAPTEUR_CPU="Debian - CPU"
  T_CAPTEUR_MEMOIRE="Debian - Memory"
  T_CAPTEUR_FOND="Debian - Background tabs"
  T_CAPTEUR_EN_COURS="Debian - Running commands"
  # --- web page, tab bar ---
  T_WEB_TERMINAL="Terminal"
  T_WEB_EDITEUR="Code editor"
  T_TMUX_FOND="in the background"
  T_TMUX_NOM_ONGLET="Tab name:"
  # --- config-github ---
  T_GH_TITRE="=== git and GitHub setup ==="
  T_GH_NOM="Your name (shown in your commits): "
  T_GH_EMAIL="Your GitHub e-mail: "
  T_GH_CREATION_CLE="Creating your SSH key. You can give it a passphrase, or press Enter for none."
  T_GH_CLE_PRESENTE="✓ SSH key already present (~/.ssh/id_ed25519)"
  T_GH_CLE_PUBLIQUE="Your public key:"
  T_GH_DEJA_CONNECTE="✓ gh is already connected to GitHub"
  T_GH_QUESTION="Connect gh to your GitHub account now (it will add the key for you)? [y/N] "
  T_GH_OUI="^[yYoO]"
  T_GH_A_LA_MAIN="To add the key by hand: https://github.com/settings/ssh/new (paste the key above)."
  T_GH_TEST="Testing the SSH connection to GitHub…"
  T_GH_REUSSI="✓ Connected to GitHub: you can now run \"git clone git@github.com:account/repo.git\""
  T_GH_PHRASE="✓ Your key is registered on GitHub. Its passphrase will be asked for on every push (git push)."
  T_GH_ECHEC="✗ GitHub does not recognise your key yet. Add it at https://github.com/settings/ssh/new then run config-github again."
  # --- docker-vm ---
  T_DVM_DESACTIVE="Docker is turned off: turn on the \"Docker\" option of the app, then restart it."
  T_DVM_PAS_KVM="Docker needs hardware virtualization (/dev/kvm), which this machine does not offer."
  T_DVM_TELECHARGEMENT="Docker: downloading Debian for the virtual machine (about 400 MB, first start only)"
  T_DVM_INSTALLATION="Docker: installing Docker in the virtual machine (a few minutes, first start only)"
  T_DVM_DEMARRAGE="Docker: starting the virtual machine"
  T_DVM_PRET="Docker is ready"
  T_DVM_ARRET="Shutting down the Docker virtual machine cleanly"
  T_DVM_ARRETE="Docker: virtual machine stopped"
  T_DVM_ERREUR="Docker: error (see the log of the app, or docker-vm log)"
  T_DVM_RESUME="Docker virtual machine: %s MB of memory, %s core(s), %s GB of disk; open ports: %s"
  T_DVM_AUCUN_PORT="none"
  T_DVM_REINIT_CONFIRMER="This erases the virtual machine with ALL your containers, images and volumes. Type \"yes\" to confirm: "
  T_DVM_OUI="yes"
  T_DVM_REINIT_FAIT="The virtual machine will be erased at the next start of the app: restart it."
fi
