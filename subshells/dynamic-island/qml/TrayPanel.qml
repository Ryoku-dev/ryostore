pragma ComponentBehavior: Bound
import QtQuick
import Quickshell
import shell.services as Shell

Item {
    id: root
    property string service: ""
    property var path: []
    signal serviceRequested(string service)
    signal closed()
    readonly property var currentItem: Shell.Tray.items.find(item => item.service === root.service) || null
    readonly property var currentMenu: {
        let node = currentItem ? currentItem.menu : null
        for (let i = 0; node && i < path.length; ++i)
            node = (node.children || []).find(child => child.id === path[i]) || null
        return node
    }
    readonly property var entries: currentMenu && currentMenu.children ? currentMenu.children.filter(entry => entry.visible !== false) : []
    onServiceChanged: path = []
    function back() {
        if (path.length) path = path.slice(0, -1)
        else if (service !== "") serviceRequested("")
        else closed()
    }
    function openMenu(item) {
        if (!item.menu) return false
        Shell.Tray.aboutToShow(item.service)
        path = []
        serviceRequested(item.service)
        return true
    }
    function iconSource(item) {
        const p = item.iconPath || ""
        return p ? (p.startsWith("/") ? "file://" + p : p) : Quickshell.iconPath(item.iconName || "application-x-executable-symbolic", true)
    }
    Keys.onEscapePressed: event => { root.back(); event.accepted = true }

    Row {
        id: header
        x: 20; y: 14; spacing: 12
        Lens {
            width: 32; height: 32
            hovered: backMouse.containsMouse; pressed: backMouse.pressed
            Icon { anchors.centerIn: parent; text: "chevron_left"; size: 20; color: Theme.fg }
            MouseArea { id: backMouse; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor; onClicked: root.back() }
        }
        Txt { anchors.verticalCenter: parent.verticalCenter; text: root.service ? ((root.currentItem && (root.currentItem.title || root.currentItem.id)) || "Menu") : "Menu Bar Extras"; size: 17; weight: Font.Bold }
    }
    Flickable {
        id: scroll
        x: 20; y: 62; width: parent.width - 40; height: parent.height - y - 14
        clip: true
        contentHeight: root.service ? menuColumn.height : grid.height
        boundsBehavior: Flickable.StopAtBounds
        Grid {
            id: grid
            visible: root.service === ""
            width: scroll.width; columns: 5; spacing: 10
            Repeater {
                model: Shell.Tray.items
                Item {
                    id: tile
                    required property var modelData
                    width: (grid.width - 40) / 5; height: 90
                    Lens { id: well; width: 48; height: 48; radius: 15; anchors.horizontalCenter: parent.horizontalCenter; hovered: tileMouse.containsMouse; pressed: tileMouse.pressed
                        Image { anchors.centerIn: parent; width: 24; height: 24; source: root.iconSource(tile.modelData); fillMode: Image.PreserveAspectFit; asynchronous: true }
                    }
                    Txt { anchors.top: well.bottom; anchors.topMargin: 5; width: parent.width; text: tile.modelData.title || tile.modelData.id || tile.modelData.service; horizontalAlignment: Text.AlignHCenter; elide: Text.ElideRight; size: 11 }
                    MouseArea {
                        id: tileMouse; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor
                        acceptedButtons: Qt.LeftButton | Qt.RightButton
                        onClicked: m => {
                            const item = tile.modelData
                            const p = tile.mapToGlobal(tile.width / 2, tile.height / 2)
                            if (m.button === Qt.RightButton || item.itemIsMenu) {
                                if (!root.openMenu(item)) Shell.Tray.contextMenu(item.service, Math.round(p.x), Math.round(p.y))
                            } else {
                                Shell.Tray.activate(item.service, Math.round(p.x), Math.round(p.y))
                                root.closed()
                            }
                        }
                    }
                }
            }
        }
        Column {
            id: menuColumn
            visible: root.service !== ""
            width: scroll.width; spacing: 2
            Repeater {
                model: root.entries
                Item {
                    id: row
                    required property var modelData
                    readonly property bool separator: modelData.type === "separator"
                    readonly property bool submenu: !!modelData.children && modelData.children.length > 0
                    width: menuColumn.width; height: separator ? 9 : 38
                    Rectangle { visible: row.separator; anchors.centerIn: parent; width: parent.width - 16; height: 1; color: Theme.sep }
                    Rectangle { visible: !row.separator && rowMouse.containsMouse; anchors.fill: parent; radius: 9; color: Theme.fill2 }
                    Txt { visible: !row.separator; anchors.left: parent.left; anchors.leftMargin: 12; anchors.verticalCenter: parent.verticalCenter; width: parent.width - 48; text: ((row.modelData.toggleType && row.modelData.toggleState === 1) ? "✓  " : "") + String(row.modelData.label || "").replace(/_([^_])/g, "$1").replace(/__/g, "_"); opacity: row.modelData.enabled === false ? 0.4 : 1; elide: Text.ElideRight; size: 13 }
                    Icon { visible: row.submenu; anchors.right: parent.right; anchors.rightMargin: 10; anchors.verticalCenter: parent.verticalCenter; text: "chevron_right"; size: 18; color: Theme.fg2 }
                    MouseArea { id: rowMouse; anchors.fill: parent; hoverEnabled: true; enabled: !row.separator && row.modelData.enabled !== false; cursorShape: Qt.PointingHandCursor
                        onClicked: {
                            if (row.submenu) root.path = root.path.concat([row.modelData.id])
                            else { Shell.Tray.menuEvent(root.service, row.modelData.id); root.closed() }
                        }
                    }
                }
            }
        }
    }
}
