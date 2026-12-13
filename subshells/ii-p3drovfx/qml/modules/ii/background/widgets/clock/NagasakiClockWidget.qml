import QtQuick
import "../../../../.."
import "../../../../../services"
import "../../../../common"
import "../../../../common/widgets"
import ".."

AbstractBackgroundWidget {
    id: root

    configEntryName: "clock_nagasaki"

    implicitWidth: 240
    implicitHeight: 240

    property bool wallpaperSafetyTriggered: false

    visibleWhenLocked: root.lockBehavior === "keep" || root.lockBehavior === "custom" || root.lockBehavior === "center" || root.lockBehavior === "lockOnly"
    opacity: {
        if (root.lockBehavior === "lockOnly") return root.lockLookHere ? 1 : 0;
        if (root.lockLookHere && !visibleWhenLocked) return 0;
        return 1;
    }

    needsColText: false

    NagasakiClock {}
}
