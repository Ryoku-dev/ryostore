import QtQuick

// Two targeting brackets, on the top-left and bottom-right corners of the item.
Item {
    id: brackets

    required property var look
    property real inset: 3
    property real arm: 10
    property real startOpacity: 1
    property real endOpacity: 1

    Repeater {
        model: brackets.visible ? 2 : 0
        delegate: Item {
            id: bracket
            required property int index
            readonly property real line: Math.max(1, 1.5 * brackets.look.k)
            readonly property color tone: brackets.look.alpha(brackets.look.accent, 0.65)
            width: brackets.arm
            height: brackets.arm
            x: bracket.index === 0 ? brackets.inset : brackets.width - brackets.arm - brackets.inset
            y: bracket.index === 0 ? brackets.inset : brackets.height - brackets.arm - brackets.inset
            opacity: bracket.index === 0 ? brackets.startOpacity : brackets.endOpacity
            Rectangle {
                y: bracket.index === 0 ? 0 : bracket.height - height
                width: brackets.arm
                height: bracket.line
                color: bracket.tone
            }
            Rectangle {
                x: bracket.index === 0 ? 0 : bracket.width - width
                width: bracket.line
                height: brackets.arm
                color: bracket.tone
            }
        }
    }
}
