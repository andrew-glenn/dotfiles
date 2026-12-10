[[ ! -d "$PWD" ]] && cd ~

HISTFILE=~/.zsh_history
HISTSIZE=50000
SAVEHIST=50000
setopt SHARE_HISTORY
setopt EXTENDED_HISTORY
setopt INC_APPEND_HISTORY
setopt HIST_IGNORE_DUPS
setopt HIST_IGNORE_ALL_DUPS
setopt HIST_IGNORE_SPACE
setopt HIST_REDUCE_BLANKS
setopt HIST_VERIFY

[[ -o interactive ]] || return

# Force emacs keymap so ^R history search works.
# (zsh picks viins when EDITOR is vim/nvim, where ^R is unbound.)
bindkey -e

(( $+commands[nvim] )) && export EDITOR=nvim || export EDITOR=vim
[[ -n "${TMUX}" ]] && export TERM=tmux-256color
[[ -L ${HOME}/.tmux.conf ]] && export DOTFILES_GIT_REPO=${DOTFILES_GIT_REPO:-$(git -C ${$(readlink -f ${HOME}/.tmux.conf)%%tmux.conf} rev-parse --show-toplevel)}

export LESS_TERMCAP_mb=$'\e[1;32m'
export LESS_TERMCAP_md=$'\e[1;32m'
export LESS_TERMCAP_me=$'\e[0m'
export LESS_TERMCAP_se=$'\e[0m'
export LESS_TERMCAP_so=$'\e[01;33m'
export LESS_TERMCAP_ue=$'\e[0m'
export LESS_TERMCAP_us=$'\e[1;4;31m'

update_path_if_exists() {
  [[ ":${PATH}:" == *":${1}:"* ]] && return
  [[ -d ${1} ]] && export PATH="${PATH}:${1}"
}

source_if_exists() { [[ -f ${1} ]] && source ${1} }

if [[ -z "$SKIP_OMZ" ]]; then
  if [[ -r "${XDG_CACHE_HOME:-$HOME/.cache}/p10k-instant-prompt-${(%):-%n}.zsh" ]]; then
    source "${XDG_CACHE_HOME:-$HOME/.cache}/p10k-instant-prompt-${(%):-%n}.zsh"
  fi
fi

source_if_exists ${XDG_DATA_HOME:-$HOME/.local/share}/powerlevel10k/powerlevel10k.zsh-theme
export POWERLEVEL9K_CONFIG_FILE=${XDG_CONFIG_HOME:-$HOME/.config}/p10k/p10k.zsh
source_if_exists ${POWERLEVEL9K_CONFIG_FILE}

update_path_if_exists /opt/homebrew/bin
update_path_if_exists /usr/local/bin
update_path_if_exists /opt/homebrew/opt/gnu-sed/libexec/gnubin
update_path_if_exists ${HOME}/bin
update_path_if_exists ${HOME}/.cargo/bin
update_path_if_exists ${HOME}/.local/bin
update_path_if_exists ${HOME}/.toolbox/bin
update_path_if_exists ${HOME}/.aim/mcp-servers

if [[ -d "${HOME}/.pyenv" ]]; then
  export PYENV_ROOT="$HOME/.pyenv"
  export PATH="$PYENV_ROOT/bin:$PYENV_ROOT/shims:$PATH"
  pyenv() {
    unfunction pyenv
    eval "$(command pyenv init --path)"
    eval "$(command pyenv init -)"
    pyenv "$@"
  }
fi

[[ -f ${HOME}/.local/bin/mise && -f ${DOTFILES_GIT_REPO}/zsh/mise-include.zsh ]] && source ${DOTFILES_GIT_REPO}/zsh/mise-include.zsh
[ -r ${HOME}/bin/configure-ssh-agent.sh ] && source ${HOME}/bin/configure-ssh-agent.sh

alias ll="ls -lah"
(( $+commands[lsd] )) && alias ls="lsd"
(( $+commands[bat] )) && alias cat="bat" || { (( $+commands[batcat] )) && alias cat="batcat" }
[[ -f ${DOTFILES_GIT_REPO}/scripts/claude-sandbox.sh && ! -e ${HOME}/.config/claude-local-only ]] && alias claude="${DOTFILES_GIT_REPO}/scripts/claude-sandbox.sh"
(( $+commands[colordiff] )) && diff() { command colordiff -u "$@" }

(( $+commands[direnv] )) && eval "$(direnv hook zsh)"

_set_cursor_shape() { print -n '\e[4 q' }
_chpwd_refresh_prompt() { zle && zle reset-prompt }
autoload -Uz add-zsh-hook
add-zsh-hook precmd _set_cursor_shape
add-zsh-hook chpwd _chpwd_refresh_prompt

