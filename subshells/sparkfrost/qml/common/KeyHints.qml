pragma ComponentBehavior: Bound

import QtQuick

// What the keys do, along the foot of a full surface: a cap and a word for
// each. `keys` holds [cap, text key] pairs; a cap that is one of `signs` can
// also be clicked.
Row {
    id: root

    property var keys: []
    property var signs: []
    property color wordColor: Theme.text2

    signal pressed(string sign)

    spacing: 16

    Repeater {
        model: root.keys

        Row {
            id: hint
            required property var modelData
            readonly property string cap: hint.modelData[0]
            readonly property bool sign: root.signs.includes(hint.cap)
            readonly property bool warm: hint.sign && way.containsMouse
            spacing: 6

            Rectangle {
                anchors.verticalCenter: parent.verticalCenter
                width: Math.max(height, face.width + 12)
                height: 20
                color: hint.warm ? Theme.hover : Theme.alpha(Theme.deepest, 0.72)
                border.width: 1
                border.color: hint.warm ? Theme.accent : Theme.alpha(Theme.khaki, 0.42)

                Row {
                    id: face
                    anchors.centerIn: parent

                    // Few fonts have arrows worth looking at.
                    Repeater {
                        model: hint.cap === "← →" ? ["chevronLeft", "chevronRight"] : []
                        Icon {
                            required property string modelData
                            name: modelData
                            size: 12
                            color: Theme.text1
                        }
                    }
                    Txt {
                        visible: hint.cap !== "← →"
                        text: visible ? hint.cap : ""
                        font.pixelSize: 11
                        weight: Font.Medium
                    }
                }
                MouseArea {
                    id: way
                    width: hint.width
                    height: hint.height
                    enabled: hint.sign
                    hoverEnabled: true
                    cursorShape: hint.sign ? Qt.PointingHandCursor : Qt.ArrowCursor
                    onClicked: root.pressed(hint.cap)
                }
            }
            Txt {
                anchors.verticalCenter: parent.verticalCenter
                text: I18n.t(hint.modelData[1])
                font.pixelSize: 12
                color: root.wordColor
            }
        }
    }
}
