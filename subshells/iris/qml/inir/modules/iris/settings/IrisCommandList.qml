pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Layouts
import inir.services
import inir.services.deferred
import inir.modules.common
import inir.modules.common.models
import inir.modules.common.widgets
import inir.modules.iris.components
import inir.modules.iris.style
import "IrisBinds.js" as IrisBinds

// What iNiR can be told, under the shortcuts and drawn as them: a kind opens on its rows, and a row on what to do with it.
Rectangle {
    id: root

    property alias query: sheet.query
    property bool bare: false
    property real markInset: Math.round(52 * root.d)
    property var capText: key => key
    property var openKinds: ({})
    readonly property bool any: sheet.groups.length > 0
    readonly property real d: IrisStyle.settingsDensity
    readonly property int line: Math.round(40 * root.d)
    implicitHeight: kinds.implicitHeight
    radius: IrisStyle.radiusTile
    color: root.bare ? "transparent" : IrisStyle.readingCard

    CommandSheet { id: sheet }

    Column {
        id: kinds
        width: parent.width
        Repeater { model: sheet.groups; Kind {} }
    }

    component Kind: Column {
        id: kind
        required property var modelData
        required property int index
        readonly property bool expanded: sheet.query.trim().length > 0 || (root.openKinds[kind.modelData.kind] ?? false)
        width: parent ? parent.width : 0
        IrisHairline { visible: kind.index > 0; x: root.markInset; width: parent.width - x }
        IrisButton {
            id: header
            width: parent.width
            height: Math.round(46 * root.d)
            quiet: true
            enabled: sheet.query.trim().length === 0
            opacity: 1
            Accessible.name: kind.modelData.name
            onClicked: { const next = Object.assign({}, root.openKinds); next[kind.modelData.kind] = !kind.expanded; root.openKinds = next }
            IrisSquircle {
                plain: IrisStyle.settingsPlainMarks
                anchors.left: parent.left
                anchors.leftMargin: 14 * root.d
                anchors.verticalCenter: parent.verticalCenter
                width: Math.round(26 * root.d)
                height: width
                tint: IrisStyle.accent
                glyph: kind.modelData.icon
            }
            IrisText {
                anchors.left: parent.left
                anchors.leftMargin: root.markInset
                anchors.verticalCenter: parent.verticalCenter
                text: kind.modelData.name
                font.pixelSize: IrisStyle.typeLabel
                font.weight: kind.expanded ? IrisStyle.weight(Font.DemiBold) : IrisStyle.weight(Font.Normal)
            }
            IrisText {
                anchors.right: chevron.left
                anchors.rightMargin: 8 * root.d
                anchors.verticalCenter: parent.verticalCenter
                text: String(kind.modelData.rows.length)
                color: IrisStyle.muted
                font.pixelSize: IrisStyle.typeLabel
            }
            MaterialSymbol {
                id: chevron
                anchors.right: parent.right
                anchors.rightMargin: 12 * root.d
                anchors.verticalCenter: parent.verticalCenter
                text: "chevron_right"
                iconSize: Math.round(18 * root.d)
                color: IrisStyle.textTertiary
                rotation: kind.expanded ? 90 : 0
                Behavior on rotation { NumberAnimation { duration: IrisStyle.duration(160); easing.type: IrisStyle.feedbackEasing } }
            }
        }
        Repeater { model: kind.expanded ? kind.modelData.rows : []; Command {} }
    }

    component Command: Column {
        id: command
        required property var modelData
        readonly property bool opened: sheet.open?.id === command.modelData.id
        readonly property string keys: ShellCommands.keysOf(command.modelData)
        width: parent ? parent.width : 0
        IrisHairline { x: root.markInset; width: parent.width - x }
        IrisButton {
            width: parent.width
            height: root.line
            quiet: true
            Accessible.name: command.modelData.name + (command.keys.length > 0 ? ", " + command.keys : "")
            onClicked: sheet.toggle(command.modelData)
            MaterialSymbol {
                x: Math.round(18 * root.d)
                anchors.verticalCenter: parent.verticalCenter
                text: command.modelData.icon
                iconSize: Math.round(17 * root.d)
                color: command.opened ? IrisStyle.accent : IrisStyle.muted
            }
            IrisText {
                anchors.left: parent.left
                anchors.leftMargin: root.markInset
                anchors.right: caps.left
                anchors.rightMargin: 10 * root.d
                anchors.verticalCenter: parent.verticalCenter
                text: command.modelData.name
                font.pixelSize: IrisStyle.typeLabel
                font.weight: command.opened ? IrisStyle.weight(Font.DemiBold) : IrisStyle.weight(Font.Normal)
                elide: Text.ElideRight
            }
            Row {
                id: caps
                anchors.right: parent.right
                anchors.rightMargin: 14 * root.d
                anchors.verticalCenter: parent.verticalCenter
                spacing: 3 * root.d
                Repeater { model: command.keys.length > 0 ? command.keys.split("+") : []; Cap {} }
            }
        }
        Loader { width: parent.width; active: command.opened; visible: active; sourceComponent: detail }
    }

    component Cap: Rectangle {
        id: cap
        required property var modelData
        implicitWidth: Math.max(word.width + Math.round(12 * root.d), Math.round(24 * root.d))
        implicitHeight: Math.round(22 * root.d)
        radius: IrisStyle.radiusMicro
        color: IrisStyle.fill
        border.width: 1
        border.color: IrisStyle.hairlineStrong
        IrisText { id: word; anchors.centerIn: parent; text: root.capText(cap.modelData); font.pixelSize: IrisStyle.typeMeta; font.weight: IrisStyle.weight(Font.Medium) }
    }

    Component {
        id: detail
        ColumnLayout {
            spacing: 8 * root.d
            RowLayout {
                Layout.leftMargin: root.markInset
                Layout.rightMargin: 14 * root.d
                spacing: 8 * root.d
                IrisText { Layout.fillWidth: true; text: sheet.line; color: IrisStyle.subtext; font.pixelSize: IrisStyle.typeLabel; elide: Text.ElideRight }
                IrisButton { text: Translation.tr("Copy the command"); quiet: true; onClicked: sheet.copy() }
                IrisButton { text: Translation.tr("Try it now"); enabled: sheet.ready; onClicked: sheet.run() }
            }
            IrisField {
                Layout.fillWidth: true
                Layout.leftMargin: root.markInset
                Layout.rightMargin: 14 * root.d
                Layout.preferredHeight: Math.round(36 * root.d)
                visible: (sheet.open?.args.length ?? 0) > 0
                font.pixelSize: IrisStyle.typeLabel
                placeholderText: sheet.hint
                Accessible.name: Translation.tr("What goes after it")
                onTextChanged: sheet.extra = text
            }
            RowLayout {
                Layout.leftMargin: root.markInset
                Layout.rightMargin: 14 * root.d
                spacing: 8 * root.d
                visible: ShellCommands.keysWritable
                IrisField {
                    id: keysField
                    Layout.fillWidth: true
                    Layout.preferredHeight: Math.round(36 * root.d)
                    font.pixelSize: IrisStyle.typeLabel
                    placeholderText: Translation.tr("Press the keys, or write them: %1").arg("Mod+Shift+E")
                    Accessible.name: Translation.tr("Keys")
                    onTextChanged: sheet.combo = text
                    Keys.onPressed: event => { const keys = ShellCommands.pressed(event); if (keys.length > 0) { keysField.text = keys; event.accepted = true } }
                    onAccepted: sheet.save()
                    Connections { target: sheet; function onComboChanged() { if (keysField.text !== sheet.combo) keysField.text = sheet.combo } }
                }
                IrisButton { text: Translation.tr("Put it on a key"); emphasized: true; enabled: sheet.ready && !sheet.saving && sheet.combo.trim().length > 0; onClicked: sheet.save() }
            }
            IrisText {
                Layout.fillWidth: true
                Layout.leftMargin: root.markInset
                Layout.rightMargin: 14 * root.d
                visible: text.length > 0
                text: sheet.said.length > 0 ? sheet.said : sheet.taken.length > 0 ? Translation.tr("Already used by “%1”").arg(sheet.taken) : ""
                color: sheet.said.length > 0 && !sheet.failed ? IrisStyle.success : IrisStyle.danger
                font.pixelSize: IrisStyle.typeMeta
                wrapMode: Text.WordWrap
            }
            Item { implicitHeight: 4 * root.d }
        }
    }
}
