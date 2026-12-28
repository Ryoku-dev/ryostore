pragma ComponentBehavior: Bound
import QtQuick
import inir.modules.waffle.looks

LContextMenu {
    id: root
    property var model: []
    namespace: "waffle-desktop-menu"
    above: false
    centerAnchor: false
    rows: root.model.map(entry => entry.type === "separator" ? ({ line: true })
        : ({ label: entry.text, icon: entry.iconName, run: entry.action, enabled: entry.enabled ?? true }))
    function showAt(x: real, y: real): void { root.popup(root.screen, Qt.point(x, y)) }
}
