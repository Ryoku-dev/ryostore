import QtQuick
import Quickshell
import Quickshell.Wayland
import shell.services as Ryoku

// Optional Specimen Stage Desktop Clock: WlrLayer.Bottom, 100% click-through.
// Automatically adds clearance on whichever edge Strata's rail occupies.
PanelWindow {
    id: stageWin
    required property var screenModel
    required property var style
    required property var config
    property var dateObj: new Date()
    property bool focusActive: false
    property string focusLabel: ""

    screen: screenModel
    color: "transparent"
    exclusiveZone: 0
    WlrLayershell.layer: WlrLayer.Bottom
    WlrLayershell.namespace: "strata-stage-clock"
    WlrLayershell.keyboardFocus: WlrKeyboardFocus.None

    mask: Region {}

    readonly property string corner: config ? config.stageClockCorner : "bottom-right"
    readonly property string barEdge: config ? config.barEdge : "left"
    readonly property bool isRight: corner === "bottom-right" || corner === "top-right"
    readonly property bool isLeft: corner === "bottom-left" || corner === "top-left"
    readonly property bool isBottom: corner === "bottom-right" || corner === "bottom-left"
    readonly property bool isTop: corner === "top-right" || corner === "top-left"

    anchors {
        right: stageWin.isRight
        left: stageWin.isLeft
        bottom: stageWin.isBottom
        top: stageWin.isTop
    }
    margins {
        right: stageWin.isRight ? (stageWin.barEdge === "right" ? 82 : 28) : 0
        left: stageWin.isLeft ? (stageWin.barEdge === "left" ? 82 : 28) : 0
        bottom: stageWin.isBottom ? (stageWin.barEdge === "bottom" ? 78 : 26) : 0
        top: stageWin.isTop ? (stageWin.barEdge === "top" ? 78 : 26) : 0
    }

    implicitWidth: Math.max(244, plateCol.implicitWidth + 48)
    implicitHeight: plateCol.implicitHeight + 40

    Rectangle {
        anchors.fill: parent
        radius: stageWin.style.frameRadius
        color: Qt.alpha(stageWin.style.surface, Math.max(0.55, stageWin.style.railAlpha - 0.14))
        border.width: 1
        border.color: stageWin.style.frameBorder

        Rectangle {
            visible: stageWin.style.showSpecular
            anchors { top: parent.top; topMargin: 1; horizontalCenter: parent.horizontalCenter }
            width: parent.width * 0.50; height: 1
            gradient: Gradient {
                orientation: Gradient.Horizontal
                GradientStop { position: 0.0; color: "transparent" }
                GradientStop { position: 0.5; color: Qt.alpha(stageWin.style.primary, 0.55) }
                GradientStop { position: 1.0; color: "transparent" }
            }
        }

        Column {
            id: plateCol
            anchors.centerIn: parent
            spacing: 4

            Text {
                anchors.horizontalCenter: parent.horizontalCenter
                text: Qt.formatDateTime(stageWin.dateObj, stageWin.config.showSeconds ? "HH:mm:ss" : "HH:mm")
                color: stageWin.style.fg
                font { family: stageWin.style.fontDisplay; pixelSize: 58; weight: Font.Black; letterSpacing: 1.4 }
            }

            Row {
                anchors.horizontalCenter: parent.horizontalCenter
                spacing: 8
                Text {
                    text: Qt.formatDateTime(stageWin.dateObj, "ddd · d MMMM").toUpperCase()
                    color: stageWin.style.primary
                    font { family: stageWin.style.fontMono; pixelSize: 10; weight: Font.Bold; letterSpacing: 1.0 }
                }
                Text {
                    visible: stageWin.focusActive
                    text: "· FOCUS " + stageWin.focusLabel
                    color: stageWin.style.tertiary
                    font { family: stageWin.style.fontMono; pixelSize: 10; weight: Font.Bold }
                }
            }

            Text {
                visible: Boolean(Ryoku.Media?.playing && Ryoku.Media?.player?.trackTitle)
                width: Math.min(260, implicitWidth)
                elide: Text.ElideRight
                anchors.horizontalCenter: parent.horizontalCenter
                text: "♪ " + String(Ryoku.Media?.player?.trackTitle || "")
                color: stageWin.style.fgMuted
                font { family: stageWin.style.fontSans; pixelSize: 11; weight: Font.Medium }
            }
        }
    }
}
