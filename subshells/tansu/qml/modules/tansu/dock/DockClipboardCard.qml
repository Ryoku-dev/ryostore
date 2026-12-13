import QtQuick
import Quickshell
import shell.services as Ryoku
import "../../common/functions/Extras.js" as X
import "../../../services"
import "../../common"
import "../../common/widgets"

// The dock's Clipboard key (Dock.qml): the last copies, newest first. Click one to put
// it back on the clipboard (the card then closes); the x deletes it from the history.
// Same history the launcher's "clip" search shows (cliphist + wl-clipboard; the shell
// already keeps `wl-paste --watch cliphist store` running, see ExtrasSource.qml).
DockCard {
    id: root

    signal closeRequested()
    // Open the full history in the launcher.
    signal moreRequested()

    property var entries: []
    property bool missing: false

    readonly property int shownMax: 8
    readonly property real rowH: 40
    readonly property real listW: 360

    contentWidth: root.listW
    contentHeight: header.height + 12 + Math.max(1, Math.min(root.entries.length, root.shownMax)) * (root.rowH + 3)
        + (root.entries.length > root.shownMax ? 34 : 0)

    // Reads the history each time the card opens.
    onOpenChanged: {
        if (root.open)
            root.refresh()
    }

    // Ryoku: the history is Ryoku's (Ryoku.Clipboard, the daemon's clipboard topic), shaped
    // like the cliphist rows this card reads; copy and delete go back through it.
    function refresh() {
        root.missing = false
        root.entries = Ryoku.Clipboard.entries.map(e => ({
            id: e.id,
            image: e.kind !== "text",
            preview: e.kind === "text" ? String(e.preview || "")
                : "[[ binary data " + (e.mime || "") + (e.w ? " " + e.w + "x" + e.h : "") + " ]]",
            line: ""
        }))
    }

    Connections {
        target: Ryoku.Clipboard
        enabled: root.open
        function onEntriesChanged() {
            root.refresh()
        }
    }

    function copyEntry(entry) {
        Ryoku.Clipboard.copy(entry.id)
        root.closeRequested()
    }

    function deleteEntry(entry) {
        Ryoku.Clipboard.del(entry.id)
        root.entries = root.entries.filter(e => e.id !== entry.id)
    }

    Row {
        id: header
        x: root.pad
        y: root.pad
        spacing: 9

        Rectangle {
            anchors.verticalCenter: parent.verticalCenter
            width: 13
            height: 13
            radius: 4
            rotation: 45
            color: mt.accentMint
            border.width: 2
            border.color: mt.line
        }

        Text {
            anchors.verticalCenter: parent.verticalCenter
            text: "Clipboard"
            color: mt.ink
            font.family: mt.fontFamily
            font.pixelSize: 17
            font.weight: Font.ExtraBold
            font.styleName: mt.fontStyleBold
        }
    }

    Text {
        visible: root.entries.length === 0
        x: root.pad
        y: root.pad + header.height + 12
        width: root.listW
        wrapMode: Text.WordWrap
        text: root.missing
            ? "Needs cliphist and wl-clipboard installed."
            : "Nothing copied yet."
        color: mt.inkSub
        font.family: mt.fontFamily
        font.pixelSize: 14
        font.weight: Font.Bold
    }

    Column {
        x: root.pad
        y: root.pad + header.height + 12
        width: root.listW
        spacing: 3

        Repeater {
            model: root.entries.slice(0, root.shownMax)

            delegate: Item {
                id: row
                required property var modelData

                width: root.listW
                height: root.rowH

                Rectangle {
                    anchors.fill: parent
                    radius: 10
                    color: area.containsMouse
                        ? Qt.rgba(mt.accentCyan.r, mt.accentCyan.g, mt.accentCyan.b, area.pressed ? 0.34 : 0.2)
                        : "transparent"
                    antialiasing: true

                    Behavior on color {
                        ColorAnimation { duration: 90 }
                    }
                }

                MaterialIcon {
                    x: 10
                    anchors.verticalCenter: parent.verticalCenter
                    name: row.modelData.image ? "image" : "notes"
                    size: 20
                }

                Text {
                    x: 40
                    anchors.verticalCenter: parent.verticalCenter
                    width: root.listW - 40 - 44
                    elide: Text.ElideRight
                    maximumLineCount: 1
                    text: row.modelData.image ? X.imageLabel(row.modelData.preview) : row.modelData.preview.replace(/\s+/g, " ").trim()
                    color: mt.ink
                    font.family: mt.fontFamily
                    font.pixelSize: 14
                    font.weight: Font.Bold
                }

                MouseArea {
                    id: area
                    anchors.fill: parent
                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor
                    onClicked: root.copyEntry(row.modelData)
                }

                // Delete from the history. After the row's own MouseArea so it takes its click.
                Rectangle {
                    x: root.listW - width - 8
                    anchors.verticalCenter: parent.verticalCenter
                    width: 26
                    height: 26
                    radius: 8
                    color: mt.surface
                    border.width: 2
                    border.color: delArea.containsMouse ? "#e0575b" : mt.line
                    opacity: area.containsMouse || delArea.containsMouse ? 1 : 0
                    visible: opacity > 0.01
                    antialiasing: true

                    Behavior on opacity {
                        NumberAnimation { duration: 110 }
                    }

                    MaterialIcon {
                        anchors.centerIn: parent
                        name: "delete"
                        size: 16
                        weight: 700
                    }

                    MouseArea {
                        id: delArea
                        anchors.fill: parent
                        hoverEnabled: true
                        cursorShape: Qt.PointingHandCursor
                        onClicked: root.deleteEntry(row.modelData)
                    }
                }
            }
        }

        // More than fits: open the whole history in the launcher.
        Item {
            visible: root.entries.length > root.shownMax
            width: root.listW
            height: 34

            DockButton {
                anchors.centerIn: parent
                height: 30
                icon: "search"
                label: "More in search"
                fontSize: 13
                iconSize: 18
                onClicked: root.moreRequested()
            }
        }
    }
}
