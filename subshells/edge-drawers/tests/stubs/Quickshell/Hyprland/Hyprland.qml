pragma Singleton
import QtQuick
QtObject {
    property var focusedMonitor: ({ name: "TEST-1" })
    signal rawEvent(var event)
    property var reserved
    property int refreshes: 0
    function monitorFor(screen) { return { lastIpcObject: { reserved: this.reserved } }; }
    function refreshMonitors() { this.refreshes++; }
}
