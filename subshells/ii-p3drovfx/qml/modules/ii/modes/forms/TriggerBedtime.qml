pragma ComponentBehavior: Bound
import "../../../../services"
import "../../../common"
import "../../../common/widgets"
import "../../../common/functions"
import ".."
import QtQuick
import QtQuick.Layouts
import "../../../../services/bedtimeService"

/**
 * Parameters of the `bedtime` condition. `row` is the TriggerRow this form
 * unfolds from; every change goes back through it.
 */
ColumnLayout {
    required property var row

    spacing: 10

    FormChoice {
        current: row.trigger.phase
        onPicked: v => row.set({ phase: v })
        options: [
            { displayName: Translation.tr("Wind-down and after"), value: "either" },
            { displayName: Translation.tr("Winding down"), value: "windDown" },
            { displayName: Translation.tr("Past bedtime"), value: "bedtime" }
        ]
    }

    FormHint {
        text: BedtimeService.enabled
            ? Translation.tr("Bedtime is %1, wind-down starts %2 min before.").arg(BedtimeService.targetTime).arg(BedtimeService.windDownMinutes)
            : Translation.tr("Bedtime is off. Turn it on in the Clock app's Bedtime tab.")
    }
}
