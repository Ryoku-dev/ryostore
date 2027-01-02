import QtQuick
import QtQuick.Shapes
import "kit"
import "cyber.js" as Cyber

// A drawer's title, with what the style puts before it, and the ruler under the
// whole header where the style has one. Fills the header it is put in, from `start` up to
// `end`; one without an icon, as of a page inside a drawer, has nothing before it.
Item {
    id: title
    required property real fs
    required property string text
    property string icon: ""
    property real start: 0               // kept free at the left
    property real end: 0                 // and at the right
    readonly property var trim: Theme.trim

    anchors.fill: parent
    Rectangle {
        id: badge
        readonly property bool disc: title.trim.badge === "disc"
        readonly property bool sign: title.trim.badge === "section"
        visible: title.trim.badge !== "" && title.icon !== ""
        anchors.left: parent.left
        anchors.leftMargin: title.start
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
        Component { id: rule; Rule {} }
    }

    component Trace: ShapePath {
        property var lines: []
        fillColor: "transparent"
        strokeWidth: 1.2
        joinStyle: ShapePath.MiterJoin
        PathMultiline { paths: lines.map(l => l.map(p => Qt.point(p[0], p[1]))) }
    }
    // Original: two traces, one of which steps down and runs to a pad. As high as Lithic's
    // ruler, so that it is as far from what follows.
    component Rule: Shape {
        id: rule
        readonly property real bend: width * 0.44
        height: 7
        preferredRendererType: Shape.CurveRenderer
        Trace { strokeColor: Theme.accent; lines: [[[0, 1], [rule.bend, 1], [rule.bend + 3.5, 4.5], [rule.width - 5, 4.5]], Cyber.pad(rule.width - 3, 4.5, 2)] }
        Trace { strokeColor: Qt.rgba(Theme.accent.r, Theme.accent.g, Theme.accent.b, 0.4); lines: [[[0, 4.5], [rule.bend - 9, 4.5]], Cyber.pad(rule.bend - 7, 4.5, 2)] }
    }
}
