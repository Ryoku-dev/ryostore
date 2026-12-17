import QtQuick
import Quickshell
import Quickshell.Wayland
import shell.services as Ryoku
import "../../../shared"

Item {
    id: root
    property bool open: false
    readonly property bool shown: open
    property string monitor: ""
    property string query: ""
    readonly property var entries: DesktopEntries.applications.values.filter(app =>
        !app.noDisplay && app.name.toLowerCase().indexOf(root.query.toLowerCase()) >= 0)
    function show(mon) { monitor = mon || Quickshell.screens[0]?.name || ""; query = ""; open = true; }
    function hide() { open = false; }
    function toggle(mon) { if (shown) hide(); else show(mon); }
    function stateDump() { return JSON.stringify({shown:shown, monitor:monitor, query:query}); }
    Component.onDestruction: hide()

    Variants {
        model: Quickshell.screens
        PanelWindow {
            required property var modelData
            screen: modelData
            visible: root.shown && root.monitor === modelData.name
            color: "transparent"
            implicitWidth: 560
            implicitHeight: 440
            exclusiveZone: 0
            WlrLayershell.layer: WlrLayer.Overlay
            WlrLayershell.namespace: "example-subshell-launcher"
            WlrLayershell.keyboardFocus: visible ? WlrKeyboardFocus.Exclusive : WlrKeyboardFocus.None
            onVisibleChanged: if (visible) Qt.callLater(body.focusSearch)
            LauncherBody {
                id: body
                anchors.fill: parent
                query: root.query
                entries: root.entries
                onQueryEdited: value => root.query = value
                onLaunchRequested: entry => { Ryoku.AppLaunch.run(entry); root.hide(); }
                Keys.onEscapePressed: root.hide()
            }
        }
    }
}
