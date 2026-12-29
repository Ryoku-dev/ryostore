pragma Singleton
pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import Quickshell.Services.SystemTray
import "../common"

// The system tray (StatusNotifierItem): the programs that keep running in
// the background, such as Vesktop, Steam or Claude. Inside Ryoku the list is
// its daemon's; elsewhere it is Quickshell's own.
Singleton {
    id: root

    readonly property bool ryoku: Host.ryoku?.trays ?? false

    // Ryoku's items, each kept while its program runs, in the same shape as
    // Quickshell's.
    Variants {
        id: theirs
        model: root.ryoku ? Host.ryoku.trayItems.map(i => i.service) : []

        QtObject {
            id: entry
            required property string modelData
            // As text first, so a new list changes only what did change.
            readonly property string text: JSON.stringify(Host.ryoku?.trayItems.find(i => i.service === entry.modelData) ?? {})
            readonly property var data_: JSON.parse(entry.text)
            readonly property string id: entry.data_.id ?? ""
            readonly property string title: entry.data_.title ?? ""
            readonly property string tooltipTitle: entry.data_.tooltip?.title ?? ""
            readonly property int status: entry.data_.status === "NeedsAttention" ? Status.NeedsAttention : (entry.data_.status === "Passive" ? Status.Passive : Status.Active)
            readonly property bool onlyMenu: entry.data_.itemIsMenu ?? false
            readonly property bool hasMenu: (entry.data_.menu?.children?.length ?? 0) > 0
            readonly property string icon: {
                const path = entry.data_.iconPath ?? "";
                if (path !== "")
                    return path.startsWith("/") ? "file://" + path : path;
                return entry.data_.iconName ? Quickshell.iconPath(entry.data_.iconName, true) : "";
            }
            readonly property var tree: entry.data_.menu ?? null

            function activate() {
                Host.ryoku.traySend("activate", {
                    service: entry.modelData,
                    x: 0,
                    y: 0
                });
            }
            function secondaryActivate() {
                Host.ryoku.traySend("secondaryActivate", {
                    service: entry.modelData,
                    x: 0,
                    y: 0
                });
            }
            // Some programs fill their menu only when asked.
            function fillMenu() {
                Host.ryoku.traySend("aboutToShow", {
                    service: entry.modelData
                });
            }
            function pick(line) {
                Host.ryoku.traySend("menuEvent", {
                    service: entry.modelData,
                    item: line
                });
            }
        }
    }

    // The ones asking for attention first, then by name.
    readonly property var items: {
        const all = (root.ryoku ? theirs.instances : SystemTray.items.values).filter(i => i && (Settings.o.trayPassive || i.status !== Status.Passive));
        return all.sort((a, b) => (root.attentionOf(b) - root.attentionOf(a)) || root.nameOf(a).localeCompare(root.nameOf(b)));
    }
    readonly property int count: root.items.length
    readonly property bool attention: root.items.some(i => root.attentionOf(i))

    function attentionOf(item) {
        return item?.status === Status.NeedsAttention ? 1 : 0;
    }
    function idleOf(item) {
        return item?.status === Status.Passive;
    }

    // Electron programs leave the title empty and name themselves in the
    // tooltip ("Vesktop"); their id reads "vesktop_status_icon_1".
    function nameOf(item) {
        if (!item)
            return "";
        // A tooltip can name an account or a network.
        const named = Privacy.on ? "" : (item.tooltipTitle || item.title || "").trim();
        if (named !== "")
            return named;
        const id = (item.id || "").replace(/_status_icon_\d+$/, "").replace(/[-_]+/g, " ").trim();
        return id.length > 0 ? id.charAt(0).toUpperCase() + id.slice(1) : "?";
    }

    // Some programs send "name?path=/dir": the icon is a file in that folder,
    // usually without its extension (Steam: steam_tray_mono, a .png). The
    // places to try, in order.
    function iconsOf(item) {
        const icon = item?.icon ?? "";
        if (!icon.includes("?path="))
            return icon === "" ? [] : [icon];
        const parts = icon.split("?path=");
        const file = "file://" + parts[1] + "/" + parts[0].slice(parts[0].lastIndexOf("/") + 1);
        return [file + ".png", file + ".svg", file, icon];
    }
    function iconOf(item) {
        return root.iconsOf(item)[0] ?? "";
    }

    // Menu labels mark their shortcut letter with "_" ("_Quit"); "__" is a
    // real underscore.
    function label(text) {
        return (text ?? "").replace(/__/g, "\u0001").replace(/_/g, "").replace(/\u0001/g, "_");
    }
}
