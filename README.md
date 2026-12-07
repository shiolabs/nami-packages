# nami packages

Packages for [nami](https://namios.dev): a program, the setup it needs, and checks that CI runs on every change.

```sh
nami install github:shiolabs/nami-packages/packages/caddy
```

This adds one line to your file, pinned to the commit you installed:

```yaml
packages:
  - github:shiolabs/nami-packages/packages/caddy
```

Services go in `/etc/nami/system.nami.yaml` (`sudo nami install …`). Everything else goes in your `user.nami.yaml`.

| Package | What it is | Sets up | Runs on |
|---|---|---|---|
| [atuin](packages/atuin) | Shell history in a searchable database | shell init (bash, zsh, fish) · `~/.config/atuin/config.toml` | Linux, Mac |
| [bat](packages/bat) | cat with syntax highlighting | `MANPAGER`, `MANROFFOPT` · `~/.config/bat/config` | Linux, Mac |
| [blocky](packages/blocky) | DNS server that blocks ads and trackers | `blocky.service` (system) · `/etc/blocky/config.yml` | Linux |
| [bun](packages/bun) | JavaScript runtime, 1.4.5 from its release | — | Linux |
| [caddy](packages/caddy) | Web server with automatic HTTPS | `caddy.service` (system) · `/etc/caddy/Caddyfile` · `/etc/caddy/sites/` | Linux |
| [delta](packages/delta) | Syntax-highlighting pager for git | `~/.gitconfig`: `core.pager`, `interactive.diffFilter` | Linux, Mac |
| [direnv](packages/direnv) | Per-folder environment from `.envrc` | shell hook · `~/.config/direnv/direnv.toml` | Linux, Mac |
| [eza](packages/eza) | ls replacement | aliases `ls`, `ll`, `la`, `lt` | Linux, Mac |
| [forgejo](packages/forgejo) | Git hosting | `forgejo.service` (system) · `/etc/forgejo/app.ini` · `+ git` | Linux |
| [fzf](packages/fzf) | Fuzzy finder | shell key bindings · `FZF_*` · `+ fd` | Linux, Mac |
| [git](packages/git) | git with sensible defaults | `~/.gitconfig` · `~/.config/git/ignore` | Linux, Mac |
| [jellyfin](packages/jellyfin) | Media server | `jellyfin.service` (system) | Linux |
| [jujutsu](packages/jujutsu) | jj version control, 0.48.0 from its release | — | Linux |
| [lazygit](packages/lazygit) | Terminal UI for git, 0.67.0 built from source | — | Linux |
| [miniflux](packages/miniflux) | Feed reader | `miniflux.service`, `miniflux-db.service` (system) · `+ postgresql` | Linux |
| [navidrome](packages/navidrome) | Music streaming server | `navidrome.service` (system) · `/etc/navidrome/navidrome.toml` | Linux |
| [neovim](packages/neovim) | Neovim with a small config | `~/.config/nvim/init.lua` · `EDITOR`, `VISUAL` · `+ wl-clipboard` | Linux, Mac |
| [nginx](packages/nginx) | Web server | `nginx.service` (system) · `/etc/nginx/nginx.conf` · `/etc/nginx/sites/` | Linux |
| [ntfy-sh](packages/ntfy-sh) | Push notifications over HTTP | `ntfy.service` (system) · `/etc/ntfy/server.yml` | Linux |
| [ollama](packages/ollama) | Local LLM server (CPU; GPU variants in the file) | `ollama.service` (system) | Linux |
| [starship](packages/starship) | Shell prompt | shell init · `~/.config/starship.toml` | Linux, Mac |
| [syncthing](packages/syncthing) | Peer-to-peer folder sync | `syncthing.service` (user) | Linux |
| [tmux](packages/tmux) | tmux with sane defaults | `~/.config/tmux/tmux.conf` | Linux, Mac |
| [uptime-kuma](packages/uptime-kuma) | Uptime monitor | `uptime-kuma.service` (system) | Linux |
| [uv](packages/uv) | Python package manager, 0.13.13 from its release | — | Linux |
| [vaultwarden](packages/vaultwarden) | Bitwarden-compatible server | `vaultwarden.service` (system) · `+ vaultwarden-webvault` | Linux |
| [yazi](packages/yazi) | Terminal file manager | shell function `y` · `~/.config/yazi/yazi.toml` | Linux, Mac |
| [zoxide](packages/zoxide) | cd that learns (`z`, `zi`) | shell init | Linux, Mac |
| [zsh-autosuggestions](packages/zsh-autosuggestions) | Suggestions from history as you type | zsh init | Linux, Mac |
| [zsh-syntax-highlighting](packages/zsh-syntax-highlighting) | Highlights commands as you type | zsh init | Linux, Mac |

`+ name` is another package it installs. Each package file says in its comments what it sets up and how to change it.

To change one, run `nami package fork github:shiolabs/nami-packages/packages/<name>`. It copies the package into your `packages/` folder.

To add one, open a pull request with a folder in `packages/` that holds a `package.nami.yaml` and a `checks.nami.yaml`.

MIT licence: see [LICENSE](LICENSE).
