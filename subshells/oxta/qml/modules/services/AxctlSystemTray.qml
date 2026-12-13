pragma Singleton
pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import shell.services as Ryoku

// Ryoku adapter for Ambxst's AxctlSystemTray. Upstream listed tray items and
// their menus through axctl; Ryoku's daemon owns the StatusNotifier watcher
// and publishes the items with their menu trees on the `tray` topic (Tray).
// An Ambxst item id is Ryoku's stable `service` key.
Singleton {
    id: root

    property list<var> items: []
    readonly property bool ready: true

    function iconUrl(name, path) {
        if (path)
            return AxctlBackend.imageUrl(path);
        if (!name)
            return "";
        return Quickshell.iconPath(String(name), true) || "image://icon/" + name;
    }

    function mapItem(item) {
        const tooltip = item.tooltip || {};
        return {
            id: String(item.service),
            service: String(item.service),
            title: item.title || item.id || "",
            status: item.status || "",
            category: item.category || "",
            iconName: item.iconName || "",
            iconPath: root.iconUrl(item.iconName, item.iconPath),
            toolTip: tooltip.description || tooltip.text || "",
            toolTipTitle: tooltip.title || item.title || "",
            itemIsMenu: item.itemIsMenu === true,
            menu: item.menu ? true : false,
            hasMenu: !!item.menu || item.itemIsMenu === true
        };
    }

    function loadItems(callback) {
        root.items = (Ryoku.Tray.items || []).map(item => root.mapItem(item));
        if (callback) callback(root.items, "");
    }

    Connections {
        target: Ryoku.Tray
        function onItemsChanged() { root.loadItems(); }
    }

    function raw(id) {
        return (Ryoku.Tray.items || []).find(item => String(item.service) === String(id)) ?? null;
    }

    function activate(id, callback) {
        Ryoku.Tray.activate(String(id), 0, 0);
        if (callback) callback({ ok: true }, "");
    }

    // StatusNotifier SecondaryActivate (middle click); Ryoku's tray verbs carry
    // primary activation and the context menu, so this opens the item's menu.
    function secondaryActivate(id, callback) {
        Ryoku.Tray.contextMenu(String(id), 0, 0);
        if (callback) callback({ ok: true }, "");
    }

    function contextMenu(id, x, y, callback) {
        Ryoku.Tray.contextMenu(String(id), x || 0, y || 0);
        if (callback) callback({ ok: true }, "");
    }

    function scroll(id, delta, orientation) {
        Ryoku.Tray.scroll(String(id), delta, orientation || "vertical");
    }

    function loadMenu(id, callback) {
        const item = root.raw(id);
        if (!item || !item.menu) {
            if (callback) callback([], "0xta: tray item " + id + " has no menu");
            return;
        }
        Ryoku.Tray.aboutToShow(String(id));
        const mapIcons = nodes => (nodes || []).filter(node => node.visible !== false).map(node => Object.assign({}, node, {
            iconPath: node.iconName ? root.iconUrl(node.iconName, "") : "",
            children: mapIcons(node.children || [])
        }));
        if (callback) callback(mapIcons(item.menu.children || []), "");
    }

    function menuEvent(id, menuId, event) {
        Ryoku.Tray.menuEvent(String(id), Number(menuId));
    }

    Component.onCompleted: root.loadItems()
}
