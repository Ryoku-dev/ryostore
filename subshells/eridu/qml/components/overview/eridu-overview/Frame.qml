import QtQuick
import Quickshell
import Quickshell.Wayland
import Ryoku.Ui.Singletons
import shell.services as Ryoku
import "../../../kit"

// One frame of film: a workspace in small with its windows where they are.
Item {
    id: root
    required property var space
    property var windows: []
    property var area: ({ x: 0, y: 0, width: 1920, height: 1080 })     // the output, logical
    property bool selected: false
    property bool target: false              // a dragged window would land here
    property int chosenWindow: -1
    property string dragging: ""
    property bool live: false
    signal entered()
    signal picked(var window)
    signal closed(var window)
    signal dragged(var window, real x, real y)     // in this item's coordinates
    signal dropped()

    readonly property bool active: space.active === true
    z: selected || target ? 2 : 0

    // Real places where the compositor tells them; elsewhere the windows stand side by side at their own widths.
    function place(w, i) {
        const a = root.area;
        if (Wm.caps.windowGeometry) {
            const all = root.windows;
            const left = Math.min(a.x, ...all.map(v => v.x)), right = Math.max(a.x + a.width, ...all.map(v => v.x + v.width));
            const k = a.width / (right - left);
            return Qt.rect((w.x - left) / a.width * k, (w.y - a.y) / a.height * k + (1 - k) / 2, w.width / a.width * k, w.height / a.height * k);
        }
        const wide = v => v.width > 0 ? v.width : a.width / Math.max(1, root.windows.length);
        const total = root.windows.reduce((n, v) => n + wide(v), 0), span = Math.max(a.width, total);
        const before = root.windows.slice(0, i).reduce((n, v) => n + wide(v), 0);
        const h = w.height > 0 ? Math.min(1, w.height / a.height) : 1;
        return Qt.rect(((span - total) / 2 + before) / span, (1 - h) / 2, wide(w) / span, h);
    }

    // ---- the number
    Row {
        id: head
        x: Look.px(8); anchors.bottom: body.top; anchors.bottomMargin: Look.px(4)
        spacing: Look.px(10)
        Say { voice: "stamp"; size: 74; text: String(root.space.index ?? root.space.name).padStart(2, "0"); color: root.selected ? Look.voltA : Look.paper; anchors.bottom: parent.bottom }
        Column {
            anchors.bottom: parent.bottom; anchors.bottomMargin: Look.px(14)
            Say { voice: "micro"; size: 13; text: I18n.tr("Workspace") }
            Say { size: 15; font.weight: Font.Bold; color: Look.steel; text: root.windows.length === 0 ? I18n.tr("Nothing here") : root.windows.length === 1 ? I18n.tr("1 window") : I18n.tr("%1 windows").arg(root.windows.length) }
        }
    }
    Slab {
        visible: root.active
        width: Look.px(104); height: Look.px(30); radius: Look.px(7); lean: 0.3; color: Look.voltA
        anchors { right: parent.right; rightMargin: Look.px(10); bottom: body.top; bottomMargin: Look.px(14) }
        Say { anchors.centerIn: parent; voice: "act"; size: 13; color: Look.onVolt; text: I18n.tr("YOU ARE HERE") }
    }

    // ---- the frame itself
    Item {
        id: body
        anchors.fill: parent
        scale: root.selected || root.target ? 1.035 : 1
        Behavior on scale { NumberAnimation { duration: Look.snap; easing.type: Easing.OutBack } }
        Accessible.role: Accessible.Button
        Accessible.name: I18n.tr("Workspace %1").arg(root.space.index ?? root.space.name)
        Accessible.onPressAction: root.entered()

        Rectangle { anchors.fill: parent; anchors.margins: -Look.px(8); radius: Look.px(24); color: Look.hair }
        Rectangle { anchors.fill: parent; anchors.margins: -Look.px(7); radius: Look.px(23); color: root.selected || root.target ? Look.volt : ground.containsMouse ? Look.rimHi : Look.rim; antialiasing: true }
        Rectangle { anchors.fill: parent; anchors.margins: -Look.px(1); radius: Look.px(17); color: Look.hair }
        Rectangle {
            id: field
            anchors.fill: parent; anchors.margins: Look.px(2)
            radius: Look.px(14)
            color: Look.panel
            Pattern { anchors.fill: parent; anchors.margins: Look.px(8) }
            Empty { visible: root.windows.length === 0; anchors.fill: parent; anchors.margins: Look.px(14); size: 54; text: I18n.tr("EMPTY") }
        }
        MouseArea { id: ground; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor; onClicked: root.entered() }

        Item {
            id: desk
            anchors.fill: field; anchors.margins: Look.px(8)
            Repeater {
                model: ScriptModel { values: root.windows; objectProp: "id" }
                Item {
                    id: pane
                    required property var modelData
                    required property int index
                    readonly property rect spot: root.place(modelData, index)
                    readonly property bool marked: root.chosenWindow === index
                    x: spot.x * desk.width + 2; y: spot.y * desk.height + 2
                    width: spot.width * desk.width - 4; height: spot.height * desk.height - 4
                    z: marked || grab.containsMouse ? 2 : 1
                    opacity: root.dragging === modelData.id ? 0.25 : 1
                    scale: 1 - (grab.pressed ? 0.03 : 0)
                    Accessible.role: Accessible.Button
                    Accessible.name: modelData.title || modelData.appId
                    Behavior on x { NumberAnimation { duration: Look.quick; easing.type: Easing.OutCubic } }
                    Behavior on width { NumberAnimation { duration: Look.quick; easing.type: Easing.OutCubic } }

                    Rectangle { anchors.fill: parent; radius: Look.px(9); color: Look.shell }
                    // the app's face, under the live picture where the compositor can give one
                    Column {
                        anchors.centerIn: parent
                        width: parent.width - Look.px(16)
                        spacing: Look.px(8)
                        visible: !shot.hasContent
                        Image {
                            anchors.horizontalCenter: parent.horizontalCenter
                            width: Math.min(Look.px(64), pane.width * 0.6, pane.height * 0.5); height: width
                            source: Ryoku.Icons.appIcon(pane.modelData.appId)
                            sourceSize: Qt.size(128, 128); asynchronous: true
                        }
                        Say { visible: pane.height > Look.px(110); width: parent.width; horizontalAlignment: Text.AlignHCenter; voice: "act"; size: 13; color: Look.steel; text: pane.modelData.title || pane.modelData.appId }
                    }
                    // made only where there is a picture to take: on an old or virtual graphics driver it ends the whole shell
                    Loader {
                        id: shot
                        readonly property bool hasContent: item?.hasContent ?? false
                        anchors.fill: parent; anchors.margins: 1
                        active: Wm.caps.windowGeometry
                        sourceComponent: ScreencopyView { captureSource: pane.modelData.toplevel; live: root.live }
                    }
                    Rectangle {
                        anchors.fill: parent; radius: Look.px(9); color: "transparent"
                        border.width: pane.marked || grab.containsMouse ? Look.px(4) : 1
                        border.color: pane.marked ? Look.volt : grab.containsMouse ? Look.paper : Look.hair
                    }
                    // name tag under the pointer or the cursor
                    Rectangle {
                        visible: (pane.marked || grab.containsMouse) && (shot.hasContent || pane.height <= Look.px(110))
                        anchors { horizontalCenter: parent.horizontalCenter; bottom: parent.bottom; bottomMargin: Look.px(8) }
                        width: Math.min(tag.implicitWidth + Look.px(24), parent.width - Look.px(8)); height: Look.px(28); radius: height / 2
                        color: Look.void_
                        Say { id: tag; anchors { fill: parent; leftMargin: Look.px(12); rightMargin: Look.px(12) } horizontalAlignment: Text.AlignHCenter; size: 13; text: pane.modelData.title || pane.modelData.appId }
                    }
                    MouseArea {
                        id: grab
                        anchors.fill: parent
                        hoverEnabled: true
                        preventStealing: true
                        acceptedButtons: Qt.LeftButton | Qt.MiddleButton | Qt.RightButton
                        cursorShape: drag_ ? Qt.ClosedHandCursor : Qt.PointingHandCursor
                        property point from
                        property bool drag_: false
                        onPressed: m => { from = Qt.point(m.x, m.y); drag_ = false }
                        onPositionChanged: m => {
                            if (!(pressedButtons & Qt.LeftButton)) return;
                            if (!drag_ && Math.abs(m.x - from.x) + Math.abs(m.y - from.y) < 8) return;
                            drag_ = true;
                            const p = mapToItem(root, m.x, m.y);
                            root.dragged(pane.modelData, p.x, p.y);
                        }
                        onReleased: m => {
                            if (drag_) { drag_ = false; root.dropped() }
                            else if (!containsMouse) return;
                            else if (m.button === Qt.MiddleButton) root.closed(pane.modelData);
                            else if (m.button === Qt.RightButton) root.entered();
                            else root.picked(pane.modelData);
                        }
                        onCanceled: { if (drag_) root.dropped(); drag_ = false }
                    }
                }
            }
        }
    }
}
