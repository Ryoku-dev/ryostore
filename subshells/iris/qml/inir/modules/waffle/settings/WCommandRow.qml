pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Layouts
import inir.services
import inir.services.deferred
import inir.modules.waffle.looks

// One thing iNiR can be told, as a row of WSettingsCard: its name and keys, and once pressed what to do with it.
ColumnLayout {
    id: root

    required property var command
    required property var sheet
    property var keySubstitutions: ({})
    readonly property bool opened: root.sheet.open?.id === root.command.id
    readonly property string keys: ShellCommands.keysOf(root.command)

    readonly property string settingsCardRole: "row"
    property string cardStyle: "item"
    property real itemIndent: Looks.settings.cardPadding
    property real endInset: Looks.settings.cardPadding
    property bool hairline: false

    Layout.fillWidth: true
    spacing: 0

    LDivider { visible: root.hairline; Layout.fillWidth: true; Layout.leftMargin: root.itemIndent }
    LButton {
        Layout.fillWidth: true
        Layout.margins: Lattice.s(4)
        implicitHeight: Lattice.rowHeight
        kind: "subtle"
        square: false
        showTip: false
        Accessible.name: root.command.name + (root.keys.length > 0 ? ", " + root.keys : "")
        onClicked: root.sheet.toggle(root.command)
        LText {
            anchors.left: parent.left
            anchors.leftMargin: root.itemIndent - Lattice.s(4)
            anchors.right: caps.left
            anchors.rightMargin: Lattice.s(12)
            anchors.verticalCenter: parent.verticalCenter
            text: root.command.name
            font.weight: root.opened ? Font.DemiBold : Font.Normal
            elide: Text.ElideRight
        }
        Row {
            id: caps
            anchors.right: parent.right
            anchors.rightMargin: root.endInset - Lattice.s(4)
            anchors.verticalCenter: parent.verticalCenter
            spacing: Lattice.s(4)
            Repeater {
                model: root.keys.length > 0 ? root.keys.split("+") : []
                delegate: Rectangle {
                    id: cap
                    required property var modelData
                    implicitWidth: Math.max(word.implicitWidth + Lattice.s(10), Lattice.s(26))
                    implicitHeight: Lattice.s(24)
                    radius: Lattice.radiusControl
                    color: Looks.settings.tile
                    border.width: 1
                    border.color: Looks.settings.cardStroke
                    LText { id: word; anchors.centerIn: parent; text: root.keySubstitutions[cap.modelData] ?? cap.modelData }
                }
            }
        }
    }
    Loader {
        Layout.fillWidth: true
        Layout.leftMargin: root.itemIndent
        Layout.rightMargin: root.endInset
        Layout.bottomMargin: active ? Lattice.space3 : 0
        active: root.opened
        visible: active
        sourceComponent: ColumnLayout {
            spacing: Lattice.space2
            RowLayout {
                spacing: Lattice.space2
                LText { Layout.fillWidth: true; text: root.sheet.line; color: Lattice.textSecondary; elide: Text.ElideRight }
                LButton { text: Translation.tr("Copy the command"); onClicked: root.sheet.copy() }
                LButton { text: Translation.tr("Try it now"); enabled: root.sheet.ready; onClicked: root.sheet.run() }
            }
            LField {
                Layout.fillWidth: true
                visible: root.command.args.length > 0
                placeholder: root.sheet.hint
                Accessible.name: Translation.tr("What goes after it")
                onEdited: value => root.sheet.extra = value
            }
            RowLayout {
                visible: ShellCommands.keysWritable
                spacing: Lattice.space2
                LField {
                    id: keysField
                    Layout.fillWidth: true
                    placeholder: Translation.tr("Press the keys, or write them: %1").arg("Mod+Shift+E")
                    Accessible.name: Translation.tr("Keys")
                    onEdited: value => root.sheet.combo = value
                    onEntered: root.sheet.save()
                    input.Keys.forwardTo: [ears]
                    Item { id: ears; Keys.onPressed: event => { const keys = ShellCommands.pressed(event); if (keys.length > 0) { root.sheet.combo = keys; event.accepted = true } } }
                    Connections { target: root.sheet; function onComboChanged() { if (keysField.input.text !== root.sheet.combo) keysField.input.text = root.sheet.combo } }
                }
                LButton { kind: "accent"; text: Translation.tr("Put it on a key"); enabled: root.sheet.ready && !root.sheet.saving && root.sheet.combo.trim().length > 0; onClicked: root.sheet.save() }
            }
            LText {
                Layout.fillWidth: true
                visible: text.length > 0
                text: root.sheet.said.length > 0 ? root.sheet.said : root.sheet.taken.length > 0 ? Translation.tr("Already used by “%1”").arg(root.sheet.taken) : ""
                color: root.sheet.said.length > 0 && !root.sheet.failed ? Lattice.accent : Looks.colors.danger
                wrapMode: Text.WordWrap
            }
        }
    }
}
