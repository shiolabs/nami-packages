# nami packages

Packages for [nami](https://namios.dev): a program, the setup it needs, and checks that CI runs on every change.

```sh
sudo nami install github:shiolabs/nami-packages/packages/caddy
```

This adds the package to your file. nami.lock pins the commit you installed.

```hcl
from github.com/shiolabs/nami-packages import caddy

system laptop {
  packages {
    caddy
  }
}
```

Services go in `/etc/nami/system.nami` (`sudo nami install …`). Everything else goes in your `user.nami`.

| Package | What it is | Sets up | Runs on |
|---|---|---|---|
| [actual-server](packages/actual-server) | Actual Budget: budgeting app and its sync server | `actual-server.service` (system) | Linux |
| [adguardhome](packages/adguardhome) | DNS server that blocks ads and trackers, with a web page | `adguardhome.service` (system) · `/etc/adguardhome/AdGuardHome.yaml` | Linux |
| [atuin](packages/atuin) | Shell history in a searchable database | shell init (bash, zsh, fish) · `~/.config/atuin/config.toml` | Linux, Mac |
| [atuin-server](packages/atuin-server) | Sync server for atuin's shell history | `atuin-server.service` (system) · `+ atuin` | Linux |
| [audiobookshelf](packages/audiobookshelf) | Audiobook and podcast server | `audiobookshelf.service` (system) | Linux |
| [authelia](packages/authelia) | Sign-in portal with two-factor login | `authelia.service` (system) · `/etc/authelia/configuration.yml` | Linux |
| [bat](packages/bat) | cat with syntax highlighting | `MANPAGER`, `MANROFFOPT` · `~/.config/bat/config` | Linux, Mac |
| [bazarr](packages/bazarr) | Subtitles for Sonarr and Radarr | `bazarr.service` (system) | Linux |
| [blocky](packages/blocky) | DNS server that blocks ads and trackers | `blocky.service` (system) · `/etc/blocky/config.yml` | Linux |
| [bun](packages/bun) | JavaScript runtime, 1.4.5 from its release | — | Linux |
| [caddy](packages/caddy) | Web server with automatic HTTPS | `caddy.service` (system) · `/etc/caddy/Caddyfile` · `/etc/caddy/sites/` | Linux |
| [calibre-web](packages/calibre-web) | Web page for a Calibre library | `calibre-web.service` (system) | Linux |
| [changedetection-io](packages/changedetection-io) | Watches web pages for changes | `changedetection-io.service` (system) | Linux |
| [delta](packages/delta) | Syntax-highlighting pager for git | `~/.gitconfig`: `core.pager`, `interactive.diffFilter` | Linux, Mac |
| [direnv](packages/direnv) | Per-folder environment from `.envrc` | shell hook · `~/.config/direnv/direnv.toml` | Linux, Mac |
| [esphome](packages/esphome) | Firmware for ESP32 and ESP8266 boards, with its Device Builder | `esphome.service` (system) · `+ esphome-device-builder` | Linux |
| [eza](packages/eza) | ls replacement | aliases `ls`, `ll`, `la`, `lt` | Linux, Mac |
| [forgejo](packages/forgejo) | Git hosting | `forgejo.service` (system) · `/etc/forgejo/app.ini` · `+ git` | Linux |
| [fzf](packages/fzf) | Fuzzy finder | shell key bindings · `FZF_*` · `+ fd` | Linux, Mac |
| [garage](packages/garage) | S3-compatible object storage | `garage.service` (system) · `/etc/garage.toml` · `+ garage_2` | Linux |
| [gatus](packages/gatus) | Status page that checks your services | `gatus.service` (system) · `/etc/gatus/config.yaml` | Linux |
| [git](packages/git) | git with sensible defaults | `~/.gitconfig` · `~/.config/git/ignore` | Linux, Mac |
| [gitea](packages/gitea) | Git hosting | `gitea.service` (system) · `/etc/gitea/app.ini` · `+ git` | Linux |
| [glance](packages/glance) | Dashboard page from one YAML file | `glance.service` (system) · `/etc/glance/glance.yml` | Linux |
| [gotify-server](packages/gotify-server) | Push notifications over HTTP | `gotify.service` (system) | Linux |
| [grafana](packages/grafana) | Dashboards for metrics and logs | `grafana.service` (system) · `/etc/grafana/grafana.ini` · `/etc/grafana/provisioning/` | Linux |
| [grafana-loki](packages/grafana-loki) | Log database | `loki.service` (system) · `/etc/loki/config.yaml` | Linux |
| [headscale](packages/headscale) | Coordination server for Tailscale clients | `headscale.service` (system) · `/etc/headscale/config.yaml` | Linux |
| [hedgedoc](packages/hedgedoc) | Markdown notes edited together | `hedgedoc.service` (system) | Linux |
| [homepage-dashboard](packages/homepage-dashboard) | Start page for your services | `homepage-dashboard.service` (system) · `/etc/homepage-dashboard/` | Linux |
| [jellyfin](packages/jellyfin) | Media server | `jellyfin.service` (system) | Linux |
| [jujutsu](packages/jujutsu) | jj version control, 0.48.0 from its release | — | Linux |
| [kavita](packages/kavita) | Reading server for books, comics and manga | `kavita.service` (system) | Linux |
| [komga](packages/komga) | Comics and manga server | `komga.service` (system) | Linux |
| [lazygit](packages/lazygit) | Terminal UI for git, 0.67.0 built from source | — | Linux |
| [lidarr](packages/lidarr) | Finds, downloads and sorts music | `lidarr.service` (system) | Linux |
| [lldap](packages/lldap) | Small LDAP server for accounts and groups | `lldap.service` (system) | Linux |
| [mealie](packages/mealie) | Recipes and meal plans | `mealie.service` (system) | Linux |
| [miniflux](packages/miniflux) | Feed reader | `miniflux.service`, `miniflux-db.service` (system) · `+ postgresql` | Linux |
| [mosquitto](packages/mosquitto) | MQTT broker | `mosquitto.service` (system) · `/etc/mosquitto/mosquitto.conf` | Linux |
| [navidrome](packages/navidrome) | Music streaming server | `navidrome.service` (system) · `/etc/navidrome/navidrome.toml` | Linux |
| [neovim](packages/neovim) | Neovim with a small config | `~/.config/nvim/init.lua` · `EDITOR`, `VISUAL` · `+ wl-clipboard` | Linux, Mac |
| [nginx](packages/nginx) | Web server | `nginx.service` (system) · `/etc/nginx/nginx.conf` · `/etc/nginx/sites/` | Linux |
| [node-red](packages/node-red) | Flows that wire devices and services together | `node-red.service` (system) · `/etc/node-red/settings.js` | Linux |
| [ntfy-sh](packages/ntfy-sh) | Push notifications over HTTP | `ntfy.service` (system) · `/etc/ntfy/server.yml` | Linux |
| [ollama](packages/ollama) | Local LLM server (CPU; GPU variants in the file) | `ollama.service` (system) | Linux |
| [photoprism](packages/photoprism) | Photo and video library | `photoprism.service` (system) | Linux |
| [prometheus](packages/prometheus) | Metrics database | `prometheus.service` (system) · `/etc/prometheus/prometheus.yml` | Linux |
| [prometheus-node-exporter](packages/prometheus-node-exporter) | This computer's metrics for Prometheus | `prometheus-node-exporter.service` (system) | Linux |
| [prowlarr](packages/prowlarr) | Indexer manager for Sonarr, Radarr and Lidarr | `prowlarr.service` (system) | Linux |
| [qbittorrent-nox](packages/qbittorrent-nox) | BitTorrent client with a web page | `qbittorrent-nox.service` (system) · `+ openssl` | Linux |
| [radarr](packages/radarr) | Finds, downloads and sorts films | `radarr.service` (system) | Linux |
| [readeck](packages/readeck) | Saves web pages to read later | `readeck.service` (system) | Linux |
| [restic-rest-server](packages/restic-rest-server) | Backup destination for restic | `restic-rest-server.service` (system) · `+ restic`, `+ openssl` | Linux |
| [rustdesk-server](packages/rustdesk-server) | ID and relay server for RustDesk | `rustdesk-server.service` (system) | Linux |
| [samba](packages/samba) | File shares for your network | `samba.service` (system) · `/etc/samba/smb.conf` | Linux |
| [searxng](packages/searxng) | Search page that asks many search engines | `searxng.service` (system) · `/etc/searxng/settings.yml` | Linux |
| [seerr](packages/seerr) | Request page for films and series | `seerr.service` (system) | Linux |
| [sonarr](packages/sonarr) | Finds, downloads and sorts series | `sonarr.service` (system) | Linux |
| [starship](packages/starship) | Shell prompt | shell init · `~/.config/starship.toml` | Linux, Mac |
| [syncthing](packages/syncthing) | Peer-to-peer folder sync | `syncthing.service` (user) | Linux |
| [tmux](packages/tmux) | tmux with sane defaults | `~/.config/tmux/tmux.conf` | Linux, Mac |
| [traefik](packages/traefik) | Reverse proxy with routes from files | `traefik.service` (system) · `/etc/traefik/traefik.yml` · `/etc/traefik/dynamic/` | Linux |
| [transmission](packages/transmission) | BitTorrent client with a web page | `transmission.service` (system) · `+ transmission_4` | Linux |
| [unbound](packages/unbound) | Validating, caching DNS resolver | `unbound.service` (system) · `/etc/unbound/unbound.conf` | Linux |
| [uptime-kuma](packages/uptime-kuma) | Uptime monitor | `uptime-kuma.service` (system) | Linux |
| [uv](packages/uv) | Python package manager, 0.13.13 from its release | — | Linux |
| [vaultwarden](packages/vaultwarden) | Bitwarden-compatible server | `vaultwarden.service` (system) · `+ vaultwarden-webvault` | Linux |
| [vikunja](packages/vikunja) | To-do lists and kanban boards | `vikunja.service` (system) | Linux |
| [yazi](packages/yazi) | Terminal file manager | shell function `y` · `~/.config/yazi/yazi.toml` | Linux, Mac |
| [zoxide](packages/zoxide) | cd that learns (`z`, `zi`) | shell init | Linux, Mac |
| [zsh-autosuggestions](packages/zsh-autosuggestions) | Suggestions from history as you type | zsh init | Linux, Mac |
| [zsh-syntax-highlighting](packages/zsh-syntax-highlighting) | Highlights commands as you type | zsh init | Linux, Mac |

### Stacks

One package in system.nami for several services that work together. A stack runs its own copies of its parts' services: list the stack, not its parts beside it. The service packages above each add a file to /etc/homelab/services.d, so with homelab installed they get a name, a dashboard tile, a status check and backups.

| Package | What it is | Sets up | Runs on |
|---|---|---|---|
| [homelab](packages/homelab) | Caddy with HTTPS names, a dashboard, status checks and backups for the services here | `caddy`, `glance`, `gatus`, `homelab-sync`, `homelab-names`, `homelab-backup` (system) · `/etc/homelab/` | Linux |
| [media-stack](packages/media-stack) | Jellyfin, qBittorrent, Radarr, Sonarr, Lidarr, Prowlarr, Bazarr, Seerr and Unpackerr, wired together | 9 apps, `media-stack-wire`, `media-stack-folders`, `media-stack-vpn` (system) · `/srv/media/` | Linux |
| [monitoring-stack](packages/monitoring-stack) | Prometheus, node exporter, Loki, Alloy and Grafana, wired together | `prometheus`, `prometheus-node-exporter`, `loki`, `alloy`, `grafana` (system) · a Grafana dashboard | Linux |

`+ name` is another package it installs. Each package file says in its comments what it sets up and how to change it.

### Shells for namiOS

Another package's bar, launcher and lock screen on namiOS's niri, for nami 0.53 or later. In `/etc/nami/system.nami`:

```hcl
from nami import namios-desktop
from github.com/shiolabs/nami-packages import dux

system {
  desktop namios-desktop {
    shell dux
  }
}
```

| Package | What it is | Replaces |
|---|---|---|
| [dux](packages/dux) | Dux Shell | The bar, launcher, notifications and lock screen |

### Components for namiOS

Parts of the desktop and widgets, for nami 0.52 or later. **[All components on namios.dev](https://namios.dev/components)**, with the hosts, commands and files each accesses.

```sh
nami install --user github:shiolabs/nami-packages/packages/quiet-lock
```

| Component | What it is |
|---|---|
| [app-drawer](packages/app-drawer) | All apps in a drawer that comes up from the bottom edge |
| [big-clock](packages/big-clock) | The time in very large figures on the desktop, under the windows |
| [edge-controls](packages/edge-controls) | Sound, brightness and switches, at the right edge |
| [filmstrip](packages/filmstrip) | Live previews of the open windows, at the left edge |
| [mini-player](packages/mini-player) | What plays, as a small cover that opens under the pointer |
| [pulse](packages/pulse) | The processor and the memory of the last minute, as lines on the desktop |
| [quiet-lock](packages/quiet-lock) | A lock screen: the time in large figures at the left, with what plays and the notifications under it |
| [sorted-dock](packages/sorted-dock) | A Dock in your order: drag an icon to its place |
| [spaces](packages/spaces) | A map of the workspaces at the top edge, with their windows live. Drag a window to another one |

### Widgets, bar items and Settings pages

<a href="https://namios.dev/components"><img src=".github/plugins.webp" alt="Six widgets on namiOS's desktop: moon phase, rain, Pomodoro, electricity price, a habit and the sunset"></a>

For nami 0.49 or later. They install in your `user.nami`:

```sh
nami install --user github:shiolabs/nami-packages/packages/rain
```

| Component | What it shows |
|---|---|
| [air-quality](packages/air-quality) | The European air quality index at one place |
| [aurora](packages/aurora) | The planetary Kp index, for the chance of northern lights |
| [birthdays](packages/birthdays) | The next birthdays, from a list kept on this computer |
| [break-reminder](packages/break-reminder) | A notification when it is time for a break from the screen |
| [currency](packages/currency) | An amount in another currency, at the day's reference rate from Frankfurter |
| [days-left](packages/days-left) | The days left until a date |
| [disk-usage](packages/disk-usage) | The largest folders in a folder |
| [earthquakes](packages/earthquakes) | Earthquakes of magnitude 4.5 or more in the last day |
| [electricity-price](packages/electricity-price) | Today's day-ahead electricity price in one bidding zone, from Energy-Charts |
| [flathub-installs](packages/flathub-installs) | Installs of an app on Flathub |
| [github-actions](packages/github-actions) | The newest workflow runs of a public GitHub repository |
| [github-releases](packages/github-releases) | The newest release of a public GitHub repository |
| [github-status](packages/github-status) | Whether GitHub's services work |
| [habit](packages/habit) | One daily habit: today, the days in a row and the last week |
| [hacker-news](packages/hacker-news) | The front page of Hacker News |
| [moon-phase](packages/moon-phase) | The moon's phase and the next full moon |
| [npm-downloads](packages/npm-downloads) | Daily downloads of an npm package |
| [pomodoro](packages/pomodoro) | 25 minutes of work, then a break |
| [public-holidays](packages/public-holidays) | The next public holidays in one country |
| [pull-requests](packages/pull-requests) | Open pull requests in a public GitHub repository |
| [rain](packages/rain) | Chance and amount of rain in the next 24 hours |
| [reading](packages/reading) | The page you are on in a book |
| [rocket-launches](packages/rocket-launches) | The next orbital launches |
| [sea-conditions](packages/sea-conditions) | Waves and water temperature at one place |
| [sunrise-sunset](packages/sunrise-sunset) | Sunrise, sunset and the length of the day at one place |
| [time-tracking](packages/time-tracking) | Hours on each project, kept on this computer |
| [uncommitted-changes](packages/uncommitted-changes) | Git repositories in a folder with changes that are not committed |
| [unit-converter](packages/unit-converter) | Length, weight, volume and temperature in other units |
| [week-number](packages/week-number) | The ISO week number, and how much of the year has passed |

### Styles for namiOS

A style sets the surfaces, lines, corners, fonts, controls and colors of the whole desktop, light and dark. For nami 0.52 or later. **[All styles on namios.dev](https://namios.dev/styles)**.

```sh
nami install --user github:shiolabs/nami-packages/packages/porcelain
```

Then pick it in Settings.

| Style | What it is |
|---|---|
| [cassette](packages/cassette) | Cream, brown and orange, in geometric letters |
| [moss](packages/moss) | Deep green, very round, with tinted buttons and soft shadows |
| [porcelain](packages/porcelain) | White and cobalt blue: fine lines, serif titles, no shadow |
| [riso](packages/riso) | Two inks on paper, pink and blue: thick outlines and hard shadows |

### Your own

To change one, run `nami package fork github:shiolabs/nami-packages/packages/<name>`. It copies the package into your `packages/` folder.

To add one, open a pull request with a folder in `packages/` that holds a `package.nami` and a `checks.nami`.

MIT licence: see [LICENSE](LICENSE).
