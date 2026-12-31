import QtQuick
import Quickshell
import Quickshell.Wayland
import Ryoku.Ui.Singletons
import shell.services as Ryoku
import "../../../kit"

// REC: a small slip under the bar while the screen is recorded. Point at it for pause and stop.
Item {
    id: root
    property var screen: null
    readonly property string phase: Ryoku.Recorder.phase
    readonly property bool wanted: !!screen && phase !== "idle" && Ryoku.Recorder.showsOn(screen)
    onWantedChanged: if (wanted) hold.active = true
    Component.onCompleted: if (wanted) hold.active = true
    LazyLoader {
        id: hold
        PanelWindow {
            id: win
            screen: root.screen
            color: "transparent"
            anchors.top: true
            implicitWidth: Look.px(360); implicitHeight: Look.px(64)
            exclusionMode: ExclusionMode.Normal
            WlrLayershell.layer: WlrLayer.Overlay
            WlrLayershell.namespace: "stoa-recording"
            mask: Region { item: root.wanted ? slab : null }
            property bool born: false
            Component.onCompleted: born = true
            property real k: born && root.wanted ? 1 : 0
            Behavior on k { NumberAnimation { duration: root.wanted ? Look.swift : Look.ms(150); easing.type: Easing.BezierSpline; easing.bezierCurve: root.wanted ? Look.enter : Look.leave } }
            onKChanged: if (k <= 0 && !root.wanted) Qt.callLater(() => { if (!root.wanted) hold.active = false })
            Item {
                id: slab
                readonly property bool rolling: root.phase === "recording"
                readonly property bool held: root.phase === "paused"
                readonly property bool live: rolling || held
                anchors.horizontalCenter: parent.horizontalCenter; y: Look.px(10); width: row.implicitWidth + Look.px(28); height: Look.px(40) * win.k; clip: true
                Behavior on width { NumberAnimation { duration: Look.quick; easing.type: Easing.OutCubic } }
                Accessible.role: Accessible.StaticText; Accessible.name: word.text + " " + Ryoku.Recorder.elapsedText
                HoverHandler { id: over }
                Rectangle { width: parent.width; height: Look.px(40); color: slab.rolling || root.phase === "failed" ? Look.red : Look.ground; border.width: 1; border.color: slab.rolling ? Look.red : Look.paper; Dust { anchors.fill: parent } }
                Row {
                    id: row
                    x: Look.px(14); height: Look.px(40); spacing: Look.px(10)
                    readonly property color ink: slab.rolling || root.phase === "failed" ? "#FFFFFF" : Look.paper
                    Target { id: reel; width: Look.px(22); ink: row.ink; anchors.verticalCenter: parent.verticalCenter; RotationAnimation on rotation { running: slab.rolling && !Look.calm; from: 0; to: 360; duration: 3200; loops: Animation.Infinite } }
                    Say { id: word; anchors.verticalCenter: parent.verticalCenter; voice: "gothic"; size: 24; color: row.ink; text: root.phase === "arming" || root.phase === "starting" ? I18n.tr("Stand by") : slab.held ? I18n.tr("Paused") : root.phase === "stopping" ? I18n.tr("Saving") : root.phase === "saved" ? I18n.tr("Saved") : root.phase === "failed" ? I18n.tr("Failed") : I18n.tr("Rec") }
                    Say { visible: slab.live || root.phase === "arming" || root.phase === "stopping"; anchors.verticalCenter: parent.verticalCenter; voice: "gothic"; size: 24; color: row.ink; text: root.phase === "arming" ? Ryoku.Recorder.countdownSec : Ryoku.Recorder.elapsedText }
                    Row {
                        anchors.verticalCenter: parent.verticalCenter; spacing: Look.px(6); visible: slab.live && over.hovered || root.phase === "arming"
                        Key { visible: slab.live; implicitHeight: Look.px(26); size: 10; on: true; text: slab.held ? I18n.tr("Resume") : I18n.tr("Pause"); onClicked: Ryoku.Recorder.togglePause() }
                        Key { implicitHeight: Look.px(26); size: 10; on: true; text: I18n.tr("Stop"); onClicked: Ryoku.Recorder.stop() }
                    }
                }
            }
        }
    }
}
