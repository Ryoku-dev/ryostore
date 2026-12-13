import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Wayland
import shell.services as Ryoku
import Ryoku.Ui.Singletons as Ui

// CHROMA's clipboard manager (upstream ClipboardPanel.qml) on Ryoku's
// clipboard route (Super+V). The clipboard part (components/clipboard/
// chroma-clipboard) loads it only while it is open. What changed against
// upstream:
// - History comes from Ryoku's clipboard (shell.services Clipboard, the
//   daemon's `clipboard` topic, newest first) instead of chroma-clipboardctl,
//   cliphist and wl-paste watchers: no backend script, no watcher processes,
//   no 1.3 s refresh poll. The list rebuilds when Ryoku streams a change.
//   Restore, delete and clear are Ryoku's clipboard.copy/delete/clear calls.
// - The preview pane shows what Ryoku's entries carry: a text entry's
//   200-character preview (Ryoku keeps the full text out of its frame) and a
//   picture's thumbnail file.
// - Ryoku has no synthetic paste (Wayland gives the shell no way to type
//   into another window), so PASTE / Enter restores the entry and closes the
//   panel; the user pastes with Ctrl+V. Upstream's hyprctl send-paste is gone.
// - Private mode: Ryoku's daemon records the selection itself and has no pause
//   setting, so CHROMA's private toggle (still clipboardPrivate in CHROMA's
//   settings) hides the history in this panel instead of pausing capture.
// - The limit (clipboardLimit) caps how many entries the panel lists, as
//   upstream's list call did; Ryoku keeps up to 100.
// - With Ryoku's "find pictures by the text in them" on, search also matches
//   the words read from pictures (Clipboard.words), as Ryoku's own palette does.
// - One window on the output Ryoku asked for (upstream: a Variants copy per
//   screen, shown on the bar's output); the lists' ids are then reachable
//   from the functions above them.
// - Text uses shell.fontFamily so Ryoku style follows the desktop font.
Scope {
    id: component

    required property var shell
    required property var settings

    property string query: ""
    property var entries: []
    property var inspectedEntry: ({})
    // Words Ryoku read from pictures, by entry id (empty unless the user turned
    // reading on in Ryoku's clipboard settings).
    property var words: ({})
    // Ryoku's clipboard lives in its daemon; it is there while the bus is.
    readonly property bool dependenciesReady: Ui.Bus.connected
    property bool clearArmed: false
    property string statusMessage: "INITIALISING CLIPBOARD CHANNEL"

    // The output Ryoku opened the panel on (upstream: the bar's output).
    readonly property string targetMonitor:
        component.shell.monitor || component.shell.resolvedBarMonitor

    function selectedEntry() {
        if (
            clipboardList.currentIndex < 0
            || clipboardList.currentIndex >= entries.length
        ) {
            return null
        }

        return entries[clipboardList.currentIndex]
    }

    // One Ryoku entry in the shape upstream's list call returned:
    // {id, preview, kind, mime, detail}, plus Ryoku's thumbnail and star.
    function entryFor(source) {
        var image = source.kind === "image"
        var size = source.w && source.h ? source.w + "x" + source.h : ""
        var preview = image
            ? "[[ binary data " + (source.mime || "image") + " " + size + " ]]"
            : source.kind === "binary"
                ? "[[ binary data " + (source.mime || "") + " " + (source.size || 0) + " B ]]"
                : (source.preview || "")

        return {
            id: String(source.id),
            entryId: Number(source.id),
            preview: preview,
            kind: image ? "image" : "text",
            mime: source.mime || "text/plain",
            detail: image ? (size || "IMAGE ENTRY") : "TEXT ENTRY",
            thumb: source.thumb || "",
            starred: source.starred === true
        }
    }

    function refresh() {
        var source = Ryoku.Clipboard.entries || []
        var needle = query.toLowerCase()
        var limit = Math.max(1, Math.min(200, settings.clipboardLimit))
        var results = []
        var kept = selectedEntry()

        if (!settings.clipboardPrivate) {
            for (var index = 0; index < source.length; index++) {
                if (!source[index] || source[index].id === undefined) {
                    continue
                }

                var entry = entryFor(source[index])

                if (
                    needle.length > 0
                    && entry.preview.toLowerCase().indexOf(needle) < 0
                    && entry.id.indexOf(needle) < 0
                    && String(words[entry.id] || "").toLowerCase().indexOf(needle) < 0
                ) {
                    continue
                }

                results.push(entry)

                if (results.length >= limit) {
                    break
                }
            }
        }

        entries = results

        // Refresh now runs when the history changes, not on a timer, so the
        // selection stays on its entry instead of jumping back to the top.
        var current = results.length > 0 ? 0 : -1
        for (var keep = 0; kept && keep < results.length; keep++) {
            if (results[keep].id === kept.id) {
                current = keep
                break
            }
        }

        clipboardList.currentIndex = current
        statusMessage = !dependenciesReady
            ? "RYOKU CLIPBOARD SERVICE IS NOT CONNECTED"
            : settings.clipboardPrivate
                ? "PRIVATE MODE ENABLED // HISTORY HIDDEN"
                : results.length + " CLIPBOARD ENTRIES INDEXED"
        inspectCurrent()
    }

    function inspectCurrent() {
        var entry = selectedEntry()

        if (!entry) {
            inspectedEntry = ({})
            return
        }

        inspectedEntry = entry.kind === "image"
            ? {
                ok: true,
                id: entry.id,
                kind: "image",
                path: entry.thumb.length > 0 ? "file://" + entry.thumb : "",
                text: ""
            }
            : {
                ok: true,
                id: entry.id,
                kind: "text",
                path: "",
                text: entry.preview
            }
    }

    function fetchWords() {
        Ryoku.Clipboard.words(function(map) {
            component.words = map
            component.refresh()
        })
    }

    function moveSelection(delta) {
        if (clipboardList.count <= 0) {
            return
        }

        var next = clipboardList.currentIndex + delta

        if (next < 0) {
            next = clipboardList.count - 1
        } else if (next >= clipboardList.count) {
            next = 0
        }

        clipboardList.currentIndex = next
        clipboardList.positionViewAtIndex(next, ListView.Contain)
    }

    // Ryoku re-sets the Wayland selection to the entry and promotes it to the
    // front. There is no synthetic paste: with pasteAfter the panel closes so
    // the user pastes into the window underneath with Ctrl+V.
    function restoreEntry(pasteAfter) {
        var entry = selectedEntry()

        if (!entry) {
            return
        }

        Ryoku.Clipboard.copy(entry.entryId)
        statusMessage = "CLIPBOARD ENTRY RESTORED"

        if (pasteAfter) {
            component.shell.clipboardOpen = false
        }
    }

    function deleteCurrent() {
        var entry = selectedEntry()

        if (!entry) {
            return
        }

        // A starred entry (starred in Ryoku's own palette) is protected; drop
        // the star first so the delete goes through, as CHROMA has no stars.
        if (entry.starred) {
            Ryoku.Clipboard.star(entry.entryId, false)
        }

        Ryoku.Clipboard.del(entry.entryId)
        statusMessage = "CLIPBOARD ENTRY DELETED"
    }

    function requestClear() {
        if (!clearArmed) {
            clearArmed = true
            clearArmTimer.restart()
            statusMessage = "PRESS CLEAR AGAIN TO WIPE HISTORY"
            return
        }

        clearArmed = false
        // Ryoku's clear keeps entries starred in its own palette.
        Ryoku.Clipboard.clear()
        statusMessage = "CLIPBOARD HISTORY CLEARED"
    }

    function togglePrivate() {
        settings.clipboardPrivate = !settings.clipboardPrivate
        settings.scheduleSave()
        refresh()

        statusMessage = settings.clipboardPrivate
            ? "PRIVATE MODE ENABLED // HISTORY HIDDEN"
            : "PRIVATE MODE DISABLED // HISTORY SHOWN"
    }

    Connections {
        target: Ryoku.Clipboard

        function onEntriesChanged() {
            component.refresh()
            wordsTimer.restart()
        }
    }

    Connections {
        target: Ui.Bus

        function onConnectedChanged() {
            component.refresh()
        }
    }

    Timer {
        id: clearArmTimer
        interval: 4200
        repeat: false
        onTriggered: component.clearArmed = false
    }

    Timer {
        id: searchTimer
        interval: 140
        repeat: false
        onTriggered: component.refresh()
    }

    // Ryoku's picture reader stays up two minutes past the last wake; keep it
    // awake while the panel is open, as Ryoku's own palette does.
    Timer {
        interval: 60000
        repeat: true
        running: component.shell.clipboardOpen
        onTriggered: Ryoku.Clipboard.wake()
    }

    Timer {
        id: wordsTimer
        interval: 250
        repeat: false
        onTriggered: component.fetchWords()
    }

    Timer {
        id: focusTimer
        interval: 45
        repeat: false
        onTriggered: {
            searchInput.forceActiveFocus()
            searchInput.selectAll()
        }
    }

    Connections {
        target: component.shell

        function onClipboardOpenChanged() {
            if (component.shell.clipboardOpen) {
                component.query = ""
                searchInput.text = ""
                component.refresh()
                focusTimer.restart()
            }
        }
    }

    Connections {
        target: component.settings

        function onClipboardPrivateChanged() {
            component.refresh()
        }

        function onClipboardLimitChanged() {
            component.refresh()
        }
    }

    ScriptModel {
        id: clipboardModel
        values: component.entries
    }

    PanelWindow {
        id: clipboardWindow

        screen: component.shell.screenFor(component.targetMonitor)
        visible: component.shell.clipboardOpen

        anchors {
            top: true
            bottom: true
            left: true
            right: true
        }

        exclusiveZone: 0
        aboveWindows: true
        focusable: component.shell.clipboardOpen
        color: "transparent"

        WlrLayershell.namespace: "chroma-clipboard"
        WlrLayershell.keyboardFocus:
            component.shell.clipboardOpen
                ? WlrKeyboardFocus.Exclusive
                : WlrKeyboardFocus.None

        Rectangle {
            anchors.fill: parent
            color: "#44000000"

            MouseArea {
                anchors.fill: parent
                onClicked: component.shell.clipboardOpen = false
            }
        }

        Rectangle {
            id: panel

            width: Math.min(980, clipboardWindow.width - 80)
            height: Math.min(660, clipboardWindow.height - 110)

            anchors.centerIn: parent

            color: component.shell.backgroundAlt
            border.width: component.shell.borderWidth
            border.color: searchInput.activeFocus
                ? component.shell.uiPalette[4]
                : component.shell.border
            radius: component.shell.panelRadius
            clip: true

            Rectangle {
                x: component.shell.panelRadius > 4
                    ? Math.max(8, Math.round(component.shell.panelRadius * 0.6))
                    : 0
                y: component.shell.panelRadius > 4
                    ? Math.max(9, Math.round(component.shell.panelRadius * 0.7))
                    : 0
                width: 4
                height: component.shell.panelRadius > 4
                    ? panel.height - y * 2
                    : panel.height
                radius: component.shell.panelRadius > 4 ? 2 : 0
                color: component.shell.uiPalette[4]
            }

            ColumnLayout {
                anchors {
                    fill: parent
                    margins: 18
                    leftMargin: component.shell.panelRadius > 4 ? 34 : 22
                }
                spacing: 12

                RowLayout {
                    Layout.fillWidth: true
                    spacing: 12

                    Rectangle {
                        Layout.preferredWidth: 42
                        Layout.preferredHeight: 42
                        color: component.shell.uiPalette[4]
                        radius: component.shell.controlRadius

                        Text {
                            anchors.centerIn: parent
                            text: "󰅌"
                            color: component.shell.ink
                            // Nerd Font glyph: stays in CHROMA's icon face.
                            font.family: "JetBrainsMono Nerd Font"
                            font.pixelSize: Math.round(20 * component.shell.fontScale)
                            font.weight: Font.Black
                        }
                    }

                    ColumnLayout {
                        Layout.fillWidth: true
                        spacing: 2

                        Text {
                            text: "CHROMA//CLIPBOARD"
                            color: component.shell.textStrong
                            font.family: component.shell.fontFamily
                            font.pixelSize: Math.round(16 * component.shell.fontScale)
                            font.weight: Font.Black
                            font.letterSpacing: 1
                        }

                        Text {
                            text: component.statusMessage
                            color: component.settings.clipboardPrivate
                                ? component.shell.warning
                                : component.shell.muted
                            font.family: component.shell.fontFamily
                            font.pixelSize: Math.round(7 * component.shell.fontScale)
                            font.weight: Font.Bold
                            font.letterSpacing: 0.8
                            elide: Text.ElideRight
                            Layout.fillWidth: true
                        }
                    }

                    Rectangle {
                        Layout.preferredWidth: 126
                        Layout.preferredHeight: 38
                        color: component.settings.clipboardPrivate
                            ? component.shell.warning
                            : component.shell.surface
                        border.width: component.shell.borderWidth
                        border.color: component.settings.clipboardPrivate
                            ? component.shell.warning
                            : component.shell.border
                        radius: component.shell.controlRadius

                        Text {
                            anchors.centerIn: parent
                            text: component.settings.clipboardPrivate
                                ? "PRIVATE // ON"
                                : "PRIVATE // OFF"
                            color: component.settings.clipboardPrivate
                                ? component.shell.ink
                                : component.shell.text
                            font.family: component.shell.fontFamily
                            font.pixelSize: Math.round(8 * component.shell.fontScale)
                            font.weight: Font.Black
                        }

                        MouseArea {
                            anchors.fill: parent
                            cursorShape: Qt.PointingHandCursor
                            onClicked: component.togglePrivate()
                        }
                    }

                    Rectangle {
                        Layout.preferredWidth: 42
                        Layout.preferredHeight: 38
                        color: closeMouse.containsMouse
                            ? component.shell.error
                            : component.shell.surface
                        border.width: component.shell.borderWidth
                        border.color: closeMouse.containsMouse
                            ? component.shell.error
                            : component.shell.border
                        radius: component.shell.controlRadius

                        Text {
                            anchors.centerIn: parent
                            text: "×"
                            color: closeMouse.containsMouse
                                ? component.shell.ink
                                : component.shell.text
                            font.pixelSize: Math.round(22 * component.shell.fontScale)
                            font.weight: Font.Black
                        }

                        MouseArea {
                            id: closeMouse
                            anchors.fill: parent
                            hoverEnabled: true
                            cursorShape: Qt.PointingHandCursor
                            onClicked: component.shell.clipboardOpen = false
                        }
                    }
                }

                Rectangle {
                    Layout.fillWidth: true
                    Layout.preferredHeight: 48
                    color: component.shell.surface
                    border.width: component.shell.borderWidth
                    border.color: searchInput.activeFocus
                        ? component.shell.uiPalette[4]
                        : component.shell.border
                    radius: component.shell.controlRadius

                    RowLayout {
                        anchors {
                            fill: parent
                            leftMargin: 14
                            rightMargin: 14
                        }
                        spacing: 10

                        Text {
                            text: "⌕"
                            color: component.shell.uiPalette[4]
                            font.pixelSize: Math.round(20 * component.shell.fontScale)
                            font.weight: Font.Black
                        }

                        TextInput {
                            id: searchInput

                            Layout.fillWidth: true
                            color: component.shell.text
                            selectionColor: component.shell.uiPalette[4]
                            selectedTextColor: component.shell.ink
                            clip: true

                            font.family: component.shell.fontFamily
                            font.pixelSize: Math.round(11 * component.shell.fontScale)
                            font.weight: Font.Bold

                            onTextChanged: {
                                component.query = text
                                searchTimer.restart()
                            }

                            Keys.onPressed: function(event) {
                                if (event.key === Qt.Key_Escape) {
                                    component.shell.clipboardOpen = false
                                    event.accepted = true
                                } else if (event.key === Qt.Key_Up) {
                                    component.moveSelection(-1)
                                    event.accepted = true
                                } else if (event.key === Qt.Key_Down) {
                                    component.moveSelection(1)
                                    event.accepted = true
                                } else if (
                                    event.key === Qt.Key_Return
                                    || event.key === Qt.Key_Enter
                                ) {
                                    component.restoreEntry(
                                        (event.modifiers & Qt.ControlModifier) === 0
                                    )
                                    event.accepted = true
                                } else if (
                                    event.key === Qt.Key_Delete
                                    && text.length === 0
                                ) {
                                    component.deleteCurrent()
                                    event.accepted = true
                                }
                            }
                        }

                        Text {
                            visible: searchInput.text.length === 0
                            text: "SEARCH TEXT OR IMAGE HISTORY"
                            color: component.shell.dim
                            font.family: component.shell.fontFamily
                            font.pixelSize: Math.round(8 * component.shell.fontScale)
                            font.weight: Font.Bold
                        }
                    }
                }

                RowLayout {
                    Layout.fillWidth: true
                    Layout.fillHeight: true
                    spacing: 12

                    Rectangle {
                        Layout.fillWidth: true
                        Layout.fillHeight: true
                        Layout.preferredWidth: 5
                        color: component.shell.surface
                        border.width: component.shell.borderWidth
                        border.color: component.shell.border
                        radius: component.shell.cardRadius
                        clip: true

                        ListView {
                            id: clipboardList
                            anchors.fill: parent
                            anchors.margins: 8
                            spacing: 6
                            clip: true
                            model: clipboardModel
                            currentIndex: -1

                            onCurrentIndexChanged: component.inspectCurrent()

                            delegate: Rectangle {
                                id: entryRow

                                required property var modelData
                                property var entry: modelData

                                width: ListView.view.width
                                height: 68
                                color: ListView.isCurrentItem
                                    ? component.shell.surfaceHover
                                    : entryMouse.containsMouse
                                        ? component.shell.surfaceAlt
                                        : component.shell.backgroundAlt
                                border.width: component.shell.borderWidth
                                border.color: ListView.isCurrentItem
                                    ? component.shell.uiPalette[index % component.shell.uiPalette.length]
                                    : component.shell.border
                                radius: component.shell.cardRadius

                                RowLayout {
                                    anchors {
                                        fill: parent
                                        margins: 10
                                    }
                                    spacing: 10

                                    Rectangle {
                                        Layout.preferredWidth: 42
                                        Layout.preferredHeight: 42
                                        color: entryRow.entry.kind === "image"
                                            ? component.shell.uiPalette[5]
                                            : component.shell.uiPalette[3]
                                        radius: component.shell.controlRadius

                                        Text {
                                            anchors.centerIn: parent
                                            text: entryRow.entry.kind === "image"
                                                ? "IMG"
                                                : "TXT"
                                            color: component.shell.ink
                                            font.family: component.shell.fontFamily
                                            font.pixelSize: Math.round(8 * component.shell.fontScale)
                                            font.weight: Font.Black
                                        }
                                    }

                                    ColumnLayout {
                                        Layout.fillWidth: true
                                        spacing: 3

                                        Text {
                                            Layout.fillWidth: true
                                            text: entryRow.entry.kind === "image"
                                                ? entryRow.entry.detail
                                                : entryRow.entry.preview
                                            color: component.shell.text
                                            font.family: component.shell.fontFamily
                                            font.pixelSize: Math.round(9 * component.shell.fontScale)
                                            font.weight: Font.Bold
                                            elide: Text.ElideRight
                                        }

                                        Text {
                                            Layout.fillWidth: true
                                            text: "ENTRY " + entryRow.entry.id
                                                + " // " + entryRow.entry.mime.toUpperCase()
                                            color: component.shell.muted
                                            font.family: component.shell.fontFamily
                                            font.pixelSize: Math.round(7 * component.shell.fontScale)
                                            font.weight: Font.Bold
                                            elide: Text.ElideRight
                                        }
                                    }
                                }

                                MouseArea {
                                    id: entryMouse
                                    anchors.fill: parent
                                    hoverEnabled: true
                                    cursorShape: Qt.PointingHandCursor
                                    onClicked: clipboardList.currentIndex = index
                                    onDoubleClicked: {
                                        clipboardList.currentIndex = index
                                        component.restoreEntry(true)
                                    }
                                }
                            }
                        }

                        ColumnLayout {
                            anchors.centerIn: parent
                            visible: component.entries.length === 0
                            spacing: 8

                            Text {
                                Layout.alignment: Qt.AlignHCenter
                                text: component.dependenciesReady ? "󰅇" : "!"
                                color: component.shell.uiPalette[4]
                                // Nerd Font glyph: stays in CHROMA's icon face.
                                font.family: "JetBrainsMono Nerd Font"
                                font.pixelSize: 34
                                font.weight: Font.Black
                            }

                            Text {
                                Layout.alignment: Qt.AlignHCenter
                                text: !component.dependenciesReady
                                    ? "CLIPBOARD TOOLS UNAVAILABLE"
                                    : component.settings.clipboardPrivate
                                        ? "PRIVATE MODE // HISTORY HIDDEN"
                                        : "NO CLIPBOARD ENTRIES"
                                color: component.shell.text
                                font.family: component.shell.fontFamily
                                font.pixelSize: Math.round(10 * component.shell.fontScale)
                                font.weight: Font.Black
                            }
                        }
                    }

                    Rectangle {
                        Layout.fillWidth: true
                        Layout.fillHeight: true
                        Layout.preferredWidth: 4
                        color: component.shell.surface
                        border.width: component.shell.borderWidth
                        border.color: component.shell.border
                        radius: component.shell.cardRadius
                        clip: true

                        ColumnLayout {
                            anchors {
                                fill: parent
                                margins: 14
                            }
                            spacing: 10

                            RowLayout {
                                Layout.fillWidth: true

                                Text {
                                    Layout.fillWidth: true
                                    text: "ENTRY PREVIEW"
                                    color: component.shell.textStrong
                                    font.family: component.shell.fontFamily
                                    font.pixelSize: Math.round(10 * component.shell.fontScale)
                                    font.weight: Font.Black
                                    font.letterSpacing: 1
                                }

                                Text {
                                    text: component.selectedEntry()
                                        ? "#" + component.selectedEntry().id
                                        : "—"
                                    color: component.shell.uiPalette[4]
                                    font.family: component.shell.fontFamily
                                    font.pixelSize: Math.round(8 * component.shell.fontScale)
                                    font.weight: Font.Black
                                }
                            }

                            Rectangle {
                                Layout.fillWidth: true
                                Layout.fillHeight: true
                                color: component.shell.backgroundAlt
                                border.width: component.shell.borderWidth
                                border.color: component.shell.border
                                radius: component.shell.cardRadius
                                clip: true

                                Image {
                                    anchors {
                                        fill: parent
                                        margins: 12
                                    }
                                    visible: component.inspectedEntry.kind === "image"
                                    source: component.inspectedEntry.path || ""
                                    fillMode: Image.PreserveAspectFit
                                    asynchronous: true
                                    cache: false
                                }

                                Flickable {
                                    anchors {
                                        fill: parent
                                        margins: 12
                                    }
                                    visible: component.inspectedEntry.kind === "text"
                                    contentWidth: width
                                    contentHeight: previewText.implicitHeight
                                    clip: true

                                    Text {
                                        id: previewText
                                        width: parent.width
                                        text: component.inspectedEntry.text || ""
                                        color: component.shell.text
                                        wrapMode: Text.WrapAnywhere
                                        font.family: component.shell.fontFamily
                                        font.pixelSize: Math.round(9 * component.shell.fontScale)
                                        font.weight: Font.Medium
                                    }
                                }

                                Text {
                                    anchors.centerIn: parent
                                    visible: !component.inspectedEntry.kind
                                    text: "SELECT AN ENTRY"
                                    color: component.shell.dim
                                    font.family: component.shell.fontFamily
                                    font.pixelSize: Math.round(9 * component.shell.fontScale)
                                    font.weight: Font.Black
                                }
                            }
                        }
                    }
                }

                RowLayout {
                    Layout.fillWidth: true
                    spacing: 8

                    Text {
                        Layout.fillWidth: true
                        // Ryoku has no synthetic paste: Enter restores and closes, Ctrl+V pastes.
                        text: "ENTER RESTORE + CLOSE, THEN CTRL+V  //  CTRL+ENTER COPY  //  DELETE REMOVE  //  ESC CLOSE"
                        color: component.shell.dim
                        font.family: component.shell.fontFamily
                        font.pixelSize: Math.round(7 * component.shell.fontScale)
                        font.weight: Font.Bold
                        elide: Text.ElideRight
                    }

                    Rectangle {
                        Layout.preferredWidth: 86
                        Layout.preferredHeight: 36
                        color: copyMouse.containsMouse
                            ? component.shell.uiPalette[3]
                            : component.shell.surface
                        border.width: component.shell.borderWidth
                        border.color: copyMouse.containsMouse
                            ? component.shell.uiPalette[3]
                            : component.shell.border
                        radius: component.shell.controlRadius

                        Text {
                            anchors.centerIn: parent
                            text: "COPY"
                            color: copyMouse.containsMouse
                                ? component.shell.ink
                                : component.shell.text
                            font.family: component.shell.fontFamily
                            font.pixelSize: Math.round(8 * component.shell.fontScale)
                            font.weight: Font.Black
                        }

                        MouseArea {
                            id: copyMouse
                            anchors.fill: parent
                            hoverEnabled: true
                            cursorShape: Qt.PointingHandCursor
                            onClicked: component.restoreEntry(false)
                        }
                    }

                    Rectangle {
                        Layout.preferredWidth: 86
                        Layout.preferredHeight: 36
                        color: pasteMouse.containsMouse
                            ? component.shell.uiPalette[4]
                            : component.shell.surface
                        border.width: component.shell.borderWidth
                        border.color: pasteMouse.containsMouse
                            ? component.shell.uiPalette[4]
                            : component.shell.border
                        radius: component.shell.controlRadius

                        Text {
                            anchors.centerIn: parent
                            // restores and closes; Ryoku has no synthetic paste
                            text: "COPY+CLOSE"
                            color: pasteMouse.containsMouse
                                ? component.shell.ink
                                : component.shell.text
                            font.family: component.shell.fontFamily
                            font.pixelSize: Math.round(8 * component.shell.fontScale)
                            font.weight: Font.Black
                        }

                        MouseArea {
                            id: pasteMouse
                            anchors.fill: parent
                            hoverEnabled: true
                            cursorShape: Qt.PointingHandCursor
                            onClicked: component.restoreEntry(true)
                        }
                    }

                    Rectangle {
                        Layout.preferredWidth: 86
                        Layout.preferredHeight: 36
                        color: deleteMouse.containsMouse
                            ? component.shell.error
                            : component.shell.surface
                        border.width: component.shell.borderWidth
                        border.color: deleteMouse.containsMouse
                            ? component.shell.error
                            : component.shell.border
                        radius: component.shell.controlRadius

                        Text {
                            anchors.centerIn: parent
                            text: "DELETE"
                            color: deleteMouse.containsMouse
                                ? component.shell.ink
                                : component.shell.text
                            font.family: component.shell.fontFamily
                            font.pixelSize: Math.round(8 * component.shell.fontScale)
                            font.weight: Font.Black
                        }

                        MouseArea {
                            id: deleteMouse
                            anchors.fill: parent
                            hoverEnabled: true
                            cursorShape: Qt.PointingHandCursor
                            onClicked: component.deleteCurrent()
                        }
                    }

                    Rectangle {
                        Layout.preferredWidth: 106
                        Layout.preferredHeight: 36
                        color: component.clearArmed
                            ? component.shell.error
                            : clearMouse.containsMouse
                                ? component.shell.warning
                                : component.shell.surface
                        border.width: component.shell.borderWidth
                        border.color: component.clearArmed
                            ? component.shell.error
                            : clearMouse.containsMouse
                                ? component.shell.warning
                                : component.shell.border
                        radius: component.shell.controlRadius

                        Text {
                            anchors.centerIn: parent
                            text: component.clearArmed ? "CONFIRM" : "CLEAR ALL"
                            color: component.clearArmed || clearMouse.containsMouse
                                ? component.shell.ink
                                : component.shell.text
                            font.family: component.shell.fontFamily
                            font.pixelSize: Math.round(8 * component.shell.fontScale)
                            font.weight: Font.Black
                        }

                        MouseArea {
                            id: clearMouse
                            anchors.fill: parent
                            hoverEnabled: true
                            cursorShape: Qt.PointingHandCursor
                            onClicked: component.requestClear()
                        }
                    }
                }
            }
        }
    }

    // The panel is built when it opens: run upstream's open-time reset, and
    // wake Ryoku's picture reader for the time it is on screen.
    Component.onCompleted: {
        searchInput.text = ""
        component.query = ""
        component.refresh()
        Ryoku.Clipboard.wake()
        component.fetchWords()
        focusTimer.restart()
    }

    Component.onDestruction: Ryoku.Clipboard.wake()
}
