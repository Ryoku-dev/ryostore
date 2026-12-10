import QtQuick
import "../lib/search.js" as Search

// The category filter. `mode`: "row" along the search line, "rail" a list with
// counts, "runes" the narrow edge rail.
Item {
    id: root

    property var look
    property var session
    property string mode: "row"

    implicitWidth: loader.item ? loader.item.implicitWidth : 0
    implicitHeight: loader.item ? loader.item.implicitHeight : 0

    Loader {
        id: loader
        sourceComponent: root.mode === "rail" ? rail : root.mode === "runes" ? runes : row
    }

    Component {
        id: row
        Row {
            spacing: root.look.brutal ? 8 : root.look.galdr ? 30 : 38
            Repeater {
                model: Search.CATEGORIES
                Item {
                    id: tab
                    required property var modelData
                    readonly property bool on: root.session.category === modelData.id
                    // Galdr's line grows out from the middle, Shizuka's dot
                    // lands; Brutalismo's plate cuts in
                    property real lit: tab.on ? 1 : 0
                    Behavior on lit {
                        enabled: root.look.lively && !root.look.brutal
                        NumberAnimation { duration: root.look.moveMs; easing.type: root.look.ease }
                    }
                    implicitWidth: label.implicitWidth + (root.look.brutal ? 28 : 0)
                    implicitHeight: root.look.brutal ? 32 : 30
                    Rectangle {
                        anchors.fill: parent
                        visible: root.look.brutal
                        radius: root.look.style.radius
                        color: tab.on ? root.look.accent : "transparent"
                        border.width: tab.on ? 0 : 1
                        border.color: root.look.lineStrong
                    }
                    Text {
                        id: label
                        anchors.horizontalCenter: parent.horizontalCenter
                        y: root.look.brutal ? (parent.height - height) / 2 : 0
                        text: root.look.caps(root.look.t(tab.modelData.label))
                        color: root.look.brutal ? (tab.on ? root.look.accentInk : over.containsMouse ? root.look.text : root.look.muted)
                            : tab.on ? (root.look.galdr ? root.look.accentText : root.look.text)
                            : over.containsMouse ? root.look.text : root.look.muted
                        Behavior on color {
                            enabled: !root.look.brutal
                            ColorAnimation { duration: root.look.hoverMs }
                        }
                        font.family: root.look.galdr ? root.look.display : root.look.ink ? root.look.family : root.look.mono
                        font.weight: root.look.galdr ? Font.DemiBold : root.look.ink && tab.on ? Font.Normal : root.look.bodyWeight
                        font.pixelSize: root.look.galdr ? 17 : root.look.ink ? 11 : 12
                        font.letterSpacing: root.look.galdr ? 2 : root.look.track
                    }
                    Rectangle {
                        visible: root.look.galdr && tab.lit > 0
                        anchors.horizontalCenter: parent.horizontalCenter
                        y: parent.height - 1
                        width: Math.round(parent.width * tab.lit); height: 2
                        color: root.look.accent
                    }
                    Rectangle {
                        visible: root.look.ink && tab.lit > 0
                        anchors { horizontalCenter: parent.horizontalCenter; top: label.bottom; topMargin: 7 }
                        width: 5; height: 5; radius: 3
                        scale: tab.lit
                        opacity: tab.lit
                        color: root.look.text
                    }
                    MouseArea {
                        id: over
                        anchors.fill: parent
                        hoverEnabled: true
                        cursorShape: Qt.PointingHandCursor
                        onClicked: root.session.category = tab.modelData.id
                    }
                }
            }
        }
    }

    Component {
        id: rail
        Column {
            spacing: 4
            Repeater {
                model: Search.CATEGORIES
                Rectangle {
                    id: entry
                    required property var modelData
                    readonly property bool on: root.session.category === modelData.id
                    width: 240; height: 44
                    radius: root.look.style.radius
                    color: on ? root.look.accent : "transparent"
                    Meta {
                        anchors { left: parent.left; leftMargin: 16; verticalCenter: parent.verticalCenter }
                        look: root.look
                        text: root.look.caps(root.look.t(entry.modelData.label))
                        font.pixelSize: 14
                        color: entry.on ? root.look.accentInk : root.look.muted
                    }
                    Meta {
                        anchors { right: parent.right; rightMargin: 16; verticalCenter: parent.verticalCenter }
                        look: root.look
                        text: String(root.session.counts[entry.modelData.id] || 0).padStart(2, "0")
                        font.pixelSize: 12
                        color: entry.on ? root.look.accentInk : root.look.muted
                    }
                    MouseArea {
                        anchors.fill: parent
                        cursorShape: Qt.PointingHandCursor
                        onClicked: root.session.category = entry.modelData.id
                    }
                }
            }
        }
    }

    Component {
        id: runes
        Column {
            spacing: 8
            Repeater {
                model: Search.CATEGORIES
                Rectangle {
                    id: mark
                    required property var modelData
                    required property int index
                    readonly property bool on: root.session.category === modelData.id
                    width: 96; height: 72
                    color: on ? root.look.raised : "transparent"
                    Rectangle { visible: mark.on; width: 3; height: parent.height; color: root.look.accent }
                    Column {
                        anchors.centerIn: parent
                        spacing: 4
                        Text {
                            anchors.horizontalCenter: parent.horizontalCenter
                            text: root.look.glyphs.charAt(mark.index % Math.max(1, root.look.glyphs.length))
                            color: mark.on ? root.look.accentText : root.look.muted
                            font.family: root.look.runes
                            font.pixelSize: 18
                        }
                        Meta {
                            anchors.horizontalCenter: parent.horizontalCenter
                            look: root.look
                            text: root.look.caps(root.look.t(mark.modelData.label))
                            color: mark.on ? root.look.accentText : root.look.muted
                            font.pixelSize: 12
                        }
                    }
                    MouseArea {
                        anchors.fill: parent
                        cursorShape: Qt.PointingHandCursor
                        onClicked: root.session.category = mark.modelData.id
                    }
                }
            }
        }
    }
}
