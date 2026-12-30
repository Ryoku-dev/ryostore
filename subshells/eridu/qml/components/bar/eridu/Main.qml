import QtQuick
import Quickshell
import Quickshell.Wayland
import Ryoku.Ui.Singletons
import shell.services as Ryoku
import "../../../kit"

// The black top bar of the phone menu: who you are, where you are, what plays, what is left.
PanelWindow {
    id: win
    required property var modelData
    readonly property string output: modelData?.name ?? ""
    screen: modelData
    color: "transparent"
    anchors { top: true; left: true; right: true }
    implicitHeight: Look.px(54)
    // tucked away it leaves a line of a few pixels to find it by; an open card or the menus keep it out
    readonly property bool tucks: Prefs.bar === "auto"
    readonly property bool out: !tucks || over.hovered || Stagehand.popoutOn === output && Stagehand.popout !== "" || linger.running
    exclusionMode: ExclusionMode.Ignore
    WlrLayershell.layer: tucks && out ? WlrLayer.Overlay : WlrLayer.Top
    Reserve { screen: win.modelData; top: true; tall: win.tucks ? 0 : win.implicitHeight }
    mask: Region { width: win.width; height: win.out ? win.height : Look.px(3) }
    Timer { id: linger; interval: 500 }
    Ear {}
    WlrLayershell.namespace: "eridu-bar"
    Component.onCompleted: { Ryoku.Shells.activeBarEdge = "top"; Ryoku.Sysinfo.setActive(win, true); Stagehand.setBar(output, true) }
    Component.onDestruction: { Ryoku.Sysinfo.setActive(win, false); Stagehand.setBar(output, false) }

    function pop(name, item, extra) {
        if (Stagehand.popout === name && Stagehand.popoutOn === output) { Stagehand.popout = ""; return }
        const p = item.mapToItem(null, item.width / 2, 0);
        popout.at = p.x;
        popout.extra = extra ?? null;
        Stagehand.popoutOn = output;
        Stagehand.popout = name;
    }
    Popout { id: popout; screen: win.screen; name: Stagehand.popoutOn === win.output ? Stagehand.popout : "" }

    Item {
        id: face
        width: parent.width; height: parent.height
        y: win.out ? 0 : -height + 1
        Behavior on y { NumberAnimation { duration: win.out ? Look.quick : Look.ms(150); easing.type: Easing.BezierSpline; easing.bezierCurve: win.out ? Look.enter : Look.leave } }
        Rectangle { anchors.fill: parent; color: Look.void_ }
        Rectangle { width: parent.width; height: Look.px(3); anchors.bottom: parent.bottom; color: Look.panel }

        Row {
            id: left
            anchors { left: parent.left; leftMargin: Look.px(14); verticalCenter: parent.verticalCenter }
            spacing: Look.px(12)
            StartKey { anchors.verticalCenter: parent.verticalCenter; onClicked: Ryoku.ShellState.requestSurface("launcher", win.output) }
            Profile { anchors.verticalCenter: parent.verticalCenter; onClicked: Ryoku.ShellState.requestSurface("sidebar-left", win.output) }
            Spaces { anchors.verticalCenter: parent.verticalCenter; output: win.output }
        }
        NowPlaying {
            id: now
            shown: Prefs.barMedia
            anchors.verticalCenter: parent.verticalCenter
            readonly property real mid: (left.x + left.width + right.x) / 2
            maxWidth: Math.max(0, right.x - left.x - left.width - Look.px(48))
            x: Math.round(mid - width / 2)
            onClicked: win.pop("media", now)
        }
        Row {
            id: right
            anchors { right: parent.right; rightMargin: Look.px(14); verticalCenter: parent.verticalCenter }
            spacing: Look.px(12)
            TrayRow { visible: Prefs.barTray && width > 0; anchors.verticalCenter: parent.verticalCenter; onMenuAsked: (item, from) => win.pop("tray", from, item) }
            Gauge { anchors.verticalCenter: parent.verticalCenter; icon: "memory"; value: Math.round(Ryoku.Sysinfo.cpu * 100); tone: Look.elements.fire; hot: value > 85; visible: Prefs.barLoad && win.width > 1500; onClicked: Ryoku.ShellState.requestSurface("sidebar-left", win.output) }
            Gauge { anchors.verticalCenter: parent.verticalCenter; icon: "database"; value: Math.round(Ryoku.Sysinfo.mem * 100); tone: Look.elements.electric; hot: value > 88; visible: Prefs.barLoad && win.width > 1700; onClicked: Ryoku.ShellState.requestSurface("sidebar-left", win.output) }
            Gauge {
                id: vol
                visible: Prefs.barSound
                anchors.verticalCenter: parent.verticalCenter
                readonly property var au: Ryoku.Audio.sink?.audio ?? null
                icon: !au || au.muted ? "volume_off" : au.volume > 0.5 ? "volume_up" : "volume_down"
                value: Math.round((au?.volume ?? 0) * 100); tone: Look.elements.ice; hot: value > 100
                onClicked: if (au) au.muted = !au.muted
                onScrolled: d => Ryoku.Audio.setNodeVolume(Ryoku.Audio.sink, Math.max(0, Math.min(1, (au?.volume ?? 0) + d * Ryoku.Audio.volumeStep / 100)))
            }
            Gauge {
                anchors.verticalCenter: parent.verticalCenter
                visible: Ryoku.Battery.present
                icon: Ryoku.Battery.charging ? "bolt" : "battery_full"
                value: Ryoku.Battery.pct; tone: Ryoku.Battery.charging ? Look.ok : Look.voltA; hot: Ryoku.Battery.low
            }
            Clock { id: clock; anchors.verticalCenter: parent.verticalCenter; onClicked: win.pop("calendar", clock) }
            Bell { anchors.verticalCenter: parent.verticalCenter; onClicked: Ryoku.ShellState.requestSurface("sidebar-left", win.output) }
        }
    }
    HoverHandler { id: over; onHoveredChanged: if (!hovered) linger.restart() }
}
