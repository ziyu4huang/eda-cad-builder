#!/usr/bin/env bash
# Install / upgrade / remove the llama-srvd launchd agent (gui domain, current user).
#   bin/install.sh            install (or upgrade) and start now
#   bin/install.sh --remove   stop and unload
#   bin/install.sh --status   launchctl view + control-port status
set -euo pipefail
here="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
label="com.dsh.llama-srvd"
plist="$HOME/Library/LaunchAgents/$label.plist"
conf_dir="$HOME/.config/llama-srvd"
log_dir="$HOME/Library/Logs/llama-srvd"
node_bin="${NODE_BIN:-$(command -v node)}"

case "${1:-}" in
  --status)
    launchctl print "gui/$(id -u)/$label" 2>/dev/null | grep -E 'state|pid|last exit' || echo "agent not loaded"
    curl -s -m 3 "http://127.0.0.1:${CONTROL_PORT:-1237}/status" || echo "(control port not answering)"
    exit 0 ;;
  --remove)
    launchctl bootout "gui/$(id -u)/$label" 2>/dev/null || true
    rm -f "$plist"
    echo "removed $label"; exit 0 ;;
esac

mkdir -p "$conf_dir" "$log_dir" "$(dirname "$plist")"
[ -f "$conf_dir/server.conf" ] || cp "$here/config/server.conf.default" "$conf_dir/server.conf"
sed -e "s|__NODE__|$node_bin|g" -e "s|__SRVD__|$here/lib/srvd.mjs|g" -e "s|__HOME__|$HOME|g" \
  "$here/config/com.dsh.llama-srvd.plist.template" > "$plist"
plutil -lint "$plist" >/dev/null

launchctl bootout "gui/$(id -u)/$label" 2>/dev/null || true
sleep 1
launchctl bootstrap "gui/$(id -u)" "$plist"
echo "installed $label -> $plist"
echo "node=$node_bin srvd=$here/lib/srvd.mjs"
echo "conf=$conf_dir/server.conf  logs=$log_dir/{daemon,server}.log"
