pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Layouts
import Quickshell.Services.UPower
import inir
import inir.services
import inir.modules.common
import inir.modules.common.models.quickToggles
import inir.modules.common.widgets
import inir.modules.iris.style

// The Control Center's System expansion: quiet, play, stay awake and how hard the machine runs.
ColumnLayout {
    id: root

    readonly property real d: IrisStyle.density
    // Its rows' corner: the plate it lies in sets it, so the rows stay concentric with that plate.
    property real rowRadius: IrisStyle.radiusTile
    spacing: 2 * root.d

    NotificationToggle { id: focus }
    GameModeToggle { id: game }
    IdleInhibitorToggle { id: awake }

    IrisControlRow {
        plateRadius: root.rowRadius
        glyph: "bedtime"
        label: Translation.tr("Do Not Disturb")
        // The shared model says "notifications shown": Do Not Disturb is its opposite.
        detail: Notifications.silent ? Translation.tr("Banners wait in Today") : Translation.tr("Banners come in")
        on: Notifications.silent
        tint: IrisStyle.identity.indigo
        onToggled: focus.mainAction()
    }
    IrisControlRow {
        plateRadius: root.rowRadius
        glyph: "sports_esports"
        label: Translation.tr("Game mode")
        detail: Translation.tr("The shell steps back while you play")
        on: game.toggled
        available: game.available
        tint: IrisStyle.identity.green
        onToggled: game.mainAction()
    }
    IrisControlRow {
        plateRadius: root.rowRadius
        glyph: "coffee"
        label: Translation.tr("Stay awake")
        detail: Translation.tr("The screen never sleeps on its own")
        on: awake.toggled
        tint: IrisStyle.identity.orange
        onToggled: awake.mainAction()
    }
    RowLayout {
        visible: PowerProfilePersistence.available
        Layout.fillWidth: true
        Layout.leftMargin: 10 * root.d
        Layout.rightMargin: 6 * root.d
        Layout.topMargin: 4 * root.d
        implicitHeight: Math.round(44 * root.d)
        spacing: 10 * root.d
        MaterialSymbol {
            Layout.preferredWidth: Math.round(28 * root.d)
            horizontalAlignment: Text.AlignHCenter
            text: "bolt"
            iconSize: Math.round(18 * root.d)
            color: IrisStyle.subtext
        }
        IrisSegmented {
            Layout.fillWidth: true
            accessibleName: Translation.tr("Power profile")
            options: [{ value: PowerProfile.PowerSaver, label: Translation.tr("Saver") },
                { value: PowerProfile.Balanced, label: Translation.tr("Balanced") }]
                .concat(PowerProfilePersistence.available && PowerProfiles.hasPerformanceProfile ? [{ value: PowerProfile.Performance, label: Translation.tr("Performance") }] : [])
            current: PowerProfilePersistence.available ? PowerProfiles.profile : PowerProfile.Balanced
            onPicked: value => PowerProfiles.profile = value
        }
    }
}
