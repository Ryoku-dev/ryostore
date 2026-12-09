import QtQuick
import "../parts"

// One thing on the bar. Resting the pointer on it opens its panel, a click pins
// it. Set `acts` for an item whose click does something else (`activated`).
Item {
    id: root

    property var look
    property var backend
    property var desk
    property string panel: ""
    property bool acts: false
    property bool highlight: true
    property real pad: look.px(7)
    // how far the plate stays from the bar's edges
    property real rim: look.px(5)
    signal activated()
    signal secondary()
    signal wheeled(int direction)
    // the pointer arrived, before the panel is told
    signal entered()

    default property alias content: holder.data
    // this item's panel is open; items that share a panel say which one it is for
    property bool marked: root.panel !== "" && root.desk.controller.open === root.panel
    readonly property bool lit: root.highlight && (pointer.hovered || root.marked)

    implicitWidth: holder.childrenRect.width + root.pad * 2
    implicitHeight: parent ? parent.height : look.px(48)

    onVisibleChanged: if (!visible && root.panel) root.desk.controller.remove(root.panel)
    // taken off the bar: its panel goes with it
    Component.onDestruction: if (root.panel && root.desk && root.desk.controller.target === root)
        root.desk.controller.remove(root.panel)

    // 0 at rest, 1 lit. Only the plate and the mark under the item move; the
    // item's text stays put, so it stays sharp.
    property real glow: root.lit ? 1 : 0
    Behavior on glow {
        enabled: root.visible
        NumberAnimation { duration: root.look.moveMs; easing.type: root.look.ease }
    }

    Plate {
        anchors.fill: parent
        anchors.topMargin: root.rim
        anchors.bottomMargin: root.rim
        // Brutalismo cuts the plate in at once, the others let it come up
        opacity: root.look.brutal ? (root.lit ? 1 : 0) : root.glow
        visible: opacity > 0
        radius: root.look.ink ? 20 : root.look.radius
        chamfer: root.look.px(root.look.chamfer)
        fill: press.pressed ? root.look.pressFill : root.look.hoverFill
    }
    // the mark grows out from the middle of the item
    Rectangle {
        readonly property real full: root.width - 2 * Math.round(Math.min(root.look.px(18), root.width * 0.18))
        anchors { horizontalCenter: parent.horizontalCenter; bottom: parent.bottom }
        width: Math.round(full * root.glow)
        height: Math.max(2, root.look.px(3))
        radius: root.look.ink ? height / 2 : 0
        visible: width > 0
        color: root.look.mark
    }
    HoverHandler {
        id: pointer
        cursorShape: Qt.PointingHandCursor
        onHoveredChanged: {
            if (!root.panel)
                return;
            if (hovered) {
                root.entered();
                root.desk.controller.enter(root.panel, root);
            }
            else
                root.desk.controller.leave(root.panel, root);
        }
    }
    MouseArea {
        id: press
        anchors.fill: parent
        acceptedButtons: Qt.LeftButton | Qt.RightButton
        onClicked: mouse => {
            if (mouse.button === Qt.RightButton)
                root.secondary();
            else if (root.acts)
                root.activated();
            else
                root.desk.controller.click(root.panel, root);
        }
        onWheel: wheel => {
            if (wheel.angleDelta.y !== 0)
                root.wheeled(wheel.angleDelta.y > 0 ? 1 : -1);
        }
    }
    Item {
        id: holder
        x: root.pad
        // whole pixels: half a pixel would blur the text. Brutalismo's block
        // is pushed one pixel down while pressed.
        y: Math.round((parent.height - height) / 2) + (root.look.brutal && press.pressed ? 1 : 0)
        width: childrenRect.width
        height: childrenRect.height
    }
}
