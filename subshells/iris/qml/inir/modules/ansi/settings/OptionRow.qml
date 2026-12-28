pragma ComponentBehavior: Bound

import QtQuick
import inir.services
import inir.modules.ansi.style

// One option on its row: a star if it was changed, its name, and its control where every other control starts. The arrows
// change it, Enter works it, U takes it back.
FocusScope {
    id: root

    required property var row
    required property var host
    property bool here: false
    property bool housed: true
    property bool active: false
    readonly property bool lit: root.here && root.active
    readonly property alias option: option
    signal pointed()

    readonly property bool pinnable: Pins.idOf(root.row).length > 0
    readonly property bool pinned: root.pinnable && Pins.has(root.row)
    readonly property int cols: Tui.cols(root.width)
    readonly property int nameCols: Math.max(16, Math.min(38, Math.floor(root.cols * 0.4)))
    readonly property int controlX: (root.nameCols + 3) * Tui.cw
    readonly property int controlW: Math.max(Tui.cw * 12, Tui.snapW(root.width - root.controlX - (undo.shown ? undo.width + Tui.cw : 0) - Tui.cw))
    readonly property bool drawn: option.kind === "choice" && Boolean(root.row.draw)
    readonly property bool several: option.kind === "pieces" || option.kind === "screens"
    // Drawings and long lists of marks take the rows under the name.
    readonly property bool under: root.drawn || (root.several && root.markCols > root.controlW / Tui.cw)
    // Names of fonts, themes and places keep their case; the shell's own words follow the chosen one.
    readonly property bool named: root.row.raw === true || Boolean(root.row.source ?? root.row.widgetSpec?.choicesFrom) && root.row.widgetSpec?.choicesFrom !== "ansiModules"
    readonly property int markCols: option.choices.reduce((sum, pick) => sum + pick.label.length + 6, 0)
    readonly property bool wide: root.row.listed === true || option.choices.reduce((sum, pick) => sum + pick.label.length + 2, 0) * Tui.cw > root.controlW || option.choices.length > 6
    implicitHeight: Math.max(Math.ceil(name.height / Tui.ch) * Tui.ch, root.under ? 0 : control.height) + (root.under ? control.height + (root.drawn ? Tui.ch : 0) : 0)
    height: implicitHeight

    Option { id: option; row: root.row; host: root.host }

    Accessible.role: ({ "switch": Accessible.CheckBox, level: Accessible.Slider, action: Accessible.Button, text: Accessible.EditableText })[option.kind] ?? Accessible.ComboBox
    Accessible.name: option.label + ", " + option.said
    Accessible.description: option.note
    Accessible.checked: option.value === true
    Keys.onPressed: event => event.accepted = root.key(event)
    function key(event: var): bool {
        if (event.modifiers & (Qt.ControlModifier | Qt.AltModifier)) return false
        switch (event.key) {
        case Qt.Key_Left: case Qt.Key_H: control.item?.walk ? control.item.walk(-1) : option.nudge(-1); return true
        case Qt.Key_Right: case Qt.Key_L: control.item?.walk ? control.item.walk(1) : option.nudge(1); return true
        case Qt.Key_Space: case Qt.Key_Return: case Qt.Key_Enter: root.use(); return true
        case Qt.Key_U: case Qt.Key_Delete: case Qt.Key_Backspace: option.restore(); return true
        case Qt.Key_P: Pins.toggle(root.row); return root.pinnable
        }
        return false
    }
    function use(): void {
        if (control.item?.use) control.item.use()
        else if (option.kind === "switch") option.write(option.value !== true)
        else if (root.row.menu) root.host.openMenu(option.label, root.row.menu(), control, 0)
        else if (option.kind === "action") option.act()
        else if (option.kind === "choice" && !root.drawn && (root.wide || option.choices.length > 3)) root.openMenu()
        else if (option.kind === "choice") { const next = option.choices[(option.at + 1) % Math.max(1, option.choices.length)]; if (next) option.write(next.value) }
        else if (option.kind === "level" && root.row.fit !== undefined) option.write(option.fits ? option.snapped((option.from + option.to) / 2) : root.row.fit)
    }
    function openMenu(): void {
        root.host.openMenu(option.label, option.choices.map(pick => ({ text: pick.label, raw: root.named, on: String(pick.value) === String(option.value), run: () => option.write(pick.value) })), control, option.at)
    }

    Rectangle { anchors.fill: parent; color: root.lit ? Tui.cursorRow : hand.over ? Tui.hover : "transparent" }
    Rectangle { visible: root.here; width: 2; height: parent.height; color: root.lit ? Tui.accent : Tui.line }
    THand {
        id: hand
        anchors.fill: parent
        cursorShape: ["switch", "action"].includes(option.kind) ? Qt.PointingHandCursor : Qt.ArrowCursor
        onMoved: root.pointed()
        onClicked: { root.pointed(); root.settle(); if (["switch", "action"].includes(option.kind)) root.use() }
    }
    TText {
        id: name
        x: Tui.cw * (root.row.deep ? 4 : 2)
        width: (root.under ? root.cols - 14 : root.nameCols) * Tui.cw - x + Tui.cw * 2
        label: !root.row.proper
        wrapMode: Text.Wrap
        maximumLineCount: 3
        say: option.label + (root.row.place ? " · " + Translation.tr(root.row.place) : "")
        color: option.missing ? Tui.dim : root.lit ? Tui.fg : option.changed ? Tui.fg : Tui.soft
        font.bold: root.lit
    }

    // The star of what was changed takes it back too: the only way with the pointer in a row too narrow for the word.
    THand {
        id: star
        visible: option.changed
        x: Tui.cw
        width: Tui.cw
        height: Tui.ch
        onClicked: { root.pointed(); option.restore() }
        Accessible.role: Accessible.Button
        Accessible.name: Translation.tr("Restore the original value")
        TText { say: "*"; color: star.over ? Tui.fg : Tui.accent; font.bold: true }
    }

    // The house every code page had: this one is on Home, or a press puts it there.
    THand {
        id: house
        visible: root.housed && (root.pinned || root.pinnable && (root.here || house.over))
        x: name.x + Math.min(Math.ceil(name.contentWidth / Tui.cw + 1) * Tui.cw, name.width)
        width: Tui.cw
        height: Tui.ch
        onClicked: { root.pointed(); Pins.toggle(root.row) }
        Accessible.role: Accessible.CheckBox
        Accessible.name: Translation.tr("On Home")
        Accessible.checked: root.pinned
        TText { say: "⌂"; color: root.pinned ? Tui.accent : house.over ? Tui.fg : Tui.dim }
    }

    Loader {
        id: control
        enabled: !option.missing
        opacity: enabled ? 1 : 0.5
        x: root.under ? Tui.cw * 2 : root.controlX
        y: root.under ? Math.ceil(name.height / Tui.ch) * Tui.ch : 0
        width: root.under ? Tui.snapW(root.width - Tui.cw * 3) : root.controlW
        sourceComponent: root.drawn ? drawn : root.several ? marks : ({ "switch": toggle, level: level, text: text, tone: tone, action: action })[option.kind] ?? (root.wide ? picked : words)
    }
    TButton {
        id: undo
        readonly property bool shown: option.changed && root.cols >= 50 && (root.here || undo.over)
        visible: undo.shown
        anchors.right: parent.right
        focusable: false
        plain: true
        label: Translation.tr("Undo")
        name: Translation.tr("Restore the original value")
        onClicked: option.restore()
    }

    Component { id: toggle; Item {
        implicitHeight: Tui.ch
        TSwitch { on: option.value === true; name: option.label; focusable: false; onToggled: { root.pointed(); option.write(option.value !== true) } }
    } }
    Component { id: words; TSegmented {
        options: option.choices
        current: option.choices[option.at]?.value
        accessibleName: option.label
        focusable: false
        raw: root.row.raw === true
        lit: root.lit
        onPicked: value => { root.pointed(); option.write(value) }
    } }
    // Too many to stand side by side: the one chosen, and the way to the rest.
    Component { id: picked; Item {
        implicitHeight: Tui.ch
        Row {
            id: way
            TButton { plain: true; focusable: false; enabled: option.at > 0; label: "<"; name: Translation.tr("Previous"); onClicked: { root.pointed(); option.nudge(-1) } }
            TButton {
                focusable: false
                plain: true
                raw: root.named
                name: option.label
                width: Math.min(implicitWidth, root.controlW - Tui.cw * 6)
                label: option.said
                onClicked: { root.pointed(); root.openMenu() }
            }
            TButton { plain: true; focusable: false; enabled: option.at < option.choices.length - 1; label: ">"; name: Translation.tr("Next"); onClicked: { root.pointed(); option.nudge(1) } }
        }
        TWheel { anchors.fill: way; onTurned: by => { root.pointed(); option.nudge(-by) } }
    } }
    Component { id: level; Item {
        implicitHeight: Tui.ch
        TSlider {
            id: slide
            width: Math.min(Tui.cw * 28, root.controlW - Tui.cw * 12)
            focusable: false
            lit: root.lit
            opacity: option.fits ? 0.45 : 1
            from: option.from
            to: option.to
            stepSize: option.step
            value: option.fits ? option.from : Number(option.value)
            name: option.label
            // The compositor rewrites its file on each change: it takes the value where the drag ends.
            onMoved: value => { root.pointed(); if (!option.spec && !option.widgetSpec && !root.row.settles) option.write(option.snapped(value)) }
            onSeekRequested: value => { if (option.spec || option.widgetSpec || root.row.settles) { root.pointed(); option.write(option.snapped(value)) } }
        }
        TText { x: slide.width + Tui.cw; width: root.controlW - x; label: !/\d/.test(say); say: slide.shown !== slide.value ? option.figure(option.snapped(slide.shown)) : option.figure(Number(option.value)); color: root.lit ? Tui.accent : Tui.fg; font.bold: root.lit }
    } }
    Component { id: text; Item {
        id: line
        implicitHeight: Tui.ch
        property bool refused: false
        function use(): void { field.take() }
        function walk(by: int): void { field.take() }
        Rectangle { width: field.width + Tui.cw; height: Tui.ch; color: field.input.activeFocus ? Tui.hover : "transparent" }
        Rectangle { y: Tui.ch - 1; width: field.width + Tui.cw; height: 1; color: line.refused ? Tui.red : field.input.activeFocus ? Tui.accent : Tui.line }
        TField {
            id: field
            width: Math.min(Tui.cw * (option.row?.short ? 5 : 44), root.controlW - Tui.cw)
            prompt: ""
            placeholder: option.placeholder
            raw: true
            text: String(option.value ?? "")
            input.activeFocusOnTab: false
            input.onActiveFocusChanged: if (input.activeFocus) root.pointed(); else line.keep()
            onEntered: { if (line.keep()) root.settle() }
            onEdited: line.refused = false
            Keys.onEscapePressed: { field.text = Qt.binding(() => String(option.value ?? "")); line.refused = false; root.settle() }
        }
        function keep(): bool {
            if (field.text === String(option.value ?? "")) return true
            line.refused = !option.put(field.text)
            if (!line.refused) field.text = Qt.binding(() => String(option.value ?? ""))
            return !line.refused
        }
    } }
    // The keys go back from the field to the row.
    function settle(): void { rest.forceActiveFocus() }
    Item { id: rest; focus: true }
    Component { id: action; Item {
        implicitHeight: Tui.ch
        TButton { width: Math.min(implicitWidth, root.controlW); focusable: false; danger: root.row.danger === true; label: option.button; on: root.lit; onClicked: { root.pointed(); root.use() } }
    } }
    Component { id: tone; Tones {
        value: String(option.value ?? "")
        shown: option.tone
        own: root.row.own === true
        name: option.label
        lit: root.lit
        onPointed: root.pointed()
        onPicked: value => option.write(value)
        onDone: root.settle()
    } }
    Component { id: marks; Flow {
        id: chips
        property int at: 0
        // Many of them stand in columns.
        readonly property int column: option.choices.length < 5 ? 0 : option.choices.reduce((most, pick) => Math.max(most, String(pick.label).length), 0) + 6
        readonly property int columns: chips.column > 0 ? Math.max(1, Math.floor(width / Tui.cw / chips.column)) : 0
        function walk(by: int): void { chips.at = Math.max(0, Math.min(option.choices.length - 1, chips.at + by)) }
        function use(): void { const pick = option.choices[chips.at]; if (pick) option.mark(pick.value) }
        Repeater {
            model: option.choices
            TCheck {
                required property var modelData
                required property int index
                held: Array.from(option.value ?? []).includes(modelData.value)
                words: modelData.label
                raw: true
                underline: root.lit && chips.at === index
                width: chips.columns > 0 ? Math.floor(chips.width / Tui.cw / chips.columns) * Tui.cw : implicitWidth
                onClicked: { root.pointed(); chips.at = index; option.mark(modelData.value) }
            }
        }
    } }
    Component { id: drawn; Drawn {
        art: root.row.draw
        options: option.choices
        current: option.value
        name: option.label
        lit: root.lit
        onPicked: value => { root.pointed(); option.write(value) }
    } }
}
