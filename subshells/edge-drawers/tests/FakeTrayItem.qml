import QtQuick
import Quickshell.Services.SystemTray
// An app in the tray; `calls` is what was asked of it.
QtObject {
    id: item
    property string id: "app"
    property string title: ""
    property string tooltipTitle: ""
    property string tooltipDescription: ""
    property int status: Status.Active
    property string icon: ""
    property bool onlyMenu: false
    property var menu: null
    readonly property bool hasMenu: item.menu !== null
    property var calls: []
    function activate() { item.calls.push("activate"); }
    function secondaryActivate() { item.calls.push("second"); }
    function scroll(delta, horizontal) { item.calls.push("scroll " + delta); }
}
