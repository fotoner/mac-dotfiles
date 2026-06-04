# mac-dotfiles

Personal macOS dotfiles for `fotoner`.

This repository uses GNU Stow to link tracked configuration files into `$HOME`,
and keeps machine-private values out of Git. Package installation is layered so
a new Mac can be bootstrapped lightly or as a full workstation.

## Layout

- `zsh/` - Zsh and login shell setup
- `git/` - Git configuration and global ignore rules
- `gh/` - GitHub CLI preferences, excluding auth state
- `Brewfile` - Core bootstrap packages
- `Brewfile.dev` - CLI development tools, runtimes, and local services
- `Brewfile.apps` - GUI apps and fonts
- `Brewfile.ai` - AI coding CLIs installed through npm
- `Brewfile.vscode` - Optional VS Code extensions
- `bootstrap.sh` - Package install + Stow entrypoint
- `install.sh` - Stow-only wrapper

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

Optional VS Code extensions:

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

## Do Not Commit

Do not commit tokens, host auth files, history files, caches, or app state such
as `~/.ssh`, `~/.npmrc`, `~/.zsh_history`, `~/.claude.json`,
`~/.config/gh/hosts.yml`, or `~/.config/configstore`.
