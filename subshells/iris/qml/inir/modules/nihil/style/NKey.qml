import QtQuick
import inir.modules.nihil.style

// A round key, solid in the light while on, its word under it.
MouseArea {
    id: root

    property string glyph: ""
    property string word: ""
    property bool on: false
    property bool usable: true
    property real disc: NihilStyle.s(42)

    signal tapped()

    implicitWidth: NihilStyle.s(100)
    implicitHeight: root.disc + NihilStyle.s(20)
    enabled: root.usable
    hoverEnabled: true
    cursorShape: Qt.PointingHandCursor
    opacity: root.usable ? 1 : 0.4
    activeFocusOnTab: activeFocus || root.usable
    Keys.onSpacePressed: root.tapped()
    Keys.onReturnPressed: root.tapped()
    Accessible.role: Accessible.Button
    Accessible.name: root.word
    Accessible.checkable: true
    Accessible.checked: root.on
    onClicked: root.tapped()

    Rectangle {
        id: plate
        x: Math.round((parent.width - width) / 2)
        width: root.disc
        height: width
        radius: width / 2
        color: root.on ? NihilStyle.accent : root.containsMouse ? NihilStyle.fillHover : NihilStyle.fill
        scale: root.pressed ? 0.94 : 1
        Behavior on color { ColorAnimation { duration: NihilStyle.durationShort } }
        Behavior on scale { NumberAnimation { duration: NihilStyle.durationShort } }
        NIcon {
            anchors.centerIn: parent
            text: root.glyph
            size: NihilStyle.s(19)
            color: root.on ? NihilStyle.accentText : NihilStyle.text
        }
        NFocusRing { shown: root.activeFocus }
    }
    NText {
        anchors.horizontalCenter: parent.horizontalCenter
        anchors.bottom: parent.bottom
        width: Math.min(implicitWidth, parent.width - NihilStyle.s(4))
        text: root.word
        font.pixelSize: NihilStyle.textCaption
        color: root.on ? NihilStyle.text : NihilStyle.textSecondary
    }
}
