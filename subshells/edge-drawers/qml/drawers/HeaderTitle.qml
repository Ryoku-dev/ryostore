import QtQuick
import "kit"

// A drawer's title, with what the style puts before it, and the ruler under the
// whole header where the style has one. Fills the header it is put in, up to `end`.
Item {
    id: title
    required property var cfg
    required property string text
    property string icon: ""
    property real end: 0                 // kept free at the right
    readonly property real fs: title.cfg.fontSize
    readonly property var trim: Theme.trim

    anchors.fill: parent
    Rectangle {
        id: badge
        readonly property bool disc: title.trim.badge === "disc"
        readonly property bool sign: title.trim.badge === "section"
        visible: title.trim.badge !== "" && (badge.sign || title.icon !== "")
        anchors.verticalCenter: parent.verticalCenter
        width: !badge.visible ? 0 : badge.disc ? parent.height : mark.implicitWidth
        height: parent.height
        radius: height / 2
        color: badge.disc ? title.trim.badgeFill : "transparent"
        Text {
            id: mark
            anchors.centerIn: parent
            text: badge.sign ? "§" : title.icon
            color: title.trim.badgeInk
            font.family: badge.sign ? title.trim.figures : Theme.icons
            font.pixelSize: badge.sign ? title.fs + 1 : badge.disc ? title.fs + 3 : title.fs + 6
        }
    }
    PlainLabel {
        anchors.left: badge.right
        anchors.leftMargin: badge.visible ? 8 : 0
        anchors.right: parent.right
        anchors.rightMargin: title.end
        anchors.verticalCenter: parent.verticalCenter
        cfg: title.cfg
        text: title.text
        fs: title.fs + (title.trim.ruled ? 1 : 4)
        strong: true
        heading: true
        engraved: true
    }
    Loader {
        anchors.top: parent.bottom
        anchors.topMargin: -3
        width: parent.width
        sourceComponent: title.trim.ruled ? ruler : title.trim.etched ? rule : null
        Component { id: ruler; Ruler {} }
        Component { id: rule; CyberRule {} }
    }
}
