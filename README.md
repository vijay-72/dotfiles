# dotfiles

Managed with [chezmoi](https://chezmoi.io). Used on Arch, macOS and headless Linux.

## Install

```sh
sh -c "$(curl -fsLS https://get.chezmoi.io)" -- -b ~/.local/bin init --apply vijay-72
chsh -s "$(command -v zsh)"
```

Linux asks if the machine is headless. Use `kitten ssh` to connect to it from kitty.

## Layout

- `.chezmoiignore` lists what headless machines and macOS skip.
- `.chezmoidata/packages.yaml` lists system packages.
- `dot_config/mise/config.toml` lists dev tools. `conf.d/cli.toml` adds terminal tools on machines without pacman.
- `system/keyd.conf` is copied to `/etc/keyd/default.conf`.

## Local overrides

Settings for one machine go in `~/.config/local/`, outside this repo. Every file is optional and loads last.

| File | Used by |
|---|---|
| `env.sh` | login environment |
| `init.zsh` | zsh |
| `gitconfig` | git |
| `tmux.conf` | tmux |
| `nvim.lua` | nvim |
| `mise.toml` | mise |
| `kitty.conf` | kitty |
