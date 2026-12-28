pragma ComponentBehavior: Bound

import QtQuick
import inir.services
import inir.services.deferred
import inir.modules.common.models
import inir.modules.nihil.style

// Everything iNiR can be told, found in plain words: a kind opens on its rows, and a row on what to do with it.
NScroller {
    id: root

    property var openKinds: ({ tools: true })
    function focusSearch(): bool { find.take(); return true }
    spacing: NihilStyle.s(18)
    bottomPad: NihilStyle.s(32)

    CommandSheet { id: sheet; query: find.text }

    NField {
        id: find
        width: root.innerWidth
        glyph: "search"
        clearable: true
        placeholder: Translation.tr("What do you want to do?")
    }
    NEmpty {
        width: root.innerWidth
        visible: sheet.groups.length === 0
        icon: "search_off"
        title: Translation.tr("Nothing like that")
        note: Translation.tr("Try another word")
    }

    Repeater {
        model: sheet.groups
        delegate: Column {
            id: kind
            required property var modelData
            readonly property bool expanded: sheet.query.trim().length > 0 || (root.openKinds[kind.modelData.kind] ?? false)
            width: root.innerWidth
            spacing: NihilStyle.s(4)
            NHead {
                width: parent.width
                title: kind.modelData.name
                note: String(kind.modelData.rows.length)
                NButton {
                    visible: sheet.query.trim().length === 0
                    width: NihilStyle.s(32)
                    height: NihilStyle.s(32)
                    tone: "transparent"
                    icon: kind.expanded ? "expand_less" : "expand_more"
                    Accessible.name: kind.modelData.name
                    onClicked: { const next = Object.assign({}, root.openKinds); next[kind.modelData.kind] = !kind.expanded; root.openKinds = next }
                }
            }
            Repeater { model: kind.expanded ? kind.modelData.rows : []; Command {} }
        }
    }

    component Command: Column {
        id: command
        required property var modelData
        readonly property bool opened: sheet.open?.id === command.modelData.id
        readonly property string keys: ShellCommands.keysOf(command.modelData)
        width: parent ? parent.width : 0
        NButton {
            width: parent.width
            height: NihilStyle.s(44)
            radius: NihilStyle.r(12)
            tone: command.opened ? NihilStyle.fill : "transparent"
            Accessible.name: command.modelData.name + (command.keys.length > 0 ? ", " + command.keys : "")
            onClicked: sheet.toggle(command.modelData)
            NText {
                x: NihilStyle.s(12)
                anchors.verticalCenter: parent.verticalCenter
                width: caps.x - x - NihilStyle.s(12)
                text: command.modelData.name
                font.pixelSize: NihilStyle.s(15)
                font.weight: Font.Medium
                elide: Text.ElideRight
            }
            Row {
                id: caps
                anchors.right: parent.right
                anchors.rightMargin: NihilStyle.s(12)
                anchors.verticalCenter: parent.verticalCenter
                spacing: NihilStyle.s(4)
                Repeater {
                    model: command.keys.length > 0 ? command.keys.split("+") : []
                    delegate: Rectangle {
                        id: cap
                        required property var modelData
                        width: Math.max(Math.ceil(word.implicitWidth) + NihilStyle.s(14), height)
                        height: NihilStyle.s(24)
                        radius: NihilStyle.s(8)
                        color: NihilStyle.fillHover
                        NText { id: word; anchors.centerIn: parent; text: cap.modelData; font.pixelSize: NihilStyle.textSmall }
                    }
                }
            }
        }
        Loader { width: parent.width; active: command.opened; visible: active; sourceComponent: detail }
    }

    Component {
        id: detail
        Column {
            id: body
            readonly property real inner: width - NihilStyle.s(24)
            topPadding: NihilStyle.s(8)
            bottomPadding: NihilStyle.s(12)
            leftPadding: NihilStyle.s(12)
            spacing: NihilStyle.s(8)
            Item {
                width: body.inner
                height: NihilStyle.s(36)
                NText { anchors.verticalCenter: parent.verticalCenter; width: acts.x - NihilStyle.s(10); text: sheet.line; color: NihilStyle.textSecondary; elide: Text.ElideRight }
                Row {
                    id: acts
                    anchors.right: parent.right
                    spacing: NihilStyle.s(6)
                    NButton { label: Translation.tr("Copy the command"); onClicked: sheet.copy() }
                    NButton { label: Translation.tr("Try it now"); enabled: sheet.ready; onClicked: sheet.run() }
                }
            }
            NField {
                width: body.inner
                visible: (sheet.open?.args.length ?? 0) > 0
                placeholder: sheet.hint
                onEdited: text => sheet.extra = text
            }
            Item {
                visible: ShellCommands.keysWritable
                width: body.inner
                height: NihilStyle.s(40)
                NField {
                    id: keysField
                    width: placer.x - NihilStyle.s(8)
                    height: parent.height
                    placeholder: Translation.tr("Press the keys, or write them: %1").arg("Mod+Shift+E")
                    onEdited: text => sheet.combo = text
                    onEntered: sheet.save()
                    input.Keys.forwardTo: [ears]
                    Item { id: ears; Keys.onPressed: event => { const keys = ShellCommands.pressed(event); if (keys.length > 0) { sheet.combo = keys; event.accepted = true } } }
                    Connections { target: sheet; function onComboChanged() { if (keysField.input.text !== sheet.combo) keysField.input.text = sheet.combo } }
                }
                NButton { id: placer; anchors.right: parent.right; height: parent.height; highlighted: enabled; label: Translation.tr("Put it on a key"); enabled: sheet.ready && !sheet.saving && sheet.combo.trim().length > 0; onClicked: sheet.save() }
            }
            NText {
                width: body.inner
                visible: text.length > 0
                text: sheet.said.length > 0 ? sheet.said : sheet.taken.length > 0 ? Translation.tr("Already used by “%1”").arg(sheet.taken) : ""
                color: sheet.said.length > 0 && !sheet.failed ? NihilStyle.accent : NihilStyle.danger
                font.pixelSize: NihilStyle.textSmall
                wrapMode: Text.Wrap
            }
        }
    }
}
