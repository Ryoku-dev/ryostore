import QtQuick

// The square seal: the style's two glyphs alternating in a checker pattern,
// slightly turned. Its rim is part of the stamp.
Rectangle {
    id: hanko

    required property var look
    property real side: 28

    width: hanko.side
    height: hanko.side
    radius: Math.max(1, hanko.look.px(2))
    rotation: -3
    color: hanko.look.alpha(hanko.look.accent, 0.12)
    border.width: Math.max(1, Math.round(2 * hanko.look.k))
    border.color: hanko.look.alpha(hanko.look.accent, 0.55)

    Grid {
        anchors.centerIn: parent
        columns: 2
        Repeater {
            model: 4
            delegate: Text {
                required property int index
                width: hanko.side * 0.4
                height: width
                horizontalAlignment: Text.AlignHCenter
                verticalAlignment: Text.AlignVCenter
                text: hanko.look.glyphs.charAt((index % 2 + Math.floor(index / 2)) % 2
                    % Math.max(1, hanko.look.glyphs.length))
                font.family: hanko.look.cjkSans
                font.weight: Font.Bold
                font.pixelSize: Math.max(5, Math.round(hanko.side * 0.34))
                color: hanko.look.alpha(hanko.look.accent, 0.70)
            }
        }
    }
}
