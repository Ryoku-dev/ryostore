pragma ComponentBehavior: Bound
import QtQuick
import Quickshell
import shell.services as Shell

Item {
    id: root
    property real maxWidth: 130
    property real iconSize: 16
    property int collapsedMax: 3
    readonly property int count: Shell.Tray.items.length
    readonly property bool needsMore: count > collapsedMax || count * 27 > maxWidth
    readonly property int shownCount: Math.min(count, collapsedMax, Math.max(0, Math.floor((maxWidth - (needsMore ? 28 : 0)) / 27)))
    signal activated()
    signal menuRequested(string service)
    signal listRequested()
    implicitHeight: 26
    implicitWidth: Math.min(maxWidth, icons.implicitWidth + (more.visible ? more.width : 0))

    function iconSource(item) {
        const path = item.iconPath || ""
        return path ? (path.startsWith("/") ? "file://" + path : path)
                    : Quickshell.iconPath(item.iconName || "application-x-executable-symbolic", true)
    }
    Row {
        id: icons
        anchors.verticalCenter: parent.verticalCenter
        spacing: 1
        Repeater {
            model: Shell.Tray.items.slice(0, root.shownCount)
            Item {
                id: slot
                required property var modelData
                width: 26; height: 26
                Lens { anchors.fill: parent; hovered: mouse.containsMouse; pressed: mouse.pressed }
                Image { anchors.centerIn: parent; width: root.iconSize; height: width; source: root.iconSource(slot.modelData); fillMode: Image.PreserveAspectFit; asynchronous: true }
                MouseArea {
                    id: mouse
                    anchors.fill: parent
                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor
                    acceptedButtons: Qt.LeftButton | Qt.RightButton | Qt.MiddleButton
                    onClicked: m => {
                        const item = slot.modelData
                        const p = slot.mapToGlobal(slot.width / 2, slot.height / 2)
                        if (m.button === Qt.RightButton || (m.button === Qt.LeftButton && item.itemIsMenu)) {
                            if (item.menu) root.menuRequested(item.service)
                            else Shell.Tray.contextMenu(item.service, Math.round(p.x), Math.round(p.y))
                        } else if (m.button === Qt.MiddleButton) {
                            Shell.Tray.send("tray.secondaryActivate", { service: item.service, x: Math.round(p.x), y: Math.round(p.y) })
                        } else {
                            Shell.Tray.activate(item.service, Math.round(p.x), Math.round(p.y))
                            root.activated()
                        }
                    }
                    onWheel: w => {
                        const horizontal = Math.abs(w.angleDelta.x) > Math.abs(w.angleDelta.y)
                        Shell.Tray.scroll(slot.modelData.service, horizontal ? w.angleDelta.x : w.angleDelta.y, horizontal ? "horizontal" : "vertical")
                    }
                }
            }
        }
    }
    Lens {
        id: more
        visible: root.count > root.shownCount
        anchors.left: icons.right
        anchors.verticalCenter: parent.verticalCenter
        width: 28; height: 24
        hovered: moreMouse.containsMouse
        Txt { anchors.centerIn: parent; text: "+" + (root.count - root.shownCount); size: 10; weight: Font.DemiBold }
        MouseArea { id: moreMouse; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor; onClicked: root.listRequested() }
    }
}
