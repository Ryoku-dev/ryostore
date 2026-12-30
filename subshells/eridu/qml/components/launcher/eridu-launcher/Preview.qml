import QtQuick
import Ryoku.Ui.Singletons
import "../../../kit"

// The App Select in small, drawn only: the strip with the chosen app, search and the leaning wall.
Item {
    id: root
    implicitWidth: 720; implicitHeight: 250
    readonly property color field: "#8E3A1C"
    clip: true

    Rectangle { anchors.fill: parent; color: Look.void_; radius: 14 }
    Pattern { anchors.fill: parent; kind: "hatch" }
    Backdrop { anchors.fill: parent; word: I18n.tr("APP SELECT"); size: 150; running: false }

    Rectangle {
        x: 62; y: -40; width: 150; height: 340; rotation: 12; color: root.field
        Column {
            x: 7; y: 4; spacing: 9
            Repeater { model: 17; Rectangle { width: 8; height: 12; radius: 2; color: Look.hair } }
        }
        Column {
            anchors.right: parent.right; anchors.rightMargin: 7; y: 4; spacing: 9
            Repeater { model: 17; Rectangle { width: 8; height: 12; radius: 2; color: Look.hair } }
        }
    }
    Rectangle {
        x: 84; y: 34; width: 108; height: 108; radius: 28; rotation: -9; color: Look.void_
        Icon { anchors.centerIn: parent; name: "sports_esports"; size: 62 / Look.s; renderType: Text.NativeRendering }
    }
    Rectangle {
        x: 18; y: 158; width: 244; height: 78; radius: 20; color: Look.ink; border.width: 4; border.color: Look.rim
        Say { x: 18; y: 8; width: 210; voice: "title"; size: 22 / Look.s; text: I18n.tr("Arcade") }
        Rectangle { x: 14; y: 44; width: 216; height: 24; radius: 12; color: Look.voltA; Say { anchors.centerIn: parent; voice: "act"; size: 12 / Look.s; color: Look.onVolt; text: I18n.tr("Open") } }
    }

    Rectangle {
        x: 434; y: 16; width: 236; height: 30; radius: 15; color: Look.void_; border.width: 3; border.color: Look.voltA
        Icon { x: 10; anchors.verticalCenter: parent.verticalCenter; name: "search"; size: 17 / Look.s }
        Rectangle { x: 36; width: 2; height: 14; color: Look.voltA; anchors.verticalCenter: parent.verticalCenter }
    }
    Item {
        x: 300; y: 66; rotation: 5
        Repeater {
            model: ["sports_esports", "language", "music_note", "image", "terminal", "folder", "mail", "settings", "chat", "movie"]
            Rectangle {
                required property var modelData
                required property int index
                readonly property bool chosen: index === 0
                x: (index % 5) * 74; y: Math.floor(index / 5) * 82 + (index % 2) * 10
                width: 66; height: 66; radius: 12
                color: chosen ? root.field : Look.shell
                border.width: chosen ? 4 : 2; border.color: chosen ? Look.voltA : Look.rim
                Icon { anchors.centerIn: parent; name: parent.modelData; size: 28 / Look.s; renderType: Text.NativeRendering; color: parent.chosen ? "#ffffff" : Look.steel }
            }
        }
    }
    Rectangle {
        x: 690; width: 30; height: parent.height; color: root.field
        Say { anchors.centerIn: parent; rotation: 90; voice: "anton"; size: 22 / Look.s; text: I18n.tr("SELECT"); color: "#ffffff" }
    }
}
