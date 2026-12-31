#!/usr/bin/env bash
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

python3 "$SCRIPT_DIR/token_from_key.py" "$@" # Ryoku: no environment of the maker's; needs python-google-auth
