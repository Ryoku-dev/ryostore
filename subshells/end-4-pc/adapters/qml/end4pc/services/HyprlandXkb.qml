pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Io
import Ryoku.Ui.Singletons
import "../modules/common"

/**
 * Active keyboard layout name and code for indicators. Ryoku's Wm facade
 * reports the layout name and the loaded set on every compositor; the code is
 * looked up in the xkb rules list by description, as upstream did.
 */
Singleton {
    id: root

    property list<string> layoutCodes: Wm.keyboardLayouts || []
    property var cachedLayoutCodes: ({})
    readonly property string currentLayoutName: Wm.keyboardLayout || ""
    property string currentLayoutCode: ""
    property var baseLayoutFilePath: "/usr/share/X11/xkb/rules/base.lst"
    // Layout changes arrive live, so a config reload needs no refetch.
    property bool needsLayoutRefresh: false

    property bool _wantRules: false
    property int _rulesState: 0 // 0 pending, 1 loaded, 2 unreadable
    property bool _seenLayout: false

    onCurrentLayoutNameChanged: {
        root.updateLayoutCode();
        if (!root.currentLayoutName)
            return;
        // Upstream follows a layout switch with the on-screen keyboard; the
        // first report is the starting layout, not a switch.
        if (root._seenLayout && root.layoutCodes.length > 1 && Config.ready)
            Config.options.osk.layout = root.currentLayoutName.split(" (")[0];
        root._seenLayout = true;
    }
    Component.onCompleted: root.updateLayoutCode()

    function updateLayoutCode() {
        const name = root.currentLayoutName;
        if (!name) {
            root.currentLayoutCode = "";
            return;
        }
        if (root.cachedLayoutCodes.hasOwnProperty(name)) {
            root.currentLayoutCode = root.cachedLayoutCodes[name];
            return;
        }
        // A single loaded layout reported as a code is its own answer.
        if (root.layoutCodes.length === 1 && /^[a-z]{2,3}$/.test(root.layoutCodes[0])) {
            root.currentLayoutCode = root.layoutCodes[0];
            return;
        }
        if (!root._wantRules) {
            root._wantRules = true;
            return; // rulesFile.onLoaded comes back here
        }
        if (root._rulesState !== 0)
            root._lookup(root._rulesState === 1 ? rulesFile.text() : "");
    }

    function _lookup(text) {
        const target = root.currentLayoutName;
        const lines = text.split("\n");
        for (let i = 0; i < lines.length; i++) {
            const line = lines[i];
            if (!line.trim() || line.trim().startsWith("!"))
                continue;
            const layout = line.match(/^\s*(\S+)\s+(.+)$/);
            if (layout && layout[2] === target) {
                root.cachedLayoutCodes[target] = layout[1];
                root.currentLayoutCode = layout[1];
                return;
            }
            const variant = line.match(/^\s*(\S+)\s+(\S+)\s+(.+)$/);
            if (variant && variant[3] === target) {
                const code = variant[2] + variant[1];
                root.cachedLayoutCodes[target] = code;
                root.currentLayoutCode = code;
                return;
            }
        }
        // Not in the rules list (niri may report a custom name): a short form.
        const word = target.match(/[A-Za-z]{2,}/);
        root.currentLayoutCode = (word ? word[0] : target).slice(0, 2).toLowerCase();
    }

    // The xkb rules list is static data; it is read only once a name needs it.
    FileView {
        id: rulesFile
        path: root._wantRules ? root.baseLayoutFilePath : ""
        onLoaded: {
            root._rulesState = 1;
            root.updateLayoutCode();
        }
        onLoadFailed: {
            root._rulesState = 2;
            root.updateLayoutCode();
        }
    }
}
