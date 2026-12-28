pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Layouts
import inir.services
import inir.modules.common
import inir.modules.common.widgets
import inir.modules.nihil.style

// The selected day's agenda shares Today’s scroll and the shell's reminder store.
Column {
    id: root
    required property date selected
    required property var entries
    property bool composing: false
    property var editing: null
    spacing: NihilStyle.s(4)

    onSelectedChanged: root.cancel()
    function cancel(): void {
        root.composing = false
        root.editing = null
    }
    function compose(event: var): void {
        add.forceActiveFocus()
        root.editing = event ?? null
        root.composing = true
        subject.value = ""
        subject.clear()
        notes.value = ""
        notes.clear()
        subject.value = event?.title ?? ""
        notes.value = event?.description ?? ""
        moment.value = ""
        moment.clear()
        moment.value = Qt.formatTime(event ? new Date(event.dateTime) : DateTime.clock.date, "hh:mm")
        subject.take()
    }
    function save(): void {
        if (!root.composing || !saveButton.enabled) return
        const hhmm = moment.text.trim().split(":")
        const when = new Date(root.selected.getFullYear(), root.selected.getMonth(), root.selected.getDate(),
            Number(hhmm[0]), Number(hhmm[1]))
        const title = subject.text.trim(), description = notes.text.trim(), dateTime = when.toISOString()
        if (root.editing) {
            const updates = { title, description, dateTime }
            if (new Date(root.editing.dateTime).getTime() !== when.getTime()) {
                updates.notified = false
                updates.reminderNotified = false
            }
            if (!Events.updateEvent(root.editing.id, updates)) {
                root.cancel()
                add.forceActiveFocus()
                return
            }
        } else Events.addEvent(title, description, dateTime, "general", "normal", 0, "none")
        root.cancel()
        add.forceActiveFocus()
    }

    NHead {
        width: parent.width
        title: root.selected.toLocaleDateString(Translation.locale, "ddd d MMM")
        note: root.entries.length ? String(root.entries.length) : ""
        NButton {
            id: add
            width: NihilStyle.s(32)
            height: width
            icon: root.composing ? "close" : "add"
            tone: "transparent"
            Accessible.name: root.composing ? Translation.tr("Cancel") : Translation.tr("New event")
            onClicked: {
                if (root.composing) root.cancel()
                else root.compose(null)
            }
        }
    }

    RowLayout {
        width: parent.width
        visible: root.composing
        spacing: NihilStyle.s(6)
        NField {
            id: subject
            Layout.fillWidth: true
            Layout.minimumWidth: 0
            placeholder: Translation.tr("Event")
            Accessible.name: placeholder
            onEntered: moment.take()
        }
        NField {
            id: moment
            Layout.preferredWidth: NihilStyle.s(84)
            placeholder: "HH:MM"
            Accessible.name: Translation.tr("Time")
            onEntered: notes.take()
        }
        NButton {
            id: saveButton
            icon: "check"
            highlighted: enabled
            Accessible.name: Translation.tr("Save")
            enabled: subject.text.trim().length > 0 && /^([01]?[0-9]|2[0-3]):[0-5][0-9]$/.test(moment.text.trim())
            onClicked: root.save()
        }
    }
    NField {
        id: notes
        width: parent.width
        visible: root.composing
        placeholder: Translation.tr("Notes")
        Accessible.name: placeholder
        onEntered: root.save()
    }
    NText {
        width: parent.width
        visible: !root.entries.length && !root.composing
        text: Translation.tr("Nothing scheduled for this day.")
        color: NihilStyle.textSecondary
        font.pixelSize: NihilStyle.textSmall
    }
    Repeater {
        model: root.entries
        RowLayout {
            id: row
            required property var modelData
            width: root.width
            spacing: NihilStyle.s(8)
            readonly property bool local: row.modelData.dateTime !== undefined && Number.isInteger(row.modelData.id)
                && row.modelData.source !== "external"
            NText {
                Layout.preferredWidth: NihilStyle.s(72)
                figures: true
                font.pixelSize: NihilStyle.textSmall
                color: NihilStyle.textSecondary
                text: row.modelData.allDay ? Translation.tr("All day")
                    : Qt.formatTime(new Date(row.modelData.dateTime ?? row.modelData.startDate), Config.options?.time?.format || "hh:mm")
            }
            NText {
                Layout.fillWidth: true
                Layout.minimumWidth: 0
                Layout.minimumHeight: NihilStyle.s(30)
                textFormat: Text.PlainText
                text: row.modelData.title || row.modelData.summary || Translation.tr("Event")
                CalendarEventTip { entry: row.modelData }
            }
            NButton {
                visible: row.local
                icon: "edit"
                iconSize: NihilStyle.s(14)
                implicitWidth: NihilStyle.s(30)
                implicitHeight: implicitWidth
                tone: "transparent"
                Accessible.name: Translation.tr("Edit") + " " + row.modelData.title
                onClicked: if (row.local) root.compose(row.modelData)
            }
            NButton {
                visible: row.local
                icon: "close"
                iconSize: NihilStyle.s(14)
                implicitWidth: NihilStyle.s(30)
                implicitHeight: implicitWidth
                tone: "transparent"
                Accessible.name: Translation.tr("Remove") + " " + row.modelData.title
                onClicked: if (row.local) {
                    if (root.editing?.id === row.modelData.id) root.cancel()
                    Events.removeEvent(row.modelData.id)
                }
            }
        }
    }
    Item { width: 1; height: NihilStyle.s(10) }
}
