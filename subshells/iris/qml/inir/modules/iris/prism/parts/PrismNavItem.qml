import QtQuick
import inir.services
import inir.modules.iris.prism.core
import inir.modules.iris.prism.controls

Item {
    id: root
    property string glyph: "circle"
    property string text: ""
    property color tone: PrismTheme.accent
    readonly property color voice: PrismTheme.inkOf(root.tone)
    property bool current: false
    property string trailing: ""
    property bool changed: false
    // Its subject is switched off (the Dock taken off the screen): the name steps back and says so.
    property bool off: false
    // Where the mark stands: a page under its chapter stands in from the chapter's mark.
    property real inset: PrismTheme.dp(9)
    signal clicked()
    signal trailingClicked()
    signal focused()

    // macOS's sidebar rhythm: a page a little more than its name's height, so the whole list is seen in fewer screens.
    implicitHeight: PrismTheme.dp(32)
    readonly property bool pointed: area.containsMouse || (tail.item?.pointed ?? false)
    readonly property bool engaged: root.pointed || area.activeFocus || (tail.item?.focused ?? false)

    // The page you are on is lit from its near edge: a wash of its chapter's tone that leaves toward the far end, and
    // the light's source, a short bar in the tone's voice with its glow.
    // A page standing in under its chapter is washed from where it stands in, so the chapter's thread stays clear.
    PrismFade {
        x: Math.max(0, root.inset - PrismTheme.dp(9))
        width: parent.width - x
        height: parent.height
        tone: area.pressed ? PrismTheme.fillPress : root.current ? PrismTheme.washNear(root.tone)
            : root.engaged ? PrismTheme.fillHover : Qt.alpha(PrismTheme.fillHover, 0)
        border.width: area.activeFocus ? 1 : 0
        border.color: root.voice
    }
    PrismLitEdge {
        x: Math.max(0, root.inset - PrismTheme.dp(9))
        height: parent.height
        tone: root.voice
        shown: root.current
    }
    onCurrentChanged: if (root.current && PrismTheme.motion) pop.restart()
    // The page's mark in ink, quiet at rest (a tinted mark on every line read as one blue column, and a plate per line
    // as a grid of boxes): only the page you are on lights its mark, in its chapter's tone.
    PrismGlyph {
        id: icon
        x: root.inset
        anchors.verticalCenter: parent.verticalCenter
        width: PrismTheme.dp(20)
        horizontalAlignment: Text.AlignHCenter
        text: root.glyph
        iconSize: PrismTheme.dp(18)
        filled: root.current
        color: root.current ? root.voice : root.engaged ? PrismTheme.ink : PrismTheme.ink2
        Behavior on color { enabled: !Recolour.moving; ColorAnimation { duration: PrismTheme.ms(160); easing.type: Easing.OutCubic } }
        SequentialAnimation {
            id: pop
            NumberAnimation { target: icon; property: "scale"; to: 0.84; duration: PrismTheme.ms(70); easing.type: Easing.OutQuad }
            NumberAnimation { target: icon; property: "scale"; to: 1; duration: PrismTheme.ms(280); easing.type: Easing.OutBack; easing.overshoot: 2.2 }
        }
    }
    PrismText {
        anchors.left: icon.right
        anchors.leftMargin: PrismTheme.dp(10)
        anchors.right: parent.right
        anchors.rightMargin: PrismTheme.dp(root.trailing.length > 0 ? 36 : root.changed ? 24 : 8) + (root.off ? offWord.width + PrismTheme.dp(6) : 0)
        anchors.verticalCenter: parent.verticalCenter
        text: root.text
        // One size at rest, pointed and chosen (macOS sidebars): the name never jumps under the pointer; weight and
        // colour say where you are. A long name in a long language is cut at its end, never shrunk.
        font.pixelSize: PrismTheme.row
        elide: Text.ElideRight
        font.weight: root.current ? Font.DemiBold : Font.Medium
        color: root.current ? root.voice : root.engaged ? PrismTheme.ink : root.off ? PrismTheme.ink2 : PrismTheme.inkNav
        Behavior on color { enabled: !Recolour.moving; ColorAnimation { duration: PrismTheme.ms(160); easing.type: Easing.OutCubic } }
    }
    PrismText {
        id: offWord
        visible: root.off
        anchors.right: parent.right
        anchors.rightMargin: PrismTheme.dp(root.changed ? 24 : 10)
        anchors.verticalCenter: parent.verticalCenter
        text: Translation.tr("Off")
        color: PrismTheme.ink2
        font.pixelSize: PrismTheme.small
    }
    Rectangle {
        anchors.right: parent.right
        anchors.rightMargin: PrismTheme.dp(12)
        anchors.verticalCenter: parent.verticalCenter
        width: PrismTheme.dp(5)
        height: width
        radius: width / 2
        visible: scale > 0 && !(tail.active && root.engaged)
        scale: root.changed ? 1 : 0
        // Quiet at rest: with many pages changed, bright dots out-shouted the names.
        color: root.current || root.pointed ? PrismTheme.ink : PrismTheme.ink2
        Behavior on scale { NumberAnimation { duration: PrismTheme.ms(220); easing.type: Easing.OutBack } }
        Behavior on color { enabled: !Recolour.moving; ColorAnimation { duration: PrismTheme.ms(140); easing.type: Easing.OutCubic } }
    }
    MouseArea {
        id: area
        anchors.fill: parent
        hoverEnabled: true
        cursorShape: Qt.PointingHandCursor
        Accessible.role: Accessible.PageTab
        Accessible.name: root.text
        Accessible.description: [root.off ? Translation.tr("Off") : "", root.changed ? Translation.tr("Changed here") : ""].filter(said => said.length > 0).join(", ")
        Accessible.selected: root.current
        Accessible.onPressAction: root.clicked()
        activeFocusOnTab: true
        onActiveFocusChanged: if (activeFocus) root.focused()
        Keys.onReturnPressed: root.clicked()
        Keys.onSpacePressed: root.clicked()
        onClicked: root.clicked()
    }
    Loader {
        id: tail
        active: root.trailing.length > 0
        anchors.right: parent.right
        width: PrismTheme.dp(34)
        height: parent.height
        sourceComponent: Item {
            readonly property bool pointed: tailArea.containsMouse
            readonly property bool focused: tailArea.activeFocus
            PrismGlyph {
                visible: root.engaged
                anchors.right: parent.right
                anchors.rightMargin: PrismTheme.dp(10)
                anchors.verticalCenter: parent.verticalCenter
                text: root.trailing
                iconSize: PrismTheme.dp(15)
                color: tailArea.activeFocus ? PrismTheme.navVoice : tailArea.containsMouse ? PrismTheme.ink : PrismTheme.ink2
            }
            MouseArea {
                id: tailArea
                anchors.fill: parent
                hoverEnabled: true
                cursorShape: Qt.PointingHandCursor
                Accessible.role: Accessible.Button
                Accessible.name: Translation.tr("Unpin")
                Accessible.onPressAction: root.trailingClicked()
                activeFocusOnTab: visible
                Keys.onReturnPressed: root.trailingClicked()
                Keys.onSpacePressed: root.trailingClicked()
                onClicked: root.trailingClicked()
            }
        }
    }
}
