#!/usr/bin/env bash
# homelab-sync: reads /etc/homelab/services.d/*.json (one per service, each
# package's own) and writes, in /var/lib/homelab:
#   caddy/homelab.caddy  a site per service, https://<host>.<domain>, with
#                        Caddy's own CA (tls internal)
#   glance.yml           the dashboard: a tile per service
#   gatus.yaml           a check per service, every minute
#   backup-paths         the services' data folders, for homelab-backup
#   names                the names homelab-names publishes over mDNS
# then restarts what reads a file that changed. Run by homelab-sync.service
# (root), at each start and when nami changes a file in services.d.
set -euo pipefail
D=/var/lib/homelab
mkdir -p $D/caddy
[ -r /etc/homelab/homelab.env ] && . /etc/homelab/homelab.env
domain=${DOMAIN:-local}
host=$(hostname -s)
all=$(for f in /etc/homelab/services.d/*.json; do [ -e "$f" ] && jq -c --arg id "$(basename "$f" .json)" '. + {id: $id}' "$f"; done | jq -sc 'sort_by(.name)')
changed=()
put() {  # put <file> <unit to restart>: from stdin, only when it differs
  local new; new=$(cat)
  if [ "$(cat "$1" 2>/dev/null)" != "$new" ]; then printf '%s\n' "$new" > "$1.new" && mv "$1.new" "$1"; changed+=("$2"); fi
}

jq -r --arg d "$domain" --arg h "$host" '
  "# Written by homelab-sync from /etc/homelab/services.d; changes here are replaced.\n",
  "http://\($h).\($d), http://home.\($d) {\n\thandle /ca.crt {\n\t\troot * /var/lib/caddy/caddy/pki/authorities/local\n\t\trewrite * /root.crt\n\t\tfile_server\n\t}\n\thandle {\n\t\tredir https://{host}{uri}\n\t}\n}\n",
  "https://\($h).\($d), https://home.\($d) {\n\ttls internal\n\treverse_proxy 127.0.0.1:8280\n}\n",
  (.[] | select(.host and .port and .host != "home") | "https://\(.host).\($d) {\n\ttls internal\n\treverse_proxy \(.scheme // "http")://127.0.0.1:\(.port)\(if (.scheme // "http") == "https" then " {\n\t\ttransport http {\n\t\t\ttls_insecure_skip_verify\n\t\t}\n\t}" else "" end)\n}\n")
' <<<"$all" | put $D/caddy/homelab.caddy caddy.service

jq -r --arg d "$domain" --arg h "$host" '
  {server: {host: "127.0.0.1", port: 8280},
   pages: [{name: "Home", columns: [{size: "full", widgets: [
     {type: "monitor", title: "Services", cache: "1m",
      sites: [.[] | select(.host) | {title: .name, url: "https://\(.host).\($d)",
        "check-url": "\(.scheme // "http")://127.0.0.1:\(.port)\(.check // "/")", "allow-insecure": true}
        + (if .icon then {icon: "di:\(.icon)"} else {} end)]}]}]}]}
' <<<"$all" | put $D/glance.yml glance.service

jq -r '
  {web: {address: "127.0.0.1", port: 8095},
   storage: {type: "sqlite", path: "/var/lib/gatus/data.db"},
   endpoints: [.[] | select(.port) | {name: .name, group: "homelab",
     url: "\(.scheme // "http")://127.0.0.1:\(.port)\(.check // "/")", interval: "1m",
     client: {insecure: true}, conditions: ["[STATUS] < 400"]}]}
' <<<"$all" | put $D/gatus.yaml gatus.service

jq -r '.[] | (.data // [])[]' <<<"$all" | sort -u | put $D/backup-paths none
jq -r --arg d "$domain" --arg h "$host" '"home.\($d)", (.[] | select(.host) | "\(.host).\($d)")' <<<"$all" | sort -u | put $D/names homelab-names.service

for u in "${changed[@]}"; do
  [ "$u" = none ] && continue
  systemctl is-active -q "$u" && systemctl restart --no-block "$u" || true
done
echo "homelab: $(jq length <<<"$all") services: $(jq -r 'map(.name) | join(", ")' <<<"$all")"
