pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import inir.services
import inir.modules.ansi.style

// An app's own menu, under its icon.
Scope {
    id: root
    property var item: null
    property real at: 0
    property var screen: null
    property string edge: "top"
    property bool open: false
    property bool held: false
    Binding { target: AnsiBars; property: "asking"; value: root.open ? root.item : null }
    // Where the icons are: they answer while a menu is open, so a press on another one goes to its menu.
    property var icons: null
    property bool waited: false
    signal renewed()
    function show(item: var, at: real, icons: var, screen: var, edge: string): void {
        if (root.open && root.item === item) { root.open = false; return }
        root.icons = icons
        root.waited = false
        patience.restart()
        root.item = item
        root.at = at
        root.screen = screen
        root.edge = edge
        root.held = true
        root.open = true
        root.renewed()
    }
    // An app that takes its time to say what it has.
    Timer { id: patience; interval: 500; onTriggered: root.waited = true }
    LazyLoader {
        active: root.held
        component: TWindow {
            id: window
            open: root.open
            screen: root.screen
            namespace: "ansi-menu"
            shown: reveal.shown
            blurs: reveal.blurs ? [reveal.region] : []
            onDismissed: root.open = false
            mask: root.icons ? around : null
            Region {
                id: around
                width: window.width
                height: window.height
                Region { intersection: Intersection.Subtract; x: root.icons?.x ?? 0; y: root.edge === "bottom" ? window.height - AnsiBars.space : 0; width: root.icons?.width ?? 0; height: AnsiBars.space }
            }
            // The first one holds the whole menu while a submenu shows.
            QsMenuOpener { id: opener; menu: root.item?.menu ?? null }
            QsMenuOpener { id: deeper; menu: menu.here?.handle ?? null }
            TReveal {
                id: reveal
                open: root.open && (root.waited || (opener.children?.values?.length ?? 0) > 0)
                upward: root.edge === "bottom"
                x: Math.round(Math.max(Tui.cw, Math.min(window.width - width - Tui.cw, root.at - width / 2)))
                y: root.edge === "bottom" ? window.height - AnsiBars.space - height : AnsiBars.space
                width: menu.implicitWidth
                height: menu.implicitHeight
                onGone: { root.held = false; root.item = null }
                TMenu {
                    id: menu
                    width: implicitWidth
                    height: implicitHeight
                    title: String(root.item?.tooltipTitle || root.item?.title || root.item?.id || "")
                    entries: root.rowsOf(opener)
                    handleRows: root.rowsOf(deeper)
                    onFinished: root.open = false
                    Component.onCompleted: { forceActiveFocus(); reset() }
                    Connections { target: root; function onRenewed(): void { menu.reset() } }
                }
            }
        }
    }

    function rowsOf(from: var): var {
        const rows = []
        for (const entry of from?.children?.values ?? []) {
            if (!entry) continue
            if (entry.isSeparator) { if (rows.length > 0 && !rows[rows.length - 1].line) rows.push({ line: true }); continue }
            rows.push({
                text: String(entry.text ?? ""), raw: true, image: String(entry.icon ?? ""), enabled: entry.enabled,
                on: entry.buttonType === QsMenuButtonType.None ? undefined : entry.checkState === Qt.Checked, radio: entry.buttonType === QsMenuButtonType.RadioButton,
                handle: entry.hasChildren ? entry : null, run: () => entry.triggered()
            })
        }
        while (rows.length > 0 && rows[rows.length - 1].line) rows.pop()
        return rows.length > 0 ? rows : [{ text: Translation.tr("Nothing here yet"), enabled: false }]
    }
}
