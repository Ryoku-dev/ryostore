pragma Singleton

import QtQuick
import Quickshell
import Ryoku.Ui.Singletons

/**
 * Upstream's niri twin of HyprlandXkb. Ryoku's Wm facade reports the layout
 * the same way on every compositor, so this mirrors HyprlandXkb.
 */
Singleton {
    id: root

    property list<string> layoutNames: Wm.keyboardLayouts || []
    readonly property int currentIdx: Math.max(0, root.layoutNames.indexOf(root.currentLayoutName))
    readonly property var cachedLayoutCodes: HyprlandXkb.cachedLayoutCodes
    readonly property string currentLayoutName: HyprlandXkb.currentLayoutName
    readonly property string currentLayoutCode: HyprlandXkb.currentLayoutCode
    readonly property var baseLayoutFilePath: HyprlandXkb.baseLayoutFilePath

    function updateLayoutCode() {
        HyprlandXkb.updateLayoutCode();
    }

    // Layout changes arrive live through Wm.
    function refresh() {}
}
