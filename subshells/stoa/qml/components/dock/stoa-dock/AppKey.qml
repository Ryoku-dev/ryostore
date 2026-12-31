import QtQuick
import shell.services as Ryoku
import "../../../kit"

// One app: its icon as a black and white print that shows its colours under the pointer. Windows are tallied, the front one is circled.
Item {
    id: root
    property string appId: ""
    property string name: ""
    property int order: 0
    property bool movable: false
    property bool attention: false
    property bool menuOpen: false
    property bool carried: false
    property real shift: 0
    signal carry()
    signal dropped()
    signal menuAsked()
    readonly property int count: Ryoku.Dock.countFor(appId)
    readonly property bool front: count > 0 && Ryoku.Dock.sameApp(Ryoku.Dock.activeClass, appId)
    z: carried ? 5 : mouse.containsMouse ? 3 : 1
    activeFocusOnTab: true
    Accessible.role: Accessible.Button; Accessible.name: name; Accessible.onPressAction: Ryoku.Dock.activate(appId)
    Keys.onReturnPressed: Ryoku.Dock.activate(appId)
    property real flash: 0
    NumberAnimation { id: fade; target: root; property: "flash"; from: 1; to: 0; duration: Look.ms(260); easing.type: Easing.OutQuad }
    onFlashChanged: Look.boil(root, flash > 0)
    Component.onDestruction: Look.boil(root, false)
    Etching {
        id: icon
        width: Math.round(Math.min(root.height, root.width) * 0.62); height: width
        anchors.horizontalCenter: parent.horizontalCenter
        y: (parent.height - height) / 2 - (root.count ? Look.px(5) : 0) - (mouse.containsMouse ? Look.px(4) : 0)
        source: Ryoku.Dock.iconFor(root.appId) || Ryoku.Icons.path("application-x-executable", true)
        wide: 128; whole: true; light: Look.dark ? Look.paper : Look.line; dark: Look.dark ? "#1c1c1b" : Look.paper; tear: root.flash
        colour: Prefs.prints === "colour" || mouse.containsMouse ? 1 : 0
        Behavior on colour { NumberAnimation { duration: Look.quick } }
        Behavior on y { NumberAnimation { duration: Look.quick; easing.type: Easing.OutBack } }
        scale: mouse.pressed ? 0.9 : 1
    }
    Scrawl { on: root.front; anchors.centerIn: icon; width: icon.width * 1.5; height: icon.height * 1.32; ink: Look.paper; thick: Look.px(2.2); hot: root.front && mouse.containsMouse; seed: 3 + root.order * 11 }
    Tally { count: root.count; most: 9; height: Look.px(9); anchors { horizontalCenter: parent.horizontalCenter; bottom: parent.bottom; bottomMargin: Look.px(5) } ink: root.front ? Look.paper : Look.ash }
    Rectangle { visible: root.attention; width: Look.px(8); height: width; radius: width / 2; color: Look.red; x: icon.x + icon.width - width / 2; y: icon.y - height / 2 }
    Rectangle { visible: root.activeFocus; anchors.fill: parent; anchors.margins: Look.px(4); color: "transparent"; border.width: 1; border.color: Look.paper }
    Tag { text: root.name; shown: mouse.containsMouse && !root.menuOpen && !root.carried }
    MouseArea {
        id: mouse
        anchors.fill: parent; hoverEnabled: true; preventStealing: true; cursorShape: Qt.PointingHandCursor
        acceptedButtons: Qt.LeftButton | Qt.RightButton | Qt.MiddleButton
        property real from: 0
        onPressed: m => { from = mapToItem(root.parent, m.x, 0).x; root.flash = 0 }
        onPositionChanged: m => {
            if (!(pressedButtons & Qt.LeftButton) || !root.movable) return;
            const at = mapToItem(root.parent, m.x, 0).x;
            if (!root.carried && Math.abs(at - from) < 10) return;
            root.shift = at - from; root.carried = true; root.carry();
        }
        onReleased: m => {
            if (root.carried) { root.carried = false; root.shift = 0; root.dropped(); return }
            if (!containsMouse) return;
            if (m.button === Qt.RightButton) { root.menuAsked(); return }
            fade.restart();
            if (m.button === Qt.MiddleButton) Ryoku.Dock.launch(root.appId); else Ryoku.Dock.activate(root.appId);
        }
        onCanceled: if (root.carried) { root.carried = false; root.shift = 0; root.dropped() }
    }
}
