#!/usr/bin/env bash
# Bootstrap a new Mac from this repo. Idempotent: safe to re-run.
set -euo pipefail

DOTFILES="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

log() { printf '\n\033[1;32m==> %s\033[0m\n' "$*"; }

log "Homebrew"
if ! command -v brew >/dev/null 2>&1; then
  /bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"
  eval "$(/opt/homebrew/bin/brew shellenv)"
fi
brew bundle --file="$DOTFILES/Brewfile"

log "Real directories that must exist before stow (prevents folding whole trees into the repo)"
mkdir -p "$HOME/.config" "$HOME/.ssh" "$HOME/.claude" "$HOME/.claude-enterprise" "$HOME/.claude-pro" "$HOME/.local/bin"
chmod 700 "$HOME/.ssh"

log "Stow (per-file symlinks, never fold directories)"
cd "$DOTFILES"
stow --restow --no-folding --verbose=1 .

log "Local private dotfiles, if present (config that does not belong in a public repository)"
if [ -d "$HOME/dotfiles-private" ]; then
  (cd "$HOME/dotfiles-private" && stow --restow --no-folding --verbose=1 --target="$HOME" .)
fi

log "Claude account profiles (rules are machine-local, see claude-profile)"
if [ ! -f "$HOME/.config/claude-profiles/rules" ]; then
  cp "$DOTFILES/.config/claude-profiles/rules.example" "$HOME/.config/claude-profiles/rules"
  echo "Created ~/.config/claude-profiles/rules: add the customer directories before using Claude there."
fi

log "herdr integration for every Claude profile"
# herdr installs its hook script and adds a hook entry with an absolute path to
# settings.json. The tracked settings already carry an entry that works for any user
# name, so the absolute one is dropped again (written through the stow symlink).
for config_dir in "$HOME/.claude" "$HOME/.claude-enterprise" "$HOME/.claude-pro"; do
  CLAUDE_CONFIG_DIR="$config_dir" herdr integration install claude
  settings="$config_dir/settings.json"
  cleaned="$(jq --indent 2 '.hooks.SessionStart |= map(select(any(.hooks[]; .command | test("^bash \\x27/.*herdr-agent-state\\.sh\\x27 session$")) | not))' "$settings")"
  printf '%s\n' "$cleaned" >"$settings"
done

log "Herdr app (not in Homebrew; holds the max and pro agents, enterprise stays in hd)"
if [ ! -d "$HOME/Applications/Herdr.app" ]; then
  curl -fsSL https://releases.herdr.dev/app/install.sh | sh
fi
# Switch the daily anonymous usage report off before the first start.
if [ ! -f "$HOME/.config/herdr-app/settings.json" ]; then
  mkdir -p "$HOME/.config/herdr-app"
  printf '{\n  "telemetry": false\n}\n' >"$HOME/.config/herdr-app/settings.json"
fi

log "tmux plugin manager"
if [ ! -d "$HOME/.tmux/plugins/tpm" ]; then
  git clone https://github.com/tmux-plugins/tpm "$HOME/.tmux/plugins/tpm"
fi
"$HOME/.tmux/plugins/tpm/bin/install_plugins" || true

log "mise tools"
mise install --yes

log "Python host for nvim remote plugins (molten)"
if [ ! -x "$HOME/.local/share/nvim/venv/bin/python" ]; then
  uv venv "$HOME/.local/share/nvim/venv"
fi
uv pip install --quiet --python "$HOME/.local/share/nvim/venv/bin/python" pynvim jupyter_client ipykernel

log "German spell files (spelllang=en,de)"
mkdir -p "$HOME/.local/share/nvim/site/spell"
for f in de.utf-8.spl de.utf-8.sug; do
  [ -f "$HOME/.local/share/nvim/site/spell/$f" ] || curl -fsSL -o "$HOME/.local/share/nvim/site/spell/$f" "https://ftp.nluug.nl/pub/vim/runtime/spell/$f"
done

log "Neovim plugins, treesitter parsers and mason packages"
nvim --headless "+Lazy! restore" +qa
nvim --headless "+lua require('nvim-treesitter').install(require('phant0mw0lf.treesitter_parsers')):wait(900000)" +qa
nvim --headless "+MasonToolsInstallSync" +qa
nvim --headless "+Lazy load molten-nvim" "+UpdateRemotePlugins" +qa

log "Done. Open a new shell (or run: exec zsh)."
