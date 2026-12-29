import QtQuick
import inir.modules.waffle.looks

// A key on a face, in the face's own inks so it reads on glass and bare on the wallpaper: a glyph, a word, or both.
// `lit` fills it with the accent (what runs, what is chosen).
MouseArea {
    id: root

    required property var face
    property string glyph: ""
    property string label: ""
    property bool lit: false
    property real glyphSize: root.face.dp(17)
    readonly property color ink: root.lit ? root.face.accentForeground : root.face.foreground

    readonly property real lead: icon.visible ? icon.width + row.spacing : 0
    implicitWidth: root.label.length > 0 ? root.lead + word.implicitWidth + root.face.dp(22) : root.face.dp(32)
    implicitHeight: root.face.dp(32)
    opacity: root.enabled ? 1 : 0.46
    hoverEnabled: root.enabled
    cursorShape: Qt.PointingHandCursor
    acceptedButtons: Qt.LeftButton | Qt.RightButton
    activeFocusOnTab: activeFocus || root.enabled
    Keys.onSpacePressed: if (root.enabled) root.clicked(null)
    Keys.onReturnPressed: if (root.enabled) root.clicked(null)
    Accessible.role: Accessible.Button
    Accessible.name: root.label || root.glyph

    Rectangle {
        anchors.fill: parent
        radius: Math.min(Looks.radius.medium, height / 3)
        color: root.lit ? root.face.accent : Qt.alpha(root.face.foreground, root.pressed ? 0.2 : root.containsMouse ? 0.14 : 0.07)
        border.width: root.activeFocus ? 1 : 0
        border.color: root.face.accent
        scale: root.pressed ? 0.95 : 1
        Behavior on color { ColorAnimation { duration: Looks.effectiveDuration(100) } }
        Behavior on scale { NumberAnimation { duration: Looks.effectiveDuration(100) } }
    }
    Row {
        id: row
        x: Math.round((parent.width - width) / 2)
        y: Math.round((parent.height - height) / 2)
        spacing: root.face.dp(6)
        FaceIcon {
            id: icon
            anchors.verticalCenter: parent.verticalCenter
            visible: root.glyph.length > 0
            text: root.glyph
            size: root.glyphSize
            color: root.ink
        }
        FaceText {
            id: word
            anchors.verticalCenter: parent.verticalCenter
            width: Math.min(implicitWidth, root.width - root.face.dp(22) - root.lead)
            visible: root.label.length > 0
            text: root.label
            font.pixelSize: root.face.dp(12)
            font.weight: Font.Medium
            color: root.ink
        }
    }
}
