/* SPDX-License-Identifier: GPL-3.0-only */
import QtQuick
import QtQuick.Layouts
import "../../theme"
import "../../primitives"

// Compact Windose 20 mini-window OSD for Volume / Brightness / Mic
WindoseWindow {
    id: osd

    property string kind: "volume"
    property real value: 0
    property bool muted: false
    property string label: ""
    property bool shown: false

    title: kind === "brightness" ? "Display" : (kind === "mic" ? "Microphone" : "Audio")
    iconSource: kind === "brightness"
        ? Qt.resolvedUrl("../../assets/icons/icon_watch_noon.png")
        : Qt.resolvedUrl("../../assets/icons/icon_desktop_movie.png")
    showMinimize: false
    showMaximize: false
    showClose: false
    showStatusBar: true
    statusText: muted ? "MUTED" : (Math.round(Math.max(0, Math.min(1, value)) * 100) + "%")

    implicitWidth: 272
    implicitHeight: 94
    opacity: shown ? 1.0 : 0.0

    Behavior on opacity {
        NumberAnimation { duration: Motion.fast }
    }

    RowLayout {
        anchors.fill: parent
        anchors.margins: 8
        spacing: 10

        Text {
            text: osd.muted ? "MUTE" : (osd.label.length > 0 ? osd.label : (Math.round(osd.value * 100) + "%"))
            color: osd.muted ? WindosePalette.danger : WindosePalette.ink
            font.family: Typography.pixelBold
            font.pixelSize: Typography.md
            font.bold: true
            Layout.preferredWidth: 52
            renderType: Text.NativeRendering
        }

        WindoseProgressBar {
            Layout.fillWidth: true
            implicitHeight: 18
            value: osd.muted ? 0 : osd.value
            fillColor: osd.kind === "brightness" ? WindosePalette.graphFill : WindosePalette.statusPill
        }
    }
}
