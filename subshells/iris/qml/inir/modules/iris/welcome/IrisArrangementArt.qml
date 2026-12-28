pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Shapes
import Quickshell.Widgets
import inir
import inir.modules.iris.style
import inir.modules.iris.components as Iris

ClippingRectangle {
    id: art

    required property var values
    property real head: 0
    property var screen: GlobalStates.focusedScreen

    readonly property bool full: art.values["iris.bar.layout"] === "full"
    readonly property bool attached: Boolean(art.values["iris.bar.notch"])
    readonly property bool framed: Boolean(art.values["iris.surround.enable"])
    readonly property bool dockAttached: Boolean(art.values["iris.dock.notch"])
    readonly property int band: art.framed ? 7 : 0
    readonly property int thick: 24
    readonly property int away: art.attached ? art.band : art.band + 9
    readonly property color body: IrisStyle.surfaceHighOpaque
    readonly property color ink: IrisStyle.textStrong

    color: "transparent"

    component Notch: Shape {
        id: notch
        property real curve: 9
        property real flare: 9
        property bool hanging: true
        preferredRendererType: Shape.CurveRenderer
        rotation: notch.hanging ? 0 : 180
        ShapePath {
            strokeWidth: -1
            fillColor: art.body
            startX: -notch.flare
            startY: -1
            PathLine { x: -notch.flare; y: 0 }
            PathQuad { x: 0; y: notch.flare; controlX: 0; controlY: 0 }
            PathLine { x: 0; y: notch.height - notch.curve }
            PathQuad { x: notch.curve; y: notch.height; controlX: 0; controlY: notch.height }
            PathLine { x: notch.width - notch.curve; y: notch.height }
            PathQuad { x: notch.width; y: notch.height - notch.curve; controlX: notch.width; controlY: notch.height }
            PathLine { x: notch.width; y: notch.flare }
            PathQuad { x: notch.width + notch.flare; y: 0; controlX: notch.width; controlY: 0 }
            PathLine { x: notch.width + notch.flare; y: -1 }
        }
    }

    ClippingRectangle {
        id: desk
        anchors { left: parent.left; right: parent.right; bottom: parent.bottom; margins: 8 }
        height: Math.max(0, art.height - art.head - 8)
        radius: Math.max(4, art.radius - 8)
        color: "transparent"

        Iris.IrisWallpaperView {
            anchors.fill: parent
            screen: art.screen
            live: false
            decodeSize: Qt.size(Math.round(width), Math.round(height))
        }

        Rectangle {
            visible: art.framed
            anchors.fill: parent
            anchors.margins: -40
            color: "transparent"
            border.width: 40 + art.band
            border.color: art.body
            radius: border.width + 12
        }

        Item {
            id: island
            width: art.full ? desk.width - 2 * (art.attached ? 0 : art.away) : Math.min(126, desk.width * 0.42)
            height: art.full ? art.thick + 2 : art.thick + (art.attached ? 3 : 0)
            x: Math.round((desk.width - width) / 2)
            y: art.away

            Notch { anchors.fill: parent; visible: art.attached && !art.full }
            Rectangle {
                anchors.fill: parent
                visible: !art.attached || art.full
                radius: art.full && art.attached ? 0 : height / 2
                color: art.body
            }
            Text {
                anchors.centerIn: parent
                text: "10:24"
                color: art.ink
                font.family: IrisStyle.fontNumbers
                font.pixelSize: 12
                font.weight: Font.DemiBold
            }
            Rectangle {
                x: art.full ? 14 : 11
                anchors.verticalCenter: parent.verticalCenter
                width: 6; height: 6; radius: 3
                color: IrisStyle.accent
            }
            Rectangle {
                x: parent.width - width - (art.full ? 14 : 11)
                anchors.verticalCenter: parent.verticalCenter
                width: art.full ? 22 : 12; height: 6; radius: 3
                color: Qt.alpha(art.ink, 0.36)
            }
            Rectangle {
                visible: art.full
                x: 26
                anchors.verticalCenter: parent.verticalCenter
                width: 30; height: 6; radius: 3
                color: Qt.alpha(art.ink, 0.36)
            }
        }

        Repeater {
            model: art.full ? [] : [-1, 1]
            Rectangle {
                required property int modelData
                width: art.thick - 2
                height: width
                radius: width / 2
                color: art.body
                x: modelData < 0 ? island.x - width - (art.attached ? 14 : 6) : island.x + island.width + (art.attached ? 14 : 6)
                y: art.band + (art.attached ? 5 : 10)
                Rectangle {
                    anchors.centerIn: parent
                    width: 8; height: 8; radius: modelData < 0 ? 4 : 2.5
                    color: modelData < 0 ? IrisStyle.secondaryAccent : Qt.alpha(art.ink, 0.5)
                }
            }
        }

        Item {
            id: dock
            width: icons.implicitWidth + 18
            height: 34
            x: Math.round((desk.width - width) / 2)
            y: desk.height - height - (art.dockAttached ? art.band : art.band + 9)
            Notch { anchors.fill: parent; visible: art.dockAttached; hanging: false }
            Rectangle { anchors.fill: parent; visible: !art.dockAttached; radius: 12; color: art.body }
            Row {
                id: icons
                anchors.centerIn: parent
                spacing: 6
                Repeater {
                    model: [IrisStyle.accent, Qt.alpha(art.ink, 0.5), IrisStyle.secondaryAccent, Qt.alpha(art.ink, 0.3), Qt.alpha(art.ink, 0.42)]
                    Rectangle { required property color modelData; width: 19; height: 19; radius: 6; color: modelData }
                }
            }
        }
    }
}
