#!/usr/bin/env bash
# media-stack-wire: connects the stack's apps to each other through their own
# HTTP APIs, with the keys they generated on first start. Each step looks
# first and changes only what's missing, so running it again changes nothing.
# Run by media-stack-wire.service (root) at each start; log: journalctl -u media-stack-wire.
set -euo pipefail
S=/var/lib/media-stack
mkdir -p $S && chmod 700 $S
say() { echo "media-stack: $*"; }

# Each app, ready: its port answering, its key on disk.
wait_for() {  # wait_for <url> [seconds]
  local i
  for i in $(seq "${2:-300}"); do curl -fsS -o /dev/null "$1" 2>/dev/null && return 0; sleep 1; done
  say "$1 didn't answer"; return 1
}
xml_key() { sed -n 's:.*<ApiKey>\([^<]*\)</ApiKey>.*:\1:p' "/var/lib/$1/config.xml"; }

declare -A PORT=([radarr]=7878 [sonarr]=8989 [lidarr]=8686 [prowlarr]=9696)
declare -A API=([radarr]=v3 [sonarr]=v3 [lidarr]=v1 [prowlarr]=v1)
declare -A KEY
for app in radarr sonarr lidarr prowlarr; do
  wait_for "http://127.0.0.1:${PORT[$app]}/ping"
  for i in $(seq 60); do [ -n "$(xml_key $app 2>/dev/null)" ] && break; sleep 1; done
  KEY[$app]=$(xml_key $app)
done
arr() {  # arr <app> <GET|POST|PUT> <path> [json]
  local app=$1 method=$2 path=$3
  curl -fsS -X "$method" -H "X-Api-Key: ${KEY[$app]}" -H 'Content-Type: application/json' \
    "http://127.0.0.1:${PORT[$app]}/api/${API[$app]}/$path" ${4:+--data "$4"}
}

