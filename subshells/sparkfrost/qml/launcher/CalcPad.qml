pragma ComponentBehavior: Bound

import QtQuick
import "../common"

// The calculator in the launcher's right card: what is typed, what it comes
// to, and keys for the mouse. A key struck on the keyboard lights up here.
Item {
    id: root

    property var plate: null
    property var item: null
    property string typed: ""
    readonly property int pad: 16
    readonly property var keys: ["C", "(", ")", "⌫", "÷", "7", "8", "9", "√", "×", "4", "5", "6", "^", "−", "1", "2", "3", "%", "+", "0", ".", "π", "="]
    readonly property int face: Math.max(84, Math.min(130, Math.round(root.height * 0.28)))
    readonly property real cell: (root.width - 2 * root.pad + 6) / 5
    readonly property real line: Math.min(76, (root.height - root.face - 2 * root.pad + 6) / 5)

    property string last: ""
    property string was: ""
    onTypedChanged: {
        const c = root.typed.length > root.was.length ? root.typed.slice(-1) : (root.typed.length === root.was.length - 1 ? "⌫" : "");
        root.was = root.typed;
        root.last = ({
                "*": "×",
                "/": "÷",
                "-": "−",
                ",": "."
            })[c] ?? c;
        lit.restart();
    }
    property real flash: 0
    NumberAnimation {
        id: lit
        target: root
        property: "flash"
        from: 1
        to: 0
        duration: Theme.t500
        easing.type: Easing.OutCubic
    }

    // ── The face
    MarkedBox {
        x: root.pad
        y: root.pad
        width: root.width - 2 * root.pad
        height: root.face - 8
        lit: root.flash > 0.3
    }
    Txt {
        x: root.pad + 14
        y: root.pad + 10
        width: root.width - 2 * x
        horizontalAlignment: Text.AlignRight
        text: root.item?.sub ?? ""
        elide: Text.ElideLeft
        mono: true
        font.pixelSize: 14
        color: Theme.text2
    }
    Txt {
        id: out
        x: root.pad + 14
        y: root.pad + root.face - 8 - height - 8
        width: root.width - 2 * x
        horizontalAlignment: Text.AlignRight
        text: root.item?.title ?? "0"
        font.pixelSize: Math.min(40, Math.max(17, Math.floor(width / Math.max(1, text.length) * 1.65)))
        weight: Font.Light
        color: root.item?.open ? Theme.text3 : Theme.select
    }
    Txt {
        x: root.pad + 14
        anchors.verticalCenter: out.verticalCenter
        text: "="
        font.pixelSize: 26
        weight: Font.Light
        color: Theme.accent
    }

    // ── The keys
    Repeater {
        model: root.keys
        delegate: Item {
            id: key
            required property string modelData
            required property int index
            readonly property bool op: !/[\d.]/.test(key.modelData)
            readonly property bool equals: key.modelData === "="
            readonly property real now: root.last === key.modelData ? root.flash : 0
            x: root.pad + key.index % 5 * root.cell
            y: root.pad + root.face + Math.floor(key.index / 5) * root.line
            width: root.cell * (key.equals ? 2 : 1) - 6
            height: root.line - 6
            scale: hand.pressed ? 0.95 : 1
            Behavior on scale {
                NumberAnimation {
                    duration: Theme.t100
                }
            }
            Rectangle {
                anchors.fill: parent
                color: key.equals ? Theme.alpha(Theme.accent, hand.containsMouse ? 0.42 : 0.26) : (hand.containsMouse ? Theme.hover : Theme.alpha(key.op ? Theme.lift : Theme.raised, 0.5))
                border.width: 1
                border.color: hand.containsMouse || key.equals ? Theme.alpha(Theme.accent, 0.8) : Theme.hairline
            }
            Rectangle {
                anchors.fill: parent
                color: Theme.accent
                opacity: 0.45 * key.now
            }
            Txt {
                anchors.centerIn: parent
                text: key.modelData
                font.pixelSize: 17
                weight: key.op ? Font.Medium : Font.Normal
                color: key.modelData === "C" ? Theme.accent : (key.op ? Theme.gold : Theme.text1)
            }
            MouseArea {
                id: hand
                anchors.fill: parent
                hoverEnabled: true
                cursorShape: Qt.PointingHandCursor
                onClicked: root.plate.strike(key.modelData)
            }
            Accessible.role: Accessible.Button
            Accessible.name: key.modelData
        }
    }
}
