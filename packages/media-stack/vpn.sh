#!/usr/bin/env bash
# media-stack-vpn: a network namespace, media-vpn, whose only way out is a
# WireGuard tunnel made from /etc/media-stack/wg0.conf. The tunnel's own
# UDP socket stays in this computer's namespace (WireGuard keeps the one it
# was made in); everything inside goes through it, or nowhere.
# Run by media-stack-vpn.service (root); log: journalctl -u media-stack-vpn.
set -euo pipefail
ns=media-vpn conf=/etc/media-stack/wg0.conf run=/run/media-stack
down() { ip netns del $ns 2>/dev/null || true; ip link del wg-media 2>/dev/null || true; }
down
trap 'down; exit 0' TERM INT

# wg-quick's own lines (Address, DNS, ...) aren't wg's: kept apart.
val() { sed -n "s/^[[:space:]]*$1[[:space:]]*=[[:space:]]*//p" $conf | tr ',' ' '; }
addrs=$(val Address) dns=$(val DNS) mtu=$(val MTU)
grep -viE '^[[:space:]]*(Address|DNS|MTU|Table|PreUp|PostUp|PreDown|PostDown|SaveConfig)[[:space:]]*=' $conf > $run/wg.conf

ip netns add $ns
nsenter --net=/run/netns/$ns ip link set lo up
ip link add wg-media type wireguard
ip link set wg-media netns $ns
nsenter --net=/run/netns/$ns wg setconf wg-media $run/wg.conf
rm -f $run/wg.conf
for a in $addrs; do nsenter --net=/run/netns/$ns ip addr add "$a" dev wg-media; done
nsenter --net=/run/netns/$ns ip link set wg-media mtu "${mtu:-1420}" up
nsenter --net=/run/netns/$ns ip route add default dev wg-media
nsenter --net=/run/netns/$ns ip -6 route add default dev wg-media 2>/dev/null || true

# Names inside: the tunnel's DNS servers (systemd's units read them through
# BindReadOnlyPaths, `ip netns exec` by itself).
mkdir -p /etc/netns/$ns
: > /etc/netns/$ns/resolv.conf
for d in $dns; do echo "nameserver $d" >> /etc/netns/$ns/resolv.conf; done
echo "media-stack: $ns up through WireGuard ($addrs)"

# qBittorrent's web page, from inside to 127.0.0.1:8090 here, through a socket.
rm -f $run/qbt.sock
nsenter --net=/run/netns/$ns socat UNIX-LISTEN:$run/qbt.sock,fork,mode=600 TCP:127.0.0.1:8090 &
for i in $(seq 50); do [ -S $run/qbt.sock ] && break; sleep 0.1; done
socat TCP-LISTEN:8090,bind=127.0.0.1,fork,reuseaddr UNIX-CONNECT:$run/qbt.sock &
wait
