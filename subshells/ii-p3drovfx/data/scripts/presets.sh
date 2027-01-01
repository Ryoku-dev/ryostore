#!/usr/bin/env bash
# Upstream's scripts/presets.sh on Ryoku. The command line is upstream's:
#   save <name> | update <name> | load <name> | revert | delete <name>
#   scan <name> | list | export <name> [dest.zip] | import [file.zip|file.json]
# with these Ryoku differences:
#  - The item's own settings: ~/.config/ryoku/subshells/ii-p3drovfx/settings.json,
#    presets in its presets/ folder, backups in its state folder.
#  - The item's store presets (one per ii theme, from Ryoku's shells index) are
#    listed beside the user's own (`kind` "store"/"user" on every list row) and
#    load with `ryoku-shell shells apply`; they ship with the item, so they are
#    not saved over, deleted or exported.
#  - Colours and wallpaper go through Ryoku instead of matugen and mpvpaper: a
#    preset's wallpaper is set with `ryogami wallpaper set` (Ryoku derives the
#    palette from it) and its palette type through switchwall.sh, which hands it
#    to Ryoku's palette settings. Ryoku themes the other apps from that palette.
#  - Every load leaves a backup of the settings and of Ryoku's wallpaper and
#    palette, so revert steps back through user and store presets alike.

ITEM=ii-p3drovfx
CONFIG_DIR="${XDG_CONFIG_HOME:-$HOME/.config}/ryoku/subshells/$ITEM"
PRESETS_DIR="$CONFIG_DIR/presets"
CONFIG_FILE="$CONFIG_DIR/settings.json"
SCRIPTS_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
STATE_DIR="${XDG_STATE_HOME:-$HOME/.local/state}/ryoku/subshells/$ITEM"
BACKUP_DIR="$STATE_DIR/preset-backups"
BACKUP_KEEP=10
# Ryoku's index of installed items and the look it applied last.
SHELLS_INDEX="${XDG_STATE_HOME:-$HOME/.local/state}/ryoku/store/shells.json"
# Ryogami mirrors the desktop's wallpaper here.
RYOKU_WALLPAPER_FILE="${XDG_STATE_HOME:-$HOME/.local/state}/ryoku-wallpaper"
# Which preset the running config came from. Nothing else records this, and
# an update is only worth applying on the spot when it is the one in use.
ACTIVE_FILE="$PRESETS_DIR/.active"
mkdir -p "$PRESETS_DIR"

notify_export() {
    local urgency="$1"
    local title="$2"
    local body="$3"
    if command -v notify-send >/dev/null 2>&1; then
        notify-send -a "II Presets" -u "$urgency" "$title" "$body" >/dev/null 2>&1 &
    fi
}

fail_export() {
    local message="$1"
    printf '[presets.sh] Export failed: %s\n' "$message" >&2
    notify_export critical "Preset export failed" "$message"
    exit 1
}

# ── The item's store presets ────────────────────────────────────────────────

# `rows`: one list row per store preset (the item's themes). `id <name>`: the
# preset id for a store preset name or id, nothing when there is none.
store_presets() {
    python3 - "$SHELLS_INDEX" "$ITEM" "$@" <<'PY' 2>/dev/null
import json, sys

index, item, what, *rest = sys.argv[1:]
try:
    data = json.load(open(index))
except Exception:
    sys.exit()
record = next((r for r in data.get("items", []) if r.get("id") == item), {})
for preset in (record.get("provides") or {}).get("preset") or []:
    system = (preset.get("data") or {}).get("system") or {}
    if not system.get("colorscheme") or not isinstance(preset.get("name"), str):
        continue
    if what == "id":
        if rest and rest[0] in (preset["name"], preset.get("id")):
            print(preset["id"])
            break
        continue
    print(json.dumps({"name": preset["name"], "wallpaper": "", "configVersion": 0,
                      "video": False, "screenWallpapers": 0, "modified": 0,
                      "kind": "store", "id": preset.get("id", "")}))
PY
}

is_store_preset() {
    [[ ! -f "$PRESETS_DIR/$1.json" && -n "$(store_presets id "$1")" ]]
}

refuse_store() {
    printf '[presets.sh] "%s" is one of this item'"'"'s themes; it comes with the item and cannot be %s.\n' "$1" "$2" >&2
    exit 1
}

