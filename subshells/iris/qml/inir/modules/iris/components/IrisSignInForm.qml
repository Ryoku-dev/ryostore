pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Layouts
import inir.services
import inir.services.network
import inir.modules.iris.style

// The login of a WPA2/WPA3-Enterprise network, under its row: who you are, and the rest behind More options.
ColumnLayout {
    id: root
    required property WifiAccessPoint network
    readonly property WifiSignIn form: root.network?.signIn ?? null
    readonly property real d: IrisStyle.density
    spacing: 6 * root.d

    function submit(): void { Network.signIn(root.network) }

    // Once its plate has grown, down to its keys. IrisScrollFeel follows the fields from there.
    Timer {
        running: true
        interval: IrisStyle.morphDuration + 40
        onTriggered: {
            let view = root.parent
            while (view && !(view instanceof Flickable)) view = view.parent
            if (!view) return
            const last = root.mapToItem(view.contentItem, 0, root.height).y + 26 * root.d - view.height
            glide.target = view
            glide.to = Math.min(last, view.contentHeight - view.height)
            if (glide.to > view.contentY) glide.start()
        }
    }
    NumberAnimation { id: glide; property: "contentY"; duration: IrisStyle.duration(240); easing.type: Easing.OutCubic }

    component Entry: ColumnLayout {
        id: entry
        required property var modelData
        readonly property string kind: entry.modelData.kind
        Layout.fillWidth: true
        visible: entry.modelData.shown
        spacing: 4 * root.d

        // The options appear between the fields and the keys: go on from the last field.
        Connections {
            target: root.form
            function onMoreChanged(): void { if (entry.modelData === root.form?.first) field.take() }
        }

        RowLayout {
            visible: entry.kind !== "choice"
            Layout.fillWidth: true
            spacing: 4 * root.d
            IrisField {
                id: field
                Layout.fillWidth: true
                implicitHeight: Math.round(34 * root.d)
                font.pixelSize: IrisStyle.typeBody
                placeholderText: entry.modelData.placeholder
                text: entry.modelData.value
                echoMode: entry.kind === "secret" ? TextInput.Password : TextInput.Normal
                inputMethodHints: entry.kind === "secret" ? Qt.ImhSensitiveData : Qt.ImhNoAutoUppercase | Qt.ImhNoPredictiveText
                onTextEdited: entry.modelData.value = text
                onAccepted: root.submit()
                Keys.onEscapePressed: Network.cancelWifi(root.network)
                function take(): void { field.forceActiveFocus(); field.selectAll() }
                Component.onCompleted: if (entry.modelData === root.form?.first) Qt.callLater(field.take)
            }
            IrisIconButton {
                visible: entry.kind === "file"
                materialIcon: "folder_open"
                Accessible.name: Translation.tr("Choose a certificate")
                onClicked: Network.chooseSignInFile(entry.modelData)
            }
        }
        IrisText {
            visible: entry.kind === "choice"
            Layout.topMargin: 4 * root.d
            text: entry.modelData.label
            role: IrisText.Meta
        }
        IrisSegmented {
            visible: entry.kind === "choice"
            Layout.fillWidth: true
            accessibleName: entry.modelData.label
            options: entry.modelData.options
            current: entry.modelData.value
            onPicked: value => entry.modelData.value = value
        }
    }

    IrisText {
        visible: text.length > 0
        Layout.fillWidth: true
        wrapMode: Text.Wrap
        text: root.form?.error ?? ""
        role: IrisText.Meta
        color: IrisStyle.danger
    }
    Repeater {
        model: root.form?.basics ?? []
        Entry {}
    }
    Repeater {
        model: root.form?.more ? root.form.extras : []
        Entry {}
    }
    RowLayout {
        Layout.fillWidth: true
        Layout.topMargin: 2 * root.d
        spacing: 6 * root.d
        IrisButton {
            visible: root.form !== null && !root.form.more
            quiet: true
            text: Translation.tr("More options")
            onClicked: root.form.more = true
        }
        Item { Layout.fillWidth: true }
        IrisButton {
            buttonRadius: IrisStyle.capsule(height)
            buttonRadiusPressed: IrisStyle.capsule(height)
            colBackground: IrisStyle.fill
            colBackgroundHover: IrisStyle.fillHover
            text: Translation.tr("Cancel")
            onClicked: Network.cancelWifi(root.network)
        }
        IrisButton {
            buttonRadius: IrisStyle.capsule(height)
            buttonRadiusPressed: IrisStyle.capsule(height)
            emphasized: true
            enabled: root.form?.ready ?? false
            opacity: enabled ? 1 : 0.45
            text: Translation.tr("Connect")
            onClicked: root.submit()
        }
    }
}
