pragma ComponentBehavior: Bound

import QtQuick

Item {
    id: tile

    property var pluginApi
    property var screen
    property bool active: true
    property real s: 1
    property string density: "full"
    property real widthBudget: 0

    readonly property bool reduceMotion: pluginApi?.pluginSettings?.reduceMotion ?? false

    implicitWidth: (density === "compact" ? 96 : 116) * s
    implicitHeight: (density === "compact" ? 140 : 166) * s

    Accessible.role: Accessible.Button
    Accessible.name: qsTr("Mini Alita")
    Accessible.description: qsTr("Wave to your desktop companion")
    Accessible.onPressAction: sprite.wave()

    Rectangle {
        anchors.centerIn: sprite
        width: sprite.width * 1.22
        height: width
        radius: width / 2
        color: "#2be85557"
        opacity: hover.hovered ? 1 : 0.62

        Behavior on opacity {
            enabled: !tile.reduceMotion
            NumberAnimation { duration: 150 }
        }
    }

    PetSprite {
        id: sprite

        anchors.centerIn: parent
        height: Math.min(tile.height * 0.90, tile.width * 1.62)
        width: height * 64 / 130
        playing: tile.visible && tile.active
        reduceMotion: tile.reduceMotion
    }

    HoverHandler {
        id: hover
        cursorShape: tile.reduceMotion ? Qt.ArrowCursor : Qt.PointingHandCursor
    }

    TapHandler {
        enabled: !tile.reduceMotion
        acceptedButtons: Qt.LeftButton
        gesturePolicy: TapHandler.DragThreshold
        onTapped: sprite.wave()
    }
}