# qBittorrent: its password, its categories (one folder each, under downloads).
wait_for http://127.0.0.1:8090/
QPW=$(cat /var/lib/qbittorrent-nox/webui-password)
Q=$S/qbt.cookies
curl -fsS -c $Q --data-urlencode username=admin --data-urlencode "password=$QPW" http://127.0.0.1:8090/api/v2/auth/login >/dev/null
have=$(curl -fsS -b $Q http://127.0.0.1:8090/api/v2/torrents/categories)
for cat in tv movies music books; do
  if ! jq -e --arg c $cat 'has($c)' <<<"$have" >/dev/null; then
    curl -fsS -b $Q --data-urlencode "category=$cat" --data-urlencode "savePath=/srv/media/downloads/$cat" \
      http://127.0.0.1:8090/api/v2/torrents/createCategory
    say "qBittorrent: category $cat"
  fi
done

# Radarr, Sonarr, Lidarr: their root folder and qBittorrent as their download client.
declare -A FOLDER=([radarr]=/srv/media/movies [sonarr]=/srv/media/tv [lidarr]=/srv/media/music)
declare -A CATFIELD=([radarr]=movieCategory [sonarr]=tvCategory [lidarr]=musicCategory)
declare -A CAT=([radarr]=movies [sonarr]=tv [lidarr]=music)
for app in radarr sonarr lidarr; do
  if ! arr $app GET rootfolder | jq -e --arg p "${FOLDER[$app]}" 'any(.[]; .path == $p)' >/dev/null; then
    if [ $app = lidarr ]; then
      # Lidarr's root folder names its profiles.
      qp=$(arr lidarr GET qualityprofile | jq '.[0].id'); mp=$(arr lidarr GET metadataprofile | jq '.[0].id')
      arr lidarr POST rootfolder "$(jq -nc --arg p "${FOLDER[$app]}" --argjson q "$qp" --argjson m "$mp" \
        '{name: "Music", path: $p, defaultQualityProfileId: $q, defaultMetadataProfileId: $m, defaultMonitorOption: "all", defaultNewItemMonitorOption: "all", defaultTags: []}')" >/dev/null
    else
      arr $app POST rootfolder "$(jq -nc --arg p "${FOLDER[$app]}" '{path: $p}')" >/dev/null
    fi
    say "$app: root folder ${FOLDER[$app]}"
  fi
  if ! arr $app GET downloadclient | jq -e 'any(.[]; .name == "qBittorrent")' >/dev/null; then
    body=$(arr $app GET downloadclient/schema | jq -c --arg pw "$QPW" --arg cf "${CATFIELD[$app]}" --arg cat "${CAT[$app]}" '
      first(.[] | select(.implementation == "QBittorrent"))
      | .name = "qBittorrent" | .enable = true | .priority = 1
      | .fields |= map(
          if .name == "host" then .value = "127.0.0.1"
          elif .name == "port" then .value = 8090
          elif .name == "username" then .value = "admin"
          elif .name == "password" then .value = $pw
          elif .name == $cf then .value = $cat
          else . end)')
    arr $app POST downloadclient "$body" >/dev/null
    say "$app: download client qBittorrent"
  fi
done

# Prowlarr: Radarr, Sonarr and Lidarr as its apps, so its indexers reach them.
for app in radarr sonarr lidarr; do
  impl=${app^}
  if ! arr prowlarr GET applications | jq -e --arg n "$impl" 'any(.[]; .name == $n)' >/dev/null; then
    body=$(arr prowlarr GET applications/schema | jq -c --arg impl "$impl" --arg url "http://127.0.0.1:${PORT[$app]}" --arg key "${KEY[$app]}" '
      first(.[] | select(.implementation == $impl))
      | .name = $impl | .syncLevel = "fullSync"
      | .fields |= map(
          if .name == "prowlarrUrl" then .value = "http://127.0.0.1:9696"
          elif .name == "baseUrl" then .value = $url
          elif .name == "apiKey" then .value = $key
          else . end)')
    arr prowlarr POST applications "$body" >/dev/null
    say "prowlarr: app $impl"
  fi
done

# Bazarr: Sonarr and Radarr.
wait_for http://127.0.0.1:6767/
BC=/var/lib/bazarr/config/config.yaml
for i in $(seq 60); do grep -q '^  apikey: ' $BC 2>/dev/null && break; sleep 1; done
BKEY=$(sed -n '/^auth:/,/^[a-z]/s/^  apikey: *//p' $BC | tr -d "'\"")
bset=$(curl -fsS -H "X-API-KEY: $BKEY" http://127.0.0.1:6767/api/system/settings)
if [ "$(jq -r '.sonarr.apikey' <<<"$bset")" != "${KEY[sonarr]}" ] || [ "$(jq -r '.radarr.apikey' <<<"$bset")" != "${KEY[radarr]}" ] \
   || [ "$(jq -r '.general.use_sonarr' <<<"$bset")" != true ] || [ "$(jq -r '.general.use_radarr' <<<"$bset")" != true ]; then
  curl -fsS -H "X-API-KEY: $BKEY" -X POST http://127.0.0.1:6767/api/system/settings \
    --data-urlencode settings-general-use_sonarr=true --data-urlencode settings-general-use_radarr=true \
    --data-urlencode settings-sonarr-ip=127.0.0.1 --data-urlencode settings-sonarr-port=8989 \
    --data-urlencode "settings-sonarr-apikey=${KEY[sonarr]}" \
    --data-urlencode settings-radarr-ip=127.0.0.1 --data-urlencode settings-radarr-port=7878 \
    --data-urlencode "settings-radarr-apikey=${KEY[radarr]}" >/dev/null
  say "bazarr: Sonarr and Radarr"
fi

# Unpackerr: the apps' keys, in its environment (root only), then a restart.
env_new=$(printf 'UN_SONARR_0_URL=http://127.0.0.1:8989\nUN_SONARR_0_API_KEY=%s\nUN_SONARR_0_PATHS_0=/srv/media/downloads/tv\nUN_RADARR_0_URL=http://127.0.0.1:7878\nUN_RADARR_0_API_KEY=%s\nUN_RADARR_0_PATHS_0=/srv/media/downloads/movies\nUN_LIDARR_0_URL=http://127.0.0.1:8686\nUN_LIDARR_0_API_KEY=%s\nUN_LIDARR_0_PATHS_0=/srv/media/downloads/music\n' \
  "${KEY[sonarr]}" "${KEY[radarr]}" "${KEY[lidarr]}")
if [ "$(cat $S/unpackerr.env 2>/dev/null)" != "$env_new" ]; then
  (umask 077; printf '%s\n' "$env_new" > $S/unpackerr.env)
  systemctl restart unpackerr.service || true
  say "unpackerr: Sonarr, Radarr and Lidarr"
fi

# Jellyfin: its first-start setup (the user admin, a generated password), and
# a library for each kind of media.
J=http://127.0.0.1:8096
AUTH='MediaBrowser Client="media-stack", Device="nami", DeviceId="media-stack", Version="1"'
for i in $(seq 300); do curl -fsS $J/health 2>/dev/null | grep -qx Healthy && break; sleep 1; done
if [ "$(curl -fsS $J/System/Info/Public | jq -r '.StartupWizardCompleted')" != true ]; then
  [ -s $S/jellyfin-admin-password ] || (umask 077; head -c 18 /dev/urandom | base64 | tr -d '/+\n' > $S/jellyfin-admin-password)
  curl -fsS -X POST -H 'Content-Type: application/json' $J/Startup/Configuration \
    -d '{"UICulture":"en-US","MetadataCountryCode":"US","PreferredMetadataLanguage":"en"}'
  curl -fsS $J/Startup/User >/dev/null
  curl -fsS -X POST -H 'Content-Type: application/json' $J/Startup/User \
    -d "$(jq -nc --arg pw "$(cat $S/jellyfin-admin-password)" '{Name: "admin", Password: $pw}')"
  curl -fsS -X POST -H 'Content-Type: application/json' $J/Startup/RemoteAccess -d '{"EnableRemoteAccess":true,"EnableAutomaticPortMapping":false}'
  curl -fsS -X POST $J/Startup/Complete
  say "jellyfin: set up, user admin"
fi
if [ -s $S/jellyfin-admin-password ]; then
  JTOKEN=$(curl -fsS -X POST -H 'Content-Type: application/json' -H "Authorization: $AUTH" $J/Users/AuthenticateByName \
    -d "$(jq -nc --arg pw "$(cat $S/jellyfin-admin-password)" '{Username: "admin", Pw: $pw}')" | jq -r .AccessToken)
  JH="Authorization: $AUTH, Token=\"$JTOKEN\""
  libs=$(curl -fsS -H "$JH" $J/Library/VirtualFolders)
  for lib in "Movies movies /srv/media/movies" "Shows tvshows /srv/media/tv" "Music music /srv/media/music"; do
    set -- $lib
    if ! jq -e --arg p "$3" 'any(.[]; (.Locations // []) | index($p))' <<<"$libs" >/dev/null; then
      curl -fsS -X POST -H "$JH" -H 'Content-Type: application/json' \
        "$J/Library/VirtualFolders?name=$1&collectionType=$2&refreshLibrary=false" \
        -d "$(jq -nc --arg p "$3" '{LibraryOptions: {PathInfos: [{Path: $p}]}}')"
      say "jellyfin: library $1 ($3)"
    fi
  done

  # Seerr: signs in with Jellyfin's admin (that makes its own admin), then
  # its libraries, Radarr and Sonarr; then its setup is done.
  E=http://127.0.0.1:5055/api/v1
  C=$S/seerr.cookies
  wait_for $E/status
  if [ "$(curl -fsS $E/settings/public | jq -r .initialized)" != true ]; then
    jpw=$(cat $S/jellyfin-admin-password)
    # The first sign-in names the server; once it's named, the name and password alone.
    curl -fsS -c $C -X POST -H 'Content-Type: application/json' $E/auth/jellyfin -d "$(jq -nc --arg pw "$jpw" \
      '{username: "admin", password: $pw, hostname: "127.0.0.1", port: 8096, useSsl: false, urlBase: "", email: "admin@localhost", serverType: 2}')" >/dev/null 2>&1 \
    || curl -fsS -c $C -X POST -H 'Content-Type: application/json' $E/auth/jellyfin -d "$(jq -nc --arg pw "$jpw" '{username: "admin", password: $pw}')" >/dev/null
    for id in $(curl -fsS -b $C -X POST $E/settings/jellyfin/library/sync | jq -r '.[] | select(.enabled | not) | .id'); do
      curl -fsS -b $C -X PUT -H 'Content-Type: application/json' $E/settings/jellyfin/library/$id -d '{"enabled": true}' >/dev/null
    done
    for app in radarr sonarr; do
      [ "$(curl -fsS -b $C $E/settings/$app | jq length)" = 0 ] || continue
      prof=$(arr $app GET qualityprofile | jq -c '.[0] | {id, name}')
      body=$(jq -nc --arg app $app --arg key "${KEY[$app]}" --argjson port ${PORT[$app]} --argjson prof "$prof" --arg dir "${FOLDER[$app]}" '
        {name: ($app | ascii_upcase[0:1] + $app[1:]), hostname: "127.0.0.1", port: $port, apiKey: $key, useSsl: false, baseUrl: "",
         activeProfileId: $prof.id, activeProfileName: $prof.name, activeDirectory: $dir, is4k: false, isDefault: true,
         externalUrl: "", syncEnabled: true, preventSearch: false, tags: []}
        + (if $app == "radarr" then {minimumAvailability: "released"}
           else {activeAnimeProfileId: $prof.id, activeAnimeProfileName: $prof.name, activeAnimeDirectory: $dir,
                 enableSeasonFolders: true} end)')
      curl -fsS -b $C -X POST -H 'Content-Type: application/json' $E/settings/$app -d "$body" >/dev/null
    done
    curl -fsS -b $C -X POST $E/settings/initialize >/dev/null
    say "seerr: set up with Jellyfin, Radarr and Sonarr"
  fi
fi
say "wired"
