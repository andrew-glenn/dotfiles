# Escape zombie cwd (deleted directory still held by tmux server)
[[ ! -d "$PWD" ]] && cd ~

# history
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

# Everything below is interactive-only.
[[ -o interactive ]] || return

# Force emacs keymap so ^R history search works.
# (zsh picks viins when EDITOR is vim/nvim, where ^R is unbound.)
bindkey -e

(( $+commands[nvim] )) && export EDITOR=nvim || export EDITOR=vim

# p10k instant prompt (must be first — before any console output)
if [[ -z "$SKIP_OMZ" ]]; then
  if [[ -r "${XDG_CACHE_HOME:-$HOME/.cache}/p10k-instant-prompt-${(%):-%n}.zsh" ]]; then 
    source "${XDG_CACHE_HOME:-$HOME/.cache}/p10k-instant-prompt-${(%):-%n}.zsh"
  fi
fi

# Underline cursor (after p10k instant prompt to avoid console output warnings)
[[ -t 1 ]] && echo -ne '\e[4 q'

# helper functions

function update_path_if_exists(){
  [[ ":${PATH}:" == *":${1}:"* ]] && return
  [[ -d ${1} ]] && export PATH="${PATH}:${1}"
}

function source_if_exists(){
  [[ -f ${1} ]] && source ${1}
}

function exec_if_exists(){
  [[ -f ${1} ]] && ${1}
}

function pyenv_if_exists(){
  [[ -d "${HOME}/.pyenv" ]] || return
  export PYENV_ROOT="$HOME/.pyenv"
  export PATH="$PYENV_ROOT/bin:$PYENV_ROOT/shims:$PATH"
  pyenv() {
    unfunction pyenv
    eval "$(command pyenv init --path)"
    eval "$(command pyenv init -)"
    pyenv "$@"
  }
}

function tn() {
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

kill-sp() {
  read -q "?Kill the scratch session for real? [y/N] " || { echo "\nSpared."; return; }
  echo
  tmux kill-session -t scratch
  echo "Dead. For real."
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

# Termcap stuff
export LESS_TERMCAP_mb=$'\e[1;32m'
export LESS_TERMCAP_md=$'\e[1;32m'
export LESS_TERMCAP_me=$'\e[0m'
export LESS_TERMCAP_se=$'\e[0m'
export LESS_TERMCAP_so=$'\e[01;33m'
export LESS_TERMCAP_ue=$'\e[0m'
export LESS_TERMCAP_us=$'\e[1;4;31m'

# Terminal / tool stuff

# PATH updates, if path exists. 
update_path_if_exists /opt/homebrew/bin
update_path_if_exists /usr/local/bin
update_path_if_exists /opt/homebrew/opt/gnu-sed/libexec/gnubin
update_path_if_exists ${HOME}/Library/Python3.7/bin
update_path_if_exists ${HOME}/bin
update_path_if_exists ${HOME}/.cargo/bin
update_path_if_exists ${HOME}/.local/bin
update_path_if_exists ${HOME}/.toolbox/bin
update_path_if_exists ${HOME}/.aim/mcp-servers
## I'll fix this later
# if [[ -d ${HOME}/dev/me ]] && [[ -d ${HOME}/dev/me/active ]]; then 
#   for dir in ${HOME}/dev/me/active/*/bin; do
#     update_path_if_exists ${dir}
#   done
# fi

# Source p10k theme directly (no oh-my-zsh framework)
source_if_exists ${XDG_DATA_HOME:-$HOME/.local/share}/powerlevel10k/powerlevel10k.zsh-theme
# Point `p10k configure` at the XDG config so it writes back to the symlink.
export POWERLEVEL9K_CONFIG_FILE=${XDG_CONFIG_HOME:-$HOME/.config}/p10k/p10k.zsh
source_if_exists ${POWERLEVEL9K_CONFIG_FILE}
source_if_exists ${HOME}/bin/functions.sh
source_if_exists ${HOME}/.zshrc.local

# Niche conditional vars. 
[[ -L ${HOME}/.tmux.conf ]] && export DOTFILES_GIT_REPO=${DOTFILES_GIT_REPO:-$(git -C ${$(readlink -f ${HOME}/.tmux.conf)%%tmux.conf} rev-parse --show-toplevel)}

[[ -n "${TMUX}" ]] && export TERM=tmux-256color

# Non-standard source logic. 
[[ -f ${HOME}/.local/bin/mise && -f ${DOTFILES_GIT_REPO}/zsh/mise-include.zsh ]] && source ${DOTFILES_GIT_REPO}/zsh/mise-include.zsh

# Execute these scripts if they exist. 
[ -r ${HOME}/bin/configure-ssh-agent.sh ] && source ${HOME}/bin/configure-ssh-agent.sh

# conditional alias
[[ -f ${DOTFILES_GIT_REPO}/scripts/claude-sandbox.sh && ! -e ${HOME}/.config/claude-local-only ]] && alias claude="${DOTFILES_GIT_REPO}/scripts/claude-sandbox.sh"

# aliases
alias ll="ls -lah"
# hooks
(( $+commands[direnv] )) && eval "$(direnv hook zsh)"

pyenv_if_exists

# Kiro: if launched from $HOME, cd to temp dir first (no session retention)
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
# sp lives in scratch:0 — tmux global hooks handle naming and respawn.
sp() {
  if ! tmux has-session -t scratch 2>/dev/null; then
    tmux new-session -d -e TMUX_SCRATCH_SESSION=true -s scratch 'kiro-cli chat --agent sp'
  fi
  [[ -n "$TMUX" ]] && tmux switch-client -t scratch:sp || tmux attach -t scratch:sp
}
(( $+commands[bat] )) && alias cat="bat" || { (( $+commands[batcat] )) && alias cat="batcat" }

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

# refresh prompt immediately on directory change (useful for zle widgets that cd)
_chpwd_refresh_prompt() { zle && zle reset-prompt }
autoload -Uz add-zsh-hook
add-zsh-hook chpwd _chpwd_refresh_prompt

# Quick daily notes
today-notes() { mkdir -p ~/.notes && ${EDITOR:-vim} ~/.notes/$(date +%Y-%m-%d).txt }

# set steady-underline cursor (runs after prompt renders; safe with p10k instant prompt)
_set_cursor_shape() { print -n '\e[4 q' }
add-zsh-hook precmd _set_cursor_shape
