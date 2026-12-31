import QtQuick
import Quickshell
import Quickshell.Wayland
import Ryoku.Ui.Singletons
import shell.services as Ryoku
import "../../../kit"

// The masthead: a thin black strip with a hairline. Where you are, what is in front, what is left.
PanelWindow {
    id: win
    required property var modelData
    readonly property string output: modelData?.name ?? ""
    screen: modelData
    color: "transparent"
    anchors { top: true; left: true; right: true }
    implicitHeight: Look.px(36)
    readonly property bool tucks: Prefs.bar === "auto"
    readonly property bool out: !tucks || over.hovered || Stagehand.popoutOn === output && Stagehand.popout !== "" || linger.running
    exclusionMode: ExclusionMode.Ignore
    WlrLayershell.layer: tucks && out ? WlrLayer.Overlay : WlrLayer.Top
    WlrLayershell.namespace: "stoa-bar"
    Reserve { screen: win.modelData; top: true; tall: win.tucks ? 0 : win.implicitHeight }
    mask: Region { width: win.width; height: win.out ? win.height : Look.px(3) }
    Timer { id: linger; interval: 500 }
    Component.onCompleted: { Ryoku.Shells.activeBarEdge = "top"; Stagehand.setBar(output, true) }
    Component.onDestruction: Stagehand.setBar(output, false)

    // where a slip hangs: under what was pressed, or under the clock when something else on the desktop asked
    property var from: clock
    property var extra: null
    function pop(name, item, extra) {
        if (Stagehand.popout === name && Stagehand.popoutOn === output) { Stagehand.popout = ""; return }
        win.from = item; win.extra = extra ?? null;
        Stagehand.popoutOn = output; Stagehand.popout = name;
    }
    Popout {
        screen: win.screen; name: Stagehand.popoutOn === win.output ? Stagehand.popout : ""
        extra: win.extra
        onNameChanged: { at = win.from.mapToItem(null, win.from.width / 2, 0).x; if (!name) win.from = clock }
    }

    Item {
        width: parent.width; height: parent.height
        y: win.out ? 0 : -height + 1
        Behavior on y { NumberAnimation { duration: Look.quick; easing.type: Easing.BezierSpline; easing.bezierCurve: win.out ? Look.enter : Look.leave } }
        Rectangle { anchors.fill: parent; color: Look.ground }
        Dust { anchors.fill: parent }
        Rectangle { width: parent.width; height: 1; anchors.bottom: parent.bottom; color: Look.line }

        Row {
            id: left
            anchors { left: parent.left; leftMargin: Look.px(16); top: parent.top; bottom: parent.bottom }
            spacing: Look.px(18)
            Item {
                width: Look.px(26); height: parent.height
                Accessible.role: Accessible.Button; Accessible.name: I18n.tr("Applications")
                Spark { id: star; width: Look.px(20); anchors.centerIn: parent; rotation: go.containsMouse ? 90 : 0; Behavior on rotation { NumberAnimation { duration: Look.swift; easing.type: Easing.OutBack } } }
                Press { id: go; anchors.fill: parent; onActed: { star.wink(); Ryoku.ShellState.requestSurface("launcher", win.output) } }
            }
            Spaces { height: parent.height; output: win.output }
        }
        Front {
            id: now
            anchors { top: parent.top; bottom: parent.bottom }
            readonly property real lo: left.x + left.width + Look.px(26)
            readonly property real hi: right.x - Look.px(26)
            limit: Math.max(0, hi - lo)
            x: Math.round(Math.max(lo, Math.min(hi - width, (parent.width - width) / 2)))
            onClicked: win.pop("media", now)
        }
        Row {
            id: right
            anchors { right: parent.right; rightMargin: Look.px(16); top: parent.top; bottom: parent.bottom }
            spacing: Look.px(18)
            Tray { visible: Prefs.barTray && width > 0; height: parent.height; onMenuAsked: (item, from) => win.pop("tray", from, item) }
            Level {
                height: parent.height
                readonly property var au: Ryoku.Audio.sink?.audio ?? null
                icon: !au || au.muted ? "volume_off" : "volume_up"; value: au?.volume ?? 0; off: !au || au.muted; label: I18n.tr("Volume")
                onClicked: if (au) au.muted = !au.muted
                onRolled: by => Ryoku.Audio.setNodeVolume(Ryoku.Audio.sink, Math.max(0, Math.min(1, value - by * Ryoku.Audio.volumeStep / 100)))
            }
            Level { height: parent.height; visible: Ryoku.Battery.present; icon: Ryoku.Battery.charging ? "bolt" : "battery_full"; value: Ryoku.Battery.frac; hot: Ryoku.Battery.low; label: I18n.tr("Battery") }
            Clock { id: clock; height: parent.height; onClicked: win.pop("calendar", clock) }
            Bell { height: parent.height; onClicked: Ryoku.ShellState.requestSurface("sidebar-left", win.output) }
        }
    }
    HoverHandler { id: over; onHoveredChanged: if (!hovered) linger.restart() }
}
