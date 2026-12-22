# enable comment on command line mode
setopt interactivecomments

# history: /etc/zshrc keeps only 1000 entries without timestamps; keep a year or more with
# start times so tool usage can be audited (~2 MB on disk, ~8 MB extra memory per shell)
setopt EXTENDED_HISTORY
# Write each command as it starts; by default zsh saves only on exit, so long-lived tmux shells
# would stay out of the file and lose their history on a crash
setopt INC_APPEND_HISTORY
HISTSIZE=50000
SAVEHIST=50000

# zsh-syntax-highlighting
autoload -Uz colors && colors

# zsh-completions
# zsh-autosuggestionsource
if type brew &>/dev/null; then
  FPATH=/opt/homebrew/share/zsh-completions:$FPATH
  source /opt/homebrew/share/zsh-autosuggestions/zsh-autosuggestions.zsh

  autoload -Uz compinit
  compinit
  # Fallback when starship is unavailable; starship overrides PROMPT below
  PROMPT="%F{034}%n%f:%F{033}%~%f"$'\n'"%(#.#.$) "
fi

# mise
if type mise &>/dev/null; then
  eval "$(mise activate zsh)"
  eval "$(mise activate --shims)"
  # Load custom shell functions
  [ -f "$HOME/.config/mise/shell-functions.sh" ] && source "$HOME/.config/mise/shell-functions.sh"
fi

# git-worktree-runner
GTR_PATH="$HOME/Repositories/external/git-worktree-runner"
if [ -d "$GTR_PATH" ]; then
  export PATH="$GTR_PATH/bin:$PATH"
fi

# starship
# init embeds the versioned binary path (e.g. installs/starship/<version>/starship) into
# PROMPT, RPROMPT, PROMPT2 and its hook functions, so pruning that version breaks prompts in
# open shells. Replace every occurrence with the bare command name so each prompt resolves the
# current version via PATH, which mise activate keeps up to date and the mise shims back up.
# `mise which` returns the real binary path that init embeds even when PATH resolves starship
# to a shim, and a literal replacement works for any backend layout or spaces in the path.
if type starship &>/dev/null; then
  starship_init="$(starship init zsh --print-full-init)"
  if starship_bin="$(mise which starship 2>/dev/null)"; then
    starship_init=${starship_init//$starship_bin/starship}
    if [[ $starship_init == *${MISE_DATA_DIR:-$HOME/.local/share/mise}/installs/* ]]; then
      print -u2 ".zshrc: starship init still embeds a mise install path; check the starship rewrite in ~/.zshrc"
    fi
  fi
  eval "$starship_init"
  unset starship_init starship_bin
fi

# yazi
function y() {
  local tmp="$(mktemp -t "yazi-cwd.XXXXXX")" cwd
  yazi "$@" --cwd-file="$tmp"
  if cwd="$(cat -- "$tmp")" && [ -n "$cwd" ] && [ "$cwd" != "$PWD" ]; then
    builtin cd -- "$cwd"
  fi
  rm -f -- "$tmp"
}

# code
if type code &>/dev/null; then
  [[ "$TERM_PROGRAM" == "vscode" ]] && . "$(code --locate-shell-integration-path zsh)"
fi

# code-insiders
# if type code-insiders &>/dev/null; then
#   alias code="code-insiders"
#   [[ "$TERM_PROGRAM" == "vscode" ]] && . "$(code-insiders --locate-shell-integration-path zsh)"
# fi

# mise exec aliases (version-specific commands)
alias python="mise exec -- python"
alias pip="mise exec -- pip"
alias terraform="mise exec -- terraform"

# pbcopy
# alias pbcopy="ghead -c -1 | pbcopy"

# ls
alias ls="ls -G"
alias la="ls -a"
alias ll="ls -alF"

# eza
alias le="eza --git -l"
alias lt="le -snew"
alias tree="eza --tree"

# delta
alias diff="delta"

# rg
alias rg="rg --hidden --no-ignore-vcs --ignore-case"

# ruff
alias ruffc="ruff check"
alias rufff="ruff format"

# mise
alias mr="mise run"

# coreutils
alias cp="gcp"

# gnu utils
# alias sed="gsed"
# alias grep="ggrep --exclude-dir={venv,node_modules,dist}"

# git: switch/checkout で無視対象ファイルを警告なく上書きさせない
# （無視対象でも切替先が追跡しているファイルがあると、デフォルトは黙って上書きする）
# 上書きして通したい時: command git switch --overwrite-ignore <branch>
git() {
  if [[ "$1" == "switch" || "$1" == "checkout" ]]; then
    local sub="$1"; shift
    command git "$sub" --no-overwrite-ignore "$@"
  else
    command git "$@"
  fi
}

# Added by LM Studio CLI (lms)
export PATH="$PATH:/Users/rysk/.lmstudio/bin"
# End of LM Studio CLI section
