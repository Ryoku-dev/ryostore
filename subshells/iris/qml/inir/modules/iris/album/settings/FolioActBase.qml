import QtQuick
import inir.services
import inir.modules.common.widgets
import inir.modules.iris.components
import inir.modules.iris.style

// Something a place does, as a wide card: its word at one end in the quiet ink, its mark at the other in the accent.
Item {
    id: root
    property string text: ""
    property string glyph: ""
    property real d: IrisStyle.density
    property real radius: IrisStyle.radiusCard
    property color ink: IrisStyle.text
    property color inkQuiet: IrisStyle.subtext
    property color tint: IrisStyle.accent
    property real textSize: IrisStyle.typeLabel
    // The act that ends what is being done: the accent's water stands in it.
    property bool lit: false
    signal clicked()
    implicitHeight: Math.max(Math.round(42 * root.d), word.implicitHeight + Math.round(20 * root.d))
    implicitWidth: word.implicitWidth + Math.round(64 * root.d)

    activeFocusOnTab: visible
    Accessible.role: Accessible.Button
    Accessible.name: root.text
    Accessible.onPressAction: root.clicked()
    Keys.onSpacePressed: root.clicked()
    Keys.onReturnPressed: root.clicked()

    FolioSlab {
        anchors.fill: parent
        radius: root.radius
        lit: root.lit
        pointed: area.containsMouse
        pressed: area.pressed
        keyed: root.activeFocus
    }
    IrisText {
        id: word
        x: Math.round(16 * root.d)
        width: mark.x - x - Math.round(8 * root.d)
        anchors.verticalCenter: parent.verticalCenter
        text: root.text
        color: root.lit || area.containsMouse || root.activeFocus ? root.ink : root.inkQuiet
        font.pixelSize: root.textSize
        font.weight: IrisStyle.weight(Font.Medium)
        wrapMode: Text.Wrap
        maximumLineCount: 2
        elide: Text.ElideRight
        Behavior on color { enabled: !Recolour.moving; ColorAnimation { duration: IrisStyle.duration(140); easing.type: IrisStyle.feedbackEasing } }
    }
    MaterialSymbol {
        id: mark
        anchors.right: parent.right
        anchors.rightMargin: Math.round(16 * root.d)
        anchors.verticalCenter: parent.verticalCenter
        text: root.glyph
        fill: 1
        iconSize: Math.round(19 * root.d)
        color: root.lit ? root.ink : root.tint
    }
    MouseArea {
        id: area
        anchors.fill: parent
        hoverEnabled: true
        cursorShape: Qt.PointingHandCursor
        onClicked: root.clicked()
    }
}
