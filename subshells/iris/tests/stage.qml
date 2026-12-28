// The host of stage_check.py: Ryoku's own WidgetSlot holding every entry of Shima's roster, bound as Desktop.qml binds
// a contributed widget.
import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Wayland
import Ryoku.Ui.Singletons as Platform
import "@RYOKU@/ryoku/shell/quickshell/shell/modules/desktop"

ShellRoot {
    id: host
    Component.onCompleted: Platform.Wm._apply(JSON.parse(Quickshell.env("CATALOGUE_WM_SNAPSHOT")))
    readonly property string item: "file://" + Quickshell.env("CATALOGUE_ITEM_ROOT") + "/qml/components/desktopWidgets/inir/"
    readonly property string only: Quickshell.env("CATALOGUE_IDS")
    property string size: Quickshell.env("CATALOGUE_SIZE")
    property bool ryokuStyle: Quickshell.env("CATALOGUE_STYLE") !== "original"
    property string ink: Quickshell.env("CATALOGUE_INK")
    property var roster: []
    FileView {
        path: Quickshell.env("CATALOGUE_ITEM_ROOT") + "/qml/components/desktopWidgets/inir/roster.json"
        onLoaded: host.roster = JSON.parse(text()).filter(r => host.only === "" || host.only.split(",").includes(r.id))
    }
    IpcHandler {
        target: "stage"
        function size(name: string): void { host.size = name }
        function style(name: string): void { host.ryokuStyle = name !== "original" }
        // The options page's own write, for one of its rows; answers the rows' keys when there is no such row.
        function put(key: string, json: string): string {
            const rows = options.item?.page?.rows ?? []
            const row = rows.find(option => option.key === key)
            if (!row) return rows.map(option => option.key).join(" ")
            options.item.page.put(row, JSON.parse(json))
            return "set"
        }
        // What drew: one line per roster entry, "id width height" of the widget upstream built, or "id none".
        function report(): string {
            const out = []
            for (let i = 0; i < slots.count; i++) {
                const widget = slots.itemAt(i)?.face?.widget
                out.push(host.roster[i].id + (widget ? " " + Math.round(widget.width) + " " + Math.round(widget.height)
                    + " " + (widget.sizeClass || "-") + " " + (widget.opacity > 0 ? "shown" : "hidden") : " none"))
            }
            return out.join("\n")
        }
    }
    PanelWindow {
        id: win
        anchors { top: true; bottom: true; left: true; right: true }
        exclusionMode: ExclusionMode.Ignore
        WlrLayershell.layer: WlrLayer.Bottom
        color: "#3b4a5a"
        Repeater {
            id: slots
            model: host.roster
            delegate: WidgetSlot {
                id: slot
                required property var modelData
                required property int index
                readonly property var face: content.item
                widget: modelData.prefix
                monitor: win.screen.name
                anchor: "free"
                freeX: (options.active ? 1400 : 16) + (index % Number(Quickshell.env("CATALOGUE_COLUMNS") || 6)) * Number(Quickshell.env("CATALOGUE_CELL_W") || 384)
                freeY: 16 + Math.floor(index / Number(Quickshell.env("CATALOGUE_COLUMNS") || 6)) * Number(Quickshell.env("CATALOGUE_CELL_H") || 384)
                bg: host.ryokuStyle && host.ink === "" ? "card" : "none"
                scaleCfg: Number(Quickshell.env("CATALOGUE_SCALE") || 1)
                Loader {
                    id: content
                    source: host.item + "Widget.qml"
                    Binding { target: content.item; property: "faceId"; value: slot.modelData.id; when: content.item !== null }
                    Binding { target: content.item; property: "kind"; value: slot.modelData.kind; when: content.item !== null }
                    Binding { target: content.item; property: "prefix"; value: slot.modelData.prefix; when: content.item !== null }
                    Binding { target: content.item; property: "screen"; value: win.screen; when: content.item !== null }
                    Binding { target: content.item; property: "hostX"; value: slot.x; when: content.item !== null }
                    Binding { target: content.item; property: "hostY"; value: slot.y; when: content.item !== null }
                    Binding { target: content.item; property: "scaleCfg"; value: slot.scaleCfg; when: content.item !== null }
                    Binding { target: content.item; property: "sizeCfg"; value: slot.modelData.sizes.includes(host.size) ? host.size : slot.modelData.sizes[0]; when: content.item !== null }
                    Binding { target: content.item; property: "inkColorA"; value: host.ink; when: content.item !== null }
                    Binding { target: content.item; property: "ryokuStyle"; value: host.ryokuStyle; when: content.item !== null }
                }
            }
        }
    }
    // The set's options page for one entry, as the inspector loads it.
    Loader {
        id: options
        active: Quickshell.env("CATALOGUE_OPTIONS") !== ""
        sourceComponent: FloatingWindow {
            readonly property var page: form.item
            implicitWidth: 420
            implicitHeight: 1100
            color: "#1b1b1d"
            Loader {
                id: form
                width: 400
                x: 10
                y: 10
                source: host.item + "options/Options.qml"
                Binding { target: form.item; property: "widget"; value: "irisOptions"; when: form.item !== null }
                Binding { target: form.item; property: "faceId"; value: Quickshell.env("CATALOGUE_OPTIONS"); when: form.item !== null }
            }
        }
    }
}
