# mac-dotfiles

Personal macOS dotfiles for `fotoner`.

This repository uses GNU Stow to link tracked configuration files into `$HOME`,
and keeps machine-private values out of Git. Package installation is layered so
a new Mac can be bootstrapped lightly or as a full workstation. Settings are a
union across machines; machine-specific shell blocks are wrapped in existence
guards so they are no-ops where a tool is absent.

## Layout

- `zsh/` - Zsh setup, login shell, and GNU dircolors
- `git/` - Git configuration and global ignore rules
- `gh/` - GitHub CLI preferences, excluding auth state
- `nvim/` - Neovim (LazyVim) configuration
- `ghostty/` - Ghostty terminal configuration (XDG path)
- `cursor/` - Cursor editor `settings.json`
- `iterm2/` - iTerm2 preferences (see App Preferences below)
- `raycast/` - Raycast export/import workflow (see App Preferences below)
- `Brewfile` - Core bootstrap packages
- `Brewfile.dev` - CLI development tools, runtimes, and local services
- `Brewfile.apps` - GUI apps and fonts
- `Brewfile.ai` - AI tools (CLIs, local LLM, menu bar)
- `Brewfile.vscode` - VS Code / Cursor extension list
- `bootstrap.sh` - Package install + Stow entrypoint
- `install.sh` - Stow-only wrapper
- `scripts/install-editor-extensions.sh` - Install extensions into code/cursor

## First Setup

Minimal bootstrap:

```sh
./bootstrap.sh --minimal
```

Default development setup:

```sh
./bootstrap.sh
```

Full workstation setup:

```sh
./bootstrap.sh --full
```

Editor extensions (installs into whichever of `code`/`cursor` exist):

```sh
./bootstrap.sh --full --vscode
```

Preview without installing:

```sh
./bootstrap.sh --full --dry-run
```

If Stow reports conflicts, it means a real file already exists at the target
path. Move that file aside first, review the tracked replacement, then run the
command again. Do not use broad overwrite/adopt commands until the diff has
been reviewed.

## Runtimes

Node is managed by nvm, Ruby by rbenv, and pnpm by corepack — these are not
installed via Homebrew. Bun is installed via Homebrew (`brew "bun"`); the
`~/.bun` block in `.zshrc` is a no-op when absent.

## Private Git Config

The tracked `git/.gitconfig` includes a private local file:

```ini
[include]
    path = ~/.gitconfig.local
```

Create `~/.gitconfig.local` manually for values that should not be committed:

```ini
[user]
    email = you@example.com
```

## App Preferences (not Stow-managed)

- **iTerm2**: prefs live in a binary plist. The repo stores an XML copy in
  `iterm2/`. To apply, point iTerm2 → Settings → General → Preferences at
  "Load preferences from a custom folder" and select the repo's `iterm2/`
  folder (direct symlinking into `~/Library/Preferences` is overwritten by
  `cfprefsd`).
- **Raycast**: settings are an encrypted database. See `raycast/README.md` for
  the manual export/import workflow.

## Do Not Commit

Do not commit tokens, host auth files, history files, caches, or app state such
as `~/.ssh`, `~/.npmrc`, `~/.zsh_history`, `~/.claude.json`,
`~/.config/gh/hosts.yml`, `~/.config/configstore`, `~/.codex/auth.json`, or
`~/.gemini/oauth_creds.json`.
