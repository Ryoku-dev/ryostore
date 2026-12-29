import QtQuick
import inir.services
import inir.modules.common.widgets
import inir.modules.iris.style
import inir.modules.iris.widgets

// Focus, stopwatch and timer: a figure over the line it walks, and the whole of it is the key that starts and holds it. Small
// shows the one that matters. A right click starts it over; the wheel sets its length while it waits.
Print {
    id: sheet
    body: Item {
        id: page
        readonly property var face: sheet.face
        component Timepiece: Item {
            id: piece
            required property var timer
            property real figure: 40
            property bool marked: true
            readonly property bool live: page.face.live(piece.timer)
            activeFocusOnTab: true
            Keys.onReturnPressed: page.face.toggle(piece.timer.key)
            Keys.onSpacePressed: page.face.toggle(piece.timer.key)
            Accessible.role: Accessible.Button
            Accessible.name: piece.timer.label + ", " + piece.timer.value
            Accessible.onPressAction: page.face.toggle(piece.timer.key)
            Mark {
                leaf: sheet
                flush: true
                text: piece.live ? "pause" : "play_arrow"
                fill: 1
                size: page.face.large && piece.marked ? 44 : 30
                opacity: hover.hovered || piece.live || piece.activeFocus ? 1 : 0.62
                Behavior on opacity { NumberAnimation { duration: IrisStyle.duration(140); easing.type: IrisStyle.feedbackEasing } }
            }
            Figure { leaf: sheet; y: rule.y - implicitHeight - page.face.dp(12); text: piece.timer.value; size: piece.figure; rolls: false }
            Rule { id: rule; leaf: sheet; y: name.y - height - page.face.dp(10); width: parent.width; value: piece.live || piece.timer.paused ? piece.timer.progress : 0; tint: piece.live ? sheet.spark : sheet.ink }
            Foot { id: name; leaf: sheet; y: parent.height - height; width: parent.width; title: piece.timer.label; detail: page.face.state(piece.timer) }
            HoverHandler { id: hover; cursorShape: Qt.PointingHandCursor }
            TapHandler { acceptedButtons: Qt.LeftButton | Qt.RightButton; onTapped: (point, button) => button === Qt.RightButton ? page.face.reset(piece.timer.key) : page.face.toggle(piece.timer.key) }
            WheelHandler {
                enabled: piece.timer.key !== "stopwatch" && !piece.timer.running
                acceptedDevices: PointerDevice.Mouse | PointerDevice.TouchPad
                onWheel: event => piece.timer.key === "focus" ? TimerService.adjustPomodoroLap(event.angleDelta.y > 0 ? 60 : -60) : TimerService.adjustCountdownDuration(event.angleDelta.y > 0 ? 60 : -60)
            }
        }
        Timepiece {
            visible: !page.face.medium
            timer: page.face.lead
            figure: page.face.large ? 88 : 42
            width: page.width
            height: page.face.large ? page.height - page.face.dp(150) : page.height
        }
        Row {
            id: row
            readonly property var shown: page.face.small ? [] : page.face.medium ? page.face.timers : page.face.timers.filter(timer => timer.key !== page.face.lead.key)
            y: page.height - height
            width: page.width
            height: page.face.medium ? page.height : page.face.dp(122)
            spacing: page.face.dp(20)
            Repeater {
                model: row.shown.length
                Timepiece {
                    required property int index
                    timer: row.shown[index] ?? page.face.lead
                    figure: 27
                    marked: false
                    width: Math.floor((row.width - row.spacing * (row.shown.length - 1)) / Math.max(1, row.shown.length))
                    height: row.height
                }
            }
        }
    }
}
