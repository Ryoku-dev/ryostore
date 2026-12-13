import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Io
import shell.services as Ryoku
import Ryoku.Ui.Singletons as Ui
import "../components"
import "../components/Report.js" as Report

// CHROMA's Config page (aethctl/chroma-shell ac23177b): system state, managed
// configuration, recovery snapshots, runtime operations and command output,
// laid out as upstream. Upstream drove it through its backend
// (`chroma-settingsctl`, not shipped); each action is mapped here:
// - status: the Ryoku channel and release (Updates) and the item's version
//   (Shells) stand where the checkout's git branch, commit and worktree
//   stood; the runtime row says whether Ryoku wears CHROMA; the settings JSON
//   is parsed here; "Backend" is Ryoku's shell bus; the runtime log is the
//   tail of this shell's Quickshell log (`qs log`), saved to the item's
//   state folder and counted for CHROMA lines, once per refresh;
// - snapshots: upstream's archive format (manifest.json + payload/, the same
//   member checks) holding the item's own settings.json, kept in
//   ~/.config/ryoku/subshells/chroma/snapshots; restore replaces only that
//   file (after a pre-restore snapshot) and every CHROMA part follows it live;
//   export copies to ~/Downloads, import copies an archive in, as upstream;
// - validate: the settings JSON, the snapshots and Ryoku's doctor in its
//   read-only mode (`ryoku doctor --check`), Ryoku's health check;
// - managed files: the item's settings and runtime log open with xdg-open;
//   upstream's Hyprland style and display fragments are Ryoku's window style
//   and display layout now, so they open those Ryoku Settings pages; the
//   wallpaper opens Ryoku's picker; "Settings backend" is the item's folder;
// - Restart CHROMA reloads the Ryoku shell (`ryoku-shell reload`), Reload
//   Hyprland reloads the compositor through Ryoku's seam (Wm.reloadConfig),
//   Open backups opens the item's config folder;
// - Copy report: upstream's report on Ryoku's seams (Report.js).
// Every command runs once, when the page opens or the user asks.
Flickable {
    id: page

    required property var shell
    required property var settings

    readonly property string configDir:
        settings.configHome + "/ryoku/subshells/chroma"
    readonly property string snapshotsDir: configDir + "/snapshots"
    readonly property string stateDir:
        (Quickshell.env("XDG_STATE_HOME").length > 0
            ? Quickshell.env("XDG_STATE_HOME")
            : Quickshell.env("HOME") + "/.local/state")
        + "/ryoku/subshells/chroma"
    readonly property string logPath: stateDir + "/runtime.log"
    readonly property var item: Ryoku.Shells.item("chroma")
    readonly property string itemDir: item && item.dir
        ? String(item.dir)
        : decodeURIComponent(String(Qt.resolvedUrl("../../../..")).replace(/^file:\/\//, "")).replace(/\/$/, "")

    // Upstream's managed files, mapped to what holds them on Ryoku.
    readonly property var managedFiles: [
        { id: "settings", label: "CHROMA settings", path: settings.settingsPath, kind: "file" },
        { id: "style", label: "Window style", path: settings.desktopPath, kind: "file", hub: "window-style" },
        { id: "displays", label: "Display layout", path: "", kind: "outputs", hub: "displays" },
        { id: "wallpaper", label: "Wallpaper configuration", path: settings.configHome + "/ryoku/ryogami.json", kind: "file", surface: "wallpaper-picker" },
        { id: "backend", label: "Settings backend", path: itemDir, kind: "directory" },
        { id: "log", label: "Runtime log", path: logPath, kind: "file" }
    ]

    property var status: ({
        runtime: { errors: 0, warnings: 0 },
        configuration: { settingsValid: false },
        files: []
    })
    property var snapshots: []
    property string selectedSnapshot: ""
    property string importPath: ""
    property string output: "READY // CONFIGURATION CENTRE ONLINE"
    property bool busy: false
    property bool refreshAfterAction: false
    property string armedAction: ""
    property string armedTarget: ""
    property bool openLogAfterStatus: false

    readonly property string runtimeState:
        Ryoku.Shells.active === "chroma"
            ? "BAR ACTIVE"
            : Ryoku.Shells.subshell === "chroma"
                ? "SUBSHELL ACTIVE"
                : "SETTINGS ONLY"

    readonly property string compositorName: {
        var name = String(Ui.Wm.provider || "hyprland")
        return name.charAt(0).toUpperCase() + name.slice(1)
    }

    readonly property var selectedSnapshotData: {
        for (var index = 0; index < snapshots.length; index++) {
            if (snapshots[index].id === selectedSnapshot) {
                return snapshots[index]
            }
        }
        return null
    }

    contentWidth: width
    contentHeight: content.implicitHeight + 28
    clip: true

    // The item's own config space, as upstream's chroma-settingsctl kept it.
    // Arguments: config folder, state folder, shell PID, Ryoku channel,
    // Ryoku release, then the action and its operands.
    readonly property string backendScript: String.raw`set -u
cfg=$1 state=$2 pid=$3 channel=$4 release=$5
shift 5
snaps="$cfg/snapshots"
settings="$cfg/settings.json"
log="$state/runtime.log"
mkdir -p "$snaps" "$state"

slug() {
    s=$(printf '%s' "$1" | tr '[:upper:]' '[:lower:]' | sed -E 's/[^a-z0-9._-]+/-/g; s/^-+//; s/-+$//; s/-+/-/g')
    [ -n "$s" ] || s=snapshot
    printf '%s\n' "$s"
}

clean() { printf '%s' "$1" | tr -d '"\\\n'; }

archive_for() {
    case "$1" in
        ''|*/*|.*) return 1 ;;
        *.tar.gz) printf '%s/%s\n' "$snaps" "$1" ;;
        *) return 1 ;;
    esac
}

valid() {
    a=$1
    [ -f "$a" ] || return 1
    vsize=$(stat -c %s "$a" 2>/dev/null || echo 0)
    [ "$vsize" -gt 0 ] && [ "$vsize" -le 536870912 ] || return 1
    members=$(tar -tzf "$a" 2>/dev/null) || return 1
    printf '%s\n' "$members" | awk '/^\// { bad = 1 } /(^|\/)\.\.($|\/)/ { bad = 1 } $0 != "manifest.json" && $0 !~ /^payload(\/|$)/ { bad = 1 } END { exit bad }' || return 1
    tar -tvzf "$a" 2>/dev/null | awk 'substr($1, 1, 1) == "l" || substr($1, 1, 1) == "h" { bad = 1 } END { exit bad }' || return 1
    tar -xOzf "$a" manifest.json 2>/dev/null | grep -q '"type": *"chroma-snapshot"'
}

create() {
    label=$(slug "$1")
    id="chroma-$label-$(date +%Y%m%d-%H%M%S).tar.gz"
    staging=$(mktemp -d "$snaps/.staging.XXXXXX") || return 1
    mkdir -p "$staging/payload"
    if [ -f "$settings" ]; then cp -a "$settings" "$staging/payload/settings.json"; fi
    printf '{"type": "chroma-snapshot", "schema": 1, "id": "%s", "label": "%s", "createdAt": "%s", "hostname": "%s", "git": {"branch": "%s", "commit": "%s"}}\n' \
        "$id" "$label" "$(date --iso-8601=seconds)" "$(clean "$(cat /proc/sys/kernel/hostname 2>/dev/null)")" \
        "$(clean "$channel")" "$(clean "$release")" > "$staging/manifest.json"
    if tar -czf "$snaps/.$id.part" -C "$staging" manifest.json payload && mv "$snaps/.$id.part" "$snaps/$id"; then
        rm -rf "$staging"
        printf '%s\n' "$snaps/$id"
        return 0
    fi
    rm -rf "$staging" "$snaps/.$id.part"
    return 1
}

list() {
    find "$snaps" -maxdepth 1 -type f -name 'chroma-*.tar.gz' -printf '%f\n' 2>/dev/null | sort -r | while IFS= read -r id; do
        a="$snaps/$id"
        size=$(stat -c %s "$a" 2>/dev/null || echo 0)
        modified=$(date -d "@$(stat -c %Y "$a" 2>/dev/null || echo 0)" --iso-8601=seconds 2>/dev/null)
        if valid "$a"; then
            printf '%s\t%s\t%s\t1\t%s\n' "$id" "$size" "$modified" "$(tar -xOzf "$a" manifest.json 2>/dev/null | tr -d '\n\t')"
        else
            printf '%s\t%s\t%s\t0\t\n' "$id" "$size" "$modified"
        fi
    done
}

status() {
    if [ "$pid" -gt 0 ] 2>/dev/null && timeout 10 qs log --pid "$pid" -t 500 > "$log.part" 2>&1; then
        mv "$log.part" "$log"
    else
        rm -f "$log.part"
    fi
    errors=$(grep -i chroma "$log" 2>/dev/null | grep -Ec '^ *(ERROR|CRIT)|SyntaxError|Type .* unavailable')
    warnings=$(grep -i chroma "$log" 2>/dev/null | grep -Ec '^ *WARN')
    printf 'log\t%s\t%s\n' "$errors" "$warnings"
    for path in "$@"; do
        if [ -n "$path" ] && [ -e "$path" ]; then
            printf 'file\t%s\t1\t%s\n' "$path" "$(du -sb "$path" 2>/dev/null | cut -f1)"
        else
            printf 'file\t%s\t0\t0\n' "$path"
        fi
    done
}

validate() {
    failures=0
    printf '=== CHROMA CONFIGURATION VALIDATION ===\n'
    if [ "$1" = 1 ]; then printf 'PASS  settings JSON\n'; else printf 'FAIL  settings JSON\n'; failures=$((failures + 1)); fi
    if [ "$2" = 1 ]; then printf 'PASS  Ryoku shell bus\n'; else printf 'FAIL  Ryoku shell bus\n'; failures=$((failures + 1)); fi
    broken=0
    for a in "$snaps"/chroma-*.tar.gz; do
        [ -e "$a" ] || continue
        valid "$a" || broken=$((broken + 1))
    done
    if [ "$broken" -eq 0 ]; then printf 'PASS  snapshot archives\n'; else printf 'WARN  %s invalid snapshot archive(s)\n' "$broken"; fi
    if command -v ryoku >/dev/null 2>&1; then
        report=$(ryoku doctor --check --json 2>/dev/null)
        fails=$(printf '%s\n' "$report" | grep -c '"status": "fail"')
        printf 'RYOKU DOCTOR: %s fail, %s todo, %s warn\n' "$fails" \
            "$(printf '%s\n' "$report" | grep -c '"status": "todo"')" \
            "$(printf '%s\n' "$report" | grep -c '"status": "warn"')"
        printf '%s\n' "$report" | awk '/"name":/ { n = $0; sub(/^[^:]*: *"/, "", n); sub(/",? *$/, "", n) } /"status":/ && !/"ok"/ { s = $0; sub(/^[^:]*: *"/, "", s); sub(/",? *$/, "", s); printf "%-5s %s\n", toupper(s), n }'
        failures=$((failures + fails))
    else
        printf 'WARN  ryoku doctor is unavailable\n'
    fi
    printf '\nRESULT: %s FAILURE(S)\n' "$failures"
    [ "$failures" -eq 0 ]
}

restore() {
    a=$(archive_for "$1") && valid "$a" || { printf 'VALID SNAPSHOT NOT FOUND\n'; return 1; }
    tar -tzf "$a" 2>/dev/null | grep -qx 'payload/settings.json' || { printf 'SNAPSHOT HOLDS NO SETTINGS\n'; return 1; }
    pre=$(create pre-restore) || { printf 'PRE-RESTORE SNAPSHOT COULD NOT BE CREATED\n'; return 1; }
    if ! { tar -xOzf "$a" payload/settings.json > "$settings.restore" && mv "$settings.restore" "$settings"; }; then
        rm -f "$settings.restore"
        printf 'SNAPSHOT COULD NOT BE EXTRACTED\n'
        return 1
    fi
    printf 'SNAPSHOT RESTORED: %s\nPRE-RESTORE SNAPSHOT: %s\nEVERY CHROMA PART FOLLOWS THE RESTORED SETTINGS LIVE\n' "$1" "$pre"
}

delete() {
    a=$(archive_for "$1") && [ -f "$a" ] || { printf 'SNAPSHOT NOT FOUND\n'; return 1; }
    rm -f -- "$a"
    printf 'SNAPSHOT DELETED: %s\n' "$1"
}

export_archive() {
    a=$(archive_for "$1") && valid "$a" || { printf 'VALID SNAPSHOT NOT FOUND\n'; return 1; }
    mkdir -p "$HOME/Downloads"
    cp -a "$a" "$HOME/Downloads/$1"
    printf 'SNAPSHOT EXPORTED: %s\n' "$HOME/Downloads/$1"
}

import_archive() {
    src=$1
    case "$src" in file://*) src=$(printf '%s' "$src" | sed 's|^file://||') ;; esac
    case "$src" in "~/"*) src="$HOME/$(printf '%s' "$src" | cut -c3-)" ;; esac
    valid "$src" || { printf 'IMPORT ARCHIVE FAILED VALIDATION\n'; return 1; }
    stem=$(slug "$(basename -- "$src" | sed 's/\.tar\.gz$//')")
    case "$stem" in chroma-*) ;; *) stem="chroma-$stem" ;; esac
    target="$snaps/$stem.tar.gz"
    [ -e "$target" ] && target="$snaps/$stem-$(date +%Y%m%d-%H%M%S).tar.gz"
    cp -a "$src" "$target" && printf 'SNAPSHOT IMPORTED: %s\n' "$(basename -- "$target")"
}

action=$1
shift
case "$action" in
    status) status "$@" ;;
    snapshots) list ;;
    snapshot-create) archive=$(create "$1") && printf 'SNAPSHOT CREATED: %s\n' "$archive" ;;
    snapshot-restore) restore "$1" ;;
    snapshot-delete) delete "$1" ;;
    snapshot-export) export_archive "$1" ;;
    snapshot-import) import_archive "$1" ;;
    config-validate) validate "$@" ;;
    *) printf 'UNKNOWN ACTION: %s\n' "$action"; exit 2 ;;
esac
`

    function backendCommand(argumentsList) {
        var command = [
            "bash", "-c", page.backendScript, "chroma-settingsctl",
            page.configDir, page.stateDir, String(Quickshell.processId),
            Ryoku.Updates.channel || "", Ryoku.Updates.installed || ""
        ]

        for (var index = 0; index < argumentsList.length; index++) {
            command.push(String(argumentsList[index]))
        }

        return command
    }

    function formatBytes(bytes) {
        var value = Number(bytes || 0)
        if (value >= 1073741824) {
            return (value / 1073741824).toFixed(2) + " GiB"
        }
        if (value >= 1048576) {
            return (value / 1048576).toFixed(1) + " MiB"
        }
        if (value >= 1024) {
            return (value / 1024).toFixed(1) + " KiB"
        }
        return value + " B"
    }

    function formatDate(value) {
        var text = String(value || "")
        if (text.length === 0) {
            return "UNKNOWN TIME"
        }
        return text.replace("T", " ").replace(/\+.*/, "")
    }

    // The item's settings.json, parsed here (upstream: jq).
    function settingsValid() {
        settingsFile.reload()
        try {
            var parsed = JSON.parse(settingsFile.text())
            return parsed !== null && typeof parsed === "object" && !Array.isArray(parsed)
        } catch (error) {
            return false
        }
    }

    function refreshStatus() {
        var paths = []
        for (var index = 0; index < managedFiles.length; index++) {
            paths.push(managedFiles[index].path)
        }
        statusProcess.exec(backendCommand(["status"].concat(paths)))
    }

    function applyStatus(text) {
        var lines = String(text || "").split("\n")
        var runtime = { errors: 0, warnings: 0 }
        var found = ({})
        for (var index = 0; index < lines.length; index++) {
            var fields = lines[index].split("\t")
            if (fields[0] === "log") {
                runtime.errors = Number(fields[1] || 0)
                runtime.warnings = Number(fields[2] || 0)
            } else if (fields[0] === "file") {
                found[fields[1]] = { exists: fields[2] === "1", size: Number(fields[3] || 0) }
            }
        }
        var valid = settingsValid()
        var files = []
        for (var fileIndex = 0; fileIndex < managedFiles.length; fileIndex++) {
            var entry = Object.assign({}, managedFiles[fileIndex])
            var state = found[entry.path] || { exists: entry.kind === "outputs", size: 0 }
            entry.exists = entry.kind === "outputs" ? true : state.exists
            entry.size = state.size
            entry.valid = entry.id === "settings" ? (!state.exists || valid) : true
            files.push(entry)
        }
        status = {
            runtime: runtime,
            configuration: { settingsValid: valid },
            files: files
        }

        if (openLogAfterStatus) {
            openLogAfterStatus = false
            detached(["xdg-open", logPath], "OPENED: " + logPath)
        }
    }

    function refreshSnapshots() {
        snapshotsProcess.exec(backendCommand(["snapshots"]))
    }

    function applySnapshots(text) {
        var lines = String(text || "").split("\n")
        var result = []
        for (var index = 0; index < lines.length; index++) {
            if (lines[index].length === 0) {
                continue
            }
            var fields = lines[index].split("\t")
            var manifest = null
            if (fields[3] === "1") {
                try {
                    manifest = JSON.parse(fields[4] || "")
                } catch (error) {
                    manifest = null
                }
            }
            var valid = manifest !== null && manifest.schema === 1
                && typeof manifest.createdAt === "string"
            result.push(valid
                ? Object.assign({}, manifest, {
                    id: fields[0],
                    size: Number(fields[1] || 0),
                    modifiedAt: fields[2],
                    valid: true
                })
                : {
                    id: fields[0],
                    label: "INVALID ARCHIVE",
                    createdAt: fields[2],
                    modifiedAt: fields[2],
                    size: Number(fields[1] || 0),
                    valid: false,
                    git: { branch: "", commit: "" }
                })
        }
        snapshots = result

        var selectedStillExists = false
        for (var check = 0; check < result.length; check++) {
            if (result[check].id === selectedSnapshot) {
                selectedStillExists = true
                break
            }
        }

        if (!selectedStillExists) {
            selectedSnapshot = result.length > 0
                ? result[0].id
                : ""
        }
    }

    function refreshAll() {
        refreshStatus()
        refreshSnapshots()
    }

    function runAction(argumentsList, shouldRefresh) {
        startAction(backendCommand(argumentsList), String(argumentsList[0]), shouldRefresh)
    }

    function startAction(command, name, shouldRefresh) {
        if (busy) {
            return
        }

        busy = true
        refreshAfterAction = shouldRefresh === true
        output = "RUNNING // " + name.toUpperCase()
        actionProcess.collected = ""
        actionProcess.openStreams = 2
        actionProcess.exec(command)
    }

    // Actions that hand off to Ryoku or another app; nothing to wait for.
    function detached(command, message) {
        Quickshell.execDetached(command)
        output = message
    }

    function validate() {
        runAction([
            "config-validate",
            settingsValid() ? "1" : "0",
            Ui.Wm.ready ? "1" : "0"
        ], true)
    }

    function copyReport() {
        startAction(Report.command(
            Ui.Wm.outputs,
            Report.configuration(settings, [
                "settings JSON: " + (settingsValid() ? "valid" : "invalid"),
                "snapshots: " + snapshots.length + " in " + snapshotsDir,
                "runtime: " + runtimeState,
                "ryoku: " + (Ryoku.Updates.installed || "unknown") + " " + (Ryoku.Updates.channel || ""),
                "item: " + (item && item.version ? item.version : "unknown") + " at " + itemDir
            ])
        ), "copy-report", false)
    }

    function openFile(entry) {
        if (entry.hub) {
            detached(["ryoku-shell", "hub", "open", entry.hub],
                "OPENED: RYOKU SETTINGS // " + entry.hub.toUpperCase())
        } else if (entry.surface) {
            Ryoku.ShellState.requestSurfaceActive(entry.surface, shell.monitor, null)
            output = "OPENED: RYOKU WALLPAPER PICKER"
        } else {
            detached(["xdg-open", entry.path], "OPENED: " + entry.path)
        }
    }

    function copyPath(entry) {
        if (entry.kind === "outputs") {
            // Upstream's copy-monitors: the outputs Ryoku's seam reports.
            detached(["wl-copy", JSON.stringify(Ui.Wm.outputs, null, 2)],
                "MONITOR REPORT COPIED TO CLIPBOARD")
        } else {
            detached(["wl-copy", entry.path], "COPIED PATH: " + entry.path)
        }
    }

    function clearArm() {
        armedAction = ""
        armedTarget = ""
        armTimer.stop()
    }

    function confirmAction(kind, target, argumentsList) {
        if (target.length === 0) {
            output = "SELECT A SNAPSHOT FIRST"
            return
        }

        if (armedAction === kind && armedTarget === target) {
            clearArm()
            runAction(argumentsList, true)
            return
        }

        armedAction = kind
        armedTarget = target
        output = "PRESS AGAIN TO CONFIRM " + kind.toUpperCase()
        armTimer.restart()
    }

    Component.onCompleted: refreshAll()

    Timer {
        id: armTimer
        interval: 8000
        repeat: false
        onTriggered: page.clearArm()
    }

    FileView {
        id: settingsFile
        path: page.settings.settingsPath
        blockLoading: true
        printErrors: false
    }

    Process {
        id: statusProcess

        stdout: StdioCollector {
            onStreamFinished: page.applyStatus(text)
        }
    }

    Process {
        id: snapshotsProcess

        stdout: StdioCollector {
            onStreamFinished: page.applySnapshots(text)
        }
    }

    Process {
        id: actionProcess

        // Output of both streams; the action ends when both have finished.
        property string collected: ""
        property int openStreams: 0

        function streamDone(text) {
            collected += text
            openStreams -= 1
            if (openStreams > 0) {
                return
            }
            var result = collected.trim()
            collected = ""
            page.output = result.length > 0 ? result : "ACTION COMPLETED"
            page.busy = false

            if (page.refreshAfterAction) {
                page.refreshAll()
            }
        }


        stdout: StdioCollector {
            onStreamFinished: actionProcess.streamDone(text)
        }

        stderr: StdioCollector {
            onStreamFinished: actionProcess.streamDone(text)
        }
    }

    ColumnLayout {
        id: content
        width: page.width
        spacing: 16

        PageHeader {
            shell: page.shell
            index: "06"
            title: "Config"
        }

        SettingsCard {
            shell: page.shell
            Layout.fillWidth: true
            title: "System state"
            accent: shell.uiPalette[4]

            GridLayout {
                Layout.fillWidth: true
                columns: 2
                columnSpacing: 28
                rowSpacing: 4

                // Upstream: "Git branch" of the CHROMA checkout.
                InfoRow {
                    shell: page.shell
                    Layout.fillWidth: true
                    label: "Ryoku channel"
                    value: (Ryoku.Updates.channel || "—").toUpperCase()
                    valueColor: shell.uiPalette[4]
                }

                // Upstream: "Commit".
                InfoRow {
                    shell: page.shell
                    Layout.fillWidth: true
                    label: "Release"
                    value: Ryoku.Updates.installed || "—"
                }

                // Upstream: "Worktree" (uncommitted changes); the item's installed version.
                InfoRow {
                    shell: page.shell
                    Layout.fillWidth: true
                    label: "Item"
                    value: page.item && page.item.version
                        ? "CHROMA " + page.item.version
                        : "NOT INDEXED"
                    valueColor: page.item ? shell.success : shell.warning
                }

                // Upstream: CHROMA instances running; whether Ryoku wears CHROMA.
                InfoRow {
                    shell: page.shell
                    Layout.fillWidth: true
                    label: "Runtime"
                    value: page.runtimeState
                    valueColor: page.runtimeState !== "SETTINGS ONLY"
                        ? shell.success
                        : shell.warning
                }

                InfoRow {
                    shell: page.shell
                    Layout.fillWidth: true
                    label: "Settings JSON"
                    value: page.status.configuration.settingsValid
                        ? "VALID"
                        : "INVALID"
                    valueColor: page.status.configuration.settingsValid
                        ? shell.success
                        : shell.error
                }

                // Upstream: its backend script's syntax; Ryoku's shell bus.
                InfoRow {
                    shell: page.shell
                    Layout.fillWidth: true
                    label: "Backend"
                    value: Ui.Wm.ready ? "CONNECTED" : "OFFLINE"
                    valueColor: Ui.Wm.ready ? shell.success : shell.error
                }

                InfoRow {
                    shell: page.shell
                    Layout.fillWidth: true
                    label: "Style"
                    value: page.settings.stylePreset
                        + " // "
                        + page.settings.colorTreatment
                }

                InfoRow {
                    shell: page.shell
                    Layout.fillWidth: true
                    label: "Runtime log"
                    value: page.status.runtime.errors
                        + " ERRORS // "
                        + page.status.runtime.warnings
                        + " WARNINGS"
                    valueColor: Number(page.status.runtime.errors || 0) > 0
                        ? shell.error
                        : (Number(page.status.runtime.warnings || 0) > 0
                            ? shell.warning
                            : shell.success)
                }
            }

            GridLayout {
                Layout.fillWidth: true
                columns: 3
                columnSpacing: 10
                rowSpacing: 10

                SettingsButton {
                    shell: page.shell
                    Layout.fillWidth: true
                    label: "Refresh"
                    accent: shell.uiPalette[4]
                    filled: true
                    enabled: !page.busy
                    onClicked: page.refreshAll()
                }

                SettingsButton {
                    shell: page.shell
                    Layout.fillWidth: true
                    label: "Validate"
                    accent: shell.uiPalette[6]
                    enabled: !page.busy
                    onClicked: page.validate()
                }

                SettingsButton {
                    shell: page.shell
                    Layout.fillWidth: true
                    label: "Copy report"
                    enabled: !page.busy
                    onClicked: page.copyReport()
                }
            }
        }

        SettingsCard {
            shell: page.shell
            Layout.fillWidth: true
            title: "Managed configuration"
            accent: shell.uiPalette[1]

            Repeater {
                model: page.status.files || []

                Rectangle {
                    id: fileRow
                    required property var modelData

                    Layout.fillWidth: true
                    Layout.preferredHeight: 62
                    color: shell.backgroundAlt
                    border.width: shell.borderWidth
                    border.color: modelData.valid
                        ? shell.border
                        : shell.error
                    radius: shell.cardRadius

                    RowLayout {
                        anchors {
                            fill: parent
                            leftMargin: 12
                            rightMargin: 10
                        }
                        spacing: 10

                        Rectangle {
                            Layout.preferredWidth: 8
                            Layout.preferredHeight: 8
                            radius: 99
                            color: !fileRow.modelData.exists
                                ? shell.dim
                                : (fileRow.modelData.valid
                                    ? shell.success
                                    : shell.error)
                        }

                        ColumnLayout {
                            Layout.fillWidth: true
                            spacing: 2

                            Text {
                                Layout.fillWidth: true
                                text: fileRow.modelData.label.toUpperCase()
                                color: shell.textStrong
                                font.family: shell.fontFamily
                                font.pixelSize: Math.round(9 * shell.fontScale)
                                font.weight: Font.Black
                                elide: Text.ElideRight
                            }

                            Text {
                                Layout.fillWidth: true
                                text: fileRow.modelData.path.length > 0
                                    ? fileRow.modelData.path
                                    : "RYOKU SETTINGS // " + String(fileRow.modelData.hub).toUpperCase()
                                color: shell.muted
                                font.family: shell.fontFamily
                                font.pixelSize: Math.round(7 * shell.fontScale)
                                font.weight: Font.Bold
                                elide: Text.ElideMiddle
                            }
                        }

                        Text {
                            text: fileRow.modelData.kind === "outputs"
                                ? Ui.Wm.outputs.length + " OUTPUT(S)"
                                : fileRow.modelData.exists
                                    ? page.formatBytes(fileRow.modelData.size)
                                    : "MISSING"
                            color: fileRow.modelData.exists
                                ? shell.muted
                                : shell.dim
                            font.family: shell.fontFamily
                            font.pixelSize: Math.round(7 * shell.fontScale)
                            font.weight: Font.Bold
                        }

                        SettingsButton {
                            shell: page.shell
                            Layout.preferredWidth: 82
                            label: "Open"
                            enabled: !page.busy
                            onClicked: page.openFile(fileRow.modelData)
                        }

                        SettingsButton {
                            shell: page.shell
                            Layout.preferredWidth: 92
                            label: fileRow.modelData.kind === "outputs" ? "Copy layout" : "Copy path"
                            enabled: !page.busy
                            onClicked: page.copyPath(fileRow.modelData)
                        }
                    }
                }
            }
        }

        SettingsCard {
            shell: page.shell
            Layout.fillWidth: true
            title: "Recovery snapshots"
            accent: shell.uiPalette[3]

            GridLayout {
                Layout.fillWidth: true
                columns: 3
                columnSpacing: 10
                rowSpacing: 10

                SettingsButton {
                    shell: page.shell
                    Layout.fillWidth: true
                    label: "Create snapshot"
                    accent: shell.uiPalette[3]
                    filled: true
                    enabled: !page.busy
                    onClicked: page.runAction([
                        "snapshot-create",
                        "manual"
                    ], true)
                }

                SettingsButton {
                    shell: page.shell
                    Layout.fillWidth: true
                    label: "Refresh index"
                    enabled: !page.busy
                    onClicked: page.refreshSnapshots()
                }

                SettingsButton {
                    shell: page.shell
                    Layout.fillWidth: true
                    label: "Open folder"
                    enabled: !page.busy
                    onClicked: page.detached(
                        ["xdg-open", page.snapshotsDir],
                        "OPENED: " + page.snapshotsDir
                    )
                }
            }

            ColumnLayout {
                Layout.fillWidth: true
                spacing: 8

                Text {
                    visible: page.snapshots.length === 0
                    Layout.fillWidth: true
                    text: "NO SNAPSHOTS CREATED"
                    color: shell.dim
                    horizontalAlignment: Text.AlignHCenter
                    font.family: shell.fontFamily
                    font.pixelSize: Math.round(9 * shell.fontScale)
                    font.weight: Font.Bold
                }

                Repeater {
                    model: page.snapshots

                    Rectangle {
                        id: snapshotRow
                        required property var modelData

                        Layout.fillWidth: true
                        Layout.preferredHeight: 64
                        color: page.selectedSnapshot === modelData.id
                            ? shell.surfaceHover
                            : shell.backgroundAlt
                        border.width: page.selectedSnapshot === modelData.id
                            ? 2
                            : shell.borderWidth
                        border.color: !modelData.valid
                            ? shell.error
                            : (page.selectedSnapshot === modelData.id
                                ? shell.uiPalette[3]
                                : shell.border)
                        radius: shell.cardRadius

                        RowLayout {
                            anchors {
                                fill: parent
                                leftMargin: 12
                                rightMargin: 12
                            }
                            spacing: 12

                            Rectangle {
                                Layout.preferredWidth: 12
                                Layout.preferredHeight: 12
                                radius: shell.microRadius
                                color: snapshotRow.modelData.valid
                                    ? shell.uiPalette[3]
                                    : shell.error
                            }

                            ColumnLayout {
                                Layout.fillWidth: true
                                spacing: 2

                                Text {
                                    Layout.fillWidth: true
                                    text: snapshotRow.modelData.label.toUpperCase()
                                    color: shell.textStrong
                                    font.family: shell.fontFamily
                                    font.pixelSize: Math.round(9 * shell.fontScale)
                                    font.weight: Font.Black
                                    elide: Text.ElideRight
                                }

                                Text {
                                    Layout.fillWidth: true
                                    text: snapshotRow.modelData.id
                                    color: shell.muted
                                    font.family: shell.fontFamily
                                    font.pixelSize: Math.round(7 * shell.fontScale)
                                    font.weight: Font.Bold
                                    elide: Text.ElideMiddle
                                }
                            }

                            ColumnLayout {
                                spacing: 2

                                Text {
                                    Layout.alignment: Qt.AlignRight
                                    text: page.formatDate(
                                        snapshotRow.modelData.createdAt
                                    )
                                    color: shell.text
                                    font.family: shell.fontFamily
                                    font.pixelSize: Math.round(7 * shell.fontScale)
                                    font.weight: Font.Bold
                                }

                                Text {
                                    Layout.alignment: Qt.AlignRight
                                    text: page.formatBytes(snapshotRow.modelData.size)
                                        + (snapshotRow.modelData.git
                                            && snapshotRow.modelData.git.commit
                                            ? " // "
                                                + snapshotRow.modelData.git.commit
                                            : "")
                                    color: shell.muted
                                    font.family: shell.fontFamily
                                    font.pixelSize: Math.round(7 * shell.fontScale)
                                    font.weight: Font.Bold
                                }
                            }
                        }

                        MouseArea {
                            anchors.fill: parent
                            cursorShape: Qt.PointingHandCursor
                            onClicked: {
                                page.selectedSnapshot = snapshotRow.modelData.id
                                page.clearArm()
                            }
                        }
                    }
                }
            }

            GridLayout {
                Layout.fillWidth: true
                columns: 3
                columnSpacing: 10
                rowSpacing: 10

                SettingsButton {
                    shell: page.shell
                    Layout.fillWidth: true
                    label: "Export selected"
                    enabled: !page.busy
                        && page.selectedSnapshotData !== null
                        && page.selectedSnapshotData.valid
                    onClicked: page.runAction([
                        "snapshot-export",
                        page.selectedSnapshot
                    ], false)
                }

                SettingsButton {
                    shell: page.shell
                    Layout.fillWidth: true
                    label: page.armedAction === "restore"
                        ? "Confirm restore"
                        : "Restore selected"
                    accent: shell.warning
                    filled: page.armedAction === "restore"
                    enabled: !page.busy
                        && page.selectedSnapshotData !== null
                        && page.selectedSnapshotData.valid
                    onClicked: page.confirmAction(
                        "restore",
                        page.selectedSnapshot,
                        ["snapshot-restore", page.selectedSnapshot]
                    )
                }

                SettingsButton {
                    shell: page.shell
                    Layout.fillWidth: true
                    label: page.armedAction === "delete"
                        ? "Confirm delete"
                        : "Delete selected"
                    danger: true
                    filled: page.armedAction === "delete"
                    enabled: !page.busy
                        && page.selectedSnapshotData !== null
                    onClicked: page.confirmAction(
                        "delete",
                        page.selectedSnapshot,
                        ["snapshot-delete", page.selectedSnapshot]
                    )
                }
            }

            RowLayout {
                Layout.fillWidth: true
                spacing: 10

                SettingsTextField {
                    shell: page.shell
                    Layout.fillWidth: true
                    prefix: "⇩"
                    placeholder: "Snapshot archive path"
                    text: page.importPath
                    onTextChanged: page.importPath = text
                    onAccepted: {
                        if (page.importPath.trim().length > 0) {
                            page.runAction([
                                "snapshot-import",
                                page.importPath.trim()
                            ], true)
                        }
                    }
                }

                SettingsButton {
                    shell: page.shell
                    Layout.preferredWidth: 118
                    label: "Import"
                    enabled: !page.busy
                        && page.importPath.trim().length > 0
                    onClicked: page.runAction([
                        "snapshot-import",
                        page.importPath.trim()
                    ], true)
                }
            }
        }

        SettingsCard {
            shell: page.shell
            Layout.fillWidth: true
            title: "Runtime operations"
            accent: shell.uiPalette[6]

            GridLayout {
                Layout.fillWidth: true
                columns: 4
                columnSpacing: 10
                rowSpacing: 10

                SettingsButton {
                    shell: page.shell
                    Layout.fillWidth: true
                    label: "Restart CHROMA"
                    accent: shell.uiPalette[4]
                    filled: true
                    enabled: !page.busy
                    // The Ryoku shell CHROMA runs in, reloaded under its cover.
                    onClicked: page.detached(
                        ["ryoku-shell", "reload"],
                        "CHROMA RESTART REQUESTED // RYOKU SHELL RELOAD"
                    )
                }

                SettingsButton {
                    shell: page.shell
                    Layout.fillWidth: true
                    // Ryoku's compositor seam reloads Hyprland or niri.
                    label: "Reload " + page.compositorName
                    enabled: !page.busy
                    onClicked: {
                        Ui.Wm.reloadConfig()
                        page.output = page.compositorName.toUpperCase() + " CONFIGURATION RELOADED"
                        page.refreshAll()
                    }
                }

                SettingsButton {
                    shell: page.shell
                    Layout.fillWidth: true
                    label: "Open log"
                    enabled: !page.busy
                    // A fresh tail of the shell log, then the file.
                    onClicked: {
                        page.openLogAfterStatus = true
                        page.refreshStatus()
                    }
                }

                SettingsButton {
                    shell: page.shell
                    Layout.fillWidth: true
                    label: "Open backups"
                    enabled: !page.busy
                    // Upstream: its data root; the item's own config folder.
                    onClicked: page.detached(
                        ["xdg-open", page.configDir],
                        "OPENED: " + page.configDir
                    )
                }
            }
        }

        SettingsCard {
            shell: page.shell
            Layout.fillWidth: true
            title: "Command output"
            accent: shell.uiPalette[0]

            Rectangle {
                Layout.fillWidth: true
                Layout.preferredHeight: 176
                color: shell.backgroundAlt
                border.width: shell.borderWidth
                border.color: shell.border
                radius: shell.cardRadius

                Text {
                    anchors {
                        fill: parent
                        margins: 12
                    }
                    text: page.output
                    color: shell.text
                    wrapMode: Text.WrapAnywhere
                    font.family: shell.fontFamily
                    font.pixelSize: Math.round(8 * shell.fontScale)
                    font.weight: Font.Bold
                }
            }
        }
    }
}
