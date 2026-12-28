pragma ComponentBehavior: Bound

import QtQuick
import inir.services
import inir.modules.common.functions
import inir.modules.ansi.style

// The log of what came in, newest first. The one under the cursor opens in place.
Pane {
    id: root
    readonly property var log: Array.from(Notifications.list ?? []).slice().sort((a, b) => b.time - a.time)
    readonly property var here: root.log[list.currentIndex] ?? null
    status: Notifications.silent ? Translation.tr("Silenced") : root.log.length > 0 ? String(root.log.length) : ""
    wants: Math.min(19, root.log.length * 2 + 1)
    empty: root.log.length === 0 ? Translation.tr("No notifications") : ""
    drawing: "bell"
    hints: "⏎ " + Translation.tr("Open") + "  x " + Translation.tr("Dismiss") + "  c " + Translation.tr("Clear all") + "  s " + Translation.tr("Mute")
    readonly property bool wanted: root.live && root.visible
    onWantedChanged: if (root.wanted) Notifications.markAllRead()
    Component.onCompleted: { Notifications.ensureInitialized(); if (root.wanted && !root.desk) Notifications.markAllRead() }

    function when(time: real): string {
        const day = 86400000
        const now = DateTime.clock.date
        const at = new Date(time)
        return at.toDateString() === now.toDateString() ? Qt.locale().toString(at, "HH:mm") : now - at < 6 * day ? Translation.locale.toString(at, "ddd HH:mm") : Translation.locale.toString(at, "d MMM")
    }
    function key(event: var): bool {
        switch (event.key) {
        case Qt.Key_X: case Qt.Key_Delete: if (root.here) Notifications.discardNotification(root.here.notificationId); return true
        case Qt.Key_C: Notifications.discardAllNotifications(); return true
        case Qt.Key_S: Notifications.toggleSilent(); return true
        case Qt.Key_Return: case Qt.Key_Enter: if (root.here) { Notifications.open(root.here.notificationId); root.done() } return true
        }
        if (event.key >= Qt.Key_1 && event.key <= Qt.Key_9) {
            const action = root.here?.actions?.[event.key - Qt.Key_1]
            if (!action) return false
            Notifications.attemptInvokeAction(root.here.notificationId, action.identifier)
            return true
        }
        return list.key(event)
    }
    TList {
        id: list
        anchors.fill: parent
        active: root.active
        total: root.log.length
        delegate: THand {
            id: row
            required property int index
            readonly property var note: root.log[row.index] ?? null
            readonly property bool here: list.currentIndex === row.index
            readonly property bool wide: row.here && (root.active || row.over)
            readonly property string body: StringUtils.stripHtmlTags(row.note?.body ?? "").trim()
            width: list.width
            height: texts.height
            acceptedButtons: Qt.LeftButton | Qt.MiddleButton
            onClicked: mouse => {
                if (mouse.button === Qt.MiddleButton) { Notifications.discardNotification(row.note.notificationId); return }
                if (!row.here) { list.currentIndex = row.index; return }
                Notifications.open(row.note.notificationId)
                root.done()
            }
            Accessible.role: Accessible.ListItem
            Accessible.name: (row.note?.appName ?? "") + " " + (row.note?.summary ?? "")
            Rectangle { anchors.fill: parent; color: row.here && root.active ? Tui.cursorRow : row.over ? Tui.hover : "transparent" }
            Rectangle { visible: row.here; width: 2; height: parent.height; color: root.active ? Tui.accent : Tui.line }
            Column {
                id: texts
                x: Tui.cw
                width: parent.width - Tui.cw * 2
                Item {
                    width: parent.width
                    height: Tui.ch
                    TText { id: stamp; say: root.when(row.note?.time ?? 0); color: Tui.dim }
                    TText { id: app; x: stamp.implicitWidth + Tui.cw; width: Math.min(implicitWidth, parent.width * 0.4); say: row.note?.appName ?? ""; color: row.note?.urgency === 2 ? Tui.red : Tui.accent }
                    TText { x: app.x + app.width + Tui.cw; width: parent.width - x; say: row.note?.summary ?? ""; font.bold: true }
                }
                TText {
                    width: parent.width
                    visible: row.body.length > 0
                    say: row.wide ? row.body : row.body.replace(/\s+/g, " ")
                    color: Tui.soft
                    wrapMode: row.wide ? Text.Wrap : Text.NoWrap
                    maximumLineCount: row.wide ? 6 : 1
                }
                Row {
                    visible: row.wide && (row.note?.actions?.length ?? 0) > 0
                    Repeater {
                        model: row.wide ? row.note?.actions ?? [] : []
                        TButton {
                            required property var modelData
                            required property int index
                            raw: true
                            hot: String(index + 1)
                            label: modelData.text
                            focusable: false
                            onClicked: Notifications.attemptInvokeAction(row.note.notificationId, modelData.identifier)
                        }
                    }
                }
            }
        }
    }
}
