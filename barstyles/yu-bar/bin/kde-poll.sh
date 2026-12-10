#!/usr/bin/env bash
# Reads kdeconnectd over the user D-Bus and prints one line of JSON:
#   {"available":bool,"current":id,
#    "devices":[{id,name,type,paired,reachable,pairRequest,address,charge,charging}],
#    "notifications":[{id,app,title,text,dismissable}]}
# Read-only: nothing is ever set or sent. The actions live in Backend.qml.
# Usage: kde-poll.sh [wanted-device-id]
#
# Adapted from bin/poll.sh of the kdeconnect-status Ryoku plugin,
# MIT, Copyright (c) 2026 vampirejsv; its licence is in lib/phone.LICENSE.
set -uo pipefail

none() {
    printf '{"available":false,"current":"","devices":[],"notifications":[]}\n'
    exit 0
}

command -v busctl >/dev/null 2>&1 || none
command -v jq >/dev/null 2>&1 || none

DEST=org.kde.kdeconnect
DEVICE=org.kde.kdeconnect.device
wanted="${1:-}"

bus() { timeout 4 busctl --user --json=short "$@" 2>/dev/null; }
props() { bus call "$DEST" "$1" org.freedesktop.DBus.Properties GetAll s "$2" | jq -c '.data[0] | map_values(.data)' 2>/dev/null; }

# every known device (onlyReachable=false, onlyPaired=false)
ids=$(bus call "$DEST" /modules/kdeconnect org.kde.kdeconnect.daemon devices bb false false | jq -r '.data[0][]? // empty') || none

devices=$(
    while IFS= read -r id; do
        [[ "$id" =~ ^[A-Za-z0-9_]+$ ]] || continue
        base="/modules/kdeconnect/devices/$id"
        info=$(props "$base" "$DEVICE")
        [ -n "$info" ] || continue
        # strangers on the network are listed only while they ask to pair
        jq -e '.isPaired or .isPairRequestedByPeer' <<<"$info" >/dev/null 2>&1 || continue
        battery='{}'
        if jq -e '.isReachable and .isPaired' <<<"$info" >/dev/null 2>&1; then
            battery=$(props "$base/battery" "$DEVICE.battery")
            [ -n "$battery" ] || battery='{}'
        fi
        jq -nc --arg id "$id" --argjson d "$info" --argjson b "$battery" '{
            id: $id, name: ($d.name // ""), type: ($d.type // ""),
            paired: ($d.isPaired == true), reachable: ($d.isReachable == true),
            pairRequest: ($d.isPairRequestedByPeer == true),
            address: ($d.reachableAddresses[0]? // ""),
            charge: ($b.charge // -1), charging: ($b.isCharging == true)}'
    done <<<"$ids" | jq -sc '.'
)
[ -n "$devices" ] || devices='[]'

# the wanted one if still paired; else a reachable phone, any reachable, a
# phone, any
current=$(jq -r --arg want "$wanted" '
    map(select(.paired)) as $p
    | ([$p[] | select(.id == $want)]
       + [$p[] | select(.reachable and .type == "phone")]
       + [$p[] | select(.reachable)]
       + [$p[] | select(.type == "phone")] + $p)[0].id // ""' <<<"$devices")

notifications='[]'
if [ -n "$current" ] && jq -e --arg id "$current" 'any(.[]; .id == $id and .reachable)' <<<"$devices" >/dev/null; then
    base="/modules/kdeconnect/devices/$current/notifications"
    notifications=$(
        bus call "$DEST" "$base" "$DEVICE.notifications" activeNotifications \
            | jq -r '.data[0][]? // empty' | tail -n 20 | tac | while IFS= read -r nid; do
            [[ "$nid" =~ ^[A-Za-z0-9_]+$ ]] || continue
            info=$(props "$base/$nid" "$DEVICE.notifications.notification")
            [ -n "$info" ] || continue
            jq -nc --arg id "$nid" --argjson n "$info" '{
                id: $id, app: ($n.appName // ""), title: ($n.title // ""),
                text: ($n.text // $n.ticker // ""), dismissable: ($n.dismissable == true)}'
        done | jq -sc '.'
    )
    [ -n "$notifications" ] || notifications='[]'
fi

jq -nc --arg current "$current" --argjson devices "$devices" --argjson notifications "$notifications" \
    '{available: true, current: $current, devices: $devices, notifications: $notifications}'
