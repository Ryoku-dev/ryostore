pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import inir.services
import inir.modules.waffle.looks

Item {
    id: root

    property QsMenuHandle handle: null
    property var trail: []
    property bool live: false
    readonly property bool open: menu.open
    readonly property var shownMenu: root.trail.length > 0 ? root.trail[root.trail.length - 1] : root.handle

    function popupFrom(item: Item): void {
        root.trail = []
        release.stop()
        root.live = true
        menu.popupFrom(item)
    }
    function close(): void {
        menu.close()
    }
    function rowsOf(entries: var): var {
        const rows = entries.map(entry => entry.isSeparator ? { line: true } : {
            label: entry.text,
            image: entry.icon,
            enabled: entry.enabled,
            checked: entry.buttonType === QsMenuButtonType.None ? undefined : entry.checkState !== Qt.Unchecked,
            more: entry.hasChildren,
            keep: true,
            run: () => {
                if (entry.hasChildren) {
                    root.trail = [...root.trail, entry]
                } else {
                    entry.triggered()
                    menu.close()
                }
            }
        })
        if (root.trail.length === 0) return rows
        return [{ label: Translation.tr("Back"), icon: "arrow_back", back: true, keep: true, run: () => root.trail = root.trail.slice(0, -1) }, { line: true }, ...rows]
    }

    QsMenuOpener {
        id: opener
        menu: root.live ? root.shownMenu : null
    }
    Timer {
        id: release
        interval: Lattice.slow + 100
        onTriggered: root.live = false
    }
    LContextMenu {
        id: menu
        namespace: "waffle-tray-menu"
        rows: root.live ? root.rowsOf(opener.children?.values ?? []) : []
        onClosed: release.restart()
    }
}
