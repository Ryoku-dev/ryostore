pragma ComponentBehavior: Bound

import QtQuick
import inir.services
import inir.services.network
import inir.modules.nihil.style

// The login of a WPA2/WPA3-Enterprise network, under its row: who you are, and the rest behind More options.
Column {
    id: root

    required property WifiAccessPoint network
    readonly property WifiSignIn form: root.network?.signIn ?? null
    required property Flickable list
    spacing: NihilStyle.s(6)
    topPadding: NihilStyle.s(4)
    bottomPadding: NihilStyle.s(6)

    function submit(): void { Network.signIn(root.network) }
    function step(from: Item, by: int): void { from.nextItemInFocusChain(by > 0)?.forceActiveFocus() }
    Keys.onEscapePressed: Network.cancelWifi(root.network)

    // The list follows the keys, down to the last one.
    readonly property Item held: root.Window.activeFocusItem
    onHeldChanged: {
        let at = root.held
        while (at && at !== root) at = at.parent
        if (!at) return
        const room = NihilStyle.s(12)
        const y = root.held.mapToItem(root.list.contentItem, 0, 0).y
        root.list.contentY = Math.min(y - room, Math.max(root.list.contentY, y + root.held.height + room - root.list.height))
    }

    component Entry: Item {
        id: entry
        required property var modelData
        readonly property string kind: entry.modelData.kind
        width: root.width
        height: entry.kind === "choice" ? choice.y + choice.height : field.height
        visible: entry.modelData.shown

        // The options appear between the fields and the keys: go on from the last field.
        Connections {
            target: root.form
            function onMoreChanged(): void { if (entry.modelData === root.form?.first) field.take() }
        }

        NField {
            id: field
            visible: entry.kind !== "choice"
            width: parent.width - (browse.visible ? browse.width + NihilStyle.s(6) : 0)
            height: NihilStyle.s(40)
            glyph: entry.modelData === root.form?.identity ? "person" : entry.kind === "secret" ? "password" : ""
            placeholder: entry.modelData.placeholder
            value: entry.modelData.value
            echoMode: entry.kind === "secret" ? TextInput.Password : TextInput.Normal
            onEdited: text => entry.modelData.value = text
            onEntered: root.submit()
            onStepped: by => root.step(field.input, by)
            Component.onCompleted: {
                field.input.activeFocusOnTab = true
                if (entry.modelData === root.form?.first) Qt.callLater(field.take)
            }
        }
        NButton {
            id: browse
            visible: entry.kind === "file"
            anchors.right: parent.right
            width: NihilStyle.s(40)
            height: width
            icon: "folder"
            Accessible.name: Translation.tr("Choose a certificate")
            onClicked: Network.chooseSignInFile(entry.modelData)
        }
        NText {
            id: caption
            visible: entry.kind === "choice"
            x: NihilStyle.s(4)
            width: parent.width - x * 2
            height: NihilStyle.s(24)
            verticalAlignment: Text.AlignVCenter
            text: entry.modelData.label
            font.pixelSize: NihilStyle.textCaption
            font.weight: Font.Medium
            color: NihilStyle.textSecondary
        }
        NSegmented {
            id: choice
            visible: entry.kind === "choice"
            y: caption.height
            width: parent.width
            accessibleName: entry.modelData.label
            options: entry.modelData.options
            current: entry.modelData.value
            onPicked: value => entry.modelData.value = value
        }
    }

    NText {
        visible: text.length > 0
        x: NihilStyle.s(4)
        width: parent.width - x * 2
        wrapMode: Text.Wrap
        text: root.form?.error ?? ""
        font.pixelSize: NihilStyle.textSmall
        color: NihilStyle.danger
    }
    Repeater {
        model: root.form?.basics ?? []
        Entry {}
    }
    Repeater {
        model: root.form?.more ? root.form.extras : []
        Entry {}
    }
    Item {
        width: parent.width
        height: NihilStyle.s(36)
        NButton {
            visible: root.form !== null && !root.form.more
            tone: "transparent"
            label: Translation.tr("More options")
            onClicked: root.form.more = true
        }
        Row {
            anchors.right: parent.right
            spacing: NihilStyle.s(6)
            NButton {
                label: Translation.tr("Cancel")
                onClicked: Network.cancelWifi(root.network)
            }
            NButton {
                highlighted: true
                enabled: root.form?.ready ?? false
                label: Translation.tr("Connect")
                onClicked: root.submit()
            }
        }
    }
}
