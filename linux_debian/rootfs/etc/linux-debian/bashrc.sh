# Add-on « Linux Debian » : réglages des sessions interactives (lu depuis ~/.bashrc)
[ -n "${PS1:-}" ] || return 0

# Réglages choisis dans les options de l'add-on (seuil et service de notification)
[ -r /etc/linux-debian/reglages.sh ] && . /etc/linux-debian/reglages.sh

# Outils installés par l'utilisateur (npm -g, pipx/uv tool…)
export NPM_CONFIG_PREFIX="$HOME/.npm-global"
case ":$PATH:" in *":$HOME/.local/bin:"*) ;; *) PATH="$HOME/.local/bin:$HOME/.npm-global/bin:$PATH" ;; esac
export PATH

# Prompt with the git branch: user@debian:~/projects/demo (main *)$
if [ -r /usr/lib/git-core/git-sh-prompt ]; then
  . /usr/lib/git-core/git-sh-prompt
  GIT_PS1_SHOWDIRTYSTATE=1
  PS1='\[\e[1;32m\]\u@\h\[\e[0m\]:\[\e[1;34m\]\w\[\e[0;33m\]$(__git_ps1 " (%s)")\[\e[0m\]\$ '
fi

# Prévenir quand une longue commande se termine dans un onglet qu'on ne regarde pas
__ld_t0=0
PS0='${__ld_t0:0:$((__ld_t0 = EPOCHSECONDS, 0))}'
__ld_apres_commande() {
  local code=$? debut=$__ld_t0 duree cmd
  __ld_t0=0
  if [ "$debut" -gt 0 ] && [ -n "${TMUX_PANE:-}" ]; then
    duree=$(( EPOCHSECONDS - debut ))
    if [ "$duree" -ge "${LD_SEUIL:-60}" ]; then
      cmd=$(HISTTIMEFORMAT='' history 1 | sed 's/^ *[0-9]* *//')
      ( /usr/bin/onglets fin "$code" "$duree" "$cmd" >/dev/null 2>&1 & )
    fi
  fi
  return $code
}
case ";${PROMPT_COMMAND:-};" in
  *";__ld_apres_commande;"*) ;;
  *) PROMPT_COMMAND="__ld_apres_commande${PROMPT_COMMAND:+;$PROMPT_COMMAND}" ;;
esac

# Docker runs in the isolated virtual machine: a clear message while it is off or still starting
docker() {
  if [ ! -S /run/docker-vm/docker.sock ]; then docker-vm --court >&2; return 1; fi
  command docker "$@"
}
