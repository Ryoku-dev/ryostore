pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Layouts
import inir.services
import inir.services.deferred
import inir.modules.common
import inir.modules.common.widgets

// One thing iNiR can be told: what it is and its keys, and under it, once pressed, what to do with it.
ColumnLayout {
    id: root

    required property var command
    required property var sheet
    property var keySubstitutions: ({})
    readonly property bool opened: root.sheet.open?.id === root.command.id
    readonly property string keys: ShellCommands.keysOf(root.command)
    spacing: 0

    RippleButton {
        Layout.fillWidth: true
        implicitHeight: 36
        buttonRadius: Appearance.rounding.small
        toggled: root.opened
        colBackgroundToggled: Appearance.colors.colSecondaryContainer
        colBackgroundToggledHover: Appearance.colors.colSecondaryContainerHover
        Accessible.name: root.command.name + (root.keys.length > 0 ? ", " + root.keys : "")
        releaseAction: () => root.sheet.toggle(root.command)
        contentItem: RowLayout {
            spacing: 10
            MaterialSymbol {
                Layout.leftMargin: 8
                text: root.command.icon
                iconSize: Appearance.font.pixelSize.larger
                fill: root.opened ? 1 : 0
                color: root.opened ? Appearance.colors.colOnSecondaryContainer : Appearance.colors.colSubtext
            }
            StyledText {
                Layout.fillWidth: true
                text: root.command.name
                font.pixelSize: Appearance.font.pixelSize.small
                color: root.opened ? Appearance.colors.colOnSecondaryContainer : Appearance.colors.colOnLayer1
                elide: Text.ElideRight
            }
            Row {
                Layout.rightMargin: 8
                spacing: 4
                Repeater {
                    model: root.keys.length > 0 ? root.keys.split("+") : []
                    delegate: Rectangle {
                        id: cap
                        required property var modelData
                        implicitWidth: Math.max(word.implicitWidth + 10, 26)
                        implicitHeight: 22
                        radius: Appearance.rounding.small
                        color: Appearance.colors.colSurfaceContainerHigh
                        StyledText {
                            id: word
                            anchors.centerIn: parent
                            text: root.keySubstitutions[cap.modelData] ?? cap.modelData
                            font.pixelSize: Appearance.font.pixelSize.smaller
                            font.family: Appearance.font.family.monospace
                            color: Appearance.colors.colOnLayer1
                        }
                    }
                }
            }
        }
    }

    Loader {
        Layout.fillWidth: true
        active: root.opened
        visible: active
        sourceComponent: ColumnLayout {
            spacing: 8
            RowLayout {
                Layout.topMargin: 8
                Layout.leftMargin: 8
                Layout.rightMargin: 8
                spacing: 8
                StyledText {
                    Layout.fillWidth: true
                    text: root.sheet.line
                    font.family: Appearance.font.family.monospace
                    font.pixelSize: Appearance.font.pixelSize.smaller
                    color: Appearance.colors.colSubtext
                    elide: Text.ElideRight
                }
                DialogButton { buttonText: Translation.tr("Copy the command"); releaseAction: () => root.sheet.copy() }
                DialogButton { buttonText: Translation.tr("Try it now"); enabled: root.sheet.ready; releaseAction: () => root.sheet.run() }
            }
            MaterialTextField {
                Layout.fillWidth: true
                Layout.leftMargin: 8
                Layout.rightMargin: 8
                visible: root.command.args.length > 0
                enableSettingsSearch: false
                placeholderText: root.sheet.hint
                Accessible.name: Translation.tr("What goes after it")
                onTextChanged: root.sheet.extra = text
            }
            RowLayout {
                Layout.leftMargin: 8
                Layout.rightMargin: 8
                visible: ShellCommands.keysWritable
                spacing: 8
                MaterialTextField {
                    id: keysField
                    Layout.fillWidth: true
                    enableSettingsSearch: false
                    placeholderText: Translation.tr("Press the keys, or write them: %1").arg("Mod+Shift+E")
                    Accessible.name: Translation.tr("Key combination")
                    onTextChanged: root.sheet.combo = text
                    Keys.onPressed: event => {
                        const keys = ShellCommands.pressed(event)
                        if (keys.length > 0) { keysField.text = keys; event.accepted = true }
                        else if (event.key === Qt.Key_Return || event.key === Qt.Key_Enter) { root.sheet.save(); event.accepted = true }
                    }
                    Connections { target: root.sheet; function onComboChanged() { if (keysField.text !== root.sheet.combo) keysField.text = root.sheet.combo } }
                }
                DialogButton { buttonText: Translation.tr("Put it on a key"); enabled: root.sheet.ready && !root.sheet.saving && root.sheet.combo.trim().length > 0; releaseAction: () => root.sheet.save() }
            }
            StyledText {
                Layout.fillWidth: true
                Layout.leftMargin: 8
                Layout.rightMargin: 8
                visible: text.length > 0
                text: root.sheet.said.length > 0 ? root.sheet.said : root.sheet.taken.length > 0 ? Translation.tr("Already bound to: %1").arg(root.sheet.taken) : ""
                font.pixelSize: Appearance.font.pixelSize.smaller
                color: root.sheet.said.length > 0 && !root.sheet.failed ? Appearance.colors.colPrimary : Appearance.colors.colError
                wrapMode: Text.WordWrap
            }
            Item { implicitHeight: 2 }
        }
    }
}