# ── Ryoku's look: wallpaper and palette ─────────────────────────────────────

ryoku_wallpaper() {
    head -n1 -- "$RYOKU_WALLPAPER_FILE" 2>/dev/null
}

# What a revert has to put back besides the settings: Ryoku's wallpaper and the
# palette type and mode, as one JSON object.
ryoku_look() {
    local scheme mode
    scheme=$(ryogami settings get matugen.schemeType 2>/dev/null)
    mode=$(ryogami settings get theme.mode 2>/dev/null)
    jq -nc --arg wallpaper "$(ryoku_wallpaper)" --argjson scheme "${scheme:-null}" --argjson mode "${mode:-null}" \
        '{wallpaper: $wallpaper, schemeType: $scheme, mode: $mode}' 2>/dev/null || echo '{}'
}

restore_ryoku_look() {
    local sidecar="$1" wallpaper fields
    [[ -s "$sidecar" ]] || return 0
    if [[ "$(jq -r '.store // false' "$sidecar" 2>/dev/null)" == "true" ]]; then
        # A store preset is a look Ryoku applied; Ryoku keeps what it replaced.
        ryostore internal look-restore
        return
    fi
    wallpaper=$(jq -r '.wallpaper // ""' "$sidecar" 2>/dev/null)
    if [[ -n "$wallpaper" && -f "$wallpaper" && "$wallpaper" != "$(ryoku_wallpaper)" ]]; then
        ryogami wallpaper set "$wallpaper"
    fi
    fields=$(jq -c '{schemeType, mode} | with_entries(select(.value | type == "string"))' "$sidecar" 2>/dev/null)
    [[ -n "$fields" && "$fields" != "{}" ]] && ryoku-hub desktop matugen set "$fields"
}

# ── Backups ─────────────────────────────────────────────────────────────────

# Snapshot the settings before anything rewrites them. Applying a preset is the
# one action here the user cannot undo by hand, so every apply leaves a way
# back.
atomic_copy_file() {
    local source="$1" destination="$2" temporary
    # The config watcher must see the complete old or new file, never cp's
    # partially-written destination. mktemp also keeps raw backups private.
    temporary=$(mktemp "${destination}.tmp.XXXXXX") || return 1
    if ! cp -- "$source" "$temporary" || ! mv -f -- "$temporary" "$destination"; then
        rm -f -- "$temporary"
        return 1
    fi
}

LAST_BACKUP=""
# $1: "store" when the apply is a store preset (its revert is Ryoku's).
backup_config() {
    LAST_BACKUP=""
    mkdir -p -m 700 -- "$BACKUP_DIR" || return 1
    local stamp snapshot previous_active
    stamp=$(date +%Y%m%d-%H%M%S%N)
    snapshot="$BACKUP_DIR/$stamp-config.json"
    previous_active=/dev/null
    [[ -f "$ACTIVE_FILE" ]] && previous_active="$ACTIVE_FILE"
    atomic_copy_file "$previous_active" "$snapshot.active" || return 1
    if [[ "${1:-}" == store ]]; then
        echo '{"store": true}' > "$snapshot.ryoku" || return 1
    else
        ryoku_look > "$snapshot.ryoku" || return 1
    fi
    # Ryoku writes the settings file only once a setting changes; none yet is
    # remembered as none.
    if [[ ! -f "$CONFIG_FILE" ]]; then
        touch -- "$snapshot.absent" && echo '{}' > "$snapshot" || return 1
    elif ! atomic_copy_file "$CONFIG_FILE" "$snapshot"; then
        rm -f -- "$snapshot.active" "$snapshot.ryoku"
        return 1
    fi
    LAST_BACKUP="$snapshot"
}

drop_backup() {
    rm -f -- "$1" "$1.active" "$1.ryoku" "$1.absent"
}

prune_backups() {
    local old_backup
    while IFS= read -r old_backup; do
        [[ -n "$old_backup" ]] && drop_backup "$old_backup"
    done < <(newest_backups | tail -n +$((BACKUP_KEEP + 1)))
}

