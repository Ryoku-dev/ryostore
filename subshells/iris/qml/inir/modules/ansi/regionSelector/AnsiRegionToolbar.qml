import QtQuick
import inir.services
import inir.modules.common
import inir.modules.shared.regionSelector
import inir.modules.ansi.style

// What a marked piece of the screen is for, and how it is marked.
Item {
    id: root
    property var action
    property var selectionMode
    signal dismiss()
    signal fullscreenRequested()
    signal colorPickerRequested()

    implicitWidth: Math.max(acts.implicitWidth, shapes.implicitWidth + whole.implicitWidth) + Tui.cw * 4
    implicitHeight: Tui.ch * 4

    // The next capture starts from this one, but never by recording.
    function keep(): void {
        if (!(Config.options?.regionSelector?.rememberSnipChoice ?? true)) return
        const updates = { "regionSelector.lastMode": root.selectionMode }
        if (![RegionSelection.SnipAction.Record, RegionSelection.SnipAction.RecordWithSound, RegionSelection.SnipAction.Pin].includes(root.action)) updates["regionSelector.lastAction"] = root.action
        Config.setNestedValues(updates)
    }
    MouseArea { anchors.fill: parent; acceptedButtons: Qt.AllButtons }
    TFrame {
        anchors.fill: parent
        ground: true
        padX: 1
        footerRight: Tui.say("esc " + Translation.tr("Close"))
        pressable: true
        onHinted: root.dismiss()
        TSegmented {
            id: acts
            accessibleName: Translation.tr("Screenshot")
            options: [
                { value: RegionSelection.SnipAction.Copy, label: Translation.tr("Screenshot") },
                { value: RegionSelection.SnipAction.Edit, label: Translation.tr("Edit") },
                { value: RegionSelection.SnipAction.CharRecognition, label: Translation.tr("Recognize text") },
                { value: RegionSelection.SnipAction.Search, label: Translation.tr("Visual search") },
                { value: RegionSelection.SnipAction.Record, label: Translation.tr("Record") }
            ].concat(LivePins.supported ? [{ value: RegionSelection.SnipAction.Pin, label: Translation.tr("Live") }] : [])
            current: root.action === RegionSelection.SnipAction.RecordWithSound ? RegionSelection.SnipAction.Record : root.action
            onPicked: value => { root.action = value; root.keep() }
        }
        TSegmented {
            id: shapes
            y: Tui.ch
            accessibleName: Translation.tr("Rectangle")
            options: [{ value: RegionSelection.SelectionMode.RectCorners, label: Translation.tr("Rectangle") }, { value: RegionSelection.SelectionMode.Circle, label: Translation.tr("Freeform") }]
            current: root.selectionMode
            onPicked: value => { root.selectionMode = value; root.keep() }
        }
        Row {
            id: whole
            x: shapes.implicitWidth
            y: Tui.ch
            TText { say: "│"; color: Tui.line }
            TButton { plain: true; label: Translation.tr("Capture fullscreen"); onClicked: root.fullscreenRequested() }
            TButton { plain: true; label: Translation.tr("Color picker"); onClicked: root.colorPickerRequested() }
        }
    }
}
