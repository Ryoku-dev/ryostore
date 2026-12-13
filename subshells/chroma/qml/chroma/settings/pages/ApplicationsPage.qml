import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Io
import Quickshell.Widgets
// Ryoku: default apps and startup apps are Ryoku's (desktop.json desktop.apps
// and desktop.autostart, written by `ryoku-hub desktop save`, the store
// Settings > Apps > Defaults / At sign-in use), and launching goes through
// Ryoku's AppLaunch, instead of xdg-mime, ~/.config/autostart and
// upstream's backend script.
import shell.services as Ryoku
import "../components"

Flickable {
    id: page

    required property var shell
    required property var settings

    property string query: ""
    property string pickerQuery: ""
    property string pickerRole: ""
    property string selectedAppId: ""
    // Ryoku: defaults (role -> command), defaultIds (role -> matching desktop
    // entry id), autostart (entry id when an installed app runs that command,
    // else the command itself) and autostartCommands (key -> command).
    property var backendState: ({ defaults: ({}), defaultIds: ({}), autostart: [], autostartCommands: ({}) })
    // Ryoku: each role's shipped fallback, from `ryoku-hub apps`.
    property var roleFallbacks: ({})
    property string statusMessage: "APPLICATION INDEX READY"
    property bool busy: false
    property string actionSuccess: ""
    property var actionDone: null

    readonly property var selectedApp:
        selectedAppId.length > 0
            ? DesktopEntries.byId(selectedAppId)
            : null

    property var filteredApps: {
        var entries = DesktopEntries.applications.values
        var needle = query.trim().toLowerCase()
        var result = []

        for (var index = 0; index < entries.length; index++) {
            var entry = entries[index]
            if (!entry || entry.noDisplay) {
                continue
            }

            var haystack = (
                (entry.name || "") + " "
                + (entry.genericName || "") + " "
                + (entry.comment || "") + " "
                + (entry.id || "") + " "
                + (entry.keywords || []).toString()
            ).toLowerCase()

            if (needle.length === 0 || haystack.indexOf(needle) >= 0) {
                result.push(entry)
            }
        }

        result.sort(function(left, right) {
            return (left.name || "").localeCompare(right.name || "")
        })

        return result.slice(0, 18)
    }

    property var pickerApps: {
        var entries = DesktopEntries.applications.values
        var needle = pickerQuery.trim().toLowerCase()
        var result = []

        for (var index = 0; index < entries.length; index++) {
            var entry = entries[index]
            if (!entry || entry.noDisplay) {
                continue
            }

            var haystack = (
                (entry.name || "") + " "
                + (entry.genericName || "") + " "
                + (entry.comment || "") + " "
                + (entry.id || "")
            ).toLowerCase()

            if (needle.length === 0 || haystack.indexOf(needle) >= 0) {
                result.push(entry)
            }
        }

        result.sort(function(left, right) {
            return (left.name || "").localeCompare(right.name || "")
        })

        return result.slice(0, 12)
    }

    contentWidth: width
    contentHeight: content.implicitHeight + 28
    clip: true

    function entryForId(id) {
        var value = String(id || "")
        return value.length > 0 ? DesktopEntries.byId(value) : null
    }

    function findEntryByHint(hint) {
        var needle = String(hint || "").trim().toLowerCase()
        if (needle.length === 0) {
            return null
        }

        var entries = DesktopEntries.applications.values
        for (var index = 0; index < entries.length; index++) {
            var entry = entries[index]
            if (!entry) {
                continue
            }

            var id = String(entry.id || "").toLowerCase()
            var name = String(entry.name || "").toLowerCase()
            var exec = String(entry.execString || "").toLowerCase()

            if (id === needle
                    || id.indexOf(needle) >= 0
                    || name === needle
                    || exec.indexOf(needle) >= 0) {
                return entry
            }
        }

        return null
    }

    // Ryoku: the role's app is the one Ryoku launches for it.
    function roleId(role) {
        var ids = backendState.defaultIds || ({})
        switch (String(role)) {
        case "terminal":
            return ids.terminal || settings.preferredTerminalId || ""
        case "browser":
            return ids.browser || settings.preferredBrowserId || ""
        case "files":
            return ids.files || settings.preferredFilesId || ""
        case "editor":
            return ids.editor || settings.preferredEditorId || ""
        default:
            return ""
        }
    }

    function roleHint(role) {
        switch (String(role)) {
        case "terminal": return settings.preferredTerminal
        case "browser": return settings.preferredBrowser
        case "files": return settings.preferredFiles
        case "editor": return settings.preferredEditor
        default: return ""
        }
    }

    function roleEntry(role) {
        return entryForId(roleId(role)) || findEntryByHint(roleHint(role))
    }

    // Ryoku: a desktop entry's launch command as Ryoku stores it (the Hub's
    // app finder joins the entry's parsed command the same way).
    function entryCommand(entry) {
        var argv = entry && entry.command ? Array.from(entry.command) : []
        return argv.length > 0
            ? argv.map(function(part) { return String(part) }).join(" ")
            : String(entry ? (entry.execString || entry.id || "") : "")
    }

    function binOf(command) {
        var words = String(command || "").trim().split(/\s+/)
        var at = words.indexOf("-e")
        return at >= 0 && at + 1 < words.length ? words[at + 1] : (words[0] || "")
    }

    // Ryoku: the installed app a stored command runs, if any.
    function entryForCommand(command) {
        var wanted = String(command || "").trim()
        if (wanted.length === 0) {
            return null
        }

        var entries = DesktopEntries.applications.values
        for (var index = 0; index < entries.length; index++) {
            if (entries[index] && entryCommand(entries[index]) === wanted) {
                return entries[index]
            }
        }

        return findEntryByHint(binOf(wanted))
    }

    // Ryoku: mirrors Ryoku's choice into the item's own preferred* settings,
    // as upstream mirrored its defaults.
    function applyLocalDefault(role, id, command) {
        switch (String(role)) {
        case "terminal":
            settings.preferredTerminalId = id
            settings.preferredTerminal = command
            break
        case "browser":
            settings.preferredBrowserId = id
            settings.preferredBrowser = command
            break
        case "files":
            settings.preferredFilesId = id
            settings.preferredFiles = command
            break
        case "editor":
            settings.preferredEditorId = id
            settings.preferredEditor = command
            break
        }

        settings.scheduleSave()
    }

    function chooseDefault(entry) {
        if (!entry || pickerRole.length === 0 || busy) {
            return
        }

        var role = pickerRole
        var id = String(entry.id || "")
        var command = entryCommand(entry)
        saveDesktop(
            function(desktop) {
                if (!desktop.apps || typeof desktop.apps !== "object") {
                    desktop.apps = ({})
                }
                desktop.apps[role] = command
            },
            role.toUpperCase() + " DEFAULT UPDATED",
            function(ok) {
                if (!ok) {
                    return
                }
                page.applyLocalDefault(role, id, command)
                page.pickerRole = ""
                page.pickerQuery = ""
            }
        )
    }

    function isFavorite(id) {
        return settings.favoriteApplications.indexOf(String(id || "")) >= 0
    }

    function toggleFavorite(id) {
        var entryId = String(id || "")
        if (entryId.length === 0) {
            return
        }

        var next = settings.favoriteApplications.slice(0)
        var index = next.indexOf(entryId)
        if (index >= 0) {
            next.splice(index, 1)
        } else if (next.length < 12) {
            next.push(entryId)
        }

        settings.favoriteApplications = next
        settings.scheduleSave()
    }

    function moveFavorite(id, delta) {
        var next = settings.favoriteApplications.slice(0)
        var index = next.indexOf(String(id || ""))
        var target = index + Number(delta)

        if (index < 0 || target < 0 || target >= next.length) {
            return
        }

        var temporary = next[index]
        next[index] = next[target]
        next[target] = temporary
        settings.favoriteApplications = next
        settings.scheduleSave()
    }

    function isHidden(id) {
        return settings.hiddenApplications.indexOf(String(id || "")) >= 0
    }

    function toggleHidden(id) {
        var entryId = String(id || "")
        if (entryId.length === 0) {
            return
        }

        var next = settings.hiddenApplications.slice(0)
        var index = next.indexOf(entryId)
        if (index >= 0) {
            next.splice(index, 1)
        } else {
            next.push(entryId)
            var favorites = settings.favoriteApplications.slice(0)
            var favoriteIndex = favorites.indexOf(entryId)
            if (favoriteIndex >= 0) {
                favorites.splice(favoriteIndex, 1)
                settings.favoriteApplications = favorites
            }
        }

        settings.hiddenApplications = next
        settings.scheduleSave()
    }

    function isAutostartEnabled(id) {
        var entries = backendState.autostart || []
        return entries.indexOf(String(id || "")) >= 0
    }

    // Ryoku: an app starts at sign-in by its command being in Ryoku's
    // startup apps list; disabling removes every item that runs it.
    function toggleAutostart(id) {
        var key = String(id || "")
        if (key.length === 0 || busy) {
            return
        }

        var enable = !isAutostartEnabled(key)
        var commands = backendState.autostartCommands || ({})
        var entry = entryForId(key)
        var command = !enable && commands[key] !== undefined
            ? commands[key]
            : entry ? entryCommand(entry) : key
        if (command.length === 0) {
            statusMessage = "DESKTOP ENTRY COULD NOT BE LOCATED"
            return
        }

        saveDesktop(
            function(desktop) {
                var list = Array.isArray(desktop.autostart) ? desktop.autostart.slice(0) : []
                list = list.filter(function(item) {
                    return !(item && String(item.command || "").trim() === command)
                })
                if (enable) {
                    list.push({ command: command })
                }
                desktop.autostart = list
            },
            enable ? "AUTOSTART ENABLED" : "AUTOSTART DISABLED"
        )
    }

    // Ryoku: Ryoku's store, read when the page opens, on Refresh and before
    // each change (no watch, no polling).
    FileView {
        id: desktopFile
        path: (Quickshell.env("XDG_CONFIG_HOME") || (Quickshell.env("HOME") + "/.config"))
            + "/ryoku/desktop.json"
        blockLoading: true
        printErrors: false
    }

    function readDesktop() {
        desktopFile.reload()
        var desktop = ({})
        try {
            desktop = JSON.parse(desktopFile.text() || "{}") || ({})
        } catch (error) {
            desktop = ({})
        }
        if (!desktop.desktop || typeof desktop.desktop !== "object") {
            desktop.desktop = ({})
        }
        return desktop
    }

    // Ryoku: every change is one `ryoku-hub desktop save` of the whole store
    // with the edited section, then the page re-reads it.
    function saveDesktop(mutate, success, done) {
        var desktop = readDesktop()
        mutate(desktop.desktop)
        busy = true
        statusMessage = "APPLYING APPLICATION CONFIGURATION"
        actionSuccess = success
        actionDone = done || null
        actionProcess.exec(["ryoku-hub", "desktop", "save", JSON.stringify(desktop)])
    }

    function runCommand(command, success) {
        busy = true
        statusMessage = "APPLYING APPLICATION CONFIGURATION"
        actionSuccess = success
        actionDone = null
        actionProcess.exec(command)
    }

    function indexBackend() {
        var store = readDesktop().desktop
        var apps = store.apps && typeof store.apps === "object" ? store.apps : ({})
        var roles = ["terminal", "browser", "files", "editor"]
        var defaults = ({})
        var defaultIds = ({})

        for (var index = 0; index < roles.length; index++) {
            var role = roles[index]
            var command = String(apps[role] || page.roleFallbacks[role] || "").trim()
            var entry = entryForCommand(command)
            defaults[role] = command
            defaultIds[role] = entry ? String(entry.id || "") : ""

            if (command.length > 0 && (roleHint(role) !== command
                    || (defaultIds[role].length > 0 && roleId(role) !== defaultIds[role]))) {
                applyLocalDefault(role, defaultIds[role], command)
            }
        }

        var autostart = []
        var autostartCommands = ({})
        var items = Array.isArray(store.autostart) ? store.autostart : []
        for (var item = 0; item < items.length; item++) {
            var run = items[item] ? String(items[item].command || "").trim() : ""
            if (run.length === 0) {
                continue
            }
            var match = null
            var entries = DesktopEntries.applications.values
            for (var at = 0; at < entries.length; at++) {
                if (entries[at] && entryCommand(entries[at]) === run) {
                    match = entries[at]
                    break
                }
            }
            var key = match ? String(match.id || run) : run
            if (autostart.indexOf(key) < 0) {
                autostart.push(key)
                autostartCommands[key] = run
            }
        }

        backendState = {
            defaults: defaults,
            defaultIds: defaultIds,
            autostart: autostart,
            autostartCommands: autostartCommands
        }
    }

    function refreshBackend() {
        if (statusProcess.running) {
            return
        }

        statusProcess.exec(["ryoku-hub", "apps"])
    }

    ScriptModel {
        id: applicationModel
        values: page.filteredApps
    }

    ScriptModel {
        id: pickerModel
        values: page.pickerApps
    }

    // Ryoku: the roles' shipped fallbacks, then Ryoku's stored choices.
    Process {
        id: statusProcess

        stdout: StdioCollector {
            onStreamFinished: {
                try {
                    var roles = JSON.parse(text) || []
                    var fallbacks = ({})
                    for (var index = 0; index < roles.length; index++) {
                        if (roles[index] && roles[index].role) {
                            fallbacks[roles[index].role] = String(roles[index].fallback || "")
                        }
                    }
                    page.roleFallbacks = fallbacks
                } catch (error) {
                    page.statusMessage = "APPLICATION STATUS COULD NOT BE PARSED"
                }

                page.indexBackend()
                page.statusMessage = "APPLICATION DEFAULTS AND AUTOSTART INDEXED"
            }
        }

        stderr: StdioCollector {
            onStreamFinished: {
                if (text.trim().length > 0) {
                    page.statusMessage = text.trim()
                }
            }
        }
    }

    Process {
        id: actionProcess

        stdout: StdioCollector {
            id: actionOutput
        }

        stderr: StdioCollector {
            id: actionError
        }

        onExited: code => {
            var done = page.actionDone
            var ok = code === 0
            page.actionDone = null
            page.busy = false

            if (ok) {
                page.statusMessage = page.actionSuccess
            } else {
                var lines = String(actionError.text || "").trim().split("\n")
                var last = lines[lines.length - 1].trim()
                page.statusMessage = last.length > 0 ? last : "APPLICATION ACTION FAILED"
            }

            if (done) {
                done(ok)
            }
            page.indexBackend()
        }
    }

    Component.onCompleted: refreshBackend()

    ColumnLayout {
        id: content
        width: page.width
        spacing: 16

        PageHeader {
            shell: page.shell
            index: "05"
            title: "Applications"
        }

        Rectangle {
            Layout.fillWidth: true
            Layout.preferredHeight: 38
            color: shell.backgroundAlt
            border.width: shell.borderWidth
            border.color: shell.border
            radius: shell.controlRadius

            RowLayout {
                anchors {
                    fill: parent
                    leftMargin: 12
                    rightMargin: 8
                }
                spacing: 10

                Rectangle {
                    Layout.preferredWidth: 7
                    Layout.preferredHeight: 7
                    radius: 99
                    color: page.busy ? shell.warning : shell.success
                }

                Text {
                    Layout.fillWidth: true
                    text: page.statusMessage
                    color: shell.muted
                    font.family: shell.fontFamily
                    font.pixelSize: Math.round(8 * shell.fontScale)
                    font.weight: Font.Black
                    font.letterSpacing: 0.8
                    elide: Text.ElideRight
                }

                SettingsButton {
                    shell: page.shell
                    implicitWidth: 92
                    implicitHeight: 28
                    label: "Refresh"
                    enabled: !page.busy
                    onClicked: page.refreshBackend()
                }
            }
        }

        SettingsCard {
            shell: page.shell
            Layout.fillWidth: true
            title: "Preferred applications"
            accent: shell.uiPalette[1]

            GridLayout {
                Layout.fillWidth: true
                columns: 2
                rowSpacing: 10
                columnSpacing: 10

                Repeater {
                    model: [
                        { role: "terminal", label: "Terminal", glyph: "󰆍" },
                        { role: "browser", label: "Browser", glyph: "󰖟" },
                        { role: "files", label: "File manager", glyph: "󰉋" },
                        { role: "editor", label: "Text editor", glyph: "󰷈" }
                    ]

                    Rectangle {
                        id: roleCard
                        required property var modelData

                        property var application: page.roleEntry(modelData.role)

                        Layout.fillWidth: true
                        Layout.preferredHeight: 72
                        color: shell.backgroundAlt
                        border.width: shell.borderWidth
                        border.color: page.pickerRole === modelData.role
                            ? shell.uiPalette[1]
                            : shell.border
                        radius: shell.cardRadius

                        RowLayout {
                            anchors {
                                fill: parent
                                leftMargin: 12
                                rightMargin: 10
                            }
                            spacing: 11

                            Rectangle {
                                Layout.preferredWidth: 42
                                Layout.preferredHeight: 42
                                color: shell.surface
                                radius: shell.controlRadius

                                IconImage {
                                    anchors.centerIn: parent
                                    implicitSize: 28
                                    visible: roleCard.application !== null
                                    source: roleCard.application
                                        ? Quickshell.iconPath(
                                            roleCard.application.icon,
                                            "application-x-executable"
                                        )
                                        : ""
                                }

                                Text {
                                    anchors.centerIn: parent
                                    visible: roleCard.application === null
                                    text: roleCard.modelData.glyph
                                    color: shell.uiPalette[1]
                                    font.pixelSize: Math.round(19 * shell.fontScale)
                                }
                            }

                            ColumnLayout {
                                Layout.fillWidth: true
                                spacing: 2

                                Text {
                                    Layout.fillWidth: true
                                    text: roleCard.modelData.label.toUpperCase()
                                    color: shell.muted
                                    font.family: shell.fontFamily
                                    font.pixelSize: Math.round(7 * shell.fontScale)
                                    font.weight: Font.Black
                                    font.letterSpacing: 1
                                }

                                Text {
                                    Layout.fillWidth: true
                                    text: roleCard.application
                                        ? roleCard.application.name
                                        : "Not selected"
                                    color: shell.textStrong
                                    font.family: shell.fontFamily
                                    font.pixelSize: Math.round(10 * shell.fontScale)
                                    font.weight: Font.Black
                                    elide: Text.ElideRight
                                }
                            }

                            SettingsButton {
                                shell: page.shell
                                implicitWidth: 84
                                implicitHeight: 32
                                label: "Change"
                                enabled: !page.busy
                                filled: page.pickerRole === roleCard.modelData.role
                                accent: shell.uiPalette[1]
                                onClicked: {
                                    page.pickerRole = roleCard.modelData.role
                                    page.pickerQuery = ""
                                }
                            }
                        }
                    }
                }
            }
        }

        SettingsCard {
            shell: page.shell
            Layout.fillWidth: true
            visible: page.pickerRole.length > 0
            title: "Select " + page.pickerRole
            accent: shell.uiPalette[1]

            RowLayout {
                Layout.fillWidth: true
                spacing: 10

                SettingsTextField {
                    shell: page.shell
                    Layout.fillWidth: true
                    prefix: "⌕"
                    placeholder: "Filter applications"
                    text: page.pickerQuery
                    onTextChanged: page.pickerQuery = text
                }

                SettingsButton {
                    shell: page.shell
                    implicitWidth: 90
                    label: "Cancel"
                    onClicked: {
                        page.pickerRole = ""
                        page.pickerQuery = ""
                    }
                }
            }

            GridLayout {
                Layout.fillWidth: true
                columns: 3
                rowSpacing: 8
                columnSpacing: 8

                Repeater {
                    model: pickerModel

                    Rectangle {
                        id: pickerRow
                        required property var modelData

                        Layout.fillWidth: true
                        Layout.preferredHeight: 58
                        color: pickerMouse.containsMouse
                            ? shell.surfaceHover
                            : shell.backgroundAlt
                        border.width: shell.borderWidth
                        border.color: pickerMouse.containsMouse
                            ? shell.uiPalette[1]
                            : shell.border
                        radius: shell.cardRadius

                        RowLayout {
                            anchors {
                                fill: parent
                                leftMargin: 10
                                rightMargin: 10
                            }
                            spacing: 9

                            IconImage {
                                Layout.preferredWidth: 28
                                Layout.preferredHeight: 28
                                source: Quickshell.iconPath(
                                    pickerRow.modelData.icon,
                                    "application-x-executable"
                                )
                            }

                            Text {
                                Layout.fillWidth: true
                                text: pickerRow.modelData.name || pickerRow.modelData.id
                                color: shell.text
                                font.family: shell.fontFamily
                                font.pixelSize: Math.round(9 * shell.fontScale)
                                font.weight: Font.Black
                                elide: Text.ElideRight
                            }
                        }

                        MouseArea {
                            id: pickerMouse
                            anchors.fill: parent
                            hoverEnabled: true
                            cursorShape: Qt.PointingHandCursor
                            onClicked: page.chooseDefault(pickerRow.modelData)
                        }
                    }
                }
            }
        }

        SettingsCard {
            shell: page.shell
            Layout.fillWidth: true
            title: "Launcher favourites"
            accent: shell.uiPalette[2]

            Text {
                visible: settings.favoriteApplications.length === 0
                Layout.fillWidth: true
                text: "NO FAVOURITES YET — SELECT AN APPLICATION BELOW"
                color: shell.dim
                font.family: shell.fontFamily
                font.pixelSize: Math.round(8 * shell.fontScale)
                font.weight: Font.Black
                horizontalAlignment: Text.AlignHCenter
            }

            GridLayout {
                visible: settings.favoriteApplications.length > 0
                Layout.fillWidth: true
                columns: 3
                rowSpacing: 8
                columnSpacing: 8

                Repeater {
                    model: settings.favoriteApplications

                    Rectangle {
                        id: favoriteCard
                        required property string modelData
                        required property int index

                        property var application: page.entryForId(modelData)

                        Layout.fillWidth: true
                        Layout.preferredHeight: 66
                        color: shell.backgroundAlt
                        border.width: shell.borderWidth
                        border.color: shell.border
                        radius: shell.cardRadius

                        RowLayout {
                            anchors {
                                fill: parent
                                leftMargin: 10
                                rightMargin: 8
                            }
                            spacing: 8

                            IconImage {
                                Layout.preferredWidth: 30
                                Layout.preferredHeight: 30
                                source: favoriteCard.application
                                    ? Quickshell.iconPath(
                                        favoriteCard.application.icon,
                                        "application-x-executable"
                                    )
                                    : Quickshell.iconPath(
                                        "application-x-executable",
                                        "application-x-executable"
                                    )
                            }

                            Text {
                                Layout.fillWidth: true
                                text: favoriteCard.application
                                    ? favoriteCard.application.name
                                    : favoriteCard.modelData
                                color: shell.text
                                font.family: shell.fontFamily
                                font.pixelSize: Math.round(9 * shell.fontScale)
                                font.weight: Font.Black
                                elide: Text.ElideRight
                            }

                            ColumnLayout {
                                spacing: 3

                                RowLayout {
                                    spacing: 3

                                    Rectangle {
                                        Layout.preferredWidth: 25
                                        Layout.preferredHeight: 22
                                        color: leftMouse.containsMouse
                                            ? shell.uiPalette[2]
                                            : shell.surface
                                        radius: shell.controlRadius
                                        opacity: favoriteCard.index > 0 ? 1 : 0.35

                                        Text {
                                            anchors.centerIn: parent
                                            text: "←"
                                            color: leftMouse.containsMouse
                                                ? shell.ink
                                                : shell.text
                                            font.weight: Font.Black
                                        }

                                        MouseArea {
                                            id: leftMouse
                                            anchors.fill: parent
                                            enabled: favoriteCard.index > 0
                                            hoverEnabled: true
                                            cursorShape: Qt.PointingHandCursor
                                            onClicked: page.moveFavorite(favoriteCard.modelData, -1)
                                        }
                                    }

                                    Rectangle {
                                        Layout.preferredWidth: 25
                                        Layout.preferredHeight: 22
                                        color: rightMouse.containsMouse
                                            ? shell.uiPalette[2]
                                            : shell.surface
                                        radius: shell.controlRadius
                                        opacity: favoriteCard.index
                                            < settings.favoriteApplications.length - 1
                                                ? 1
                                                : 0.35

                                        Text {
                                            anchors.centerIn: parent
                                            text: "→"
                                            color: rightMouse.containsMouse
                                                ? shell.ink
                                                : shell.text
                                            font.weight: Font.Black
                                        }

                                        MouseArea {
                                            id: rightMouse
                                            anchors.fill: parent
                                            enabled: favoriteCard.index
                                                < settings.favoriteApplications.length - 1
                                            hoverEnabled: true
                                            cursorShape: Qt.PointingHandCursor
                                            onClicked: page.moveFavorite(favoriteCard.modelData, 1)
                                        }
                                    }
                                }

                                Rectangle {
                                    Layout.fillWidth: true
                                    Layout.preferredHeight: 22
                                    color: removeMouse.containsMouse
                                        ? shell.error
                                        : shell.surface
                                    radius: shell.controlRadius

                                    Text {
                                        anchors.centerIn: parent
                                        text: "REMOVE"
                                        color: removeMouse.containsMouse
                                            ? shell.ink
                                            : shell.muted
                                        font.family: shell.fontFamily
                                        font.pixelSize: Math.round(6 * shell.fontScale)
                                        font.weight: Font.Black
                                    }

                                    MouseArea {
                                        id: removeMouse
                                        anchors.fill: parent
                                        hoverEnabled: true
                                        cursorShape: Qt.PointingHandCursor
                                        onClicked: page.toggleFavorite(favoriteCard.modelData)
                                    }
                                }
                            }
                        }
                    }
                }
            }
        }

        SettingsCard {
            shell: page.shell
            Layout.fillWidth: true
            title: "Installed application index"
            accent: shell.uiPalette[4]

            SettingsTextField {
                shell: page.shell
                Layout.fillWidth: true
                prefix: "⌕"
                placeholder: "Filter applications"
                text: page.query
                onTextChanged: page.query = text
            }

            GridLayout {
                Layout.fillWidth: true
                columns: 3
                rowSpacing: 8
                columnSpacing: 8

                Repeater {
                    model: applicationModel

                    Rectangle {
                        id: appRow
                        required property var modelData

                        Layout.fillWidth: true
                        Layout.preferredHeight: 62
                        color: page.selectedAppId === modelData.id
                            ? shell.surfaceHover
                            : appMouse.containsMouse
                                ? shell.surfaceAlt
                                : shell.backgroundAlt
                        border.width: shell.borderWidth
                        border.color: page.selectedAppId === modelData.id
                            ? shell.uiPalette[4]
                            : shell.border
                        radius: shell.cardRadius

                        RowLayout {
                            anchors {
                                fill: parent
                                leftMargin: 10
                                rightMargin: 10
                            }
                            spacing: 10

                            IconImage {
                                Layout.preferredWidth: 30
                                Layout.preferredHeight: 30
                                source: Quickshell.iconPath(
                                    appRow.modelData.icon,
                                    "application-x-executable"
                                )
                            }

                            ColumnLayout {
                                Layout.fillWidth: true
                                spacing: 2

                                Text {
                                    Layout.fillWidth: true
                                    text: appRow.modelData.name || "APPLICATION"
                                    color: shell.text
                                    font.family: shell.fontFamily
                                    font.pixelSize: Math.round(9 * shell.fontScale)
                                    font.weight: Font.Black
                                    elide: Text.ElideRight
                                }

                                Text {
                                    Layout.fillWidth: true
                                    text: [
                                        page.isFavorite(appRow.modelData.id)
                                            ? "FAVOURITE"
                                            : "",
                                        page.isAutostartEnabled(appRow.modelData.id)
                                            ? "AUTOSTART"
                                            : "",
                                        page.isHidden(appRow.modelData.id)
                                            ? "HIDDEN"
                                            : ""
                                    ].filter(function(value) {
                                        return value.length > 0
                                    }).join("  ·  ") || appRow.modelData.id
                                    color: shell.muted
                                    font.family: shell.fontFamily
                                    font.pixelSize: Math.round(6 * shell.fontScale)
                                    font.weight: Font.Bold
                                    elide: Text.ElideRight
                                }
                            }
                        }

                        MouseArea {
                            id: appMouse
                            anchors.fill: parent
                            hoverEnabled: true
                            cursorShape: Qt.PointingHandCursor
                            onClicked: page.selectedAppId = appRow.modelData.id
                            // Ryoku: AppLaunch runs Terminal= apps in the user's terminal.
                            onDoubleClicked: Ryoku.AppLaunch.run(appRow.modelData)
                        }
                    }
                }
            }
        }

        SettingsCard {
            shell: page.shell
            Layout.fillWidth: true
            visible: page.selectedApp !== null
            title: "Selected application"
            accent: shell.uiPalette[4]

            RowLayout {
                Layout.fillWidth: true
                spacing: 14

                Rectangle {
                    Layout.preferredWidth: 54
                    Layout.preferredHeight: 54
                    color: shell.backgroundAlt
                    radius: shell.controlRadius

                    IconImage {
                        anchors.centerIn: parent
                        implicitSize: 38
                        source: page.selectedApp
                            ? Quickshell.iconPath(
                                page.selectedApp.icon,
                                "application-x-executable"
                            )
                            : ""
                    }
                }

                ColumnLayout {
                    Layout.fillWidth: true
                    spacing: 2

                    Text {
                        Layout.fillWidth: true
                        text: page.selectedApp ? page.selectedApp.name : ""
                        color: shell.textStrong
                        font.family: shell.fontFamily
                        font.pixelSize: Math.round(13 * shell.fontScale)
                        font.weight: Font.Black
                        elide: Text.ElideRight
                    }

                    Text {
                        Layout.fillWidth: true
                        text: page.selectedApp ? page.selectedApp.id : ""
                        color: shell.muted
                        font.family: shell.fontFamily
                        font.pixelSize: Math.round(7 * shell.fontScale)
                        font.weight: Font.Bold
                        elide: Text.ElideRight
                    }
                }
            }

            GridLayout {
                Layout.fillWidth: true
                columns: 5
                rowSpacing: 8
                columnSpacing: 8

                SettingsButton {
                    shell: page.shell
                    Layout.fillWidth: true
                    label: "Launch"
                    filled: true
                    accent: shell.uiPalette[4]
                    onClicked: Ryoku.AppLaunch.run(page.selectedApp)
                }

                SettingsButton {
                    shell: page.shell
                    Layout.fillWidth: true
                    label: page.isFavorite(page.selectedAppId)
                        ? "Unfavourite"
                        : "Favourite"
                    onClicked: page.toggleFavorite(page.selectedAppId)
                }

                SettingsButton {
                    shell: page.shell
                    Layout.fillWidth: true
                    label: page.isHidden(page.selectedAppId)
                        ? "Show in launcher"
                        : "Hide in launcher"
                    onClicked: page.toggleHidden(page.selectedAppId)
                }

                SettingsButton {
                    shell: page.shell
                    Layout.fillWidth: true
                    label: page.isAutostartEnabled(page.selectedAppId)
                        ? "Disable autostart"
                        : "Enable autostart"
                    enabled: !page.busy
                    onClicked: page.toggleAutostart(page.selectedAppId)
                }

                // Ryoku: upstream copied the entry into
                // ~/.local/share/applications and opened it in its editor; here
                // the entry is opened where it lives, in the editor chosen in
                // Ryoku's default apps (`ryoku-app editor`), without copying it.
                SettingsButton {
                    shell: page.shell
                    Layout.fillWidth: true
                    label: "Open entry"
                    enabled: !page.busy
                    onClicked: page.runCommand([
                        "sh", "-c",
                        "id=\"$1\"; case \"$id\" in *.desktop) ;; *) id=\"$id.desktop\" ;; esac; "
                            + "dirs=\"${XDG_DATA_HOME:-$HOME/.local/share}:${XDG_DATA_DIRS:-/usr/local/share:/usr/share}\"; "
                            + "IFS=:; for d in $dirs; do f=\"$d/applications/$id\"; "
                            + "if [ -f \"$f\" ]; then setsid -f ryoku-app editor -- \"$f\" >/dev/null 2>&1 </dev/null; exit 0; fi; "
                            + "done; echo 'DESKTOP ENTRY COULD NOT BE LOCATED' >&2; exit 1",
                        "sh",
                        page.selectedAppId
                    ], "DESKTOP ENTRY OPENED")
                }
            }

            GridLayout {
                Layout.fillWidth: true
                columns: 4
                rowSpacing: 8
                columnSpacing: 8

                Repeater {
                    model: [
                        { role: "terminal", label: "Set terminal" },
                        { role: "browser", label: "Set browser" },
                        { role: "files", label: "Set files" },
                        { role: "editor", label: "Set editor" }
                    ]

                    SettingsButton {
                        required property var modelData

                        shell: page.shell
                        Layout.fillWidth: true
                        label: modelData.label
                        enabled: !page.busy
                        filled: page.roleId(modelData.role) === page.selectedAppId
                        accent: shell.uiPalette[1]
                        onClicked: {
                            page.pickerRole = modelData.role
                            page.chooseDefault(page.selectedApp)
                        }
                    }
                }
            }
        }

        SettingsCard {
            shell: page.shell
            Layout.fillWidth: true
            title: "Autostart"
            accent: shell.uiPalette[3]

            Text {
                visible: (page.backendState.autostart || []).length === 0
                Layout.fillWidth: true
                text: "NO ENABLED USER AUTOSTART ENTRIES"
                color: shell.dim
                font.family: shell.fontFamily
                font.pixelSize: Math.round(8 * shell.fontScale)
                font.weight: Font.Black
                horizontalAlignment: Text.AlignHCenter
            }

            GridLayout {
                visible: (page.backendState.autostart || []).length > 0
                Layout.fillWidth: true
                columns: 2
                rowSpacing: 8
                columnSpacing: 8

                Repeater {
                    model: page.backendState.autostart || []

                    Rectangle {
                        id: autostartRow
                        required property string modelData

                        property var application: page.entryForId(modelData)

                        Layout.fillWidth: true
                        Layout.preferredHeight: 50
                        color: shell.backgroundAlt
                        border.width: shell.borderWidth
                        border.color: shell.border
                        radius: shell.cardRadius

                        RowLayout {
                            anchors {
                                fill: parent
                                leftMargin: 10
                                rightMargin: 8
                            }
                            spacing: 9

                            IconImage {
                                Layout.preferredWidth: 27
                                Layout.preferredHeight: 27
                                source: autostartRow.application
                                    ? Quickshell.iconPath(
                                        autostartRow.application.icon,
                                        "application-x-executable"
                                    )
                                    : Quickshell.iconPath(
                                        "application-x-executable",
                                        "application-x-executable"
                                    )
                            }

                            Text {
                                Layout.fillWidth: true
                                text: autostartRow.application
                                    ? autostartRow.application.name
                                    : autostartRow.modelData
                                color: shell.text
                                font.family: shell.fontFamily
                                font.pixelSize: Math.round(9 * shell.fontScale)
                                font.weight: Font.Black
                                elide: Text.ElideRight
                            }

                            SettingsButton {
                                shell: page.shell
                                implicitWidth: 84
                                implicitHeight: 30
                                label: "Disable"
                                danger: true
                                enabled: !page.busy
                                onClicked: page.toggleAutostart(autostartRow.modelData)
                            }
                        }
                    }
                }
            }
        }
    }
}
