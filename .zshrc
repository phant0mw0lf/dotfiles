# ~/.zshrc — interactive zsh. PATH for every shell (incl. non-interactive) lives in ~/.zshenv.

# ---------- editor ----------
export EDITOR=nvim
export VISUAL=nvim
export GIT_EDITOR=nvim
export MANPAGER='nvim +Man!'
alias vi='nvim'
alias vim='nvim'

# ---------- history ----------
HISTFILE=$HOME/.zhistory
HISTSIZE=100000
SAVEHIST=100000
setopt share_history          # share between sessions
setopt inc_append_history     # write immediately, not on exit
setopt hist_expire_dups_first
setopt hist_ignore_all_dups
setopt hist_ignore_space      # commands starting with a space are not recorded
setopt hist_reduce_blanks
setopt hist_verify

# ---------- completion ----------
autoload -Uz compinit
compinit -C -d "${XDG_CACHE_HOME:-$HOME/.cache}/zcompdump"
zstyle ':completion:*' menu select
zstyle ':completion:*' matcher-list 'm:{a-zA-Z}={A-Za-z}'  # case-insensitive
zstyle ':completion:*' list-colors "${(s.:.)LS_COLORS}"

# arrow keys search history by prefix
bindkey '^[[A' history-search-backward
bindkey '^[[B' history-search-forward

# ---------- tools ----------
eval "$(mise activate zsh)"     # opentofu, terragrunt, tflint, ruff, python, pwsh, ... (see ~/.config/mise/config.toml)
eval "$(zoxide init zsh)"
source <(fzf --zsh)
eval "$(starship init zsh)"

# JDK 17 for PySpark local mode
if [[ -d /opt/homebrew/opt/openjdk@17 ]]; then
  export JAVA_HOME=/opt/homebrew/opt/openjdk@17/libexec/openjdk.jdk/Contents/Home
  export PATH="$JAVA_HOME/bin:$PATH"
fi

# ---------- Azure login per directory ----------
# az and azd use logins of their own below a customer directory
# (~/.azure-customers/<customer>) and in a repository whose rule carries azure=NAME; see
# claude-profile and azs. Everywhere else they use the default ~/.azure. Shells inside a
# max or pro Claude session keep the directory of that account.
_azure_context() {
  [[ -z $CLAUDE_PROFILE || $CLAUDE_PROFILE == enterprise ]] || return 0
  local azure_dir
  azure_dir=$(claude-profile shell-azure-dir 2>/dev/null)
  if [[ -n $azure_dir ]]; then
    export AZURE_CONFIG_DIR=$azure_dir AZD_CONFIG_DIR=${azure_dir/.azure-/.azd-}
    _AZURE_CONTEXT_BY_DIR=1
  elif [[ -n $_AZURE_CONTEXT_BY_DIR ]]; then
    unset AZURE_CONFIG_DIR AZD_CONFIG_DIR _AZURE_CONTEXT_BY_DIR
  fi
}
autoload -Uz add-zsh-hook
add-zsh-hook chpwd _azure_context
_azure_context

# ---------- aliases ----------
alias ls='eza --icons=always'
alias ll='eza -la --icons=always --git --group-directories-first'
alias lt='eza --tree --level=2 --icons=always'
alias cd='z'                   # zoxide
alias lg='lazygit'
alias tofu-fmt='tofu fmt -recursive'

# ---------- 1Password SSH agent ----------
export SSH_AUTH_SOCK="$HOME/Library/Group Containers/2BUA8C4S2C.com.1password/t/agent.sock"

### MANAGED BY RANCHER DESKTOP START (DO NOT EDIT)
[[ -d "$HOME/.rd/bin" ]] && export PATH="$HOME/.rd/bin:$PATH"
### MANAGED BY RANCHER DESKTOP END (DO NOT EDIT)

# ---------- zsh plugins (syntax highlighting must be sourced last) ----------
source /opt/homebrew/share/zsh-autosuggestions/zsh-autosuggestions.zsh
source /opt/homebrew/share/zsh-syntax-highlighting/zsh-syntax-highlighting.zsh

# ---------- machine-specific overrides (not tracked) ----------
[[ -f "$HOME/.zshrc.local" ]] && source "$HOME/.zshrc.local"