# Newest first. Sorted by name rather than mtime because the name is the
# timestamp, which survives copying, restoring and touching the files.
newest_backups() {
    ls -1 "$BACKUP_DIR"/*-config.json 2>/dev/null | sort -r
}

# ── Colours ─────────────────────────────────────────────────────────────────

# Hand the look the settings now describe to Ryoku.
#
# Upstream re-ran matugen here and themed the other apps itself; in Ryoku the
# wallpaper is Ryogami's and Ryoku derives the palette from it and themes the
# apps. The wallpaper is set at once (upstream's shell drew it from the config
# as soon as the merge landed); the palette settings wait until the shell's
# transition is over, because Ryoku repainting mid-transition is the stall
# upstream deferred its own full pass for. A newer apply/revert bumps the token
# so a stale pass is skipped.
# Touched by the shell (PresetTransition) once a preset's transition is over.
SETTLED_FLAG="${XDG_RUNTIME_DIR:-/tmp}/ii-preset-settled"

# $1: "transition" when the shell is animating this apply (load), so the
# palette pass waits for it to settle; revert has no transition.
apply_colors() {
    local wait_for_shell="$1" token token_file
    rm -f -- "$SETTLED_FLAG"
    token_file="${XDG_RUNTIME_DIR:-/tmp}/ii-presets-colors.token"
    token="$$-$(date +%s%N)"
    printf '%s\n' "$token" > "$token_file"
    mkdir -p "$STATE_DIR"
    (
        set_wallpapers
        if [[ "$wait_for_shell" == "transition" ]]; then
            for _ in $(seq 100); do
                [[ -e "$SETTLED_FLAG" ]] && break
                sleep 0.1
            done
        fi
        [[ "$(cat "$token_file" 2>/dev/null)" == "$token" ]] || exit 0
        # A palette type naming one of ii's themes loads that theme's store
        # preset; it is part of this apply, so the preset in use stays this one.
        II_PRESETS_NESTED=1 "$SCRIPTS_DIR/colors/switchwall.sh" --noswitch
    ) > "$STATE_DIR/presets_switchwall.log" 2>&1 &
}

# The shared wallpaper, then each screen's own, through Ryogami.
set_wallpapers() {
    local wallpaper monitor path
    wallpaper=$(asset_source "$(jq -r '.background.wallpaperPath // ""' "$CONFIG_FILE" 2>/dev/null)")
    if [[ -n "$wallpaper" && -f "$wallpaper" && "$wallpaper" != "$(ryoku_wallpaper)" ]]; then
        "$SCRIPTS_DIR/colors/switchwall.sh" --image "$wallpaper"
    fi
    while IFS=$'\t' read -r monitor path; do
        path=$(asset_source "$path")
        [[ -n "$monitor" && -f "$path" ]] && ryogami wallpaper set --screen "$monitor" "$path"
    done < <(jq -r '.background.monitorWallpapers[]? | select(.monitor and .path) | [.monitor, .path] | @tsv' \
        "$CONFIG_FILE" 2>/dev/null)
}

# Turn a path out of the settings into something cp can take.
asset_source() {
    local path="${1#file://}"
    path="${path%%\?*}"
    printf '%s' "${path/#\$HOME/$HOME}"
}

# Bundle one asset next to the preset, dropping any stale copy that sits
# under an old extension (apply prefers the bundled copy, so a leftover would
# win). The preset json itself is kept.
#
# Applying a preset points the settings straight at the bundled file, so a
# later save reads its source back out of the presets folder: clearing first
# deleted the very file about to be copied and left the preset with no
# wallpaper at all. When the source already is this preset's bundled asset,
# keep it and clear only the other extensions.
bundle_asset() {
    local prefix="$1" source file
    source=$(asset_source "$2")
    for file in "$PRESETS_DIR/$prefix".*; do
        if [[ -f "$file" && "${file##*.}" != "json" && "$file" != "$source" ]]; then
            rm -f -- "$file"
        fi
    done
    [[ -f "$source" && "$source" != "$PRESETS_DIR/$prefix."* ]] || return 0
    cp -- "$source" "$PRESETS_DIR/$prefix.${source##*.}"
}

# Re-export the wallpaper, profile picture and sidebar banner the config
# currently points at.
bundle_preset_assets() {
    local preset_name="$1"
    bundle_asset "$preset_name" \
        "$(jq -r '.background.wallpaperPath // ""' "$PRESETS_DIR/$preset_name.json" 2>/dev/null)"
    bundle_asset "${preset_name}_profile" \
        "$(jq -r '.userProfile.imagePath // .sidebar.dashboardHeader.profileImagePath // ""' "$CONFIG_FILE" 2>/dev/null)"
    bundle_asset "${preset_name}_banner" \
        "$(jq -r '.sidebar.bannerImage // ""' "$CONFIG_FILE" 2>/dev/null)"
    # Edit Mode's per-screen wallpapers, as `{name}_screen<N>.<ext>`.
    python3 "$SCRIPTS_DIR/presets_helper.py" bundle-screens \
        "$PRESETS_DIR/$preset_name.json" "$PRESETS_DIR" "$preset_name"
    # Desktop photo widget images, as `{name}_photo<N>.<ext>`.
    python3 "$SCRIPTS_DIR/presets_helper.py" bundle-photos \
        "$PRESETS_DIR/$preset_name.json" "$PRESETS_DIR" "$preset_name"
    dedupe_assets
}

# Presets mostly share their banner, profile picture and photos; keep one copy
# of each on disk. Nothing depends on it, so a failure is not the save's.
dedupe_assets() {
    python3 "$SCRIPTS_DIR/presets_helper.py" dedupe "$PRESETS_DIR" || true
}

# Save the running settings as a preset. The desktop's wallpaper is Ryoku's,
# so the preset records the one on screen.
snapshot_preset() {
    local target="$1" source="$CONFIG_FILE" empty="" wallpaper
    if [[ ! -f "$source" ]]; then
        empty=$(mktemp) || return 1
        echo '{}' > "$empty"
        source="$empty"
    fi
    # Sanitize on the way in, not just on export: a preset that never holds
    # a token or a MAC address cannot leak one later. `snapshot` also caps
    # the schema version at this build's, which the settings can overshoot.
    python3 "$SCRIPTS_DIR/presets_helper.py" snapshot "$source" "$target"
    local status=$?
    [[ -n "$empty" ]] && rm -f -- "$empty"
    ((status == 0)) || return 1
    wallpaper=$(ryoku_wallpaper)
    if [[ -n "$wallpaper" && -f "$wallpaper" ]]; then
        jq --arg path "$wallpaper" '.background = ((.background // {}) + {wallpaperPath: $path})' "$target" \
            > "$target.tmp" && mv -f -- "$target.tmp" "$target"
    fi
}

action=$1
name=$2

case $action in
    save)
        if [[ -z "$name" ]]; then exit 1; fi
        if is_store_preset "$name"; then refuse_store "$name" "saved over"; fi
        snapshot_preset "$PRESETS_DIR/$name.json" || exit 1

        # Re-export replaces the bundled assets outright, including the
        # user's sidebar banner.
        bundle_preset_assets "$name"
        ;;
    update)
        if [[ -z "$name" ]]; then exit 1; fi
        if [[ ! -f "$PRESETS_DIR/$name.json" ]]; then
            is_store_preset "$name" && refuse_store "$name" "updated"
            exit 1
        fi
        snapshot_preset "$PRESETS_DIR/$name.json" || exit 1
        bundle_preset_assets "$name"
        ;;
    load)
        # Said out loud, not just returned: the shell shows whatever comes back
        # on stderr, and "it did not answer" is a poor thing to tell someone
        # whose preset file simply is not there any more.
        if [[ -z "$name" ]]; then
            printf '[presets.sh] No preset name was given.\n' >&2
            exit 1
        fi
        if [[ ! -f "$PRESETS_DIR/$name.json" ]]; then
            store_id=$(store_presets id "$name")
            if [[ -z "$store_id" ]]; then
                printf '[presets.sh] There is no preset called "%s".\n' "$name" >&2
                exit 1
            fi
            # Already the look Ryoku applied (switchwall.sh re-applies the
            # theme a preset's palette names): nothing to step back from.
            if [[ "$(jq -r '.lookApplied | "\(.item)/\(.preset)"' "$SHELLS_INDEX" 2>/dev/null)" == "$ITEM/$store_id" ]]; then
                [[ -n "${II_PRESETS_NESTED:-}" ]] || printf '%s\n' "$name" > "$ACTIVE_FILE"
                exit 0
            fi
            if ! backup_config store; then
                notify_export critical "Preset not applied" "Could not back up the current settings."
                printf '[presets.sh] Could not back up the current settings.\n' >&2
                exit 1
            fi
            # Ryoku applies the theme across the desktop and keeps the user's
            # own look for its revert.
            if ! ryoku-shell shells apply "$ITEM" "$store_id"; then
                drop_backup "$LAST_BACKUP"
                notify_export critical "Preset not applied" "Ryoku could not apply: $name"
                exit 1
            fi
            [[ -n "${II_PRESETS_NESTED:-}" ]] || printf '%s\n' "$name" > "$ACTIVE_FILE"
            prune_backups
            exit 0
        fi
        # Migrate up, block newer. An older preset is carried forward by the
        # shell's own migrations; a newer one names settings this build has
        # never heard of, and merging it in would mangle them silently.
        compat=$(python3 "$SCRIPTS_DIR/presets_helper.py" compat "$PRESETS_DIR/$name.json" 2>/dev/null)
        if [[ -n "$compat" ]] && [[ "$(jq -r '.ok' <<<"$compat" 2>/dev/null)" == "false" ]]; then
            notify_export critical "Preset not applied" \
                "$(jq -r '.reason // "This preset is not compatible with this version of the shell."' <<<"$compat")"
            printf '[presets.sh] %s\n' "$(jq -r '.reason // "incompatible preset"' <<<"$compat")" >&2
            exit 1
        fi
        if ! backup_config; then
            notify_export critical "Preset not applied" "Could not back up the current settings."
            printf '[presets.sh] Could not back up the current settings.\n' >&2
            exit 1
        fi
        mkdir -p "$CONFIG_DIR"
        # Layer the preset over the current settings instead of replacing them,
        # so API keys, search aliases and dock pins the preset does not carry
        # are left alone rather than erased.
        if ! python3 "$SCRIPTS_DIR/presets_helper.py" merge "$PRESETS_DIR/$name.json" "$CONFIG_FILE" "$CONFIG_FILE" "$PRESETS_DIR" "$name"; then
            # This snapshot was never applied, so it must not become an undo
            # step or evict a useful older backup.
            [[ -n "$LAST_BACKUP" ]] && drop_backup "$LAST_BACKUP"
            notify_export critical "Preset not applied" "Could not merge preset: $name"
            exit 1
        fi
        printf '%s\n' "$name" > "$ACTIVE_FILE"
        prune_backups
        apply_colors transition
        ;;
    revert)
        # Pops the newest snapshot, so pressing revert twice steps back twice.
        latest=$(newest_backups | head -n1)
        if [[ -z "$latest" || ! -f "$latest" ]]; then
            notify_export normal "Nothing to revert" "No preset has been applied yet."
            exit 1
        fi
        if ! python3 -c 'import json, sys; data = json.load(open(sys.argv[1])); sys.exit(0 if isinstance(data, dict) else 1)' "$latest"; then
            printf '[presets.sh] The backup is not a valid config; nothing was restored.\n' >&2
            exit 1
        fi
        # Ryoku's part first: its own restore may rewrite the item's settings,
        # which the snapshot then sets exactly as they were.
        restore_ryoku_look "$latest.ryoku"
        if [[ -e "$latest.absent" ]]; then
            rm -f -- "$CONFIG_FILE"
        elif ! atomic_copy_file "$latest" "$CONFIG_FILE"; then
            notify_export critical "Revert failed" "Could not restore: $latest"
            exit 1
        fi
        # Restoring Blue after Green must also restore Blue's in-use marker,
        # so its detail page still offers the next undo step after reopening.
        if [[ -s "$latest.active" ]]; then
            atomic_copy_file "$latest.active" "$ACTIVE_FILE" || exit 1
        else
            # Legacy snapshots have no marker sidecar and remain restorable.
            rm -f -- "$ACTIVE_FILE" || exit 1
        fi
        drop_backup "$latest"
        notify_export normal "Settings restored" "Reverted to the settings from before the last preset."
        ;;
    delete)
        if [[ -z "$name" ]]; then exit 1; fi
        if is_store_preset "$name"; then refuse_store "$name" "deleted"; fi
        rm -f "$PRESETS_DIR/$name.json"
        if [[ -f "$ACTIVE_FILE" && "$(cat "$ACTIVE_FILE" 2>/dev/null)" == "$name" ]]; then
            rm -f -- "$ACTIVE_FILE"
        fi
        # Delete any associated asset files
        for file in "$PRESETS_DIR/$name".* "$PRESETS_DIR/${name}_profile".* "$PRESETS_DIR/${name}_banner".* \
            "$PRESETS_DIR/${name}_screen"[0-9]*.* "$PRESETS_DIR/${name}_photo"[0-9]*.*; do
            if [[ -f "$file" && "${file##*.}" != "json" ]]; then
                rm -f "$file"
            fi
        done
        python3 "$SCRIPTS_DIR/presets_helper.py" delete-photos "$PRESETS_DIR" "$name" "$CONFIG_FILE"
        ;;
    scan)
        # One JSON line describing what applying this preset would let run.
        # Always prints something the caller can show, even on failure.
        if [[ -z "$name" ]]; then
            echo '{"ok": false, "error": "No preset name was provided."}'
            exit 1
        fi
        if [[ ! -f "$PRESETS_DIR/$name.json" ]]; then
            if [[ -n "$(store_presets id "$name")" ]]; then
                # A theme of this item carries colours only: nothing to run.
                echo '{"ok": true, "total": 0, "groups": [], "compatibility": {"ok": true, "status": "current"}}'
                exit 0
            fi
            echo '{"ok": false, "error": "That preset no longer exists."}'
            exit 1
        fi
        python3 "$SCRIPTS_DIR/presets_helper.py" scan "$PRESETS_DIR/$name.json" "$CONFIG_FILE"
        ;;
    list)
        # The user's presets, then the item's themes they do not shadow.
        user_rows=$(python3 "$SCRIPTS_DIR/presets_helper.py" list "$PRESETS_DIR" | jq -c '. + {kind: "user", id: ""}')
        [[ -n "$user_rows" ]] && printf '%s\n' "$user_rows"
        store_presets rows | while IFS= read -r row; do
            row_name=$(jq -r '.name' <<<"$row")
            [[ -f "$PRESETS_DIR/$row_name.json" ]] || printf '%s\n' "$row"
        done
        ;;
    export)
        if [[ -z "$name" ]]; then
            fail_export "No preset name was provided."
        fi
        if [[ ! -f "$PRESETS_DIR/$name.json" ]]; then
            is_store_preset "$name" && fail_export "\"$name\" is one of this item's themes; everyone with the item has it."
            fail_export "Preset not found: $name"
        fi

        # Python's zipfile stands in where the zip utility is not installed.
        zip_dir() {
            if command -v zip >/dev/null 2>&1; then
                (cd "$1" && zip -r "$2" .)
            else
                (cd "$1" && python3 -m zipfile -c "$2" ./*)
            fi
        }

        dest_override="$3"
        if [[ -n "$dest_override" ]]; then
            DEST_ZIP="$dest_override"
        elif command -v zenity >/dev/null; then
            DEST_ZIP=$(zenity --file-selection --save --confirm-overwrite --filename="$HOME/${name}.zip" --file-filter="ZIP | *.zip" 2>/dev/null)
        else
            DEST_ZIP=$(kdialog --getsavefilename "$HOME/${name}.zip" "*.zip" 2>/dev/null)
        fi

        if [[ -n "$DEST_ZIP" ]]; then
            # If the user selected .zip but extension wasn't appended automatically:
            if [[ "$DEST_ZIP" != *.zip ]]; then
                DEST_ZIP="${DEST_ZIP}.zip"
            fi

            DEST_DIR=$(dirname -- "$DEST_ZIP")
            if [[ ! -d "$DEST_DIR" ]]; then
                fail_export "Destination directory does not exist: $DEST_DIR"
            fi
            if [[ ! -w "$DEST_DIR" ]]; then
                fail_export "Destination directory is not writable: $DEST_DIR"
            fi

            if ! TMP_DIR=$(mktemp -d "${TMPDIR:-/tmp}/preset_export_XXXXXX"); then
                fail_export "Could not create a temporary export directory."
            fi

            # Copy and sanitize JSON config
            if ! cp "$PRESETS_DIR/$name.json" "$TMP_DIR/config.json"; then
                rm -rf "$TMP_DIR"
                fail_export "Could not copy the preset configuration."
            fi
            if ! python3 "$SCRIPTS_DIR/presets_helper.py" sanitize "$TMP_DIR/config.json" "$TMP_DIR/config.json"; then
                rm -rf "$TMP_DIR"
                fail_export "Could not sanitize the preset configuration."
            fi

            # 1. Find and copy wallpaper if it exists
            for file in "$PRESETS_DIR/$name".*; do
                if [[ -f "$file" ]]; then
                    base=$(basename "$file")
                    ext="${file##*.}"
                    if [[ "$ext" != "json" && "$ext" != "zip" && "$base" != "${name}_profile."* && "$base" != "${name}_banner."* ]]; then
                        cp "$file" "$TMP_DIR/wallpaper.$ext"
                        break
                    fi
                fi
            done
            # Fallback if wallpaper is not in PRESETS_DIR but local path exists
            if ! ls "$TMP_DIR"/wallpaper.* >/dev/null 2>&1; then
                wall_path=$(asset_source "$(jq -r '.background.wallpaperPath // ""' "$PRESETS_DIR/$name.json" 2>/dev/null)")
                if [[ -f "$wall_path" ]]; then
                    ext="${wall_path##*.}"
                    cp "$wall_path" "$TMP_DIR/wallpaper.$ext"
                fi
            fi

            # 1b. Per-screen wallpapers keep their asset id as the file name.
            for file in "$PRESETS_DIR/${name}_screen"[0-9]*.*; do
                [[ -f "$file" ]] || continue
                base=$(basename "$file")
                cp "$file" "$TMP_DIR/${base#"${name}_"}"
            done

            # 1c. Desktop photo widget images keep their asset id as the file name.
            for file in "$PRESETS_DIR/${name}_photo"[0-9]*.*; do
                [[ -f "$file" ]] || continue
                base=$(basename "$file")
                cp "$file" "$TMP_DIR/${base#"${name}_"}"
            done
            python3 "$SCRIPTS_DIR/presets_helper.py" export-photos \
                "$TMP_DIR/config.json" "$TMP_DIR" "$PRESETS_DIR" "$name"

            # 2. The profile picture is deliberately not exported. It is the
            #    user's own avatar, it says nothing about the theme, and an
            #    exported preset is meant to be handed to other people.

            # 3. Find and copy sidebar dashboard banner image if it exists
            for file in "$PRESETS_DIR/${name}_banner".*; do
                if [[ -f "$file" ]]; then
                    ext="${file##*.}"
                    if [[ "$ext" != "json" && "$ext" != "zip" ]]; then
                        cp "$file" "$TMP_DIR/banner.$ext"
                        break
                    fi
                fi
            done
            # Fallback if banner is not in PRESETS_DIR but local path exists
            if ! ls "$TMP_DIR"/banner.* >/dev/null 2>&1; then
                banner_path=$(asset_source "$(jq -r '.sidebar.bannerImage // ""' "$PRESETS_DIR/$name.json" 2>/dev/null)")
                if [[ -f "$banner_path" ]]; then
                    ext="${banner_path##*.}"
                    cp "$banner_path" "$TMP_DIR/banner.$ext"
                fi
            fi

            # Zip everything
            if ! zip_dir "$TMP_DIR" "$DEST_ZIP"; then
                rm -rf "$TMP_DIR"
                fail_export "Could not write the archive to: $DEST_ZIP"
            fi

            if [[ ! -s "$DEST_ZIP" ]]; then
                rm -rf "$TMP_DIR"
                fail_export "The archive was not created: $DEST_ZIP"
            fi

            # Cleanup
            rm -rf "$TMP_DIR"
            printf '[presets.sh] Exported preset to: %s\n' "$DEST_ZIP"
            notify_export normal "Preset exported" "Saved to: $DEST_ZIP"
        else
            printf '[presets.sh] Export cancelled.\n' >&2
            notify_export low "Preset export cancelled" "No destination was selected."
        fi
        ;;
    import)
        file_override="$2"
        if [[ -n "$file_override" && -f "$file_override" ]]; then
            FILE="$file_override"
        else
            # The desktop's file chooser through the portal, else upstream's dialogs.
            FILE=$(python3 "$SCRIPTS_DIR/file_picker.py" --title "Import preset" \
                --filters '[["Presets", ["*.zip", "*.json"]]]' 2>/dev/null | tail -n1)
            FILE="${FILE#file://}"
            if [[ -z "$FILE" ]]; then
                if command -v zenity >/dev/null; then
                    FILE=$(zenity --file-selection --file-filter="Presets (*.zip *.json) | *.zip *.json" 2>/dev/null)
                elif command -v kdialog >/dev/null; then
                    FILE=$(kdialog --getopenfilename "$HOME" "*.zip *.json" 2>/dev/null)
                fi
            fi
        fi

        if [[ -n "$FILE" && -f "$FILE" ]]; then
            preset_name=$(basename "$FILE" | sed 's/\.[^.]*$//')
            ext="${FILE##*.}"
            ext=$(echo "$ext" | tr '[:upper:]' '[:lower:]')

            if [[ "$ext" == "json" ]]; then
                # Clean/sanitize paths even on raw JSON import to be safe
                mkdir -p "$PRESETS_DIR"
                python3 "$SCRIPTS_DIR/presets_helper.py" sanitize "$FILE" "$PRESETS_DIR/$preset_name.json"
                echo 'success'
            elif [[ "$ext" == "zip" ]]; then
                TMP_DIR=$(mktemp -d "${TMPDIR:-/tmp}/preset_import_XXXXXX")
                if command -v unzip >/dev/null 2>&1; then
                    unzip -o "$FILE" -d "$TMP_DIR" >/dev/null
                else
                    python3 -m zipfile -e "$FILE" "$TMP_DIR"
                fi

                # Check for config file
                config_json=""
                if [[ -f "$TMP_DIR/config.json" ]]; then
                    config_json="$TMP_DIR/config.json"
                else
                    # Fallback to any json in zip
                    for f in "$TMP_DIR"/*.json; do
                        if [[ -f "$f" ]]; then
                            config_json="$f"
                            break
                        fi
                    done
                fi

                if [[ -n "$config_json" ]]; then
                    mkdir -p "$PRESETS_DIR"
                    # Sanitize paths when importing config
                    python3 "$SCRIPTS_DIR/presets_helper.py" sanitize "$config_json" "$PRESETS_DIR/$preset_name.json"

                    # Find and unpack assets (wallpaper, profile, banner)
                    # A bundled asset may be hard-linked to other presets' copies:
                    # replace it, never write into it.
                    for f in "$TMP_DIR"/*; do
                        if [[ -f "$f" ]]; then
                            fname=$(basename "$f")
                            f_ext="${fname##*.}"
                            f_ext=$(echo "$f_ext" | tr '[:upper:]' '[:lower:]')
                            if [[ "$f_ext" != "json" && "$f_ext" != "zip" ]]; then
                                fname_lower=$(echo "$fname" | tr '[:upper:]' '[:lower:]')
                                if [[ "$fname_lower" =~ ^screen[0-9]+\.[^.]+$ ]]; then
                                    cp --remove-destination "$f" "$PRESETS_DIR/${preset_name}_$fname_lower"
                                elif [[ "$fname_lower" =~ ^photo[0-9]+\.[^.]+$ ]]; then
                                    cp --remove-destination "$f" "$PRESETS_DIR/${preset_name}_$fname_lower"
                                elif [[ "$fname_lower" == profile.* || "$fname_lower" == *profile*.* ]]; then
                                    cp --remove-destination "$f" "$PRESETS_DIR/${preset_name}_profile.$f_ext"
                                elif [[ "$fname_lower" == banner.* || "$fname_lower" == *banner*.* ]]; then
                                    cp --remove-destination "$f" "$PRESETS_DIR/${preset_name}_banner.$f_ext"
                                elif [[ "$fname_lower" == wallpaper.* || "$fname_lower" == *wallpaper*.* || "$fname_lower" == "$preset_name".* ]]; then
                                    cp --remove-destination "$f" "$PRESETS_DIR/$preset_name.$f_ext"
                                else
                                    # Fallback to main preset wallpaper if no specific match
                                    if [[ ! -f "$PRESETS_DIR/$preset_name.$f_ext" ]]; then
                                        cp --remove-destination "$f" "$PRESETS_DIR/$preset_name.$f_ext"
                                    fi
                                fi
                            fi
                        fi
                    done
                    dedupe_assets
                    echo 'success'
                fi
                rm -rf "$TMP_DIR"
            fi
        fi
        ;;
esac
