import QtQuick
import inir.services
import inir.modules.iris.style
import inir.modules.iris.components

// A thing to do, said in words. The one that leads is the page's solid key; the rest are words over a line.
Rectangle {
    id: root

    property string text: ""
    property string hint: ""
    property bool lead: false
    readonly property real d: IrisStyle.density
    signal clicked()

    implicitHeight: Math.round(44 * root.d)
    implicitWidth: words.implicitWidth + (root.lead ? Math.round(44 * root.d) : 0)
    radius: height / 2
    color: root.lead ? (hand.containsMouse ? Qt.alpha(IrisTone.solid, 0.88) : IrisTone.solid) : "transparent"
    Behavior on color { enabled: !Recolour.moving; ColorAnimation { duration: IrisStyle.duration(140); easing.type: IrisStyle.feedbackEasing } }
    activeFocusOnTab: true
    Accessible.role: Accessible.Button
    Accessible.name: root.text
    Accessible.onPressAction: root.clicked()
    Keys.onReturnPressed: root.clicked()
    Keys.onSpacePressed: root.clicked()
    Rectangle { anchors.fill: parent; anchors.margins: -Math.round(3 * root.d); visible: root.activeFocus; radius: root.lead ? height / 2 : IrisStyle.radiusChip; color: "transparent"; border.width: 2; border.color: IrisTone.ink }
    Rectangle {
        visible: !root.lead
        y: root.width > words.width + 2 ? root.height - 1 : words.y + words.height + Math.round(2 * root.d)
        width: root.width
        height: 1
        color: hand.containsMouse ? IrisTone.ink : IrisTone.line
    }
    AlbumWords {
        id: words
        x: root.lead ? Math.round((root.width - width) / 2) : 0
        anchors.verticalCenter: parent.verticalCenter
        text: root.text
        color: root.lead ? IrisTone.solidInk : IrisTone.ink
    }
    AlbumWords {
        anchors.right: parent.right
        anchors.rightMargin: Math.round(18 * root.d)
        anchors.verticalCenter: parent.verticalCenter
        visible: root.hint.length > 0
        text: root.hint
        color: Qt.alpha(words.color, 0.6)
    }
    MouseArea { id: hand; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor; onClicked: root.clicked() }
}
