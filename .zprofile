# ~/.zprofile — login shells. /etc/zprofile (path_helper) runs after ~/.zshenv and moves
# the system and Homebrew paths to the front. Put the user paths first again, so the
# wrappers in ~/.local/bin (claude, see claude-profile) win over the Homebrew binaries.
typeset -U path
path=("$HOME/.local/share/mise/shims" "$HOME/.local/bin" $path)
