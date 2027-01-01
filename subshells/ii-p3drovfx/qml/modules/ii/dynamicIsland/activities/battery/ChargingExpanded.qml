pragma ComponentBehavior: Bound

import QtQuick
import "../../../../../services"
import "../../../../common"
import "../../../../common/widgets"
import "../parts"

/**
 * The laptop charging: how full, and when it will be done. Ryoku owns the charge limit,
 * so upstream's button for it is left out.
 */
Item {
    id: root

    readonly property real margin: 22
    readonly property int target: Battery.chargeLimitActive ? Battery.chargeLimit : 100
    readonly property real preferredExpandedWidth: 400
    readonly property real preferredExpandedRadius: Math.round(1.4 * Appearance.rounding.large)
    readonly property real preferredExpandedHeight: root.margin + portrait.size + root.margin
    implicitHeight: root.preferredExpandedHeight
    readonly property var heroItems: [portrait]

    readonly property string until: {
        DateTime.time;
        const seconds = Battery.timeToFullEffective;
        // Firmware says nothing for the first moments, and days when it barely sips.
        if (!(seconds > 0) || seconds > 24 * 3600)
            return Translation.tr("Charging");
        const at = Qt.formatTime(new Date(Date.now() + seconds * 1000), "HH:mm");
        return root.target >= 100 ? Translation.tr("Full at %1").arg(at) : Translation.tr("%1% at %2").arg(root.target).arg(at);
    }

    DevicePortrait {
        id: portrait
        x: root.margin
        y: root.margin
        size: 88
        source: ""
        symbol: "laptop_windows"
        shape: root.target < 100 ? MaterialShape.Shape.Cookie4Sided : MaterialShape.Shape.Cookie9Sided
    }
    Column {
        anchors.verticalCenter: portrait.verticalCenter
        x: portrait.x + portrait.size + 18
        width: root.preferredExpandedWidth - root.margin - x
        spacing: -2
        CardTitle {
            width: parent.width
            text: root.until
        }
        BatteryNumber {
            level: Battery.percent
            charging: true
            size: 40
            readonly property bool hovered: powerHover.hovered
            HoverHandler {
                id: powerHover
            }
            StyledToolTip {
                text: Translation.tr("%1 W").arg(Math.abs(Battery.energyRate).toFixed(1))
                extraVisibleCondition: Math.abs(Battery.energyRate) > 0.1
            }
        }
    }
}
