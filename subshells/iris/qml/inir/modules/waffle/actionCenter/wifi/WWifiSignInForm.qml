pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Layouts
import inir.services
import inir.services.network
import inir.modules.waffle.looks

// The login of a WPA2/WPA3-Enterprise network, inside its row: who you are, and the rest behind More options.
ColumnLayout {
    id: root
    required property WifiAccessPoint network
    readonly property WifiSignIn form: root.network?.signIn ?? null
    required property Flickable list
    spacing: Lattice.space3

    signal submitted()

    // The list follows the keys.
    readonly property Item held: root.Window.activeFocusItem
    onHeldChanged: {
        let at = root.held
        while (at && at !== root) at = at.parent
        if (!at) return
        const y = root.held.mapToItem(root.list.contentItem, 0, 0).y
        // With the row's own keys, under the form, in sight from the last field.
        root.list.contentY = Math.max(root.list.originY, Math.min(y - 12, Math.max(root.list.contentY, y + root.held.height + 52 - root.list.height)))
    }

    component Entry: ColumnLayout {
        id: entry
        required property var modelData
        readonly property string kind: entry.modelData.kind
        Layout.fillWidth: true
        visible: entry.modelData.shown
        spacing: Lattice.space2

        // The options appear between the fields and the keys: go on from the last field.
        Connections {
            target: root.form
            function onMoreChanged(): void { if (entry.modelData === root.form?.first) field.take() }
        }

        RowLayout {
            visible: entry.kind !== "choice"
            Layout.fillWidth: true
            spacing: Lattice.space2
            LField {
                id: field
                Layout.fillWidth: true
                placeholder: entry.modelData.placeholder
                value: entry.modelData.value
                secret: entry.kind === "secret"
                onEdited: text => entry.modelData.value = text
                onEntered: root.submitted()
                Component.onCompleted: if (entry.modelData === root.form?.first) Qt.callLater(field.take)
            }
            WBorderlessButton {
                visible: entry.kind === "file"
                implicitWidth: Lattice.controlHeight
                implicitHeight: Lattice.controlHeight
                Accessible.name: Translation.tr("Choose a certificate")
                onClicked: Network.chooseSignInFile(entry.modelData)
                contentItem: FluentIcon {
                    icon: "folder-open"
                    implicitSize: 18
                }
            }
        }
        LText {
            visible: entry.kind === "choice"
            Layout.fillWidth: true
            Layout.topMargin: Lattice.space2
            text: entry.modelData.label
            color: Lattice.textSecondary
        }
        LSegmented {
            visible: entry.kind === "choice"
            Layout.fillWidth: true
            accessibleName: entry.modelData.label
            options: entry.modelData.options
            current: entry.modelData.value
            onPicked: value => entry.modelData.value = value
        }
    }

    LText {
        visible: text.length > 0
        Layout.fillWidth: true
        wrapMode: Text.Wrap
        elide: Text.ElideNone
        text: root.form?.error ?? ""
        color: Lattice.critical
    }
    Repeater {
        model: root.form?.basics ?? []
        Entry {}
    }
    Repeater {
        model: root.form?.more ? root.form.extras : []
        Entry {}
    }
    WButton {
        visible: root.form !== null && !root.form.more
        implicitHeight: 30
        text: Translation.tr("More options")
        onClicked: root.form.more = true
    }
}
