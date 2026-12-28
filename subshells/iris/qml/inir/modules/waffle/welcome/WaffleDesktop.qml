pragma ComponentBehavior: Bound

import QtQuick
import inir.modules.common
import inir.modules.waffle.looks

Item {
    id: desk
    readonly property var look: parent?.look ?? ({})

    function value(key: string, fallback: var): var {
        return key in desk.look ? desk.look[key] : Config.getNestedValue(key, fallback) ?? fallback
    }

    readonly property bool low: Boolean(desk.value("waffles.bar.bottom", true))
    readonly property bool leftAligned: Boolean(desk.value("waffles.bar.leftAlignApps", false))
    readonly property int band: 28
    readonly property color ink: Looks.colors.fg

    Rectangle {
        id: start
        readonly property bool fits: desk.height > 110
        width: Math.min(176, desk.width * 0.46)
        height: Math.max(0, Math.min(230, desk.height - desk.band - 18))
        radius: Looks.settings.radiusLarge
        color: Lattice.panel
        x: desk.leftAligned ? 8 : Math.round((desk.width - width) / 2)
        y: desk.low ? desk.height - desk.band - height - 8 : desk.band + 8
        clip: true

        Rectangle {
            id: search
            x: 10
            y: 10
            width: parent.width - 20
            height: 13
            radius: 6.5
            color: Looks.settings.tile
            Rectangle { x: 7; anchors.verticalCenter: parent.verticalCenter; width: 5; height: 5; radius: 2.5; color: Looks.colors.subfg }
        }
        Grid {
            x: 12
            y: search.y + search.height + 10
            columns: 6
            spacing: (start.width - 24 - 6 * 14) / 5
            Repeater {
                model: Math.max(0, Math.floor((start.height - 40) / 22)) * 6
                Rectangle {
                    required property int index
                    width: 14
                    height: 14
                    radius: 4
                    color: index % 7 === 0 ? Looks.colors.accent : index % 3 === 1 ? Qt.alpha(desk.ink, 0.34) : Qt.alpha(desk.ink, 0.16)
                }
            }
        }
    }

    Rectangle {
        y: desk.low ? desk.height - height : 0
        width: desk.width
        height: desk.band
        color: Lattice.taskbar

        Row {
            x: desk.leftAligned ? 10 : Math.round((desk.width - width) / 2)
            anchors.verticalCenter: parent.verticalCenter
            spacing: 8
            LEmblem { size: 15 }
            Repeater {
                model: 4
                Item {
                    required property int index
                    width: 15
                    height: 15
                    Rectangle { anchors.fill: parent; radius: 4; color: Qt.alpha(desk.ink, [0.5, 0.26, 0.38, 0.2][parent.index]) }
                    Rectangle {
                        visible: parent.index < 2
                        anchors.horizontalCenter: parent.horizontalCenter
                        y: 18
                        width: parent.index === 0 ? 9 : 4
                        height: 2
                        radius: 1
                        color: parent.index === 0 ? Looks.colors.accent : Looks.colors.subfg
                    }
                }
            }
        }
        Text {
            visible: desk.width > 220
            anchors { right: parent.right; rightMargin: 12; verticalCenter: parent.verticalCenter }
            text: "10:24"
            color: desk.ink
            font.family: Looks.fontFamily
            font.pixelSize: 11
        }
    }
}
