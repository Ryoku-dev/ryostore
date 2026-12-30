import QtQuick
import shell.services as Ryoku
import "../../../kit"

// One app on the row. The one in front rises through the slab in volt.
Item {
    id: root
    property string appId: ""
    property string name: ""
    property bool movable: false
    property bool divided: true
    property bool attention: false
    property bool menuOpen: false
    property bool carried: false
    property real shift: 0
    signal carry()
    signal dropped()
    signal menuAsked()

    readonly property int count: Ryoku.Dock.countFor(appId)
    readonly property bool front: count > 0 && Ryoku.Dock.sameApp(Ryoku.Dock.activeClass, appId)
    z: carried ? 5 : front ? 2 : mouse.containsMouse ? 3 : 1
    activeFocusOnTab: true
    Accessible.role: Accessible.Button
    Accessible.name: name
    Accessible.onPressAction: Ryoku.Dock.activate(appId)
    Keys.onReturnPressed: Ryoku.Dock.activate(appId)

    Component.onCompleted: { Look.beat(root, front); pop.start() }
    Component.onDestruction: Look.beat(root, false)
    onFrontChanged: Look.beat(root, front)
    NumberAnimation { id: pop; target: face; property: "scale"; from: 0.3; to: 1; duration: Look.swift; easing.type: Easing.OutBack }

    property real flash: 0
    NumberAnimation { id: fade; target: root; property: "flash"; from: 1; to: 0; duration: Look.ms(240); easing.type: Easing.OutQuad }

    Rectangle { visible: root.divided && !root.front; width: 1; height: parent.height * 0.44; anchors.verticalCenter: parent.verticalCenter; color: Look.shell }

    Item {
        id: face
        anchors.fill: parent
        // the volt tile: out of the slab's top and down to its foot
        Item {
            x: Look.px(5); width: parent.width - x * 2
            y: root.front ? -Look.px(12) : Look.px(26)
            height: parent.height - y - Look.px(5)
            opacity: root.front ? 1 : 0
            visible: opacity > 0.01
            Behavior on y { NumberAnimation { duration: Look.swift; easing.type: Easing.OutBack } }
            Behavior on opacity { NumberAnimation { duration: Look.snap } }
            Rectangle { anchors.fill: parent; anchors.margins: -Look.px(3); radius: Look.px(19); color: Look.hair }
            Rectangle { anchors.fill: parent; radius: Look.px(16); color: Look.volt }
        }
        Rectangle {
            anchors.fill: parent; anchors.margins: Look.px(9)
            radius: Look.px(14)
            color: Look.shell
            visible: !root.front && (mouse.containsMouse || root.activeFocus || root.carried)
            border.width: root.activeFocus ? Look.px(3) : 0; border.color: Look.voltA
        }
        Image {
            id: icon
            width: Math.round(Math.min(Look.px(46), root.width * 0.6)); height: width
            anchors.horizontalCenter: parent.horizontalCenter
            y: (parent.height - height) / 2 - (root.front ? Look.px(9) : root.count ? Look.px(4) : 0) - (mouse.containsMouse ? Look.px(3) : 0)
            source: Ryoku.Dock.iconFor(root.appId) || Ryoku.Icons.path("application-x-executable", true)
            sourceSize: Qt.size(128, 128)
            asynchronous: true; mipmap: true
            scale: (mouse.containsMouse ? 1.16 : 1) * (mouse.pressed ? 0.9 : 1)
            Behavior on scale { NumberAnimation { duration: Look.snap; easing.type: Easing.OutBack } }
            Behavior on y { NumberAnimation { duration: Look.quick; easing.type: Easing.OutCubic } }
        }
        // running: one tick per window, two at most
        Row {
            anchors.horizontalCenter: parent.horizontalCenter
            y: parent.height - Look.px(16)
            spacing: Look.px(4)
            Repeater {
                model: Math.min(2, root.count)
                Rectangle {
                    width: root.count > 1 ? Look.px(11) : Look.px(20); height: Look.px(4); radius: height / 2
                    color: root.front ? Look.onVolt : Look.steel
                }
            }
        }
        Rectangle { anchors.fill: parent; anchors.margins: Look.px(7); radius: Look.px(15); color: Look.voltA; opacity: root.flash; visible: opacity > 0.01 }
    }
    Alert { visible: root.attention; x: Look.px(8); y: -Look.px(2) }
    Label { text: root.name; shown: Prefs.dockNames && mouse.containsMouse && !root.menuOpen && !root.carried; y: -height - Look.px(shown ? root.front ? 24 : 18 : 8) }

    MouseArea {
        id: mouse
        anchors.fill: parent
        hoverEnabled: true
        preventStealing: true
        acceptedButtons: Qt.LeftButton | Qt.RightButton | Qt.MiddleButton
        cursorShape: Qt.PointingHandCursor
        property real from: 0
        onPressed: m => { from = mapToItem(root.parent, m.x, 0).x; root.flash = 0 }
        onPositionChanged: m => {
            if (!(pressedButtons & Qt.LeftButton) || !root.movable) return;
            const at = mapToItem(root.parent, m.x, 0).x;
            if (!root.carried && Math.abs(at - from) < 10) return;
            root.shift = at - from;
            root.carried = true;
            root.carry();
        }
        onReleased: m => {
            if (root.carried) { root.carried = false; root.shift = 0; root.dropped(); return }
            if (!containsMouse) return;
            if (m.button === Qt.RightButton) { root.menuAsked(); return }
            fade.restart();
            if (m.button === Qt.MiddleButton) Ryoku.Dock.launch(root.appId);
            else Ryoku.Dock.activate(root.appId);
        }
        onCanceled: { if (root.carried) { root.carried = false; root.shift = 0; root.dropped() } }
    }
}
