pragma ComponentBehavior: Bound

import QtQuick
import shell.barkit as PlatformShape
import QtQuick.Controls
import QtQuick.Layouts
import Quickshell.Io
import Ryoku.Ui.Singletons
import inir
import inir.services
import inir.modules.common
import inir.modules.common.widgets
import inir.modules.iris.components
import inir.modules.iris.style
import "IrisBinds.js" as IrisBinds

// Ryoku: the shortcuts are Ryoku's keybind catalogue (`ryoku-hub keybinds`), one legend for every compositor Ryoku
// drives, instead of a parse of the niri config. A rebind goes through Ryoku's single writer
// (`ryoku-hub desktop set-rebind <default> <chosen>`), which applies it on Hyprland and niri alike; new custom
// shortcuts are made in Ryoku Settings › Keybinds, where their action picker lives.
Flickable {
    IrisScrollFeel {}
    id: root

    readonly property real d: IrisStyle.settingsDensity
    readonly property int markInset: Math.round(52 * root.d)
    property string query: ""
    property var open: ({})
    property string statusMsg: ""
    property string statusType: "saved"

    clip: true
    contentHeight: pageColumn.implicitHeight + 40 * root.d
    ScrollBar.vertical: IrisScrollBar {}

    function displayCategoryName(name: string): string {
        return I18n.tr(name)
    }
    function categoryGlyph(name: string): string {
        const glyphs = {
            "Windows": "web_asset", "Focus": "center_focus_strong", "Move": "open_with", "Resize": "photo_size_select_large",
            "Workspaces": "grid_view", "Displays": "monitor", "Apps": "apps", "Shell": "auto_awesome", "Media": "volume_up",
            "Hardware": "settings_power", "Mouse": "mouse", "Custom": "add_circle", "Screenshots": "screenshot_region"
        }
        return glyphs[name] ?? "keyboard"
    }
    function categoryTint(name: string): color {
        const tints = {
            "Windows": "sky", "Focus": "teal", "Move": "green", "Resize": "red", "Workspaces": "indigo", "Displays": "blue",
            "Apps": "blue", "Shell": "purple", "Media": "pink", "Hardware": "gray", "Mouse": "lavender", "Custom": "orange",
            "Screenshots": "orange"
        }
        return IrisStyle.identityColor(tints[name] ?? "gray")
    }
    readonly property var allCategories: KeybindCatalogue.categories.map(category => ({
        name: category.name,
        binds: (category.binds ?? []).map(bind => {
            const keys = KeybindCatalogue.keysOf(bind)
            return { mods: keys.slice(0, -1), key: keys[keys.length - 1] ?? "", action: String(bind.label ?? bind.desc ?? ""),
                hint: String(bind.hint ?? ""), unhonored: String(bind.unhonored ?? ""), disabled: String(bind.unhonored ?? "").length > 0,
                keyCombo: String(bind.chord ?? bind.combo ?? ""), defaultCombo: String(bind.default ?? bind.combo ?? ""),
                rebindable: bind.rebindable === true && bind.locked !== true }
        })
    }))
    readonly property var shownCategories: {
        const terms = root.query.toLowerCase().split(/\s+/).filter(term => term.length > 0)
        if (terms.length === 0) return root.allCategories
        return root.allCategories.map(category => ({
            name: category.name,
            binds: category.binds.filter(bind => {
                const text = [bind.action, bind.hint, bind.keyCombo, ...bind.mods, bind.key, root.displayCategoryName(category.name)].join(" ").toLowerCase()
                return terms.every(term => text.includes(term))
            })
        })).filter(category => category.binds.length > 0)
    }
    function toggle(name: string): void {
        const next = Object.assign({}, root.open)
        next[name] = !next[name]
        root.open = next
    }
    // Ryoku chords read "SUPER + SHIFT + E"; typed as "Super+Shift+E" they mean the same.
    function normChord(chord: string): string {
        return String(chord).split("+").map(part => part.trim()).filter(part => part.length > 0)
            .map(part => /^(super|mod|ctrl|control|alt|shift)$/i.test(part) ? part.toUpperCase().replace(/^MOD$/, "SUPER").replace(/^CONTROL$/, "CTRL") : part)
            .join(" + ")
    }
    function bindUsing(chord: string): var {
        const wanted = root.normChord(chord).toLowerCase()
        for (const category of root.allCategories)
            for (const bind of category.binds)
                if (root.normChord(bind.keyCombo).toLowerCase() === wanted) return bind
        return null
    }

    // One rebind at a time through Ryoku's writer; the catalogue reloads once it lands.
    property var pendingEditor: null
    function rebind(defaultCombo: string, chosen: string, editor: var): bool {
        if (rebindProc.running) return false
        root.pendingEditor = editor
        rebindProc.chosen = chosen
        rebindProc.command = ["ryoku-hub", "desktop", "set-rebind", defaultCombo, chosen]
        rebindProc.running = true
        return true
    }
    Process {
        id: rebindProc
        property string chosen: ""
        stderr: StdioCollector { id: rebindErr }
        onExited: code => {
            const editor = root.pendingEditor
            root.pendingEditor = null
            if (code === 0) {
                root.statusType = rebindProc.chosen.length > 0 ? "saved" : "removed"
                root.statusMsg = rebindProc.chosen.length > 0 ? Translation.tr("Saved:") + " " + rebindProc.chosen : Translation.tr("Back to its default")
                statusTimer.restart()
                KeybindCatalogue.reload()
                if (editor) editor.done()
            } else {
                const message = rebindErr.text.trim() || Translation.tr("Ryoku could not save that shortcut")
                root.statusType = "error"
                root.statusMsg = message
                statusTimer.stop()
                if (editor) { editor.saving = false; editor.error = message }
            }
        }
    }

    Timer {
        id: statusTimer
        interval: 3000
        onTriggered: root.statusMsg = ""
    }

    ColumnLayout {
        id: pageColumn
        width: Math.min(root.width - 32 * root.d, root.measure)
        x: Math.round((root.width - width) / 2)
        y: Math.round(6 * root.d)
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
            color: filter.activeFocus ? IrisStyle.fill : IrisStyle.readingCard
            border.width: filter.activeFocus ? 1 : 0
            border.color: IrisStyle.tintBorder(IrisStyle.accent)
            MaterialSymbol {
                id: filterGlyph
                anchors.left: parent.left
                anchors.leftMargin: 14 * root.d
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
                    visible: filter.text.length === 0
                    text: Translation.tr("Search an action or a key")
                    color: IrisStyle.muted
                    font.pixelSize: filter.font.pixelSize
                }
            }
        }

        IrisText {
            Layout.fillWidth: true
            Layout.leftMargin: 16 * root.d
            Layout.topMargin: -6 * root.d
            text: root.statusMsg.length > 0 ? root.statusMsg
                : !KeybindCatalogue.loaded ? Translation.tr("Loading shortcuts…")
                : KeybindCatalogue.error.length > 0 ? Translation.tr("Could not read Ryoku's keybinds: %1").arg(KeybindCatalogue.error)
                : Translation.tr("Ryoku's keybinds, the same on every compositor it drives")
            color: root.statusMsg.length > 0 ? (root.statusType === "error" ? IrisStyle.danger : IrisStyle.success) : IrisStyle.muted
            font.pixelSize: IrisStyle.typeMeta
            elide: Text.ElideMiddle
        }

        PlatformShape.StyleRect {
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
            visible: root.query.length > 0 && root.shownCategories.length === 0
            Layout.alignment: Qt.AlignHCenter
            Layout.topMargin: 18 * root.d
            text: Translation.tr("No shortcut matches “%1”").arg(root.query)
            color: IrisStyle.muted
        }

        // A custom shortcut needs Ryoku's action picker: it is made in Ryoku Settings › Keybinds.
        PlatformShape.StyleRect {
            visible: KeybindCatalogue.loaded && root.query.length === 0
            Layout.fillWidth: true
            implicitHeight: addHeader.height
            radius: IrisStyle.radiusTile
            color: root.bare ? "transparent" : IrisStyle.readingCard
            MouseArea {
                id: addHeader
                width: parent.width
                height: Math.round(46 * root.d)
                hoverEnabled: true
                cursorShape: Qt.PointingHandCursor
                Accessible.role: Accessible.Button
                Accessible.name: Translation.tr("Add a shortcut")
                onClicked: Spawn.run(["ryoku-shell", "hub", "open", "keybinds"])
                Rectangle {
                    anchors.fill: parent
                    anchors.margins: 3 * root.d
                    radius: IrisStyle.radiusRow
                    color: addHeader.containsMouse ? IrisStyle.fillQuiet : "transparent"
                }
                MaterialSymbol {
                    anchors.left: parent.left
                    anchors.leftMargin: 17 * root.d
                    anchors.verticalCenter: parent.verticalCenter
                    text: "add"
                    iconSize: Math.round(20 * root.d)
                    color: IrisStyle.accent
                }
                IrisText {
                    anchors.left: parent.left
                    anchors.leftMargin: root.markInset
                    anchors.right: addOut.left
                    anchors.rightMargin: 8 * root.d
                    anchors.verticalCenter: parent.verticalCenter
                    text: Translation.tr("Add a shortcut")
                    color: IrisStyle.accent
                    font.pixelSize: IrisStyle.typeLabel
                    elide: Text.ElideRight
                }
                MaterialSymbol {
                    id: addOut
                    anchors.right: parent.right
                    anchors.rightMargin: 12 * root.d
                    anchors.verticalCenter: parent.verticalCenter
                    text: "open_in_new"
                    iconSize: Math.round(16 * root.d)
                    color: addHeader.containsMouse ? IrisStyle.text : IrisStyle.textTertiary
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
                    Behavior on color { ColorAnimation { duration: IrisStyle.duration(110); easing.type: IrisStyle.feedbackEasing } }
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
            text: bindRow.modelData.action + (bindRow.modelData.disabled ? "  " + Translation.tr("(not on this compositor)") : "")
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
            visible: bindRow.modelData.rebindable && bindRow.modelData.keyCombo.length > 0
            opacity: rowHover.hovered || bindRow.editing ? 1 : 0
            Behavior on opacity { NumberAnimation { duration: IrisStyle.duration(110); easing.type: IrisStyle.feedbackEasing } }
            IrisIconButton {
                materialIcon: "edit"
                iconSize: Math.round(16 * root.d)
                onClicked: bindRow.editing = !bindRow.editing
                Accessible.name: Translation.tr("Edit")
            }
            // A shipped shortcut is never deleted, only taken back to its default keys.
            IrisIconButton {
                visible: root.normChord(bindRow.modelData.keyCombo) !== root.normChord(bindRow.modelData.defaultCombo)
                materialIcon: "restart_alt"
                iconSize: Math.round(16 * root.d)
                onClicked: root.rebind(bindRow.modelData.defaultCombo, "", null)
                Accessible.name: Translation.tr("Reset to default")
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
                defaultCombo: bindRow.modelData.defaultCombo
                action: bindRow.modelData.action
                onDone: bindRow.editing = false
            }
        }
    }

    component BindEditor: ColumnLayout {
        id: editor
        property string combo: ""
        property string defaultCombo: ""
        property string action: ""
        // Stays open until Ryoku accepts the keys, so rejected ones keep what was typed.
        property bool saving: false
        property string error: ""
        signal done()
        readonly property string conflict: {
            const v = comboField.text.trim()
            if (!v || root.normChord(v) === root.normChord(editor.combo)) return ""
            const found = root.bindUsing(v)
            return found ? found.action : ""
        }
        spacing: 8 * root.d
        Item { implicitHeight: 2 * root.d }
        EditorField { id: comboField; label: Translation.tr("Keys"); text: editor.combo; placeholder: "SUPER + SHIFT + E" }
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
        EditorField { id: actionField; label: Translation.tr("Action"); text: editor.action; readOnly: true }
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
                enabled: !editor.saving && comboField.text.trim().length > 0 && editor.conflict.length === 0
                onClicked: {
                    editor.error = ""
                    editor.saving = root.rebind(editor.defaultCombo, root.normChord(comboField.text), editor)
                }
            }
        }
    }

    component EditorField: RowLayout {
        id: field
        property string label: ""
        property alias text: input.text
        property string placeholder: ""
        property alias readOnly: input.readOnly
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
            color: input.readOnly ? IrisStyle.fillQuiet : IrisStyle.fill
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
                    visible: input.text.length === 0
                    text: field.placeholder
                    color: IrisStyle.textTertiary
                    font.pixelSize: input.font.pixelSize
                }
            }
        }
    }

    component KeyCap: PlatformShape.StyleRect {
        id: cap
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
            text: cap.keyText
            font.pixelSize: IrisStyle.typeMeta
            font.weight: IrisStyle.weight(Font.Medium)
        }
    }
}
