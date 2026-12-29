import QtQuick
import "../common"

// A tone to pick, as a small round of its two colours.
Item {
    id: sw
    property string tone: "ice"
    property bool chosen: false
    // The tag or frame whose own two colours "custom" shows.
    property var of: null
    signal picked
    readonly property var pair: Tags.colorsOf(Object.assign({}, sw.of ?? {}, {
        tone: sw.tone
    }))

    width: 30
    height: 30

    Rectangle {
        anchors.centerIn: parent
        width: 24
        height: 24
        radius: 12
        border.width: sw.chosen ? 2 : 1
        border.color: sw.chosen ? Theme.khaki : (swMouse.containsMouse ? Theme.hoverEdge : Theme.hairline)
        gradient: Gradient {
            orientation: Gradient.Horizontal
            GradientStop {
                position: 0
                color: sw.pair[0]
            }
            GradientStop {
                position: 1
                color: sw.pair[1]
            }
        }
    }
    MouseArea {
        id: swMouse
        anchors.fill: parent
        hoverEnabled: true
        cursorShape: Qt.PointingHandCursor
        onClicked: sw.picked()
    }
    SwatchTip {
        shown: swMouse.containsMouse
        text: I18n.t("tone_" + sw.tone)
    }
}
