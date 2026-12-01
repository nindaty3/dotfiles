#!/usr/bin/env bash
set -euo pipefail

status_out=$(mullvad status 2>&1 || true)

if echo "$status_out" | grep -qi "^Connected"; then
    mullvad disconnect >/dev/null 2>&1
    notify-send -i network-vpn-disconnected "Mullvad VPN" "Отключён"
else
    mullvad connect >/dev/null 2>&1
    # Ждём до 4 секунд установления соединения для точного статуса
    for _ in {1..8}; do
        sleep 0.5
        status_out=$(mullvad status 2>&1 || true)
        if echo "$status_out" | grep -qi "^Connected"; then
            break
        fi
    done
    summary=$(echo "$status_out" | tr '\n' ' ' | sed 's/  */ /g')
    notify-send -i network-vpn "Mullvad VPN" "$summary"
fi
