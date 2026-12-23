/* SPDX-License-Identifier: GPL-3.0-only */
import QtQuick
import "../theme"

Rectangle {
    id: bar

    property real value: 0.5
    property bool interactive: false
    property color trackColor: WindosePalette.graphTrack
    property color fillColor: WindosePalette.statusPill
    property bool segmented: true

    signal moved(real newValue)

    implicitWidth: 160
    implicitHeight: 18
    color: bar.trackColor
    border.width: 2
    border.color: WindosePalette.ink

    readonly property real clamped: Math.max(0, Math.min(1, bar.value))

    Item {
        id: inner
        anchors.fill: parent
        anchors.margins: 2
        clip: true

        Rectangle {
            visible: !bar.segmented
            anchors.left: parent.left
            anchors.top: parent.top
            anchors.bottom: parent.bottom
            width: Math.round(parent.width * bar.clamped)
            color: bar.fillColor
        }

        Row {
            visible: bar.segmented
            anchors.fill: parent
            spacing: 2
            readonly property int segCount: Math.max(4, Math.floor(inner.width / 10))
            readonly property int litCount: Math.round(segCount * bar.clamped)

            Repeater {
                model: parent.segCount
                Rectangle {
                    required property int index
                    width: Math.max(4, Math.floor((inner.width - (parent.segCount - 1) * 2) / parent.segCount))
                    height: inner.height
                    color: index < parent.litCount ? bar.fillColor : "transparent"
                }
            }
        }
    }

    MouseArea {
        anchors.fill: parent
        enabled: bar.interactive
        cursorShape: bar.interactive ? Qt.PointingHandCursor : Qt.ArrowCursor
        function emitAt(px) {
            var v = Math.max(0, Math.min(1, (px - 2) / Math.max(1, bar.width - 4)));
            bar.moved(v);
        }
        onPressed: function(ev) { emitAt(ev.x); }
        onPositionChanged: function(ev) { if (pressed) emitAt(ev.x); }
    }
}
