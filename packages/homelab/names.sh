#!/usr/bin/env bash
# homelab-names: publishes each name in /var/lib/homelab/names over mDNS
# (avahi), at this computer's address on its network. Run by
# homelab-names.service while avahi-daemon runs.
set -euo pipefail
[ -r /etc/homelab/homelab.env ] && . /etc/homelab/homelab.env
case ${DOMAIN:-local} in local) ;; *) echo "homelab: DOMAIN=$DOMAIN: names come from your DNS, not mDNS"; exec sleep infinity ;; esac
ip=$(ip -4 route get 1.1.1.1 | sed -n 's/.* src \([0-9.]*\).*/\1/p')
[ -n "$ip" ] || { echo "homelab: no network address yet"; exit 1; }
while read -r name; do
  [ -n "$name" ] || continue
  avahi-publish -a -R "$name" "$ip" &
done < /var/lib/homelab/names
echo "homelab: names published at $ip"
wait
