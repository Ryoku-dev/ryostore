import QtQuick
import Quickshell
import Quickshell.Wayland
import Ryoku.Ui.Singletons
import shell.services as Ryoku
import "../../../kit"

// One frame of the sheet: a workspace in small with its poster and its windows where they are.
Item {
    id: root
    required property var space
    property var windows: []
    property var area: ({ x: 0, y: 0, width: 1920, height: 1080 })     // the output, logical
    property int order: 0
    property bool selected: false
    property bool target: false              // a dragged window would land here
    property int chosenWindow: -1
    property string dragging: ""
    property bool live: false
    signal entered()
    signal picked(var window)
    signal closed(var window)
    signal dragged(var window, real x, real y)
    signal dropped()
    readonly property var poster: Posters.of(space)
    // Real places where the compositor tells them; elsewhere the windows stand side by side at their own widths.
    function place(w, i) {
        const a = root.area;
        if (Wm.caps.windowGeometry) {
            const all = root.windows, left = Math.min(a.x, ...all.map(v => v.x)), right = Math.max(a.x + a.width, ...all.map(v => v.x + v.width)), k = a.width / (right - left);
            return Qt.rect((w.x - left) / a.width * k, (w.y - a.y) / a.height * k + (1 - k) / 2, w.width / a.width * k, w.height / a.height * k);
        }
        const wide = v => v.width > 0 ? v.width : a.width / Math.max(1, root.windows.length);
        const total = root.windows.reduce((n, v) => n + wide(v), 0), keep = Prefs.poster ? 0.31 : 0, room = a.width * (1 - keep), span = Math.max(room, total);
        const before = root.windows.slice(0, i).reduce((n, v) => n + wide(v), 0), h = w.height > 0 ? Math.min(1, w.height / a.height) : 1;
        return Qt.rect(keep + ((span - total) / 2 + before) / span * (1 - keep), (1 - h) / 2, wide(w) / span * (1 - keep), h);
    }
    // ---- the edge print
    Item {
        width: parent.width; height: Look.px(30); anchors.bottom: body.top
        Say { id: no; voice: "gothic"; size: 28; text: String(root.space.index ?? root.space.name).padStart(2, "0"); color: root.selected ? Look.paper : Look.ash; anchors.verticalCenter: parent.verticalCenter }
        Say { anchors { right: parent.right; verticalCenter: parent.verticalCenter } voice: "micro"; size: 9.5; text: root.windows.length === 0 ? I18n.tr("Empty") : root.windows.length === 1 ? I18n.tr("1 window") : I18n.tr("%1 windows").arg(root.windows.length) }
    }
    Item {
        id: body
        anchors.fill: parent
        Accessible.role: Accessible.Button; Accessible.name: I18n.tr("Workspace %1").arg(root.space.index ?? root.space.name); Accessible.onPressAction: root.entered()
        Rectangle { anchors.fill: parent; color: Look.ground; border.width: 1; border.color: root.target ? Look.red : ground.containsMouse || root.selected ? Look.paper : Look.line }
        // its poster, small
        Mini { x: 1; y: 1; width: parent.width * 0.31; height: parent.height - 2; p: root.poster; lit: root.selected }
        Say { visible: root.windows.length === 0; x: parent.width * 0.31; width: parent.width * 0.69; anchors.verticalCenter: parent.verticalCenter; horizontalAlignment: Text.AlignHCenter; voice: "serif"; size: 24; color: Look.dim; text: I18n.tr("Nothing here") }
        MouseArea { id: ground; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor; onClicked: root.entered() }
        Repeater {
            model: ScriptModel { values: root.windows; objectProp: "id" }
            Item {
                id: pane
                required property var modelData
                required property int index
                readonly property rect spot: root.place(modelData, index)
                readonly property bool marked: root.chosenWindow === index
                x: spot.x * body.width + 3; y: spot.y * body.height + 3; width: spot.width * body.width - 6; height: spot.height * body.height - 6
                z: marked || grab.containsMouse ? 2 : 1; opacity: root.dragging === modelData.id ? 0.25 : 1
                Accessible.role: Accessible.Button; Accessible.name: modelData.title || modelData.appId
                Behavior on x { NumberAnimation { duration: Look.quick; easing.type: Easing.OutCubic } }
                Behavior on width { NumberAnimation { duration: Look.quick; easing.type: Easing.OutCubic } }
                Rectangle { anchors.fill: parent; color: Look.panel }
                Etching { visible: !shot.hasContent; anchors.centerIn: parent; width: Math.min(Look.px(56), pane.width * 0.6, pane.height * 0.5); height: width; source: Ryoku.Icons.appIcon(pane.modelData.appId); wide: 128; whole: true; light: Look.iconLight; dark: Look.iconDark; colour: Prefs.prints === "colour" || grab.containsMouse || pane.marked ? 1 : 0 }
                Say { visible: !shot.hasContent && pane.height > Look.px(90); anchors { left: parent.left; right: parent.right; bottom: parent.bottom; margins: Look.px(8) } horizontalAlignment: Text.AlignHCenter; size: 11; color: Look.ash; text: pane.modelData.title || pane.modelData.appId }
                // made only where there is a picture to take: on an old or virtual graphics driver it ends the whole shell
                Loader { id: shot; readonly property bool hasContent: item?.hasContent ?? false; anchors.fill: parent; anchors.margins: 1; active: Wm.caps.windowGeometry; sourceComponent: ScreencopyView { captureSource: pane.modelData.toplevel; live: root.live } }
                Rectangle { anchors.fill: parent; color: "transparent"; border.width: pane.marked ? 2 : 1; border.color: pane.marked || grab.containsMouse ? Look.paper : Look.line }
                Rectangle { visible: (pane.marked || grab.containsMouse) && shot.hasContent; anchors { left: parent.left; bottom: parent.bottom } width: Math.min(tag.implicitWidth + Look.px(14), parent.width); height: Look.px(22); color: Look.paper; Say { id: tag; anchors.centerIn: parent; width: Math.min(implicitWidth, parent.width - Look.px(12)); size: 11; weight: 600; color: Look.ground; text: pane.modelData.title || pane.modelData.appId } }
                MouseArea {
                    id: grab
                    anchors.fill: parent; hoverEnabled: true; preventStealing: true; acceptedButtons: Qt.LeftButton | Qt.MiddleButton | Qt.RightButton
                    cursorShape: drag_ ? Qt.ClosedHandCursor : Qt.PointingHandCursor
                    property point from
                    property bool drag_: false
                    onPressed: m => { from = Qt.point(m.x, m.y); drag_ = false }
                    onPositionChanged: m => { if (!(pressedButtons & Qt.LeftButton)) return; if (!drag_ && Math.abs(m.x - from.x) + Math.abs(m.y - from.y) < 8) return; drag_ = true; const p = mapToItem(root, m.x, m.y); root.dragged(pane.modelData, p.x, p.y) }
                    onReleased: m => { if (drag_) { drag_ = false; root.dropped() } else if (!containsMouse) return; else if (m.button === Qt.MiddleButton) root.closed(pane.modelData); else if (m.button === Qt.RightButton) root.entered(); else root.picked(pane.modelData) }
                    onCanceled: { if (drag_) root.dropped(); drag_ = false }
                }
            }
        }
        // grease pencil round the frame you mean
        Scrawl { kind: "circle"; on: root.selected; anchors.centerIn: parent; width: parent.width * 1.12; height: parent.height * 1.22; ink: Look.red; thick: Look.px(5); seed: 5 + root.order * 3; hot: root.selected && root.live; span: 420 }
    }
}
