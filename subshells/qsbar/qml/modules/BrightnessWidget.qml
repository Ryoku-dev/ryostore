import QtQuick
import Quickshell
import shell.services as Ryoku
import Ryoku.Ui.Singletons

Item {
    id: rootMod
    required property var root
    readonly property color contentColor: root.widgetContentColor("G13", root.ink)

    readonly property bool hasBacklight: Ryoku.Devices.backlightAvailable
    readonly property int percent: Math.max(0, Ryoku.Devices.backlightPct)

    readonly property string tooltipText: I18n.tr("Brightness · %1%").arg(percent)

    readonly property bool shown: hasBacklight && root.modBrightness
    implicitWidth:  shown ? (row.implicitWidth + 18) : 0
    implicitHeight: 28
    visible: implicitWidth > 0.5
    opacity: shown ? 1 : 0

    Behavior on opacity { NumberAnimation { duration: 140; easing.type: Easing.OutCubic } }

    function runBrightnessStep(up) {
        Ryoku.Devices.setBacklight(Math.max(0, Math.min(100, rootMod.percent + (up ? 5 : -5))))
    }

    Row {
        id: row
        anchors.centerIn: parent
        spacing: 4
        UiText {
            anchors.verticalCenter: parent.verticalCenter
            visible: root.barVariant === "v1" && !root.compactBrightness
            text: "BRI"
            color: Qt.rgba(root.ink.r, root.ink.g, root.ink.b, 0.6)
            font.family: root.mono
            font.pixelSize: 12
            font.letterSpacing: 0.5
        }


        // drawn sun - core + rays that grow/brighten with the level
        Item {
            id: sun
            width: 13
            height: 13
            anchors.verticalCenter: parent.verticalCenter

            readonly property real ratio: Math.max(0, Math.min(1, rootMod.percent / 100))
            // turns theme-red at full brightness, like the battery's full state
            readonly property color sunColor: rootMod.percent >= 100
                ? (root.widgetHasFill("G13") ? rootMod.contentColor : root.seal)
                : rootMod.contentColor

            Rectangle {
                anchors.centerIn: parent
                width: 6.5
                height: 6.5
                radius: 3.25
                color: sun.sunColor
                Behavior on color { ColorAnimation { duration: 200 } }
            }

            Repeater {
                model: 8
                delegate: Item {
                    required property int index
                    anchors.fill: parent
                    rotation: index * 45
                    Rectangle {
                        anchors.horizontalCenter: parent.horizontalCenter
                        anchors.top: parent.top
                        anchors.topMargin: 0.3
                        width: 1.5
                        height: 2 + 1.4 * sun.ratio
                        radius: 0.75
                        color: sun.sunColor
                        opacity: 0.35 + 0.65 * sun.ratio
                        Behavior on height  { NumberAnimation { duration: 250; easing.type: Easing.OutCubic } }
                        Behavior on opacity { NumberAnimation { duration: 250 } }
                        Behavior on color   { ColorAnimation  { duration: 200 } }
                    }
                }
            }
        }

        UiText {
            visible: !root.iconOnly("G13")
            anchors.verticalCenter: parent.verticalCenter
            text: rootMod.percent + "%"
            color: rootMod.percent >= 100
                ? (root.widgetHasFill("G13") ? rootMod.contentColor : root.seal)
                : rootMod.contentColor
            font.family: root.mono
            font.pixelSize: 12
            Behavior on color { ColorAnimation { duration: 200 } }
        }
    }


    TooltipMixin { id: tip; root: rootMod.root; owner: rootMod; text: rootMod.tooltipText }

    MouseArea {
        anchors.fill: parent
        hoverEnabled: true; cursorShape: Qt.PointingHandCursor
        onEntered: { if (rootMod.hasBacklight) tip.show() }
        onExited:  { tip.hide() }
        onClicked: { tip.hide(); root.brightnessVisible = !root.brightnessVisible }
        onWheel: (e) => {
            rootMod.runBrightnessStep(e.angleDelta.y > 0)
        }
    }
}
