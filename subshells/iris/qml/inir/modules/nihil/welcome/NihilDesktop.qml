pragma ComponentBehavior: Bound

import QtQuick
import inir.modules.common
import inir.modules.nihil.style

Item {
    id: desk
    readonly property var look: parent?.look ?? ({})

    function value(key: string, fallback: var): var {
        return key in desk.look ? desk.look[key] : Config.getNestedValue(key, fallback) ?? fallback
    }

    readonly property string side: String(desk.value("nihil.panel.position", "left"))
    readonly property bool upright: ["left", "right"].includes(desk.side)
    readonly property bool floating: desk.value("nihil.panel.style", "float") === "float"
    readonly property int gap: desk.floating ? 9 : 0
    readonly property int thick: 26

    Text {
        readonly property real shift: desk.upright ? (desk.side === "left" ? 1 : -1) * desk.thick / 2 : 0
        readonly property real drop: desk.upright ? 0 : (desk.side === "top" ? 1 : -1) * desk.thick / 2
        x: Math.round((desk.width - width) / 2 + shift)
        y: Math.round((desk.height - height) / 2 + drop)
        text: "10:24"
        color: NihilStyle.pictureInk
        font.family: NihilStyle.fontFamily
        font.pixelSize: Math.round(Math.min(54, desk.height * 0.42))
        font.weight: Font.ExtraLight
        font.letterSpacing: -1
    }

    Rectangle {
        id: bar
        width: desk.upright ? desk.thick : desk.width - 2 * desk.gap
        height: desk.upright ? desk.height - 2 * desk.gap : desk.thick
        x: desk.side === "right" ? desk.width - width - desk.gap : desk.gap
        y: desk.side === "bottom" ? desk.height - height - desk.gap : desk.gap
        radius: desk.floating ? 9 : 0
        color: Qt.alpha(NihilStyle.surface, 0.94)

        Rectangle {
            width: 10
            height: 10
            radius: 5
            color: NihilStyle.accent
            x: desk.upright ? (bar.width - width) / 2 : 9
            y: desk.upright ? 9 : (bar.height - height) / 2
        }
        Grid {
            anchors.centerIn: parent
            columns: desk.upright ? 1 : 4
            spacing: 6
            Repeater {
                model: 4
                Rectangle {
                    required property int index
                    width: desk.upright || index !== 0 ? 6 : 16
                    height: desk.upright && index === 0 ? 16 : 6
                    radius: 3
                    color: index === 0 ? NihilStyle.text : NihilStyle.textTertiary
                }
            }
        }
        Grid {
            columns: desk.upright ? 1 : 2
            spacing: 5
            x: desk.upright ? (bar.width - width) / 2 : bar.width - width - 9
            y: desk.upright ? bar.height - height - 9 : (bar.height - height) / 2
            Repeater {
                model: 2
                Rectangle { width: 8; height: 8; radius: 2.5; color: NihilStyle.textTertiary }
            }
        }
    }
}
