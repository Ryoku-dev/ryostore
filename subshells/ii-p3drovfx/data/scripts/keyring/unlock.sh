#!/usr/bin/env bash
# Based on https://unix.stackexchange.com/a/602935

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

# Skip if already unlocked
if "${SCRIPT_DIR}/is_unlocked.sh"; then
    exit 1
fi

# Ryoku: only gnome-keyring is ever touched. Where KWallet, KeePassXC or anything else holds the
# secrets service (or nothing does), leave it alone.
owner=$(busctl --user status org.freedesktop.secrets 2>/dev/null | sed -n 's/^Comm=//p')
[[ ${owner} == gnome-keyring-d* ]] || exit 0

# Prompt for password if not provided
if [[ -z "${UNLOCK_PASSWORD}" ]]; then
    echo -n 'Login password: ' >&2
    read -s UNLOCK_PASSWORD || return
fi

# Unlock
# Ryoku: take over from the running daemon (a plain --unlock leaves the keyring locked).
# Upstream ended every gnome-keyring-daemon of this user by name first.
echo -n "${UNLOCK_PASSWORD}" | gnome-keyring-daemon --replace --daemonize --unlock >/dev/null
unset UNLOCK_PASSWORD
echo '' >&2
