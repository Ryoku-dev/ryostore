pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Layouts
import Quickshell.Services.UPower
import inir.services
import inir.modules.iris.style
import inir.modules.iris.components

// The battery whenever it is asked for, not only when it warns: the charge, how long it lasts and the power mode.
ColumnLayout {
    id: battery
    property color light: IrisStyle.identity.green
    readonly property real d: IrisStyle.density
    // Album sets a card on the page: its levels are lines.
    readonly property bool flat: IrisDesign.wears("cards")
    readonly property real level: Math.max(0, Math.min(1, Battery.percentage))
    readonly property color ink: Battery.isLowAndNotCharging ? IrisStyle.danger : Battery.isCharging ? IrisStyle.identity.green : IrisStyle.text
    readonly property string lasts: {
        const seconds = Battery.isCharging ? Battery.timeToFull : Battery.onBattery ? Battery.timeToEmpty : 0
        if (!(seconds > 0)) return ""
        const minutes = Math.round(seconds / 60)
        const span = minutes >= 60 ? Translation.tr("%1 h %2 min").arg(Math.floor(minutes / 60)).arg(minutes % 60)
            : Translation.tr("%1 min").arg(minutes)
        return (Battery.isCharging ? Translation.tr("Full in %1") : Translation.tr("%1 left")).arg(span)
    }
    spacing: Math.round(12 * battery.d)

    CardHeader {
        glyph: Battery.isCharging ? "battery_charging_full" : "battery_full"
        tint: battery.light
        title: Translation.tr("Battery")
        detail: Battery.isCharging ? Translation.tr("Charging") : Battery.onBattery ? Translation.tr("On battery") : Translation.tr("Plugged in")
    }
    RowLayout {
        Layout.fillWidth: true
        IrisNumber {
            Layout.alignment: Qt.AlignBaseline
            text: Math.round(battery.level * 100) + "%"
            pixelSize: Math.round(IrisStyle.typeTitleLarge * 1.5)
            weight: IrisStyle.figureWeight
            color: battery.ink
        }
        IrisText {
            Layout.alignment: Qt.AlignBaseline
            Layout.fillWidth: true
            horizontalAlignment: Text.AlignRight
            text: battery.lasts
            role: IrisText.Meta
            font.features: ({ "tnum": 1 })
            elide: Text.ElideRight
        }
    }
    Rectangle {
        Layout.fillWidth: true
        implicitHeight: Math.round((battery.flat ? 2 : 8) * battery.d)
        radius: IrisStyle.capsule(height)
        color: IrisStyle.trackOf(battery.ink)
        Rectangle {
            width: Math.max(height, Math.round(parent.width * battery.level))
            height: parent.height
            radius: parent.radius
            color: battery.ink
        }
    }
    // Without a daemon (TLP and the like) there is no mode to choose, and PowerProfiles is never touched.
    Loader {
        Layout.fillWidth: true
        active: PowerProfilePersistence.available
        visible: active
        sourceComponent: IrisSegmented {
            accessibleName: Translation.tr("Power Profile")
            options: [{ value: PowerProfile.PowerSaver, label: Translation.tr("Saver") }, { value: PowerProfile.Balanced, label: Translation.tr("Balanced") }]
                .concat(PowerProfiles.hasPerformanceProfile ? [{ value: PowerProfile.Performance, label: Translation.tr("Performance") }] : [])
            current: PowerProfiles.profile
            onPicked: value => PowerProfiles.profile = value
        }
    }
}
