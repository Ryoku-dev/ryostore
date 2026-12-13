pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Controls
import Quickshell
import shell.services as R
Rectangle {
    id: root
    required property var colors
    signal closeRequested()
    signal pinRequested(var item)
    property var items: R.Tray.items
    property var pinnedItems: []
    property int visibleCount: 0
    property string initialService: ""
    Component.onCompleted: if(initialService) {
        const selected=R.Tray.items.find(t=>t.service===initialService)
        if(selected) openMenu(selected)
    }
    property string service: ""
    property var expanded: ({})
    readonly property var item: R.Tray.items.find(t=>t.service===service)
    readonly property var entries: flatten(item?.menu,0)
    readonly property int columns: Math.min(5,Math.max(1,items.length))
    implicitWidth: service ? 250 : columns*34+12
    implicitHeight: service ? Math.min(340,Math.max(112,menuList.count*32+78)) : Math.max(46,Math.ceil(items.length/columns)*34+12)
    radius: 7
    color: colors.panel
    border.color: colors.border
    clip: true
    function flatten(node,depth) {
        const rows=[]
        for (const child of node?.children || []) {
            if(child.visible===false) continue
            const nested=child.children && child.children.length>0
            rows.push({node:child,depth:depth,nested:nested})
            if(nested && expanded[child.id]) rows.push(...flatten(child,depth+1))
        }
        return rows
    }
    function openMenu(it) {

        service=it.service
        expanded=({})
        R.Tray.aboutToShow(service)
    }
    onItemChanged: if(service && !item) service=""
    MouseArea { anchors.fill: parent }
    Grid {
        visible: !root.service
        anchors.centerIn: parent
        columns: root.columns
        spacing: 0
        Repeater {
            model: root.items
            delegate: Tile {
                id: cell
                required property var modelData
                colors: root.colors
                width: 34; height: 34
                hint: modelData.title || modelData.id || "Tray application"
                contentItem: Item {
                    Icon {
                        anchors.centerIn: parent
                        width: 16; height: 16
                        tray: true
                        themeName: cell.modelData.status==="NeedsAttention" && cell.modelData.iconPath ? "" : cell.modelData.iconName || ""
                        path: cell.modelData.iconPath ? (cell.modelData.iconPath.startsWith("/") ? "file://"+cell.modelData.iconPath : cell.modelData.iconPath) : ""
                    }
                }
                onClicked: { R.Tray.activate(modelData.service,0,0); root.closeRequested() }
                TapHandler { acceptedButtons: Qt.RightButton; onTapped: root.openMenu(cell.modelData) }
            }
        }
    }
    Tile { visible: !!root.service; x: 6; y: 3; colors: root.colors; text: "Back"; glyph: "arrow_back"; onClicked: { if(root.initialService) root.closeRequested(); else root.service="" } }
    Tile {
        visible: !!root.service && !!root.item
        anchors.right: parent.right; anchors.left: parent.left; anchors.margins: 6; y: 36
        colors: root.colors; height: 32; glyph: "push_pin"
        enabled: root.pinnedItems.includes(root.item?.id || root.item?.service) || root.visibleCount<6
        text: root.pinnedItems.includes(root.item?.id || root.item?.service) ? "Hide from taskbar" : root.visibleCount>=6 ? "Taskbar icons full" : "Show on taskbar"
        onClicked: { root.pinRequested(root.item); root.closeRequested() }
    }
    Tile {
        visible: !!root.service && !!root.item && !root.item.menu
        anchors.left: parent.left; anchors.right: parent.right; anchors.margins: 6; y: 72
        colors: root.colors; text: "Application menu"
        onClicked: { R.Tray.contextMenu(root.service,0,0); root.closeRequested() }
    }
    ListView {
        id: menuList
        visible: !!root.service && !!root.item?.menu
        anchors.fill: parent; anchors.margins: 6; anchors.topMargin: 72
        model: root.entries
        clip: true
        delegate: Tile {
            required property var modelData
            colors: root.colors; width: menuList.width; height: 32
            enabled: modelData.node.enabled!==false && modelData.node.type!=="separator"
            text: modelData.node.type==="separator" ? "" : String(modelData.node.label || "").replace(/_([^_])/g,"$1")
            glyph: modelData.nested ? "chevron_right" : ""
            onClicked: {
                if(modelData.nested) { const next=Object.assign({},root.expanded); next[modelData.node.id]=!next[modelData.node.id]; root.expanded=next; R.Tray.aboutToShow(root.service) }
                else { R.Tray.menuEvent(root.service,modelData.node.id); root.closeRequested() }
            }
        }
    }
}
