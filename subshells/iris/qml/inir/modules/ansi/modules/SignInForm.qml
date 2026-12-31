pragma ComponentBehavior: Bound

import QtQuick
import inir.services
import inir.services.network
import inir.modules.ansi.style

// The login of a WPA2/WPA3-Enterprise network: a line for each thing it asks, their names in one column.
Flickable {
    id: root
    required property WifiAccessPoint network
    readonly property WifiSignIn form: root.network?.signIn ?? null
    readonly property int cols: Tui.cols(root.width)
    // The names' column: as wide as the longest on show, and never half the pane.
    readonly property int lead: Math.min(Math.floor(root.cols * 0.45),
        2 + (root.form?.fields ?? []).reduce((most, field) => field.shown && (!field.extra || root.form.more) ? Math.max(most, field.label.length) : most, 0)) * Tui.cw
    readonly property int lines: Math.ceil(sheet.height / Tui.ch)
    signal over()

    contentHeight: sheet.height
    clip: true
    boundsBehavior: Flickable.StopAtBounds
    pixelAligned: true

    function submit(): void { Network.signIn(root.network) }
    function cancel(): void { Network.cancelWifi(root.network); root.over() }
    function take(): void { basics.itemAt(root.form?.basics.indexOf(root.form.first) ?? 0)?.take() }
    function step(by: int): void {
        const next = root.Window.activeFocusItem?.nextItemInFocusChain(by > 0)
        if (!next) return
        next.forceActiveFocus()
        const at = next.mapToItem(sheet, 0, 0).y
        root.contentY = Math.max(0, Math.min(at, Math.max(root.contentY, at + Tui.ch - root.height)))
    }
    Keys.onPressed: event => {
        switch (event.key) {
        case Qt.Key_Escape: root.cancel(); break
        case Qt.Key_Down: case Qt.Key_Tab: root.step(1); break
        case Qt.Key_Up: case Qt.Key_Backtab: root.step(-1); break
        default: return
        }
        event.accepted = true
    }

    component Entry: Item {
        id: entry
        required property var modelData
        readonly property string kind: entry.modelData.kind
        function take(): void { field.take() }
        width: sheet.width
        height: entry.kind === "choice" ? Math.max(Tui.ch, choice.implicitHeight) : Tui.ch
        visible: entry.modelData.shown

        TText { width: root.lead - Tui.cw; label: true; say: entry.modelData.label; color: Tui.dim }
        TField {
            id: field
            visible: entry.kind !== "choice"
            x: root.lead
            width: parent.width - x - (browse.visible ? browse.width + Tui.cw : 0)
            name: entry.modelData.label
            // The label is beside it.
            placeholder: entry.modelData.extra && entry.kind === "text" ? Translation.tr("Optional")
                : entry.modelData.placeholder === entry.modelData.label ? "" : entry.modelData.placeholder
            secret: entry.kind === "secret"
            onEdited: text => entry.modelData.value = text
            onEntered: root.submit()
            onStepped: by => root.step(by)
            Component.onCompleted: { text = entry.modelData.value; field.input.activeFocusOnTab = true }
            Connections {
                target: entry.modelData
                function onValueChanged(): void { if (field.text !== entry.modelData.value) field.text = entry.modelData.value }
            }
        }
        TButton {
            id: browse
            visible: entry.kind === "file"
            anchors.right: parent.right
            label: Translation.tr("Browse")
            onClicked: Network.chooseSignInFile(entry.modelData)
        }
        TSegmented {
            id: choice
            visible: entry.kind === "choice"
            x: root.lead
            width: parent.width - x
            wraps: true
            raw: entry.modelData !== root.form?.certificate
            accessibleName: entry.modelData.label
            options: entry.modelData.options
            current: entry.modelData.value
            onPicked: value => entry.modelData.value = value
        }
    }

    Column {
        id: sheet
        x: Tui.cw
        width: root.width - Tui.cw * 2
        TText {
            width: parent.width
            height: Math.ceil(say.length / Math.max(1, root.cols - 2)) * Tui.ch
            visible: say.length > 0
            wrapMode: Text.Wrap
            say: root.form?.error ?? ""
            color: Tui.red
        }
        Repeater {
            id: basics
            model: root.form?.basics ?? []
            Entry {}
        }
        Repeater {
            model: root.form?.more ? root.form.extras : []
            Entry {}
        }
        Item { width: 1; height: Tui.ch }
        Row {
            spacing: Tui.cw
            TButton { label: Translation.tr("Connect"); enabled: root.form?.ready ?? false; onClicked: root.submit() }
            TButton { label: Translation.tr("Cancel"); onClicked: root.cancel() }
            TButton { visible: root.form !== null && !root.form.more; label: Translation.tr("More options"); onClicked: { root.form.more = true; root.take() } }
        }
    }
}
