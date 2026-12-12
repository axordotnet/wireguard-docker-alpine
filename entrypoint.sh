#!/bin/sh
set -eu
config=/etc/wireguard/wg-proxy.conf
test -s "$config" || { echo 'Missing /etc/wireguard/wg-proxy.conf' >&2; exit 1; }
if grep -Eq 'REMPLACER_|REPLACE_' "$config"; then
  echo 'Replace configuration placeholders before starting.' >&2
  exit 1
fi
# SaveConfig cannot write to the read-only mount; a failed save would abort
# wg-quick down before the interface is removed.
if grep -Eiq '^[[:space:]]*SaveConfig[[:space:]]*=[[:space:]]*true' "$config"; then
  echo 'SaveConfig = true is not supported with the read-only configuration mount.' >&2
  exit 1
fi
if grep -Eiq '^[[:space:]]*DNS[[:space:]]*=' "$config"; then
  echo 'Warning: DNS needs a writable resolver configuration; prefer external DNS.' >&2
fi
# Never take over an existing interface in a shared network namespace.
if ip link show wg-proxy >/dev/null 2>&1; then
  echo 'Interface wg-proxy already exists; refusing to take it over.' >&2
  exit 1
fi
wg-quick up "$config"
trap 'exit 0' TERM INT
trap 'wg-quick down "$config" || true' EXIT
while wg show wg-proxy >/dev/null 2>&1; do
  sleep 5 &
  wait $! || true
done
exit 1
