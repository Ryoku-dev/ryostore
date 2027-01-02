import QtQuick
import Quickshell
import "tray.js" as Tray

// One tray app's open menu, as plain rows, one level at a time. Letting go of
// a menu destroys the ones below it, so every level up to the open one is
// kept here.
QtObject {
    id: root

    property var handle: null            // what to show, or null
    property var levels: []
    readonly property int depth: root.levels.length
    readonly property var level: root.depth > 0 ? root.levels[root.depth - 1] : null
    readonly property string title: root.level ? root.level.title : ""
    readonly property var entries: root.level ? root.level.children.values : []
    readonly property var rows: root.entries.map(e => ({
        name: e.text, icon: e.icon, separator: e.isSeparator, off: e.isSeparator || !e.enabled, more: e.hasChildren,
        mark: e.buttonType === QsMenuButtonType.None ? "" : Tray.mark(e.buttonType === QsMenuButtonType.RadioButton, e.checkState === Qt.Checked),
        marked: e.buttonType !== QsMenuButtonType.None && e.checkState === Qt.Checked
    }))

    // goes into a submenu, or presses the entry; true if it pressed one
    function pick(i) {
        const e = root.entries[i];
        if (!e || e.isSeparator || !e.enabled) return false;
        if (e.hasChildren) { root._open(e, e.text); return false; }
        e.triggered();
        return true;
    }
    // up one level; false when already at the top
    function back() {
        if (root.depth < 2) return false;
        root._keep(root.depth - 1);
        return true;
    }

    function _open(handle, title) { root.levels = root.levels.concat([opener.createObject(root, { menu: handle, title: title })]); }
    function _keep(n) {
        const gone = root.levels.slice(n).reverse();
        root.levels = root.levels.slice(0, n);
        for (const l of gone) l.destroy();
    }
    onHandleChanged: { root._keep(0); if (root.handle) root._open(root.handle, ""); }
    property Component opener: Component {
        QsMenuOpener {
            id: self
            property string title
            // the app took this submenu away
            onMenuChanged: { const at = root.levels.indexOf(self); if (!self.menu && at > 0) root._keep(at); }
        }
    }
}
