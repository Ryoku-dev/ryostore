pragma ComponentBehavior: Bound

import QtQuick
import inir.services
import inir.modules.waffle.looks

// A place to drop pictures on NiHiL's glass: the well says what a drop does and how the work goes, the keys under it
// pick what the pictures become. Large leads with that format in Geist, as NiHiL leads a surface.
WaffleWidgetFace {
    id: root

    readonly property string phase: String(root.widget.conversionState ?? "idle")
    readonly property bool over: root.phase === "hover"
    readonly property bool working: root.phase === "converting"
    readonly property bool failed: root.phase === "error"
    readonly property bool finished: root.phase === "done"
    readonly property string format: String(root.widget.selectedFormat ?? "webp").toUpperCase()
    readonly property var formats: root.widget.formats ?? []
    readonly property int total: Number(root.widget.queueTotal ?? 0)
    readonly property int converted: Number(root.widget.queueDone ?? 0)
    readonly property color cue: root.failed ? root.danger : root.accent
    readonly property string message: root.phase === "idle" ? Translation.tr("Drop images here to convert to %1").arg(root.format)
        : root.over ? Translation.tr("Release to convert to %1").arg(root.format)
        : String(root.widget.statusMessage ?? "")

    Rectangle {
        id: well
        width: parent.width
        height: keys.y - root.dp(root.large ? 14 : 10)
        radius: Math.max(root.dp(10), root.radius - root.padding)
        color: root.over || root.finished || root.failed ? Qt.alpha(root.cue, root.over ? 0.2 : 0.14) : root.fill
        border.width: Math.max(1, root.dp(1))
        border.color: root.over || root.failed ? Qt.alpha(root.cue, 0.6) : Qt.alpha(root.foreground, root.darkText ? 0.1 : 0.14)
        Behavior on color { ColorAnimation { duration: Looks.effectiveDuration(100) } }
        Behavior on border.color { ColorAnimation { duration: Looks.effectiveDuration(100) } }

        Column {
            anchors.centerIn: parent
            width: parent.width - root.dp(24)
            spacing: root.dp(root.large ? 10 : 6)

            FaceIcon {
                id: glyph
                anchors.horizontalCenter: parent.horizontalCenter
                visible: !root.large || root.phase !== "idle"
                text: root.over ? "download" : root.working ? "hourglass" : root.finished ? "check" : root.failed ? "warning"
                    : root.format === "PDF" ? "page" : "image"
                size: root.dp(root.large ? 34 : 26)
                color: root.over || root.finished || root.failed ? root.cue : root.foregroundSecondary

                SequentialAnimation on opacity {
                    running: root.working && root.moving
                    loops: Animation.Infinite
                    onRunningChanged: if (!running) glyph.opacity = 1
                    NumberAnimation { to: 0.35; duration: 700; easing.type: Easing.InOutSine }
                    NumberAnimation { to: 1; duration: 700; easing.type: Easing.InOutSine }
                }
            }
            FaceDisplay {
                width: parent.width
                visible: root.large && root.phase === "idle"
                horizontalAlignment: Text.AlignHCenter
                size: root.dp(56)
                text: root.format
                color: root.accent
            }
            FaceText {
                width: parent.width
                horizontalAlignment: Text.AlignHCenter
                wrapMode: Text.WordWrap
                maximumLineCount: 2
                elide: Text.ElideRight
                text: root.message
                font.pixelSize: root.dp(root.large ? 13 : 12)
                font.weight: Font.Medium
                color: root.failed ? root.danger : root.phase === "idle" ? root.foregroundSecondary : root.foreground
            }
            FaceBar {
                anchors.horizontalCenter: parent.horizontalCenter
                visible: root.working && root.total > 1
                width: Math.min(parent.width, root.dp(160))
                height: root.dp(4)
                level: root.total > 0 ? root.converted / root.total : 0
                tint: root.accent
                foreground: root.foreground
            }
        }

        DropArea {
            anchors.fill: parent
            keys: ["text/uri-list"]
            onEntered: drag => {
                drag.accept(Qt.CopyAction)
                root.widget.hoverDrop(true)
            }
            onExited: root.widget.hoverDrop(false)
            onDropped: drop => root.widget.takeDrop(drop)
        }
    }

    Row {
        id: keys
        y: parent.height - height
        width: parent.width
        spacing: root.dp(4)
        enabled: !root.working

        Repeater {
            model: root.formats

            FaceKey {
                required property string modelData
                face: root
                width: Math.floor((keys.width - keys.spacing * Math.max(0, root.formats.length - 1)) / Math.max(1, root.formats.length))
                implicitHeight: root.dp(root.large ? 32 : 28)
                label: modelData.toUpperCase()
                lit: root.format === label
                Accessible.name: Translation.tr("Convert to %1").arg(label)
                onClicked: root.widget.setFormat(modelData)
            }
        }
    }
}
