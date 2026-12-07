# nami recipes

Recipes for [nami](https://namios.dev): services to run on your own computer, programs set up the way you'd set them up yourself, and programs newer than the catalog's. Each one is a folder with a `package.nami.yaml`, and a `checks.nami.yaml` that CI runs on every change to prove it works.

## Use a recipe

Install one by its address. nami shows what it builds, starts and writes, and asks first:

```sh
nami install github:shiolabs/nami-recipes/packages/zoxide
```

That adds the line to your file, pinned to the commit you saw:

```yaml file="~/.config/nami/user.nami.yaml"
packages:
  - github:shiolabs/nami-recipes/packages/zoxide
```

To change a recipe, make your own copy: `nami recipe fork github:shiolabs/nami-recipes/packages/zoxide` puts it in your `packages/` folder and points your file at it. `nami recipe diff zoxide` shows what changed here since.

Services go in the computer's file, `/etc/nami/system.nami.yaml`, with `sudo nami install` or `sudo nami apply`. Any setting in a recipe can be changed from your own file, which wins: a service's `env:`, a setting in its config file, a line in a dotfile.

```yaml file="/etc/nami/system.nami.yaml"
packages:
  - github:shiolabs/nami-recipes/packages/vaultwarden
services:
  - vaultwarden:
      env:
        SIGNUPS_ALLOWED: "false"
```

## Services

A recipe's services and `/etc` files are set up on namiOS, on any Linux with systemd (nami 0.24.2 and later), and on a Mac, where launchd runs the services (nami after 0.24.2). Without systemd, nami installs the program alone and says what it left out.

| Recipe | What it does |
|---|---|
| [blocky](packages/blocky) | A DNS server that blocks ads and trackers, its lists in the file |
| [caddy](packages/caddy) | A web server that gets HTTPS certificates by itself; a file per site |
| [forgejo](packages/forgejo) | Your own git hosting, with issues, pull requests and SSH |
| [jellyfin](packages/jellyfin) | Your films, series and music on your TV, phone and browser |
| [miniflux](packages/miniflux) | A feed reader, with its own PostgreSQL |
| [navidrome](packages/navidrome) | Your music, streamed to your browser and phone |
| [nginx](packages/nginx) | The web server, a file per site |
| [ntfy-sh](packages/ntfy-sh) | Notifications to your phone from anything that can make a web request |
| [ollama](packages/ollama) | Large language models on this computer, with notes for graphics cards |
| [syncthing](packages/syncthing) | Your folders kept the same on your computers, for you or for everyone |
| [uptime-kuma](packages/uptime-kuma) | Watches your sites and services, and tells you when one is down |
| [vaultwarden](packages/vaultwarden) | A server for the Bitwarden apps: your passwords on your own computer |

## Programs, set up

What a home-manager module does, in a few lines each. List them in your user.nami.yaml.

| Recipe | What it does |
|---|---|
| [atuin](packages/atuin) | Your shell history in a database you can search, on Ctrl+R |
| [bat](packages/bat) | cat with syntax colours, and the pager for man pages |
| [delta](packages/delta) | git's diffs with syntax colours and line numbers |
| [direnv](packages/direnv) | A folder's .envrc sets its variables when you cd into it |
| [eza](packages/eza) | ls with colours and git states; ll, la and lt |
| [fzf](packages/fzf) | Fuzzy search on Ctrl+R, Ctrl+T and Alt+C, files listed by fd |
| [git](packages/git) | git with sensible defaults and a global ignore file |
| [neovim](packages/neovim) | Neovim with a small, sane init.lua, as your editor |
| [starship](packages/starship) | A fast prompt for bash, zsh and fish |
| [tmux](packages/tmux) | tmux with the mouse on, true colour and sane splits |
| [yazi](packages/yazi) | A file manager in the terminal; `y` leaves you where you were |
| [zoxide](packages/zoxide) | `z proj` goes to the folder you use most that matches |
| [zsh-autosuggestions](packages/zsh-autosuggestions) | zsh suggests the rest of the line from your history |
| [zsh-syntax-highlighting](packages/zsh-syntax-highlighting) | zsh colours commands as you type them |

## Newer than the catalog

From the program's own release, for x86_64 and ARM Linux. Each says how to move it to a newer one.

| Recipe | What it does |
|---|---|
| [bun](packages/bun) | The JavaScript runtime, bundler and package manager |
| [jujutsu](packages/jujutsu) | jj, version control that works with git repositories |
| [lazygit](packages/lazygit) | git in a terminal window, built from its source |
| [uv](packages/uv) | The Python package and project manager |

## Where they work

| | Linux | Mac |
|---|---|---|
| Programs, set up | yes | yes, when the catalog has the program for a Mac |
| Newer than the catalog | yes | no: nami doesn't build packages on a Mac yet |
| Services | namiOS; elsewhere the program alone | yes, as launchd jobs (nami after 0.24.2), when the catalog has the program for a Mac |

## Add a recipe

A folder in `packages/` named after the program, with:

- `package.nami.yaml`: what it installs and how it's set up, with a few lines at the top saying what it does and how to use it.
- `checks.nami.yaml`: how to tell it works. Each check is a command and a regular expression a line of its output must match.

```yaml file="packages/caddy/checks.nami.yaml"
"Caddy: it answers on localhost":
  run: for i in $(seq 30); do curl -fsS http://localhost/ && break; sleep 1; done
  expect: "^Caddy is running"
```

`ci/check.sh <name>` applies a recipe and runs its checks, as CI does. It changes the computer it runs on, so run it in a virtual machine or a container.

## License

MIT. See [LICENSE](LICENSE).
