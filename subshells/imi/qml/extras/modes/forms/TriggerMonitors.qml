pragma ComponentBehavior: Bound
import "../../../shared/services"
import "../../../shared/common"
import "../../../shared/common/widgets"
import "../../../shared/common/functions"
import ".."
import "../../../shared/clock"
import QtQuick
import QtQuick.Layouts

/**
 * Parameters of the `monitors` condition. `row` is the TriggerRow this form
 * unfolds from; every change goes back through it.
 */
ColumnLayout {
    required property var row

    spacing: 10

    RowLayout {
        spacing: 10

        FormLabel {
            text: Translation.tr("At least")
        }

        ClockStepper {
            from: 1
            to: 16
            value: row.trigger.count
            onMoved: v => row.set({ count: v })
        }

        FormLabel {
            text: Translation.tr("monitors connected")
        }
    }

    ChipInput {
        Layout.fillWidth: true
        values: row.trigger.names
        placeholder: Translation.tr("Or a specific monitor name")
        suggestions: (HyprlandData.monitors ?? []).map(m => ({ label: m.name, value: m.name }))
        onChanged: list => row.set({ names: list })
    }

    FormHint {
        visible: row.trigger.names.length > 0
        text: Translation.tr("With names set, the count is ignored.")
    }
}