tn() {
  local detach=true
  local cmd=""
  local name="$1"; shift

  while [[ "$1" == -* ]]; do
    case "$1" in
      -d) detach=false; shift ;;
      -c) shift; cmd="$1"; shift ;;
      *) shift ;;
    esac
  done

  local orig=""
  if [[ -n "$TMUX" ]]; then
    orig="$(tmux display-message -p '#S')"
  fi

  if [[ -n "$cmd" ]]; then
    local wrapped="$cmd"
    if [[ -n "$orig" ]]; then
      wrapped="$cmd; tmux switch-client -t $orig; tmux kill-session -t $name"
    fi
    tmux new-session -d -s "$name" "SKIP_OMZ=1 zsh -ic '${wrapped}'"
  else
    tmux new-session -d -s "$name"
  fi

  if [[ -n "$TMUX" ]]; then
    tmux switch-client -t "$name"
  elif $detach; then
    tmux attach-session -t "$name"
  fi
  tmux kill-pane -t ${orig}
}
alias tn=" tn"

ta() {
  local s="${1:-main}"
  tmux attach -d -t "$s" 2>/dev/null || tmux new-session -s "$s"
}

s() {
  local host="${1:?Usage: s <host>}"
  local session="${host%%.*}"
  if tmux has-session -t "${session}" 2>/dev/null; then
    [[ -n "${TMUX}" ]] && tmux switch-client -t "${session}" || tmux attach -t "${session}"
    return
  fi
  tmux new-session -d -s "${session}"
  tmux send-keys -t "${session}" "ssh ${host}" Enter
  [[ -n "${TMUX}" ]] && tmux switch-client -t "${session}" || tmux attach -t "${session}"
}

kill-sp() {
  read -q "?Kill the scratch session for real? [y/N] " || { echo "\nSpared."; return; }
  echo
  tmux kill-session -t scratch
  echo "Dead. For real."
}

kag() {
  if [ "$PWD" = "$HOME" ]; then
    local tmpdir=$(mktemp -d "${TMPDIR:-/tmp}/kiro-scratch.XXXXXX")
    (cd "$tmpdir" && command kiro-cli chat --agent AG "$@")
    KIRO_AGENT=AG ~/.kiro/hooks/extract-transcript.sh "$tmpdir"
    rm -rf "$tmpdir"
  else
    command kiro-cli chat --agent AG "$@"
    KIRO_AGENT=AG ~/.kiro/hooks/extract-transcript.sh "$PWD" &!
  fi
}

sp() {
  if ! tmux has-session -t scratch 2>/dev/null; then
    tmux new-session -d -e TMUX_SCRATCH_SESSION=true -s scratch 'kiro-cli chat --agent sp'
  fi
  [[ -n "$TMUX" ]] && tmux switch-client -t scratch:sp || tmux attach -t scratch:sp
}

# fzf: fuzzy ^R history + ^T file / Alt-C dir, with preview and color
if (( $+commands[fzf] )); then
  source /usr/share/doc/fzf/examples/key-bindings.zsh 2>/dev/null \
    || source /usr/share/fzf/key-bindings.zsh 2>/dev/null
  source /usr/share/doc/fzf/examples/completion.zsh 2>/dev/null \
    || source /usr/share/fzf/completion.zsh 2>/dev/null

  export FZF_DEFAULT_OPTS="
    --height=60% --layout=reverse --border=rounded --info=inline
    --color=fg:#c0caf5,bg:-1,hl:#7aa2f7
    --color=fg+:#ffffff,bg+:#283457,hl+:#7dcfff
    --color=info:#7aa2f7,prompt:#bb9af7,pointer:#f7768e
    --color=marker:#9ece6a,spinner:#9ece6a,header:#565f89"
  export FZF_CTRL_R_OPTS="--sort --exact --prompt='history> '"
fi

if (( $+commands[kfind] )); then
  kf() {
    local sel
    sel=$(command kfind --pick "${1:-.}") || return
    [ -n "$sel" ] && cd "$sel" && kcc
  }
  kfn() { command kfind note "$*"; }
  kfp() { command kfind pin; }
  kfu() { command kfind unpin; }
fi

ensure-tunnel() {
  local name="$1"
  local pidfile="${HOME}/.ssh/tunnels/${name}.pid"

  if [[ -f "${pidfile}" ]] && kill -0 "$(<"${pidfile}")" 2>/dev/null; then
    return 0
  fi

  mkdir -p "${HOME}/.ssh/tunnels"
  AUTOSSH_GATETIME=0 AUTOSSH_PORT=0 autossh -NT "${name}" </dev/null &>/dev/null &
  disown
  echo $! > "${pidfile}"
}

today-notes() { mkdir -p ~/.notes && ${EDITOR:-vim} ~/.notes/$(date +%Y-%m-%d).txt }

# source this last, as per-device automations may depend on functions in here.
# ex `ensure-tunnels`
# ex: `ensure-tunnels host1` on a specific device.
source_if_exists ${HOME}/.zshrc.local 


