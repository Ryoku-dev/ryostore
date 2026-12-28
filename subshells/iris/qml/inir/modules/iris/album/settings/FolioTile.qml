import QtQuick
import inir.services
import inir.modules.iris.components
import inir.modules.iris.style
import inir.modules.iris.prism.core
import inir.modules.iris.prism.controls

// Something a person flips or reads often (Home's Every day) as a track: its glyph on a small tile, white (black by day)
// while it is on, its name and what it holds now. A press acts.
Item {
    id: root
    property string glyph: "tune"
    property string label: ""
    property string says: ""
    property bool on: false
    property bool isSwitch: true
    // Offered to add (Home's Edit): faint until pointed, a plus for its mark.
    property bool offer: false
    // Home's Edit: the tile comes off from its corner.
    property bool removable: false
    signal clicked()
    signal removeClicked()

    implicitHeight: Math.max(PrismTheme.dp(56), words.implicitHeight + PrismTheme.dp(18))

    Rectangle {
        id: mark
        width: PrismTheme.dp(38)
        height: width
        anchors.verticalCenter: parent.verticalCenter
        radius: IrisStyle.radiusChip
        color: root.on ? IrisTone.solid : press.containsMouse ? IrisTone.hover : IrisTone.key
        opacity: root.offer && !press.containsMouse && !press.activeFocus ? 0.6 : 1
        scale: press.pressed ? 0.95 : 1
        Behavior on scale { NumberAnimation { duration: PrismTheme.ms(140); easing.type: Easing.OutCubic } }
        Behavior on color { enabled: !Recolour.moving; ColorAnimation { duration: PrismTheme.ms(180); easing.type: Easing.OutCubic } }
        PrismGlyph {
            anchors.centerIn: parent
            text: root.offer ? "add" : root.glyph
            filled: true
            iconSize: PrismTheme.dp(20)
            color: root.on ? IrisTone.solidInk : root.offer ? PrismTheme.ink2 : PrismTheme.ink
        }
        Rectangle {
            visible: press.activeFocus
            anchors.fill: parent
            anchors.margins: -PrismTheme.dp(3)
            radius: parent.radius + PrismTheme.dp(3)
            color: "transparent"
            border.width: PrismTheme.dp(2)
            border.color: PrismTheme.ink
        }
    }
    Column {
        id: words
        x: mark.width + PrismTheme.dp(12)
        width: parent.width - x - (root.removable ? PrismTheme.dp(36) : 0)
        anchors.verticalCenter: parent.verticalCenter
        PrismText {
            width: parent.width
            text: root.label
            color: root.offer && !press.containsMouse ? PrismTheme.ink2 : PrismTheme.ink
            font.pixelSize: PrismTheme.row
            font.weight: Font.DemiBold
            wrapMode: Text.WordWrap
            maximumLineCount: 2
            elide: Text.ElideRight
            lineHeight: 1.05
        }
        PrismText {
            visible: text.length > 0
            width: parent.width
            text: root.says
            color: PrismTheme.ink2
            font.pixelSize: PrismTheme.small
        }
    }
    Rectangle {
        anchors.bottom: parent.bottom
        x: words.x
        width: parent.width - x
        height: 1
        color: IrisTone.line
    }
    MouseArea {
        id: press
        anchors.fill: parent
        hoverEnabled: true
        cursorShape: Qt.PointingHandCursor
        activeFocusOnTab: true
        Accessible.role: root.isSwitch && !root.offer && !root.removable ? Accessible.CheckBox : Accessible.Button
        Accessible.name: root.removable ? Translation.tr("Remove %1").arg(root.label)
            : root.offer ? Translation.tr("Add %1").arg(root.label) : root.label
        Accessible.description: root.says
        Accessible.checked: root.on
        Accessible.onPressAction: press.activate()
        Keys.onReturnPressed: press.activate()
        Keys.onSpacePressed: press.activate()
        function activate(): void { if (root.removable) root.removeClicked(); else root.clicked() }
        onClicked: root.clicked()
    }
    Loader {
        active: root.removable
        anchors.right: parent.right
        anchors.rightMargin: PrismTheme.dp(4)
        anchors.verticalCenter: parent.verticalCenter
        sourceComponent: PrismRound {
            implicitWidth: PrismTheme.dp(24)
            glyphSize: PrismTheme.dp(15)
            glyph: "remove"
            Accessible.name: Translation.tr("Remove %1").arg(root.label)
            onClicked: root.removeClicked()
        }
    }
}
