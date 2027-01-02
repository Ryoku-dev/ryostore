import QtQuick
// A drawer's DrawerCtl, as far as its content sees it.
QtObject {
    id: ctl
    property var own: ({})               // this drawer's settings, beside those all have
    property var changed: ({})
    readonly property var cfg: Object.assign({
        gap: 8, width: 360, height: 0, opacity: 96, fontSize: 13, stripStyle: "cyber", stripFill: true, stripColor: "accent",
        hoverThickness: 6, stripLength: 180, strip: true, stripText: "", stripLabel: true, stripThickness: 6, stripOpacity: 70,
        stripClick: false, openDelay: 120, closeOnLeave: true, closeDelay: 500, pinOnClick: true
    }, ctl.own, ctl.changed)
    property string name: "DRAWER"
    property real stripLeast: 40
    property string mode: "key"
    property string page: "main"
    property var calls: []               // what was asked of it, by name
    function set(key, value) { ctl.changed = Object.assign({}, ctl.changed, { [key]: value }); }
    function setShared(key, value) { ctl.set(key, value); }
    function resetShared() {}
    function resetSettings() { ctl.changed = {}; }
    function close() { ctl.calls = ctl.calls.concat(["close"]); }
    function openPane() { ctl.calls = ctl.calls.concat(["openPane"]); }
    function reset() { ctl.changed = {}; ctl.calls = []; ctl.page = "main"; ctl.mode = "key"; }
}
