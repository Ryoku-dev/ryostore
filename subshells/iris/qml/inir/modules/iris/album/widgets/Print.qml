import QtQuick
import Quickshell.Widgets
import inir.modules.iris.style

// One of Album's own widgets: its cover, and what the widget says on it. `face` is the family's face for the same widget, whose
// readings and options it draws. The words stand at the foot, where the page is; the head is the picture's and a drawing's.
// Drawn bare (its background off), only the words are left, in the ink the wallpaper asks for.
Item {
    id: root

    property var face: null
    property var tone: IrisTone.now
    property Component backdrop: null
    property Component body: null
    readonly property bool bare: root.face?.clear ?? false
    readonly property color ink: root.bare ? root.face.ink : root.tone.ink
    readonly property color ink2: root.bare ? root.face.inkSecondary : root.tone.ink2
    readonly property color ink3: root.bare ? root.face.inkTertiary : root.tone.ink3
    // The one mark that lives on a widget (the second hand, the sun, now): the picture's hue. Everything else is ink.
    readonly property color spark: root.bare ? root.face.accent : root.tone.voice
    readonly property color key: Qt.alpha(root.ink, root.tone.light ? 0.13 : 0.2) // iris-literal: a line's empty part on a cover
    // What is said on a fill of ink (today's disc, a done task's check).
    readonly property color knock: root.bare ? root.face.knockout : root.tone.solidInk
    readonly property color danger: root.face?.danger ?? IrisStyle.danger
    readonly property real pad: root.face?.edgePad ?? 0
    anchors.fill: parent

    Loader {
        anchors.fill: parent
        active: root.face !== null && !root.bare && root.face.plated
        sourceComponent: Plate {
            face: root.face
            tone: root.tone
            bringsOwn: root.backdrop !== null
            ClippingRectangle {
                anchors.fill: parent
                visible: root.backdrop !== null
                radius: root.face.radius
                color: "transparent"
                Loader { anchors.fill: parent; active: root.backdrop !== null; sourceComponent: root.backdrop }
            }
        }
    }
    Loader {
        anchors.fill: parent
        anchors.margins: root.pad
        active: root.face !== null
        sourceComponent: root.body
    }
}
