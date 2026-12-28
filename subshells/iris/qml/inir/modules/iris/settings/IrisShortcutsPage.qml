pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import inir
import inir.services
import inir.services.deferred
import inir.modules.common
import inir.modules.common.widgets
import inir.modules.iris.components
import inir.modules.iris.style
import "IrisBinds.js" as IrisBinds

Flickable {
    IrisScrollFeel {}
    id: root

    readonly property real d: IrisStyle.settingsDensity
    readonly property bool isNiri: CompositorService.isNiri
    readonly property bool hasEnriched: NiriKeybinds.enrichedCategories.length > 0
    readonly property bool canEdit: false // Ryoku writes the keys
    readonly property int markInset: Math.round(52 * root.d)
    property string query: ""
    property var open: ({})
    property string statusMsg: ""
    property string statusType: "saved"
    property bool adding: false

    clip: true
    contentHeight: pageColumn.implicitHeight + 40 * root.d
    ScrollBar.vertical: IrisScrollBar {}

    function displayCategoryName(name: string): string {
        return name === "ii Shell" ? Translation.tr("Shima Shell") : Translation.tr(name)
    }
    function categoryGlyph(name: string): string { return IrisBinds.glyphOf(name) }
    // A host may print each category's mark its own way (Prism: a cover of its art); iRiS's squircle otherwise. The
    // delegate reads `glyph` and `name` from its Loader.
    property Component markDelegate: null
    // How wide the column reads; a host with its own measure (Prism) sets it, so the page runs under its head.
    property Component pageHeading: null
    property real measure: 820 * root.d
    // A host that boxes nothing (Prism) sets it: the list and the inspector stand on its page, ruled by hairlines alone.
    property bool bare: false
    function categoryTint(name: string): color { return IrisStyle.identityColor(IrisBinds.tintOf(name)) }
    function parseCombo(combo: string): var {
        if (!combo || combo.length === 0) return { mods: [], key: "" }
        const parts = combo.split("+")
        if (parts.length === 1) return { mods: [], key: parts[0] }
        return { mods: parts.slice(0, parts.length - 1), key: parts[parts.length - 1] }
    }
    readonly property var keySubstitutions: ({
        "Mod": "Super", "Slash": "/", "Comma": ",", "Period": ".", "Minus": "−", "Equal": "=",
        "Return": "Enter", "Escape": "Esc", "Left": "←", "Right": "→", "Up": "↑", "Down": "↓",
        "Page_Up": "PgUp", "Page_Down": "PgDn", "BackSpace": "⌫", "Print": "PrtSc", "Delete": "Del", "Insert": "Ins",
        "WheelScrollUp": "Scroll ↑", "WheelScrollDown": "Scroll ↓", "WheelScrollLeft": "Scroll ←", "WheelScrollRight": "Scroll →"
    })
    // Named keys read as the keyboard above names them (Shift → Mayús, Space → Espacio); letters and marks stay.
    readonly property var capWords: ["Shift", "Ctrl", "Alt", "Super", "Space", "Esc", "PrtSc", "Home", "End", "PgUp", "PgDn", "Del", "Ins"]
    function capText(key: string): string {
        const name = root.keySubstitutions[key] ?? key
        return root.capWords.includes(name) ? Translation.tr(name) : name
    }
    readonly property var allCategories: {
        const source = root.hasEnriched ? NiriKeybinds.enrichedCategories : (NiriKeybinds.keybinds?.children ?? [])
        return source.map(category => ({
            name: category.name,
            binds: root.hasEnriched
                ? (category.binds ?? []).map(i => {
                    const b = NiriKeybinds.allBinds[i] ?? {}
                    const parsed = root.parseCombo(b.key_combo ?? "")
                    return { mods: parsed.mods, key: parsed.key, action: Translation.trLabel(b.description ?? b.action ?? ""), disabled: b.commented ?? false,
                        keyCombo: b.key_combo ?? "", actionRaw: b.action_raw ?? b.action ?? "", optionsStr: b.options ?? "" }
                })
                : (category.children?.[0]?.keybinds ?? []).map(item => ({ mods: item.mods ?? [], key: item.key ?? "", action: Translation.trLabel(item.comment ?? ""),
                    disabled: false, keyCombo: "", actionRaw: "", optionsStr: "" }))
        }))
    }
    readonly property var shownCategories: {
        const terms = root.query.toLowerCase().split(/\s+/).filter(term => term.length > 0)
        if (terms.length === 0) return root.allCategories
        return root.allCategories.map(category => ({
            name: category.name,
            binds: category.binds.filter(bind => {
                const text = [bind.action, bind.keyCombo, ...bind.mods, bind.key, root.displayCategoryName(category.name)].join(" ").toLowerCase()
                return terms.every(term => text.includes(term))
            })
        })).filter(category => category.binds.length > 0)
    }
    function toggle(name: string): void {
        const next = Object.assign({}, root.open)
        next[name] = !next[name]
        root.open = next
    }

    Timer {
        id: statusTimer
        interval: 3000
        onTriggered: root.statusMsg = ""
    }
    Connections {
        target: NiriKeybinds
        function onBindSaved(keyCombo) {
            root.statusType = "saved"
            root.statusMsg = Translation.tr("Saved:") + " " + keyCombo
            statusTimer.restart()
        }
        function onBindRemoved(keyCombo) {
            root.statusType = "removed"
            root.statusMsg = Translation.tr("Removed:") + " " + keyCombo
            statusTimer.restart()
        }
        function onBindError(message) {
            root.statusType = "error"
            root.statusMsg = message
            statusTimer.stop()
        }
    }

    ColumnLayout {
        id: pageColumn
        width: Math.min(root.width - 32 * root.d, root.measure)
        x: Math.round((root.width - width) / 2)
        y: Math.round((root.pageHeading !== null ? 18 : 6) * root.d)
        spacing: 14 * root.d
        Loader {
            Layout.fillWidth: true
            active: root.pageHeading !== null
            visible: active
            sourceComponent: root.pageHeading
        }

        // The keyboard first, on what Mod does: every key's bind at a glance, changed where it sits.
        IrisKeyboardMap {
            Layout.fillWidth: true
            Layout.bottomMargin: Math.round(6 * root.d)
            visible: root.hasEnriched
            startHeld: ["Mod"]
            choosing: false
            bare: root.bare
        }

        Rectangle {
            Layout.fillWidth: true
            implicitHeight: Math.round(36 * root.d)
            radius: IrisStyle.capsule(height)
            color: IrisDesign.wears("settings") ? "transparent" : filter.activeFocus ? IrisStyle.fill : IrisStyle.readingCard
            border.width: filter.activeFocus && !IrisDesign.wears("settings") ? 1 : 0
            border.color: IrisStyle.tintBorder(IrisStyle.accent)
            Rectangle {
                visible: IrisDesign.wears("settings")
                anchors.bottom: parent.bottom
                width: parent.width
                height: 1
                color: filter.activeFocus ? IrisStyle.text : IrisTone.line
            }
            MaterialSymbol {
                id: filterGlyph
                anchors.left: parent.left
                anchors.leftMargin: IrisDesign.wears("settings") ? 0 : 14 * root.d
                anchors.verticalCenter: parent.verticalCenter
                text: "search"
                iconSize: Math.round(17 * root.d)
                color: IrisStyle.muted
            }
            TextInput {
                cursorDelegate: TextCursor { accent: IrisStyle.accent }
                id: filter
                anchors.left: filterGlyph.right
                anchors.leftMargin: 8 * root.d
                anchors.right: parent.right
                anchors.rightMargin: 14 * root.d
                anchors.verticalCenter: parent.verticalCenter
                color: IrisStyle.text
                selectionColor: IrisStyle.accentContainer
                selectedTextColor: IrisStyle.inkOnAccentContainer
                font.family: IrisStyle.fontMain
                font.pixelSize: IrisStyle.typeLabel
                clip: true
                onTextChanged: root.query = text
                Keys.onEscapePressed: event => { if (text.length > 0) { text = ""; event.accepted = true } else event.accepted = false }
                IrisText {
                    anchors.verticalCenter: parent.verticalCenter
                    visible: filter.text.length === 0 && !filter.inputMethodComposing
                    text: Translation.tr("Search an action or a key")
                    color: IrisStyle.muted
                    font.pixelSize: filter.font.pixelSize
                }
            }
        }

        IrisText {
            Layout.fillWidth: true
            Layout.leftMargin: IrisDesign.wears("settings") ? 0 : 16 * root.d
            Layout.topMargin: -6 * root.d
            text: root.statusMsg.length > 0 ? root.statusMsg
                : !root.isNiri ? Translation.tr("Shortcuts are only available on Niri.")
                : NiriKeybinds.loaded ? Translation.tr("From %1").arg(NiriKeybinds.configPath)
                : CompositorService.isUmbriel ? Translation.tr("Could not read your Umbriel config, showing the defaults")
                : Translation.tr("Could not read your Niri config, showing the defaults")
            color: root.statusMsg.length > 0 ? (root.statusType === "error" ? IrisStyle.danger : IrisStyle.success) : IrisStyle.muted
            font.pixelSize: IrisStyle.typeMeta
            elide: Text.ElideMiddle
        }

        Rectangle {
            Layout.fillWidth: true
            implicitHeight: categoryList.implicitHeight
            radius: IrisStyle.radiusTile
            color: root.bare ? "transparent" : IrisStyle.readingCard
            visible: root.shownCategories.length > 0
            Column {
                id: categoryList
                width: parent.width
                Repeater {
                    model: root.shownCategories
                    Category {}
                }
            }
        }

        IrisText {
            visible: commands.any
            Layout.leftMargin: root.bare ? 0 : 16 * root.d
            Layout.topMargin: 8 * root.d
            text: Translation.tr("Everything the shell can do, to try and to put on a key")
            color: IrisStyle.muted
            font.pixelSize: IrisStyle.typeMeta
        }
        IrisCommandList {
            id: commands
            Layout.fillWidth: true
            visible: commands.any
            query: root.query
            bare: root.bare
            markInset: root.markInset
            capText: key => root.capText(key)
        }

        IrisText {
            visible: root.query.length > 0 && root.shownCategories.length === 0 && !commands.any
            Layout.alignment: Qt.AlignHCenter
            Layout.topMargin: 18 * root.d
            text: Translation.tr("No shortcut matches “%1”").arg(root.query)
            color: IrisStyle.muted
        }

        Rectangle {
            visible: root.canEdit && root.query.length === 0
            Layout.fillWidth: true
            implicitHeight: addColumn.implicitHeight
            radius: IrisStyle.radiusTile
            color: root.bare ? "transparent" : IrisStyle.readingCard
            Column {
                id: addColumn
                width: parent.width
                MouseArea {
                    id: addHeader
                    width: parent.width
                    height: Math.round(46 * root.d)
                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor
                    onClicked: root.adding = !root.adding
                    Rectangle {
                        anchors.fill: parent
                        anchors.margins: 3 * root.d
                        radius: IrisStyle.radiusRow
                        color: addHeader.containsMouse ? IrisStyle.quietHover : "transparent"
                    }
                    MaterialSymbol {
                        anchors.left: parent.left
                        anchors.leftMargin: 17 * root.d
                        anchors.verticalCenter: parent.verticalCenter
                        text: root.adding ? "remove" : "add"
                        iconSize: Math.round(20 * root.d)
                        color: IrisStyle.accent
                    }
                    IrisText {
                        anchors.left: parent.left
                        anchors.leftMargin: root.markInset
                        anchors.verticalCenter: parent.verticalCenter
                        text: Translation.tr("Add a shortcut")
                        color: IrisStyle.accent
                        font.pixelSize: IrisStyle.typeLabel
                    }
                }
                Loader {
                    width: parent.width
                    active: root.adding
                    visible: active
                    sourceComponent: BindEditor {
                        onDone: root.adding = false
                    }
                }
            }
        }
    }

    component Category: Item {
        id: category
        required property var modelData
        required property int index
        readonly property bool expanded: root.query.length > 0 || (root.open[category.modelData.name] ?? false)
        width: parent ? parent.width : 0
        implicitHeight: categoryColumn.implicitHeight

        IrisHairline {
            visible: category.index > 0
            anchors.left: parent.left
            anchors.leftMargin: root.markInset
            anchors.right: parent.right
        }
        Column {
            id: categoryColumn
            width: parent.width
            MouseArea {
                id: header
                width: parent.width
                height: Math.round(46 * root.d)
                hoverEnabled: true
                cursorShape: Qt.PointingHandCursor
                enabled: root.query.length === 0
                onClicked: root.toggle(category.modelData.name)
                Accessible.role: Accessible.Button
                Accessible.name: root.displayCategoryName(category.modelData.name)
                Rectangle {
                    anchors.fill: parent
                    anchors.margins: 3 * root.d
                    radius: IrisStyle.radiusRow
                    color: header.containsMouse ? IrisStyle.quietHover : "transparent"
                    Behavior on color { enabled: !Recolour.moving; ColorAnimation { duration: IrisStyle.duration(110); easing.type: IrisStyle.feedbackEasing } }
                }
                IrisSquircle {
                    plain: IrisStyle.settingsPlainMarks
                    id: mark
                    visible: root.markDelegate === null
                    anchors.left: parent.left
                    anchors.leftMargin: 14 * root.d
                    anchors.verticalCenter: parent.verticalCenter
                    width: Math.round(26 * root.d)
                    height: width
                    tint: root.categoryTint(category.modelData.name)
                    glyph: root.categoryGlyph(category.modelData.name)
                }
                Loader {
                    readonly property string glyph: root.categoryGlyph(category.modelData.name)
                    readonly property string name: String(category.modelData.name)
                    anchors.centerIn: mark
                    active: root.markDelegate !== null
                    sourceComponent: root.markDelegate
                }
                IrisText {
                    anchors.left: parent.left
                    anchors.leftMargin: root.markInset
                    anchors.verticalCenter: parent.verticalCenter
                    text: root.displayCategoryName(category.modelData.name)
                    font.pixelSize: IrisStyle.typeLabel
                    font.weight: category.expanded ? IrisStyle.weight(Font.DemiBold) : IrisStyle.weight(Font.Normal)
                }
                IrisText {
                    anchors.right: chevron.left
                    anchors.rightMargin: 8 * root.d
                    anchors.verticalCenter: parent.verticalCenter
                    text: String(category.modelData.binds.length)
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
                    color: header.containsMouse ? IrisStyle.text : IrisStyle.textTertiary
                    rotation: category.expanded ? 90 : 0
                    Behavior on rotation { NumberAnimation { duration: IrisStyle.duration(160); easing.type: IrisStyle.feedbackEasing } }
                }
            }
            Repeater {
                model: category.expanded ? category.modelData.binds : []
                BindRow {}
            }
        }
    }

    component BindRow: Item {
        id: bindRow
        required property var modelData
        required property int index
        property bool editing: false
        width: parent ? parent.width : 0
        implicitHeight: Math.round(40 * root.d) + (editorLoader.active ? editorLoader.implicitHeight : 0)

        HoverHandler { id: rowHover }
        IrisHairline {
            anchors.left: parent.left
            anchors.leftMargin: root.markInset
            anchors.right: parent.right
            anchors.top: parent.top
        }
        IrisText {
            anchors.left: parent.left
            anchors.leftMargin: root.markInset
            anchors.right: tools.left
            anchors.rightMargin: 10 * root.d
            y: Math.round((Math.round(40 * root.d) - height) / 2)
            text: bindRow.modelData.action + (bindRow.modelData.disabled ? "  " + Translation.tr("(off)") : "")
            color: bindRow.modelData.disabled ? IrisStyle.muted : IrisStyle.text
            font.pixelSize: IrisStyle.typeLabel
            elide: Text.ElideRight
        }
        Row {
            id: tools
            anchors.right: keys.left
            anchors.rightMargin: 8 * root.d
            y: Math.round((Math.round(40 * root.d) - height) / 2)
            spacing: 0
            visible: root.canEdit && bindRow.modelData.keyCombo.length > 0
            opacity: rowHover.hovered || bindRow.editing ? 1 : 0
            Behavior on opacity { NumberAnimation { duration: IrisStyle.duration(110); easing.type: IrisStyle.feedbackEasing } }
            IrisIconButton {
                materialIcon: "edit"
                iconSize: Math.round(16 * root.d)
                onClicked: bindRow.editing = !bindRow.editing
                Accessible.name: Translation.tr("Edit")
            }
            IrisIconButton {
                materialIcon: "delete"
                iconSize: Math.round(16 * root.d)
                danger: true
                onClicked: NiriKeybinds.removeBind(bindRow.modelData.keyCombo)
                Accessible.name: Translation.tr("Delete")
            }
        }
        Row {
            id: keys
            anchors.right: parent.right
            anchors.rightMargin: 14 * root.d
            y: Math.round((Math.round(40 * root.d) - height) / 2)
            spacing: 3 * root.d
            Repeater {
                model: [...(bindRow.modelData.mods ?? []), bindRow.modelData.key].filter(part => String(part).length > 0)
                KeyCap { required property var modelData; keyText: modelData }
            }
        }
        Loader {
            id: editorLoader
            anchors.left: parent.left
            anchors.right: parent.right
            y: Math.round(40 * root.d)
            active: bindRow.editing
            sourceComponent: BindEditor {
                combo: bindRow.modelData.keyCombo
                action: bindRow.modelData.actionRaw
                options: bindRow.modelData.optionsStr
                onDone: bindRow.editing = false
            }
        }
    }

    component BindEditor: ColumnLayout {
        id: editor
        property string combo: ""
        property string action: ""
        property string options: ""
        // Stays open until niri accepts the bind, so a rejected one keeps what was typed.
        property bool saving: false
        property string error: ""
        signal done()
        Connections {
            target: NiriKeybinds
            enabled: editor.saving
            function onBindSaved(keyCombo) {
                editor.saving = false
                // New keys on an existing bind move it instead of leaving a copy behind.
                if (editor.combo.length > 0 && keyCombo !== editor.combo)
                    NiriKeybinds.removeBindQuietly(editor.combo)
                editor.done()
            }
            function onBindError(message) { editor.saving = false; editor.error = message }
        }
        readonly property string conflict: {
            const v = comboField.text.trim()
            if (!v || v === editor.combo) return ""
            const found = (NiriKeybinds.allBinds ?? []).find(b => b.key_combo === v && !b.commented)
            return found ? Translation.trLabel(found.description ?? found.action ?? v) : ""
        }
        spacing: 8 * root.d
        Item { implicitHeight: 2 * root.d }
        EditorField { id: comboField; label: Translation.tr("Keys"); text: editor.combo; placeholder: "Mod+Shift+E" }
        IrisText {
            visible: editor.conflict.length > 0
            Layout.leftMargin: root.markInset
            Layout.rightMargin: 14 * root.d
            Layout.fillWidth: true
            text: Translation.tr("Already used by “%1”").arg(editor.conflict)
            color: IrisStyle.danger
            font.pixelSize: IrisStyle.typeMeta
            wrapMode: Text.WordWrap
        }
        EditorField { id: actionField; label: Translation.tr("Action"); text: editor.action; placeholder: "toggle-overview · firefox" }
        EditorField { id: optionsField; label: Translation.tr("Options"); text: editor.options; placeholder: "repeat=false" }
        IrisText {
            visible: editor.error.length > 0
            Layout.leftMargin: root.markInset
            Layout.rightMargin: 14 * root.d
            Layout.fillWidth: true
            text: editor.error
            color: IrisStyle.danger
            font.pixelSize: IrisStyle.typeMeta
            wrapMode: Text.WordWrap
        }
        RowLayout {
            Layout.leftMargin: root.markInset
            Layout.rightMargin: 14 * root.d
            Layout.bottomMargin: 12 * root.d
            spacing: 8 * root.d
            Item { Layout.fillWidth: true }
            IrisButton { text: Translation.tr("Cancel"); quiet: true; onClicked: editor.done() }
            IrisButton {
                text: Translation.tr("Save")
                emphasized: true
                enabled: !editor.saving && comboField.text.trim().length > 0 && actionField.text.trim().length > 0
                onClicked: {
                    editor.error = ""
                    editor.saving = NiriKeybinds.setBind(comboField.text.trim(), actionField.text.trim(), optionsField.text.trim())
                }
            }
        }
    }

    component EditorField: RowLayout {
        id: field
        property string label: ""
        property alias text: input.text
        property string placeholder: ""
        Layout.fillWidth: true
        Layout.leftMargin: root.markInset
        Layout.rightMargin: 14 * root.d
        spacing: 12 * root.d
        IrisText {
            Layout.preferredWidth: Math.round(64 * root.d)
            text: field.label
            color: IrisStyle.muted
            font.pixelSize: IrisStyle.typeLabel
        }
        Rectangle {
            Layout.fillWidth: true
            implicitHeight: Math.round(32 * root.d)
            radius: IrisStyle.radiusRow
            color: IrisStyle.fill
            border.width: input.activeFocus ? 1 : 0
            border.color: IrisStyle.tintBorder(IrisStyle.accent)
            TextInput {
                cursorDelegate: TextCursor { accent: IrisStyle.accent }
                id: input
                anchors.left: parent.left
                anchors.right: parent.right
                anchors.leftMargin: 10 * root.d
                anchors.rightMargin: 10 * root.d
                anchors.verticalCenter: parent.verticalCenter
                color: IrisStyle.text
                selectionColor: IrisStyle.accentContainer
                selectedTextColor: IrisStyle.inkOnAccentContainer
                font.family: IrisStyle.fontMain
                font.pixelSize: IrisStyle.typeLabel
                clip: true
                IrisText {
                    anchors.verticalCenter: parent.verticalCenter
                    visible: input.text.length === 0 && !input.inputMethodComposing
                    text: field.placeholder
                    color: IrisStyle.textTertiary
                    font.pixelSize: input.font.pixelSize
                }
            }
        }
    }

    component KeyCap: Rectangle {
        property string keyText: ""
        implicitWidth: Math.max(capLabel.width + Math.round(12 * root.d), Math.round(24 * root.d))
        implicitHeight: Math.round(22 * root.d)
        radius: IrisStyle.radiusMicro
        color: IrisStyle.fill
        border.width: 1
        border.color: IrisStyle.hairlineStrong
        IrisText {
            id: capLabel
            anchors.centerIn: parent
            text: root.capText(parent.keyText)
            font.pixelSize: IrisStyle.typeMeta
            font.weight: IrisStyle.weight(Font.Medium)
        }
    }
}
