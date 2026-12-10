import QtQuick
import "../parts"

// The quick menu's button. A click opens it (resting the pointer does not, so it
// stays out of the way); the wheel changes this monitor's brightness.
BarItem {
    id: root

    objectName: "menu"
    acts: true
    highlight: false
    marked: root.desk.controller.open === "menu"
    onActivated: root.desk.controller.click("menu", root)
    onWheeled: direction => {
        root.backend.stepBrightness(direction);
        root.desk.controller.flash("brightness", root);
    }
    onVisibleChanged: if (!visible) {
        root.desk.controller.remove("menu");
        root.desk.controller.remove("brightness");
    }

    Component.onDestruction: if (root.desk) {
        root.desk.controller.remove("menu");
        root.desk.controller.remove("brightness");
    }

    Seal {
        look: root.look
        open: root.marked
    }
}
