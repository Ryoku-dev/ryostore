import QtQuick
import Quickshell
import Quickshell.Wayland
import Ryoku.Ui.Singletons
import shell.services as Ryoku
import "../../../kit"

// ON AIR: a small slab under the bar while the screen is recorded. Point at it for pause and stop.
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
            margins.top: Look.px(4)
            implicitWidth: Look.px(330); implicitHeight: Look.px(56)
            exclusionMode: ExclusionMode.Normal
            WlrLayershell.layer: WlrLayer.Overlay
            WlrLayershell.namespace: "eridu-onair"
            mask: Region { item: root.wanted ? slab : null }

            property real k: 0
            readonly property bool up: root.wanted
            onUpChanged: { slide.to = up ? 1 : 0; slide.restart() }
            Component.onCompleted: { slide.to = up ? 1 : 0; slide.start() }
            NumberAnimation { id: slide; target: win; property: "k"; duration: win.up ? Look.ms(220) : Look.ms(150); easing.type: Easing.BezierSpline; easing.bezierCurve: win.up ? Look.enter : Look.leave; onFinished: if (!win.up) hold.active = false }

            Item {
                id: slab
                readonly property bool rolling: root.phase === "recording"
                readonly property bool held: root.phase === "paused"
                readonly property bool live: rolling || held
                readonly property bool keys: live && (over.hovered || pause.activeFocus || stop.activeFocus)
                anchors.horizontalCenter: parent.horizontalCenter
                y: Look.px(6) - (1 - win.k) * Look.px(60)
                opacity: win.k
                height: Look.px(42)
                width: row.implicitWidth + Look.px(36)
                Behavior on width { NumberAnimation { duration: Look.quick; easing.type: Easing.OutCubic } }
                Accessible.role: Accessible.StaticText
                Accessible.name: word.text + " " + Ryoku.Recorder.elapsedText
                HoverHandler { id: over }

                Slab { anchors.fill: parent; lean: 0.24; radius: Look.px(17); color: Look.hair }
                Slab { anchors.fill: parent; anchors.margins: 1; lean: 0.24; radius: Look.px(16); color: root.phase === "failed" || slab.rolling ? Look.danger : Look.rim }
                Slab { anchors.fill: parent; anchors.margins: Look.px(4); lean: 0.24; radius: Look.px(13); color: Look.void_ }

                Row {
                    id: row
                    anchors.centerIn: parent
                    spacing: Look.px(10)
                    Rectangle {
                        id: dot
                        anchors.verticalCenter: parent.verticalCenter
                        width: Look.px(14); height: width; radius: width / 2
                        color: slab.held ? Look.amber : root.phase === "saved" ? Look.ok : "#F0301A"
                        SequentialAnimation on opacity {
                            running: slab.rolling && !Look.calm; loops: Animation.Infinite
                            onRunningChanged: if (!running) dot.opacity = 1
                            NumberAnimation { to: 0.28; duration: 700; easing.type: Easing.InOutSine }
                            NumberAnimation { to: 1; duration: 700; easing.type: Easing.InOutSine }
                        }
                    }
                    Say {
                        id: word
                        anchors.verticalCenter: parent.verticalCenter
                        voice: "stamp"; size: 20
                        text: root.phase === "arming" || root.phase === "starting" ? I18n.tr("Stand by")
                            : slab.held ? I18n.tr("Paused") : root.phase === "stopping" ? I18n.tr("Saving")
                            : root.phase === "saved" ? I18n.tr("Saved") : root.phase === "failed" ? I18n.tr("Failed") : I18n.tr("On air")
                    }
                    Say {
                        anchors.verticalCenter: parent.verticalCenter
                        visible: slab.live || root.phase === "arming" || root.phase === "stopping"
                        voice: "digits"; size: 19
                        text: root.phase === "arming" ? Ryoku.Recorder.countdownSec : Ryoku.Recorder.elapsedText
                    }
                    Row {
                        anchors.verticalCenter: parent.verticalCenter
                        spacing: Look.px(5)
                        visible: slab.keys || root.phase === "arming"
                        Dial { id: pause; visible: slab.live; size: 28; iconSize: 17; icon: slab.held ? "play_arrow" : ""; tip: slab.held ? I18n.tr("Resume") : I18n.tr("Pause"); onClicked: Ryoku.Recorder.togglePause()
                            Row { anchors.centerIn: parent; spacing: Look.px(3); visible: !slab.held; Repeater { model: 2; Rectangle { width: Look.px(4); height: Look.px(12); radius: 1; color: pause.lit ? Look.onVolt : Look.paper } } }
                        }
                        Dial { id: stop; size: 28; tip: I18n.tr("Stop"); tone: Look.danger; on: true; onClicked: Ryoku.Recorder.stop()
                            Rectangle { anchors.centerIn: parent; width: Look.px(10); height: width; radius: Look.px(2); color: "#ffffff" }
                        }
                    }
                }
            }
        }
    }
}
