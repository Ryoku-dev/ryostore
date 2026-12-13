pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import "../../../shared"
import "../../../shared/common"
import "../../../bar" as Horizontal
import "../../../bar/vertical" as Vertical
import "../../../bar/island"
import "../../../bar/island/core"
import "../../../bar/feedback/osd"
import "../../../bar/feedback/osd/minimalist"
import "../../../bar/feedback/notifications"

Scope {
    property var modelData: null

    Component.onCompleted: Runtime.barUsers++
    Component.onDestruction: Qt.callLater(() => Runtime.barUsers--)

    Variants {
        model: !BarPlacement.vertical ? Quickshell.screens : []
        Horizontal.Bar {
            required property var modelData
            screen: modelData
        }
    }
    Loader {
        active: BarPlacement.vertical
        sourceComponent: Vertical.VerticalBar {}
    }
    Loader {
        active: IslandPolicy.enabled
        sourceComponent: DynamicIsland {}
    }
    // The OSD and the notification popups are the bar's while it is loaded,
    // unless another item's design is selected for them (Runtime.barDraws);
    // the imi-osd and imi-notification parts draw them without this bar.
    Loader {
        active: Runtime.barDraws("osd") && !["minimalist", "material"].includes(Config.options.osd.style)
        sourceComponent: OnScreenDisplay {}
    }
    Loader {
        active: Runtime.barDraws("osd") && ["minimalist", "material"].includes(Config.options.osd.style)
        sourceComponent: MinimalistOsd {}
    }
    Loader {
        active: Runtime.barDraws("notification") && !IslandPolicy.ownsNotifications
        sourceComponent: NotificationPopup {}
    }
}
