# dotfiles

macOS dotfiles, managed with [GNU Stow](https://www.gnu.org/software/stow/). Neovim is the only editor;
everything else (Alacritty, tmux, zsh, starship, AeroSpace, git) is set up around it. Theme is
Catppuccin Mocha everywhere.

## Install

```bash
git clone git@github.com:phant0mw0lf/dotfiles.git ~/dotfiles
cd ~/dotfiles
./install.sh
```

`install.sh` is idempotent. It installs Homebrew packages from `Brewfile`, links the dotfiles with
`stow --no-folding`, sets up the Claude account profiles and the herdr hooks, installs tmux
plugins, mise tools, treesitter parsers, mason packages and the python host venv for nvim.

### Stow

Always link with `--no-folding`. Without it stow symlinks whole directories such as `~/.config`
into the repo, and every app then writes its state (gh tokens, 1Password, NuGet, ...) into the
repository.

```bash
cd ~/dotfiles
stow --restow --no-folding .   # after adding or removing files
stow -D .                      # unlink everything
```

`.stow-local-ignore` keeps repo-only files (README, Brewfile, install.sh, .claude/c4a8-azure.hash) out
of `~`. App state directories are git-ignored in `.gitignore`.

## What is where

| Path | Tool | Notes |
| --- | --- | --- |
| `.config/nvim/` | Neovim 0.12 | lazy.nvim, blink.cmp, snacks.nvim, treesitter (main), native `vim.lsp.config` |
| `.config/mise/config.toml` | mise | opentofu, terragrunt, tflint, ruff, python, pwsh, jq, ... |
| `.zshrc`, `.zshenv` | zsh | starship, zoxide, fzf, mise; `.zshenv` carries PATH for non-interactive shells |
| `.gitconfig`, `.gitconfig-work` | git | SSH signing, work identity per org, delta pager, nvimdiff, aliases |
| `.tmux.conf` | tmux | prefix `C-Space`, vim navigation, catppuccin, sessionx, resurrect |
| `.config/alacritty/` | Alacritty | MesloLGS Nerd Font Mono (from the Brewfile) |
| `.config/aerospace/` | AeroSpace | tiling WM, `alt` + hjkl / workspace letters |
| `.config/karabiner/` | Karabiner | Caps Lock → Escape, left Alt as AeroSpace modifier |
| `.config/starship.toml` | starship | prompt incl. Claude Code session info |
| `.claude/` | Claude Code | `settings.json`, `statusline.sh`, global `CLAUDE.md` |
| `.claude-enterprise/`, `.claude-pro/` | Claude Code | settings of the two additional account profiles |
| `.local/bin/claude`, `claude-profile`, `hd` | Claude Code, herdr | account wrapper, profile rules, herdr launcher |
| `.local/bin/azs` | Azure CLI | switch and show tenant, login and subscription per account |
| `.config/herdr/` | herdr | agent multiplexer, prefix `C-Space` |
| `.config/claude-profiles/` | claude-profile | `rules.example`; the real `rules` file is machine-local |
| `Brewfile` | Homebrew | formulae, casks, uv tools |

## Neovim

Leader is `Space`, `jk` leaves insert mode. `<leader>fk` lists every keymap; which-key shows groups.

### Language support

| Language | LSP | Format | Lint / test / debug |
| --- | --- | --- | --- |
| OpenTofu / HCL | tofu_ls | `tofu fmt`, `terragrunt hcl fmt` | tflint |
| PowerShell | powershell_es | LSP (OTBS) | PSScriptAnalyzer via LSP |
| Python | basedpyright + ruff | ruff (format + imports) | ruff, pytest (neotest), debugpy |
| C# | roslyn | csharpier | neotest-dotnet, netcoredbg |
| YAML | yamlls + schemastore | prettier | yamllint; workflows also actionlint + zizmor |
| JSON / TOML | jsonls + schemastore, taplo | prettier, taplo | |
| Bash / zsh | bashls | shfmt | shellcheck via bashls |
| Docker | dockerls | | hadolint |
| Markdown | marksman | prettier | markdownlint-cli2, render-markdown |
| Lua | lua_ls + lazydev | stylua | |
| Web (ts/tsx/svelte/html/css) | ts_ls, svelte, html, cssls, tailwind, emmet, graphql, prisma | prettier | eslint_d |
| Bicep, XML | bicep, lemminx | | |

Language servers come from mason (`:Mason`), ruff and tflint from mise, shell linters from brew.

### Keymaps

| Keys | Action |
| --- | --- |
| `<C-e>` / `<leader>ee` / `<leader>ef` | toggle explorer / reveal file (`a` add, `r` rename, `d` delete, `c` copy, `m` move, `p` paste) |
| `-` | edit directory as buffer (oil) |
| `<leader>ff` `fr` `fs` `fc` `fb` `fg` `ft` | files, recent, grep, word under cursor, buffers, git files, todos |
| `gd` `gR` `gi` `gt` `K` | definitions, references, implementations, type defs, hover |
| `<leader>ca` `rn` `cs` `cf` | code action, rename, symbols, format |
| `<leader>d` `D` `[d` `]d` `xx` | line diagnostics, buffer diagnostics, prev/next, Trouble |
| `<C-n>` `<C-Up>` `<C-Down>` | multi-cursor: next match, cursor above/below |
| `s` / `S` / `<C-space>` | flash jump / treesitter selection |
| `gc` `gcc` | comment (native) |
| `<leader>lg` `gd` `gh` `hb` `hs` `hr` | lazygit, diffview, file history, blame, stage hunk, reset hunk |
| `<F5>` `<F10>` `<F11>` `<leader>bb` `bu` | debug continue, step over, step into, breakpoint, dap ui |
| `<leader>nr` `nf` `ns` `no` `nd` | test nearest, file, summary, output, debug |
| `<leader>ac` `as` `ab` `aa` `ad` | Claude Code toggle, send selection, add buffer, accept/deny diff |
| `<leader>mi` `ml` `me` `mo` | molten init kernel, eval line, eval operator/selection, output |
| `<leader>wr` `ws` | restore / save session |
| `<leader>sv` `sh` `sm` `to` `tn` `tp` | splits and tabs |
| `<leader>u*` | toggles: format on save `uf`, wrap `uw`, spell `us`, diagnostics `ud`, inlay hints `uh` |
| `<C-h/j/k/l>` | move between nvim splits and tmux panes |

### Notebooks

`.ipynb` files open as markdown (jupytext) and are written back on save. `<leader>mi` picks a
kernel; register the project's venv once with
`uv run python -m ipykernel install --user --name <project>`. Alacritty has no image protocol, so
plots are not shown inline.

## tmux

Prefix is `C-Space`. `/` and `-` split, `h j k l` move, `o` opens sessionx, `C` opens Claude Code in
a popup for the current pane path, `z` zooms. Plugins are installed by tpm (`prefix + I`).

## Claude accounts and herdr

Three Claude accounts live side by side, each in its own config directory with its own login,
transcripts, memory, history and plugins:

| Profile | Directory | Used for |
| --- | --- | --- |
| `max` | `~/.claude` | default everywhere |
| `enterprise` | `~/.claude-enterprise` | directories reserved for it, e.g. `~/dev/customers` |
| `pro` | `~/.claude-pro` | private, e.g. `~/dev/private` |

`~/.local/bin/claude` is a wrapper in front of the Homebrew binary. It asks `claude-profile` which
account applies to the current directory. The rules are in `~/.config/claude-profiles/rules`, one
`<profile> <directory glob> [azure=NAME]` per line, first match wins. Claude does not start
without it.

The rules file names real projects, so it is not part of this repository. Keep such files in a
local directory `~/dotfiles-private` that mirrors the layout of this one (for the rules:
`~/dotfiles-private/.config/claude-profiles/rules`). `install.sh` links that directory with stow
when it exists; without it, it creates the rules file from `rules.example`. Make
`~/dotfiles-private` a git repository without a remote if you want history, and carry it to a new
machine by hand.

Directories with an `enterprise` rule are reserved for that account; the other accounts cannot
work there. `claude-profile --help` lists what the script does.

```bash
claude-profile            # account for the current directory
claude-profile status     # rules, plus the login stored in every profile
CLAUDE_PROFILE=pro claude # pick an account by hand
```

Log in once per profile: run `claude` in a directory of that profile, then `/login`. The status
line shows the session cost, the profile and the logged-in e-mail.

### herdr

| Where | Accounts | Start |
| --- | --- | --- |
| Herdr app (`~/Applications/Herdr.app`) | `max` and `pro`, by directory | open the app |
| herdr TUI in Alacritty | `enterprise` | `hd enterprise` |

The [Herdr app](https://herdr.dev) and the herdr TUI are separate programs. `hd` without arguments
starts a TUI session that follows the directory rules, `hd pro` one pinned to the private account.
In the TUI the prefix is `C-Space` as in tmux (`v` and `-` split, `h j k l` move, `c` opens a tab,
`N` a workspace, `w` the workspace picker, `q` detaches, `a` opens the Azure picker), so run it in
its own Alacritty window, not inside tmux.

### Azure logins

Azure CLI and azd logins follow the directory as well:

| Where you are | Azure CLI directory |
| --- | --- |
| below `~/dev/customers/<customer>/` | `~/.azure-customers/<customer>` |
| a `max` or `pro` Claude session | `~/.azure-max`, `~/.azure-pro` |
| a repository whose rule carries `azure=NAME` | `~/.azure-<profile>-NAME` |
| anywhere else | `~/.azure` |

The shell switches when you `cd` (a hook in `.zshrc`), the `claude` wrapper when it starts. Each
directory can hold several logins; `azs` switches between them:

```bash
azs login --tenant contoso.example   # add a login, arguments go to az login
azs                                  # pick the login, then the subscription (fzf)
azs show                             # active tenant, login and subscription
azs max                              # the same commands for the max or pro account
```

The shell prompt and the Claude status line show the active tenant, login and subscription
(`az none` when there is none).

## git identity

Repos under the `c4a8`, `c4a8-*` and `azurefoundation-*` GitHub orgs get the work e-mail from
`.gitconfig-work` via `includeIf`. Everything else uses the personal identity. Commits are signed
with the 1Password SSH agent.
