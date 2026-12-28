pragma ComponentBehavior: Bound

import QtQuick
import inir
import inir.services
import inir.modules.common
import inir.modules.shared.background.edit
import inir.modules.shared.background.widgets
import inir.modules.ansi.style

// Every widget the desktop can hold, on or off, and beside the list the one in hand: its picture and its options. The
// first row is about all of them at once. Without room for both, the list gives way to the options.
FocusScope {
    id: root

    required property var host
    readonly property bool wide: Tui.cols(root.width) >= 84
    readonly property int listCols: root.wide ? 30 : Tui.cols(root.width) - 1
    property bool inside: false     // the options have the keys
    readonly property var option: root.inside ? page.option : null
    readonly property string help: root.inside ? page.help : root.key.length === 0 ? Translation.tr("What every widget shares") : Translation.tr("Space puts it on the desktop or takes it away, Enter goes to its options")

    readonly property var widgets: [{ key: "", name: Translation.tr("All of them") }].concat(DesktopWidgetRegistry.entriesFor(Plugins.active).map(entry => ({ key: entry.key, name: Translation.tr(entry.name) })),
        CustomWidgets.widgets.map(entry => ({ key: "custom." + entry.id, name: entry.name, own: true })))
    readonly property string key: root.widgets[list.currentIndex]?.key ?? ""
    function on(key: string): bool { Config.revision; return DesktopWidgetOptions.on(key) }
    function flip(key: string): void { if (key.length > 0) DesktopWidgetLayout.setGloballyEnabled(key, !root.on(key)) }
    readonly property var sections: root.key.length > 0 ? root.host.widgetSections(root.key, "") : [
        { title: "Look", set: true, rows: [
            { type: "action", act: "editWidgets", label: "Arrange the desktop", note: "Carry them, size them, dress them, all on the desktop itself", button: "Arrange" },
            { type: "level", key: "widgets.opacity", label: "Ground of the widgets", from: 0, to: 1, step: 0.05, unit: "percent", note: "The panes on the desktop; each one can also go without" }
        ] }
    ].concat(["Arranging", "Power saving"].map(group => ({ title: group, set: true, rows: root.host.widgetRows.filter(row => !row.widgetSpec.widget && row.section === group && row.type !== "action" && root.host.shown(row)) })))

    function place(): var { return { widget: root.key, at: root.inside ? page.place() : null } }
    function resume(kept: var): void {
        const at = root.widgets.findIndex(widget => widget.key === kept.widget)
        if (at < 0) return
        list.currentIndex = at
        if (kept.at) { root.enter(); page.resume(kept.at) }
    }
    function enter(): void { root.inside = true; page.forceActiveFocus() }
    function back(): bool {
        if (!root.inside) return false
        root.inside = false
        list.forceActiveFocus()
        return true
    }

    TList {
        id: list
        visible: root.wide || !root.inside
        width: root.listCols * Tui.cw
        height: parent.height
        focus: true
        active: list.activeFocus
        activeFocusOnTab: true
        Accessible.role: Accessible.List
        Accessible.name: Translation.tr("Widgets") + ", " + (root.widgets[list.currentIndex]?.name ?? "")
        total: root.widgets.length
        onActiveFocusChanged: if (list.activeFocus) root.inside = false
        onUsed: root.enter()
        Keys.onPressed: event => {
            if (event.key === Qt.Key_Space) root.flip(root.key)
            else if (event.key === Qt.Key_Right || event.key === Qt.Key_L) root.enter()
            else if (!list.key(event)) return
            event.accepted = true
        }
        delegate: THand {
            id: row
            required property int index
            readonly property var entry: root.widgets[row.index] ?? ({ key: "", name: "" })
            readonly property bool here: list.currentIndex === row.index
            readonly property bool held: row.entry.key.length > 0 && root.on(row.entry.key)
            width: list.width
            height: Tui.ch
            onClicked: { list.currentIndex = row.index; if (root.wide) list.forceActiveFocus(); else root.enter() }
            Accessible.role: Accessible.CheckBox
            Accessible.name: row.entry.name
            Accessible.checked: row.held
            Rectangle { anchors.fill: parent; color: row.here ? (list.activeFocus ? Tui.cursorRow : Tui.hover) : row.over ? Tui.hover : "transparent" }
            Rectangle { visible: row.here; width: 2; height: parent.height; color: list.activeFocus ? Tui.accent : Tui.line }
            TSwitch { x: Tui.cw * 2; visible: row.entry.key.length > 0; on: row.held; focusable: false; name: row.entry.name; onToggled: root.flip(row.entry.key) }
            TText {
                x: Tui.cw * (row.entry.key.length > 0 ? 6 : 2)
                width: parent.width - x - Tui.cw
                label: row.entry.own !== true
                say: row.entry.name
                color: row.held || row.here ? Tui.fg : Tui.soft
                font.bold: row.here
            }
        }
    }
    Rectangle { id: seam; visible: root.wide; x: list.width + Math.floor(Tui.cw / 2); width: 1; height: parent.height; color: Tui.line }

    Item {
        id: side
        visible: root.wide || root.inside
        x: root.wide ? list.width + Tui.cw : 0
        width: root.width - x
        height: parent.height
        // Itself, as it would stand on the desktop.
        Item {
            id: portrait
            readonly property bool room: root.key.length > 0 && root.height > Tui.ch * 26
            visible: portrait.room
            width: parent.width
            height: portrait.room ? Tui.ch * 11 : 0
            TPicture { anchors.fill: parent; anchors.leftMargin: Tui.cw * 2; source: Wallpapers.effectiveWallpaperUrl; kind: "picture"; answers: false; opacity: 0.5 }
            Image {
                anchors.centerIn: parent
                readonly property real k: Math.min(1, (parent.height - Tui.ch) / Math.max(1, implicitHeight), (parent.width - Tui.cw * 6) / Math.max(1, implicitWidth))
                source: root.key.length > 0 ? portraits.url(root.key) : ""
                width: Math.round(implicitWidth * k)
                height: Math.round(implicitHeight * k)
                smooth: true
                mipmap: true
            }
        }
        OptionsPage {
            id: page
            y: portrait.height + (portrait.room ? Tui.ch : 0)
            width: parent.width
            height: Tui.snapH(parent.height - y)
            host: root.host
            topic: root.key
            sections: root.sections
            onActiveFocusChanged: if (page.activeFocus) root.inside = true
            Keys.onEscapePressed: root.back()
        }
    }
    WidgetPortraits {
        id: portraits
        running: true
        keys: root.widgets.slice(1).map(entry => entry.key)
        screenWidth: root.Screen.width
        screenHeight: root.Screen.height
    }
}
