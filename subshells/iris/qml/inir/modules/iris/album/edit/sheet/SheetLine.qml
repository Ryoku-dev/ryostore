import QtQuick
import QtQuick.Layouts
import inir.modules.common.widgets
import inir.services
import inir.modules.iris.prism.core
import inir.modules.iris.prism.controls

// One setting as a line, at the sheet's size: its name and the control on the right, on a hairline. A line with `tappable` is an action as a whole (its glyph at the right); `danger` names it in red. What a
// line lays under itself (a folded choice's chips) goes in `under`, as a Loader active only while it is out: what is
// in there counts in the line's height.
Item {
    id: root
    property string label: ""
    // What stands under the name: how things are, never what the setting is for.
    property string detail: ""
    // What it is for, said when it is asked: the name under the pointer, or F1.
    property string hint: ""
    property bool explained: false
    property bool changed: false
    property bool tappable: false
    property bool danger: false
    property string glyph: ""
    property bool rule: true
    property real controlWidth: control.children.length > 0 ? control.children[0].implicitWidth : 0
    default property alias control: control.data
    property alias under: underBox.data
    readonly property bool hovered: root.tappable && hover.hovered
    signal tapped()
    // The mark a changed line leads with puts its factory value back.
    signal restore()

    Layout.fillWidth: true
    readonly property real underHeight: {
        let sum = 0
        for (let i = 0; i < underBox.children.length; i++)
            sum += underBox.children[i].visible ? underBox.children[i].height : 0
        return sum
    }
    implicitHeight: line.height + (root.underHeight > 0 ? root.underHeight + PrismTheme.dp(12) : 0)
    Behavior on implicitHeight { NumberAnimation { duration: PrismTheme.ms(220); easing.type: Easing.OutCubic } }

    HoverHandler { id: hover; enabled: root.tappable; cursorShape: Qt.PointingHandCursor }
    Keys.onPressed: event => {
        if (event.key !== Qt.Key_F1 || root.hint.length === 0) return
        root.explained = !root.explained
        event.accepted = true
    }
    onActiveFocusChanged: if (!root.activeFocus) root.explained = false
    Rectangle {
        anchors.fill: line
        anchors.leftMargin: -PrismTheme.dp(4)
        anchors.rightMargin: -PrismTheme.dp(4)
        anchors.topMargin: PrismTheme.dp(2)
        anchors.bottomMargin: PrismTheme.dp(2)
        radius: PrismTheme.dp(12)
        color: root.tappable && tap.pressed ? (root.danger ? Qt.alpha(PrismTheme.tint("red"), 0.18) : PrismTheme.fillPress)
            : root.hovered ? (root.danger ? Qt.alpha(PrismTheme.tint("red"), 0.1) : PrismTheme.fill) : "transparent"
        Behavior on color { enabled: !Recolour.moving; ColorAnimation { duration: PrismTheme.ms(160); easing.type: Easing.OutCubic } }
    }
    TapHandler { id: tap; enabled: root.tappable; gesturePolicy: TapHandler.WithinBounds; onTapped: root.tapped() }

    Item {
        id: line
        width: parent.width
        height: Math.max(PrismTheme.dp(44), name.implicitHeight + PrismTheme.dp(16))

        Item {
            id: figure
            width: PrismTheme.dp(24)
            height: PrismTheme.dp(24)
            visible: root.changed
            x: Math.round(Math.min(said.implicitWidth, said.width)) + PrismTheme.dp(2)
            y: name.y + Math.round((Math.min(said.height, PrismTheme.dp(20)) - height) / 2)
            Rectangle {
                anchors.fill: parent
                radius: width / 2
                color: restoreHover.hovered ? PrismTheme.fillHover : "transparent"
                border.width: figure.activeFocus ? PrismTheme.dp(2) : 0
                border.color: PrismTheme.ink
            }
            PrismGlyph {
                anchors.centerIn: parent
                text: "restart_alt"
                iconSize: PrismTheme.dp(16)
                color: restoreHover.hovered || figure.activeFocus ? PrismTheme.ink : PrismTheme.accent
            }
            activeFocusOnTab: activeFocus || root.changed
            Accessible.role: Accessible.Button
            Accessible.name: Translation.tr("Revert") + " · " + root.label
            Accessible.onPressAction: if (root.changed) root.restore()
            Keys.onReturnPressed: if (root.changed) root.restore()
            Keys.onSpacePressed: if (root.changed) root.restore()
            HoverHandler { id: restoreHover; enabled: root.changed; cursorShape: Qt.PointingHandCursor }
            StyledToolTip { text: figure.Accessible.name; extraVisibleCondition: restoreHover.hovered }
            TapHandler { enabled: root.changed; onTapped: root.restore() }
        }
        Column {
            id: name
            anchors.left: parent.left
            anchors.right: control.left
            anchors.rightMargin: PrismTheme.dp(12)
            anchors.verticalCenter: parent.verticalCenter
            spacing: PrismTheme.dp(1)
            PrismText {
                id: said
                // The way back has its place from the start: nothing moves when a value leaves its own.
                width: parent.width - (root.tappable ? 0 : PrismTheme.dp(26))
                text: root.label
                Accessible.description: root.hint
                HoverHandler { id: asked }
                PrismHint { say: root.hint; extraVisibleCondition: asked.hovered; alternativeVisibleCondition: root.explained }
                color: root.danger ? PrismTheme.tint("red") : PrismTheme.ink
                font.pixelSize: PrismTheme.body
                font.weight: Font.DemiBold
                wrapMode: Text.WordWrap
                maximumLineCount: 3
            }
            PrismText {
                width: parent.width
                visible: root.detail.length > 0
                text: root.detail
                color: PrismTheme.ink2
                font.pixelSize: PrismTheme.caption
                wrapMode: Text.WordWrap
                maximumLineCount: 3
            }
        }
        Item {
            id: control
            anchors.right: parent.right
            anchors.verticalCenter: parent.verticalCenter
            width: root.tappable ? PrismTheme.dp(28) : root.controlWidth
            height: control.children.length > 0 ? control.children[0].implicitHeight : 0
        }
        PrismGlyph {
            visible: root.tappable && root.glyph.length > 0
            anchors.right: parent.right
            anchors.verticalCenter: parent.verticalCenter
            width: PrismTheme.dp(28)
            height: PrismTheme.dp(28)
            horizontalAlignment: Text.AlignHCenter
            verticalAlignment: Text.AlignVCenter
            text: root.glyph
            filled: true
            iconSize: PrismTheme.dp(18)
            color: root.danger ? PrismTheme.tint("red") : root.hovered ? PrismTheme.ink : PrismTheme.ink2
        }
        Rectangle {
            visible: root.rule
            anchors.left: name.left
            anchors.right: parent.right
            anchors.bottom: parent.bottom
            height: 1
            color: PrismTheme.line
        }
    }
    Item {
        id: underBox
        anchors.top: line.bottom
        anchors.topMargin: PrismTheme.dp(4)
        x: name.x
        width: root.width - name.x
        height: root.underHeight
    }
}
