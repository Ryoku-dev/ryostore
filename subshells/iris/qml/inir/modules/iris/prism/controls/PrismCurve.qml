import QtQuick
import QtQuick.Shapes
import inir.services
import inir.modules.iris.prism.core

// A motion curve drawn as itself: the line from rest to arrival on the night the movements' cards
// share, its two handles as solid discs on hairline arms. Dragging a handle reshapes the curve as it goes; release writes the four numbers once.
Item {
    id: root
    property var value: [0.16, 1, 0.3, 1]
    signal committed(var value)

    property var live: Array.from(root.value ?? [0.16, 1, 0.3, 1]).map(Number)
    property bool held: false
    onValueChanged: if (!root.held) root.live = Array.from(root.value ?? [0.16, 1, 0.3, 1]).map(Number)

    implicitWidth: PrismTheme.dp(460)
    implicitHeight: PrismTheme.dp(250)

    // Room above and below the plot: a curve may overshoot its arrival or dip before it leaves.
    readonly property real pad: PrismTheme.dp(16)
    readonly property real inset: PrismTheme.dp(34)
    readonly property real span: root.width - root.inset * 2
    readonly property real box: (root.height - root.pad * 2) / 1.5
    readonly property real base: root.pad + root.box * 1.25
    readonly property color arm: Qt.alpha(PrismTheme.paper, 0.34) // iris-literal: a handle's arm on the night
    function px(x: real): real { return root.inset + x * root.span }
    function py(y: real): real { return root.base - y * root.box }

    Rectangle {
        anchors.fill: parent
        radius: PrismTheme.dp(16)
        color: PrismTheme.night
    }
    // Where it leaves from and where it arrives.
    Repeater {
        model: 2
        delegate: Rectangle {
            required property int index
            x: root.inset
            y: root.py(index)
            width: root.span
            height: 1
            color: Qt.alpha(PrismTheme.paper, index === 1 ? 0.2 : 0.09)
        }
    }

    Shape {
        anchors.fill: parent
        preferredRendererType: Shape.CurveRenderer
        ShapePath {
            strokeColor: root.arm
            strokeWidth: 1
            fillColor: "transparent"
            startX: root.px(0); startY: root.py(0)
            PathLine { x: root.px(root.live[0]); y: root.py(root.live[1]) }
        }
        ShapePath {
            strokeColor: root.arm
            strokeWidth: 1
            fillColor: "transparent"
            startX: root.px(1); startY: root.py(1)
            PathLine { x: root.px(root.live[2]); y: root.py(root.live[3]) }
        }
        ShapePath {
            strokeColor: Qt.alpha(PrismTheme.glow, 0.18)
            strokeWidth: PrismTheme.dp(10)
            fillColor: "transparent"
            capStyle: ShapePath.RoundCap
            startX: root.px(0); startY: root.py(0)
            PathCubic {
                control1X: root.px(root.live[0]); control1Y: root.py(root.live[1])
                control2X: root.px(root.live[2]); control2Y: root.py(root.live[3])
                x: root.px(1); y: root.py(1)
            }
        }
        ShapePath {
            strokeColor: PrismTheme.glow
            strokeWidth: PrismTheme.dp(3)
            fillColor: "transparent"
            capStyle: ShapePath.RoundCap
            startX: root.px(0); startY: root.py(0)
            PathCubic {
                control1X: root.px(root.live[0]); control1Y: root.py(root.live[1])
                control2X: root.px(root.live[2]); control2Y: root.py(root.live[3])
                x: root.px(1); y: root.py(1)
            }
        }
    }

    Repeater {
        model: 2
        delegate: Rectangle {
            id: handle
            required property int index
            width: PrismTheme.dp(16)
            height: width
            radius: width / 2
            x: root.px(root.live[handle.index * 2]) - width / 2
            y: root.py(root.live[handle.index * 2 + 1]) - height / 2
            color: PrismTheme.paper
            border.width: handle.activeFocus ? PrismTheme.dp(3) : 0
            border.color: PrismTheme.accent
            activeFocusOnTab: true
            Accessible.role: Accessible.Slider
            Accessible.name: handle.index === 0 ? Translation.tr("How it leaves") : Translation.tr("How it arrives")
            function nudge(x: real, y: real): void {
                const next = root.live.slice()
                next[handle.index * 2] = Math.round(Math.max(0, Math.min(1, next[handle.index * 2] + x)) * 100) / 100
                next[handle.index * 2 + 1] = Math.round(Math.max(-0.25, Math.min(1.25, next[handle.index * 2 + 1] + y)) * 100) / 100
                root.live = next
                root.committed(next.slice())
            }
            Keys.onLeftPressed: handle.nudge(-0.02, 0)
            Keys.onRightPressed: handle.nudge(0.02, 0)
            Keys.onUpPressed: handle.nudge(0, 0.02)
            Keys.onDownPressed: handle.nudge(0, -0.02)
            scale: drag.pressed ? 1.2 : drag.containsMouse ? 1.1 : 1
            Behavior on scale { NumberAnimation { duration: PrismTheme.ms(140); easing.type: Easing.OutCubic } }
            MouseArea {
                id: drag
                anchors.fill: parent
                anchors.margins: -PrismTheme.dp(8)
                hoverEnabled: true
                preventStealing: true
                cursorShape: Qt.SizeAllCursor
                onPressed: root.held = true
                onPositionChanged: mouse => {
                    if (!pressed) return
                    const point = mapToItem(root, mouse.x, mouse.y)
                    const next = root.live.slice()
                    next[handle.index * 2] = Math.round(Math.max(0, Math.min(1, (point.x - root.inset) / root.span)) * 100) / 100
                    next[handle.index * 2 + 1] = Math.round(Math.max(-0.25, Math.min(1.25, (root.base - point.y) / root.box)) * 100) / 100
                    root.live = next
                }
                onReleased: { root.committed(root.live.slice()); root.held = false }
                onCanceled: { root.held = false; root.live = Array.from(root.value).map(Number) }
            }
        }
    }
}
