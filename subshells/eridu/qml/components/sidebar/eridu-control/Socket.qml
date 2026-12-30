import QtQuick
import Ryoku.Ui.Singletons
import "../../../kit"

// One socket of the wheel. Switching on drops a disc into it with a short spin and a volt flash.
Item {
    id: root
    property var slot: ({})
    signal toggled()
    signal more()
    signal step(int dx, int dy)
    width: Look.px(92); height: width
    activeFocusOnTab: true
    Accessible.role: Accessible.CheckBox
    Accessible.name: slot.name + ", " + slot.note
    Accessible.checked: !!slot.on
    Accessible.onToggleAction: root.toggled()
    Keys.onReturnPressed: e => e.modifiers & Qt.ShiftModifier && slot.more ? root.more() : press.fire()
    Keys.onSpacePressed: press.fire()
    Keys.onMenuPressed: root.more()
    Keys.onLeftPressed: root.step(-1, 0)
    Keys.onRightPressed: root.step(1, 0)
    Keys.onUpPressed: root.step(0, -1)
    Keys.onDownPressed: root.step(0, 1)

    readonly property bool on: !!slot.on
    property bool was: false
    Component.onCompleted: { was = on; seat.on = on }
    onOnChanged: {
        seat.on = on;
        if (on && !was) { drop.restart(); flash.restart() }
        was = on;
    }

    // the recess
    Rectangle { anchors.fill: parent; radius: width / 2; color: Look.hair }
    Rectangle { anchors.fill: parent; anchors.margins: 2; radius: width / 2; color: press.containsMouse ? Look.rimHi : Look.rim }
    Rectangle { anchors.fill: parent; anchors.margins: Look.px(6); radius: width / 2; color: Look.void_ }
    Repeater {
        model: [18, 32]
        Rectangle { required property int modelData; anchors.centerIn: parent; width: root.width - Look.px(modelData); height: width; radius: width / 2; color: "transparent"; border.width: 1; border.color: Look.shell }
    }
    Icon { anchors.centerIn: parent; name: root.slot.off || ""; size: 30; color: Look.mute; visible: !seat.on }

    // the disc
    Item {
        id: seat
        property bool on: false
        anchors.fill: parent; anchors.margins: Look.px(7)
        visible: opacity > 0.01
        opacity: on ? 1 : 0
        scale: on ? 1 - 0.06 * press.flash : 0.7
        Behavior on opacity { NumberAnimation { duration: Look.snap } }
        Behavior on scale { NumberAnimation { duration: Look.quick; easing.type: Easing.OutCubic } }
        Rectangle { anchors.fill: parent; radius: width / 2; color: root.slot.tone || Look.steel }
        Rectangle { anchors.fill: parent; anchors.margins: Look.px(3); radius: width / 2; color: "#111111" }
        Repeater {
            model: [12, 18, 24]
            Rectangle { required property int modelData; anchors.centerIn: parent; width: seat.width - Look.px(modelData); height: width; radius: width / 2; color: "transparent"; border.width: 1; border.color: "#2e2e2e" }
        }
        Item {
            id: face
            anchors.fill: parent
            Rectangle { anchors.centerIn: parent; width: Look.px(50); height: width; radius: width / 2; color: root.slot.tone || Look.steel }
            // two printed ticks so a spin can be seen
            Repeater {
                model: [0, 180]
                Item {
                    required property int modelData
                    anchors.fill: parent; rotation: modelData + 40
                    Slab { x: parent.width / 2 - width / 2; y: Look.px(5); width: Look.px(10); height: Look.px(5); lean: 0.6; radius: 1; color: root.slot.tone || Look.steel }
                }
            }
        }
        Icon { anchors.centerIn: parent; name: root.slot.icon || ""; size: 26; color: Look.readable(Qt.color(root.slot.tone || "#888888")) }
    }
    ParallelAnimation {
        id: drop
        NumberAnimation { target: seat; property: "scale"; from: 1.55; to: 1; duration: Look.ms(260); easing.type: Easing.OutBack; easing.overshoot: 1.6 }
        NumberAnimation { target: face; property: "rotation"; from: -230; to: 0; duration: Look.ms(420); easing.type: Easing.OutCubic }
    }
    Rectangle {
        id: ring
        property real k: 1
        anchors.centerIn: parent; width: root.width * (0.9 + 0.4 * k); height: width; radius: width / 2
        color: "transparent"; border.width: Look.px(6) * (1 - k); border.color: Look.voltA; visible: k < 1
        NumberAnimation { id: flash; target: ring; property: "k"; from: 0; to: 1; duration: Look.ms(300); easing.type: Easing.OutCubic }
    }
    // focus: a volt rim that breathes
    Rectangle {
        anchors.fill: parent; anchors.margins: -Look.px(3); radius: width / 2; color: "transparent"
        border.width: Look.px(4); border.color: Look.volt; visible: root.activeFocus
        onVisibleChanged: Look.beat(this, visible)
        Component.onDestruction: Look.beat(this, false)
    }
    Press {
        id: press
        anchors.fill: parent
        acceptedButtons: Qt.LeftButton | Qt.RightButton
        onPressed: root.forceActiveFocus()
        onActed: m => m && m.button === Qt.RightButton ? root.more() : root.toggled()
    }

    // name and state, like a level tag
    Rectangle {
        anchors.horizontalCenter: parent.horizontalCenter; y: root.height - Look.px(10)
        width: Math.min(Look.px(112), Math.max(name.implicitWidth, note.implicitWidth) + Look.px(18)); height: Look.px(33)
        radius: Look.px(14); color: Look.void_; border.width: 1; border.color: Look.rim
        Say { id: name; width: parent.width - Look.px(10); x: Look.px(5); y: Look.px(1); horizontalAlignment: Text.AlignHCenter; voice: "act"; size: 11; text: root.slot.name || "" }
        Say { id: note; width: parent.width - Look.px(10); x: Look.px(5); y: Look.px(15); horizontalAlignment: Text.AlignHCenter; size: 10; color: Look.steel; text: root.slot.note || "" }
    }
    // the way into the socket
    Dial {
        visible: !!root.slot.more
        size: 30; iconSize: 17; icon: "chevron_right"; tip: I18n.tr("%1 details").arg(root.slot.name || "")
        x: parent.width - width * 0.7; y: -Look.px(4)
        onClicked: root.more()
    }
}
