import QtQuick
import "../parts"

// One app on the bar: a click opens it, a right click its menu, the wheel is
// passed on, and resting on it names it.
BarItem {
    id: root

    property var entry

    objectName: "tray-" + (root.entry ? root.entry.id : "")
    panel: "traytip"
    acts: true
    pad: look.px(5)
    marked: root.entry !== null && root.desk.trayService === root.entry.service
        && (root.desk.controller.open === "traytip" || root.desk.controller.open === "traymenu")

    onEntered: root.desk.trayService = root.entry.service
    onActivated: {
        // some apps only have a menu
        if (root.entry.itemIsMenu) {
            root.desk.openTrayMenu(root.entry.service, root);
        } else {
            root.desk.controller.close();
            root.backend.trayActivate(root.entry.service);
        }
    }
    onSecondary: root.desk.openTrayMenu(root.entry.service, root)
    onWheeled: direction => root.backend.trayScroll(root.entry.service, direction)

    TrayIcon {
        look: root.look
        item: root.entry
        size: root.look.px(root.desk.options.traySize === "small" ? 15
            : root.desk.options.traySize === "large" ? 21 : 18)
        quiet: !root.desk.options.trayAlert
        tinted: root.desk.options.trayColor === "style"
    }
}
