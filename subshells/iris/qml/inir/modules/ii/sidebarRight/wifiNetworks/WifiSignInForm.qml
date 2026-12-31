pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Layouts
import inir.modules.common
import inir.modules.common.widgets
import inir.services
import inir.services.network

// The login of a WPA2/WPA3-Enterprise network, under its row: who you are, and the rest behind More options.
ColumnLayout {
    id: root
    required property WifiAccessPoint wifiNetwork
    required property color ink
    required property Flickable list
    readonly property WifiSignIn form: root.wifiNetwork?.signIn ?? null
    spacing: 8

    function submit(): void { Network.signIn(root.wifiNetwork) }
    // The list follows the keys, down to the last one.
    readonly property Item held: root.Window.activeFocusItem
    onHeldChanged: {
        let at = root.held
        while (at && at !== root) at = at.parent
        if (!at) return
        const y = root.held.mapToItem(root.list.contentItem, 0, 0).y
        root.list.contentY = Math.min(y - 12, Math.max(root.list.contentY, y + root.held.height + 12 - root.list.height))
    }

    component Entry: ColumnLayout {
        id: entry
        required property var modelData
        required property int index
        readonly property string kind: entry.modelData.kind
        Layout.fillWidth: true
        visible: entry.modelData.shown
        spacing: 4

        // The options appear between the fields and the keys: go on from the last field.
        Connections {
            target: root.form
            function onMoreChanged(): void { if (entry.modelData === root.form?.first) field.take() }
        }

        RowLayout {
            visible: entry.kind !== "choice"
            Layout.fillWidth: true
            spacing: 4
            MaterialTextField {
                id: field
                Layout.fillWidth: true
                enableSettingsSearch: false
                wrapMode: TextInput.NoWrap
                placeholderText: entry.modelData.placeholder
                text: entry.modelData.value
                echoMode: entry.kind === "secret" ? TextInput.Password : TextInput.Normal
                inputMethodHints: entry.kind === "secret" ? Qt.ImhSensitiveData : Qt.ImhNoAutoUppercase | Qt.ImhNoPredictiveText
                onTextEdited: entry.modelData.value = text
                onAccepted: root.submit()
                function take(): void { field.forceActiveFocus(); field.selectAll() }
                Keys.onEscapePressed: Network.cancelWifi(root.wifiNetwork)
                Component.onCompleted: if (entry.modelData === root.form?.first) Qt.callLater(field.take)
            }
            RippleButton {
                visible: entry.kind === "file"
                implicitWidth: 40
                implicitHeight: 40
                buttonRadius: Appearance.rounding.full
                Accessible.name: Translation.tr("Choose a certificate")
                onClicked: Network.chooseSignInFile(entry.modelData)
                contentItem: MaterialSymbol {
                    horizontalAlignment: Text.AlignHCenter
                    text: "folder_open"
                    iconSize: Appearance.font.pixelSize.larger
                    color: root.ink
                }
            }
        }
        StyledText {
            visible: entry.kind === "choice"
            Layout.topMargin: 4
            text: entry.modelData.label
            font.pixelSize: Appearance.font.pixelSize.smaller
            color: root.ink
        }
        ConfigSelectionArray {
            visible: entry.kind === "choice"
            enableSettingsSearch: false
            options: entry.modelData.options.map(option => ({ displayName: option.label, value: option.value }))
            currentValue: entry.modelData.value
            onSelected: value => entry.modelData.value = value
        }
    }

    StyledText {
        visible: text.length > 0
        Layout.fillWidth: true
        wrapMode: Text.Wrap
        text: root.form?.error ?? ""
        font.pixelSize: Appearance.font.pixelSize.smaller
        color: Appearance.colors.colError
    }
    Repeater {
        model: root.form?.basics ?? []
        Entry {}
    }
    Repeater {
        model: root.form?.more ? root.form.extras : []
        Entry {}
    }
    DialogButton {
        visible: root.form !== null && !root.form.more
        buttonText: Translation.tr("More options")
        onClicked: root.form.more = true
    }
    RowLayout {
        Layout.fillWidth: true
        Item { Layout.fillWidth: true }
        DialogButton {
            buttonText: Translation.tr("Cancel")
            onClicked: Network.cancelWifi(root.wifiNetwork)
        }
        DialogButton {
            buttonText: Translation.tr("Connect")
            enabled: root.form?.ready ?? false
            onClicked: root.submit()
        }
    }
}
