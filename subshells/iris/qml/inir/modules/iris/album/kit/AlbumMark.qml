import QtQuick
import inir.services
import inir.modules.common.widgets
import inir.modules.iris.style

// A glyph that acts, bare: Album puts no disc or capsule behind its transport. Under the hand it takes a soft plate, and
// pressed it gives a little, as Music's keys do.
MouseArea {
    id: root

    property string glyph: ""
    property string label: ""
    property bool filled: true
    property bool on: false
    property real size: Math.round(22 * IrisStyle.density)
    property color ink: root.on ? IrisStyle.accent : IrisStyle.text
    property bool plate: true
    // The air round the glyph: a mark at the end of a row reaches past it by this much, so its glyph ends where the text does.
    readonly property real air: Math.round((root.implicitWidth - root.size) / 2)

    implicitWidth: Math.round(root.size * 1.75)
    implicitHeight: implicitWidth
    hoverEnabled: true
    cursorShape: Qt.PointingHandCursor
    opacity: root.enabled ? 1 : 0.35
    activeFocusOnTab: true
    Accessible.role: Accessible.Button
    Accessible.name: root.label
    Keys.onReturnPressed: root.clicked(null)
    Keys.onSpacePressed: root.clicked(null)

    Rectangle {
        anchors.fill: parent
        radius: Math.min(width, height) / 2
        color: root.pressed ? IrisStyle.fillActive : IrisStyle.fillHover
        opacity: root.plate && (root.containsMouse || root.activeFocus) ? 1 : 0
        Behavior on opacity { NumberAnimation { duration: IrisStyle.duration(140); easing.type: IrisStyle.feedbackEasing } }
    }
    MaterialSymbol {
        anchors.centerIn: parent
        text: root.glyph
        fill: root.filled ? 1 : 0
        iconSize: root.size
        color: root.ink
        scale: root.pressed ? 0.86 : 1
        Behavior on scale { NumberAnimation { duration: IrisStyle.duration(160); easing.type: Easing.OutBack } }
        Behavior on color { enabled: !Recolour.moving; ColorAnimation { duration: IrisStyle.duration(140); easing.type: IrisStyle.feedbackEasing } }
    }
}
