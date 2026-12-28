pragma ComponentBehavior: Bound

import QtQuick
import inir.services
import inir.services.deferred
import inir.modules.common
import inir.modules.ansi.style
import "Binds.js" as Binds

// The shortcuts of the compositor on a drawn keyboard: the keys that do something with the modifiers held are lit, a press
// on one finds what it does and a press on a free one gives it something. Under it the same ones as a list, and at the
// foot the one in hand with what can be done to it.
FocusScope {
    id: root

    required property var host
    readonly property bool able: false // Ryoku writes the keys
    readonly property string modKey: { CompositorConfig.revision; return String(CompositorConfig.value({ comp: "input", key: "mod-key", fallback: "Super" }) || "Super") }
    readonly property string layout: { CompositorConfig.revision; return String(CompositorConfig.value({ comp: "input", key: "keyboard.layout", fallback: "us" }) || "us") }
    readonly property int cols: Tui.cols(root.width)
    readonly property bool drawn: root.cols >= 64 && Tui.rows(root.height) >= 22
    readonly property string help: root.said.length > 0 ? root.said : root.stage === "keys" ? Translation.tr("Keys already in use run instead of being heard here: those are pressed on the drawing.")
        : root.bind ? String(root.bind.action_raw).replace(/;$/, "") : ""
    readonly property string hints: root.stage === "keys" ? "enter " + Translation.tr("Save") + "   esc " + Translation.tr("Leave it") : !root.able ? Translation.tr("Arrows move") + "   tab " + Translation.tr("Pages") : Translation.tr("Arrows move") + "   enter " + Translation.tr("Other keys") + "   n " + Translation.tr("New shortcut") + "   u " + Translation.tr("Undo") + "   tab " + Translation.tr("Pages")
    property string said: ""
    onBindChanged: root.said = ""

    // ── What is bound ───────────────────────────────────────────────────
    readonly property var binds: Array.from(NiriKeybinds.allBinds ?? []).filter(one => !one.commented)
    readonly property var shipped: Array.from(NiriKeybinds.shippedBinds ?? []).filter(one => !one.commented)
    readonly property var byKeys: root.index(root.binds)
    readonly property var cameWith: root.index(root.shipped)
    function index(list: var): var { const out = {}; for (const one of list) { const id = Binds.id(one.key_combo, root.modKey); if (!out[id]) out[id] = one } return out }
    function at(combo: string): var { return root.byKeys[Binds.id(combo, root.modKey)] ?? null }
    function does(one: var): string { return one ? Translation.trLabel(String(one.description || one.action || one.action_raw || "")) : "" }
    function differs(one: var): bool { return root.shipped.length > 0 && Binds.plain(root.cameWith[Binds.id(one.key_combo, root.modKey)]?.action_raw) !== Binds.plain(one.action_raw) }
    readonly property string words: find.text.trim().toLowerCase()
    readonly property var lines: {
        const out = [], groups = {}, names = []
        const fits = (one, group) => root.words.split(/\s+/).every(word => (group + " " + root.does(one) + " " + Binds.parts(one.key_combo, root.modKey).mods.join("+").replace("Mod", root.modKey) + "+" + one.key_combo + " " + one.action_raw).toLowerCase().includes(word))
        for (const one of root.binds) {
            const name = Translation.tr(String(one.category || "Other"))
            if (!fits(one, name)) continue
            if (!groups[name]) { groups[name] = []; names.push(name) }
            groups[name].push({ bind: one, changed: root.differs(one) })
        }
        for (const name of names) out.push({ head: name }, ...groups[name], { gap: true })
        // iNiR's own that the person took out: they wait to come back.
        const gone = root.shipped.filter(one => !root.byKeys[Binds.id(one.key_combo, root.modKey)] && fits(one, ""))
        if (gone.length > 0) out.push({ head: Translation.tr("Taken out") }, ...gone.map(one => ({ bind: one, gone: true })), { gap: true })
        return out.slice(0, -1)
    }
    // On a shortcut and never on a title: the nearest one to where the list was.
    property int last: 0
    function land(): void {
        if (!root.lines[list.currentIndex]?.bind || list.currentIndex < root.last) {
            const from = Math.min(root.last, root.lines.length - 1)
            const next = root.lines.findIndex((line, at) => at >= from && line.bind)
            list.currentIndex = Math.max(0, next >= 0 ? next : root.lines.findIndex(line => line.bind))
        }
        if (list.currentIndex <= 1) list.positionViewAtBeginning()
    }
    readonly property var line: root.lines[list.currentIndex] ?? null
    readonly property var bind: root.line?.bind ?? null
    readonly property bool gone: root.line?.gone === true
    // Every set of modifiers something waits for, the busiest first.
    readonly property var layers: {
        const count = {}
        for (const id of Object.keys(root.byKeys)) { const mods = id.split("|")[0]; if (mods.length > 0) count[mods] = (count[mods] ?? 0) + 1 }
        return Object.keys(count).sort((a, b) => count[b] - count[a]).slice(0, 6).map(mods => ({ mods: mods.split("+"), count: count[mods] }))
    }

    // ── The drawing ─────────────────────────────────────────────────────
    property var held: ["Mod"]
    readonly property var keys: Binds.keys(root.layout)
    readonly property string inHand: root.stage === "keys" ? Binds.id(root.fresh, root.modKey) : root.bind ? Binds.id(root.bind.key_combo, root.modKey) : ""
    Connections { target: list; function onCurrentIndexChanged() { if (root.bind && root.stage.length === 0) root.held = Binds.parts(root.bind.key_combo, root.modKey).mods } }
    function hold(mod: string): void { root.held = root.held.includes(mod) ? root.held.filter(one => one !== mod) : root.held.concat([mod]); if (root.stage === "keys") root.fresh = "" }
    function press(key: var): void {
        if (key.mod) { root.hold(key.name); return }
        if (key.name.length === 0) return
        const combo = Binds.join(root.held, key.name)
        const one = root.at(combo)
        if (root.stage.length === 0 && one) root.show(one)
        else if (!root.offer(root.held, key.name)) return
        else if (root.stage.length === 0) root.choose(null)
    }
    // A letter alone, or with Shift, is for writing: it takes a modifier. The keys nobody writes with can go alone.
    function offer(mods: var, key: string): bool {
        const fine = root.able && (mods.some(mod => mod !== "Shift") || /^(F\d+|Print|Insert)$/.test(key))
        if (fine) root.fresh = Binds.join(mods, key)
        else if (root.able) root.said = Translation.tr("Hold %1, Ctrl or Alt with it").arg(root.modKey)
        return fine
    }
    function show(one: var): void {
        if (!root.lines.some(line => line.bind === one)) find.clear()
        const at = root.lines.findIndex(line => line.bind === one)
        if (at >= 0) { list.currentIndex = at; list.centre(at) }
        rest.forceActiveFocus()
    }

    // ── Changing them ───────────────────────────────────────────────────
    property string stage: ""       // "keys" while new ones are waited for, "command" while one is written
    property var subject: null      // what gets the keys: { combo: "" when it is new, action, options, does }
    property string fresh: ""       // the keys chosen so far
    property var past: []           // what takes each change back
    property string looking: ""     // the keys to stand on once the compositor's file is read again
    readonly property var taken: root.fresh.length > 0 && Binds.id(root.fresh, root.modKey) !== Binds.id(root.subject?.combo ?? "", root.modKey) ? root.at(root.fresh) : null
    onLinesChanged: if (root.looking.length > 0) { const one = root.at(root.looking); if (one) { root.looking = ""; Qt.callLater(root.show, one) } }
    Connections {
        target: NiriKeybinds
        function onBindError(message) { root.said = message }
    }
    function apply(steps: var): void {
        root.past = root.past.concat([steps.map(step => { const one = root.at(step.combo); return one ? { combo: String(one.key_combo), action: String(one.action_raw), options: String(one.options ?? "") } : { combo: step.combo, action: "" } }).reverse()])
        root.looking = steps.find(step => step.action?.length > 0 || step.shipped)?.combo ?? ""
        root.last = list.currentIndex
        NiriKeybinds.applyBinds(steps)
    }
    function undo(): void {
        const steps = root.past[root.past.length - 1]
        if (!steps) return
        root.past = root.past.slice(0, -1)
        root.looking = steps.find(step => step.action.length > 0)?.combo ?? ""
        NiriKeybinds.applyBinds(steps)
    }
    function rekey(): void {
        if (!root.bind || root.gone) return
        root.subject = { combo: String(root.bind.key_combo), action: String(root.bind.action_raw), options: String(root.bind.options ?? ""), does: root.does(root.bind) }
        root.fresh = ""
        root.stage = "keys"
        rest.forceActiveFocus()
    }
    function save(): void {
        const one = root.subject
        if (!one || root.fresh.length === 0) return
        const over = root.at(root.fresh), steps = [{ combo: over ? String(over.key_combo) : root.fresh, action: one.action, options: one.options }]
        if (one.combo.length > 0 && Binds.id(one.combo, root.modKey) !== Binds.id(root.fresh, root.modKey)) steps.push({ combo: one.combo, action: "" })
        root.apply(steps)
        root.leave()
    }
    function leave(): void { root.stage = ""; root.subject = null; root.fresh = ""; rest.forceActiveFocus() }
    function remove(): void { if (root.bind && !root.gone) root.apply([{ combo: String(root.bind.key_combo), action: "" }]) }
    function bringBack(): void {
        if (!root.bind) return
        const came = root.cameWith[Binds.id(root.bind.key_combo, root.modKey)]
        root.apply([came ? { combo: String(came.key_combo), shipped: true } : { combo: String(root.bind.key_combo), action: "" }])
    }
    // What a key can do: an app, a command, or anything another key already does. Given to `one`, or to keys of its own.
    property var given: null
    function choose(one: var): void {
        root.given = one
        const seen = {}, groups = {}
        for (const bind of root.binds.concat(root.shipped)) {
            const raw = String(bind.action_raw ?? "")
            if (raw.length === 0 || seen[Binds.plain(raw)]) continue
            seen[Binds.plain(raw)] = true
            const name = Translation.tr(String(bind.category || "Other"))
            if (!groups[name]) groups[name] = []
            groups[name].push({ text: root.does(bind), run: () => root.give(raw, String(bind.options ?? ""), root.does(bind)) })
        }
        const apps = AppSearch.list.map(entry => ({ text: String(entry.name), raw: true, run: () => root.give(root.opens(Array.from(entry.command ?? [])), "", String(entry.name)) }))
        root.host.openMenu(one ? Translation.tr("What it does") : Translation.tr("New shortcut"), [{ text: Translation.tr("Something Shima does"), sub: ShellCommands.actions.filter(one => one.args.length === 0).map(one => ({ text: one.name, raw: true, run: () => root.give(ShellCommands.bindAction(one.words), "", one.name) })) }, { text: Translation.tr("Open an app"), sub: apps }, { text: Translation.tr("Run a command"), run: () => { root.stage = "command"; Qt.callLater(() => typed.take()) } }, { line: true }]
            .concat(Object.keys(groups).map(name => ({ text: name, sub: groups[name] }))), card, 0)
    }
    // What was picked on the page of the commands waits for its keys.
    function begin(action: string, does: string): void { root.given = null; root.fresh = ""; if (root.able) root.give(action, "", does) }
    function opens(words: var): string { return NiriKeybinds.tomlBinds ? "spawn " + words.join(" ") : "spawn " + words.map(word => JSON.stringify(word)).join(" ") }
    function give(action: string, options: string, does: string): void {
        if (root.given) { root.apply([{ combo: String(root.given.key_combo), action: action, options: options }]); root.leave(); return }
        root.subject = { combo: "", action: action, options: options, does: does }
        if (root.fresh.length > 0) root.save()
        else { root.stage = "keys"; rest.forceActiveFocus() }
    }
    function find_(): void { find.input.forceActiveFocus() }
    function find(): bool { if (root.stage.length > 0) return true; root.find_(); return true }
    function back(): bool {
        if (root.stage.length > 0) { root.leave(); return true }
        if (find.input.activeFocus || find.text.length > 0) { find.clear(); rest.forceActiveFocus(); return true }
        return false
    }

    focus: true
    Item {
        id: rest
        focus: true
        activeFocusOnTab: activeFocus || root.stage.length === 0
        Accessible.role: Accessible.List
        Accessible.name: Translation.tr("Shortcuts") + ", " + root.does(root.bind)
        Keys.onPressed: event => {
            event.accepted = true
            // A key held down walks the list and does nothing else.
            if (event.isAutoRepeat && !(root.stage.length === 0 && [Qt.Key_Down, Qt.Key_Up, Qt.Key_J, Qt.Key_K, Qt.Key_PageDown, Qt.Key_PageUp].includes(event.key))) return
            const bare = !(event.modifiers & (Qt.ControlModifier | Qt.AltModifier | Qt.MetaModifier))
            if (root.stage === "keys") {
                if (bare && event.key === Qt.Key_Escape) root.leave()
                else if (bare && !(event.modifiers & Qt.ShiftModifier) && root.fresh.length > 0 && [Qt.Key_Return, Qt.Key_Enter].includes(event.key)) root.save()
                else {
                    const mods = []
                    if (event.modifiers & Qt.MetaModifier) mods.push(root.modKey === "Super" ? "Mod" : "Super")
                    if (event.modifiers & Qt.ControlModifier) mods.push("Ctrl")
                    if (event.modifiers & Qt.AltModifier) mods.push(root.modKey === "Alt" ? "Mod" : "Alt")
                    if (event.modifiers & Qt.ShiftModifier) mods.push("Shift")
                    const key = root.keys.find(one => one.code > 0 && one.code === event.nativeScanCode && one.name.length > 0)
                    if (key) { root.held = mods; root.said = ""; root.offer(mods, key.name) }
                }
                return
            }
            if (!bare) event.accepted = false
            else if (root.able && event.key === Qt.Key_N) { root.fresh = ""; root.choose(null) }
            else if (root.able && root.gone && [Qt.Key_Return, Qt.Key_Enter, Qt.Key_D].includes(event.key)) root.bringBack()
            else if (root.able && (event.key === Qt.Key_R || [Qt.Key_Return, Qt.Key_Enter].includes(event.key))) root.rekey()
            else if (root.able && event.key === Qt.Key_A && root.bind && !root.gone) root.choose(root.bind)
            else if (root.able && (event.key === Qt.Key_X || event.key === Qt.Key_Delete)) root.remove()
            else if (root.able && event.key === Qt.Key_D && root.line?.changed) root.bringBack()
            else if (root.able && event.key === Qt.Key_U) root.undo()
            else event.accepted = list.key(event)
        }
    }

    component Cap: Rectangle {
        id: cap
        property string says: ""
        property bool on: false
        property bool used: false
        property bool shell: false      // its name is a word
        width: Math.max(3, cap.says.length + 2) * Tui.cw
        height: Tui.ch - 3
        color: cap.on ? Tui.accent : cap.used ? Qt.alpha(Tui.accent, 0.22) : Tui.track
        TText { anchors.horizontalCenter: parent.horizontalCenter; y: Math.round((parent.height - Tui.ch) / 2); elide: Text.ElideNone; label: cap.shell; say: cap.says; color: cap.on ? Tui.inkOnAccent : cap.used ? Tui.accent : Tui.soft; font.bold: cap.on || cap.used }
    }
    component Combo: Row {
        id: combo
        property string keys: ""
        property bool dim: false
        readonly property var parts: Binds.parts(combo.keys, root.modKey)
        spacing: Tui.cw
        Repeater {
            model: combo.keys.length > 0 ? combo.parts.mods.map(mod => mod === "Mod" ? root.modKey : mod).concat([Binds.says(combo.parts.key)]) : []
            Cap { required property string modelData; y: 1; says: modelData; used: !combo.dim }
        }
    }

    Item {
        id: board
        visible: root.drawn
        x: Tui.cw * 2
        width: root.width - x - Tui.cw
        height: root.drawn ? Tui.ch * 7 : 0
        Repeater {
            model: root.drawn ? root.keys.filter(key => !key.away || root.cols >= 84) : []
            THand {
                id: key
                required property var modelData
                readonly property string combo: Binds.join(root.held, key.modelData.name)
                readonly property var one: key.modelData.mod || key.modelData.name.length === 0 ? null : root.at(key.combo)
                x: key.modelData.x * Tui.cw
                y: key.modelData.line * Tui.ch
                width: key.modelData.wide * Tui.cw
                height: Tui.ch
                onClicked: { rest.forceActiveFocus(); root.press(key.modelData) }
                onMoved: root.said = key.one ? root.does(key.one) : key.modelData.mod || key.modelData.name.length === 0 ? "" : Translation.tr("Free")
                Accessible.role: Accessible.Button
                Accessible.name: key.modelData.says + (key.one ? ", " + root.does(key.one) : "")
                Rectangle { anchors.fill: parent; anchors.bottomMargin: 3; visible: key.over; color: Tui.hover }
                Cap {
                    width: parent.width
                    shell: true
                    says: key.modelData.name === "Mod" ? root.modKey.toLowerCase() : key.modelData.says
                    on: key.modelData.mod ? root.held.includes(key.modelData.name) : root.inHand === Binds.id(key.combo, root.modKey) && key.modelData.name.length > 0
                    used: key.one !== null || key.over
                }
            }
        }
        // What each hand of modifiers holds.
        Column {
            visible: root.cols >= 104
            x: 83 * Tui.cw
            Repeater {
                model: root.layers
                THand {
                    id: layer
                    required property var modelData
                    readonly property bool on: layer.modelData.mods.length === root.held.length && layer.modelData.mods.every(mod => root.held.includes(mod))
                    width: board.width - 83 * Tui.cw
                    height: Tui.ch
                    onClicked: { root.held = Array.from(layer.modelData.mods); rest.forceActiveFocus() }
                    Accessible.role: Accessible.RadioButton
                    Accessible.name: names.say
                    Accessible.checked: layer.on
                    Rectangle { anchors.fill: parent; color: layer.on ? Tui.cursorRow : layer.over ? Tui.hover : "transparent" }
                    TText { id: names; x: Tui.cw; say: Array.from(layer.modelData.mods).map(mod => mod === "Mod" ? root.modKey : mod).join("+"); color: layer.on ? Tui.accent : Tui.soft; font.bold: layer.on }
                    TText { anchors.right: parent.right; anchors.rightMargin: Tui.cw; say: String(layer.modelData.count); color: Tui.dim }
                }
            }
        }
    }

    TField {
        id: find
        x: Tui.cw * 2
        y: board.height
        width: Tui.cw * Math.min(50, root.cols - 26)
        prompt: "/ "
        placeholder: Translation.tr("What it does, or its keys")
        input.activeFocusOnTab: true
        onStepped: by => { rest.forceActiveFocus(); list.step(by) }
        onEntered: rest.forceActiveFocus()
        onEdited: { root.last = 0; list.begin(); Qt.callLater(root.land) }
    }
    TButton { anchors.right: parent.right; anchors.rightMargin: Tui.cw; y: board.height; visible: root.able; focusable: false; hot: "n"; label: Translation.tr("New shortcut"); onClicked: { root.fresh = ""; root.choose(null) } }

    TList {
        id: list
        x: Tui.cw
        y: board.height + Tui.ch * 2
        width: root.width - x
        height: Tui.snapH(card.y - y)
        active: rest.activeFocus
        total: root.lines.length
        passes: index => !root.lines[index]?.bind
        onCountChanged: Qt.callLater(root.land)
        delegate: THand {
            id: row
            required property int index
            readonly property var line: root.lines[row.index] ?? ({})
            readonly property bool here: list.currentIndex === row.index && Boolean(row.line.bind)
            width: list.width - Tui.cw
            height: Tui.ch
            enabled: Boolean(row.line.bind)
            onClicked: { rest.forceActiveFocus(); if (root.stage.length === 0) list.currentIndex = row.index }
            onDoubleClicked: root.gone ? root.bringBack() : root.rekey()
            Accessible.role: Accessible.ListItem
            Accessible.name: row.line.bind ? root.does(row.line.bind) + ", " + row.line.bind.key_combo : row.line.head ?? ""
            Rectangle { anchors.fill: parent; color: row.here ? Tui.cursorRow : row.over ? Tui.hover : "transparent" }
            Rectangle { visible: row.here; width: 2; height: parent.height; color: rest.activeFocus ? Tui.accent : Tui.line }
            TText { id: head; visible: row.line.head !== undefined; x: Tui.cw; label: true; say: row.line.head ?? ""; color: Tui.accent; font.bold: true }
            Rectangle { visible: head.visible; x: head.x + head.implicitWidth + Tui.cw; y: Math.floor(Tui.ch / 2); width: Math.max(0, parent.width - x); height: 1; color: Tui.line }
            TText { visible: row.line.changed === true; x: 0; say: "*"; color: Tui.accent; font.bold: true }
            TText { visible: Boolean(row.line.bind); x: Tui.cw; width: Math.floor(root.cols * 0.52) * Tui.cw; label: true; say: root.does(row.line.bind); color: row.line.gone ? Tui.dim : row.here ? Tui.fg : Tui.soft; font.bold: row.here }
            Combo { x: (Math.floor(root.cols * 0.52) + 2) * Tui.cw; visible: Boolean(row.line.bind); keys: row.line.bind ? String(row.line.bind.key_combo) : ""; dim: row.line.gone === true }
        }
    }
    TText { visible: root.lines.length === 0; anchors.horizontalCenter: list.horizontalCenter; y: list.y + Tui.ch * 2; label: true; say: root.binds.length > 0 ? Translation.tr("Nothing like that") : Translation.tr("This compositor's shortcuts are not read here"); color: Tui.soft }

    // The one in hand, or the keys waited for.
    Item {
        id: card
        y: Tui.snapH(root.height) - height
        x: Tui.cw * 2
        width: root.width - x - Tui.cw
        height: Tui.ch * 3
        Rectangle { y: Math.floor(Tui.ch / 2); width: parent.width; height: 1; color: Tui.line }
        Row {
            y: Tui.ch
            visible: root.stage === ""
            spacing: Tui.cw * 2
            Combo { keys: String(root.bind?.key_combo ?? ""); dim: root.gone }
            TText { label: true; say: root.does(root.bind); font.bold: true }
        }
        Row {
            y: Tui.ch * 2
            spacing: Tui.cw * 2
            visible: root.stage === "" && root.able && root.bind !== null
            TButton { visible: !root.gone; focusable: false; hot: "r"; label: Translation.tr("Other keys"); onClicked: root.rekey() }
            TButton { visible: !root.gone; focusable: false; hot: "a"; label: Translation.tr("Something else"); onClicked: root.choose(root.bind) }
            TButton { visible: !root.gone; focusable: false; hot: "x"; danger: true; label: Translation.tr("Take out"); onClicked: root.remove() }
            TButton { visible: root.gone || root.line?.changed === true; focusable: false; hot: "d"; label: Translation.tr("As Shima has it"); onClicked: root.bringBack() }
            TButton { visible: root.past.length > 0; focusable: false; hot: "u"; label: Translation.tr("Undo"); onClicked: root.undo() }
        }
        Row {
            y: Tui.ch
            visible: root.stage === "keys"
            spacing: Tui.cw * 2
            TText { label: true; say: Translation.tr("Press the keys for"); color: Tui.accent; font.bold: true }
            TText { label: true; say: root.subject?.does ?? ""; font.bold: true }
            Combo { visible: root.fresh.length > 0; keys: root.fresh }
            TCursor { visible: root.fresh.length === 0 }
        }
        Row {
            y: Tui.ch * 2
            visible: root.stage === "keys"
            spacing: Tui.cw * 2
            TButton { focusable: false; enabled: root.fresh.length > 0; hot: "enter"; label: Translation.tr("Save"); onClicked: root.save() }
            TButton { focusable: false; hot: "esc"; label: Translation.tr("Leave it"); onClicked: root.leave() }
            TText { visible: root.taken !== null; label: true; say: Translation.tr("They will stop doing: %1").arg(root.does(root.taken)); color: Tui.yellow }
        }
        TField {
            id: typed
            y: Tui.ch
            width: parent.width
            visible: root.stage === "command"
            enabled: visible
            prompt: "$ "
            raw: true
            placeholder: Translation.tr("A command to run")
            onEntered: { const line = typed.text.trim(); if (line.length === 0) return; typed.clear(); root.stage = ""; root.give(NiriKeybinds.tomlBinds ? "spawn " + line : "spawn-sh " + JSON.stringify(line), "", line) }
            Keys.onEscapePressed: { typed.clear(); root.leave() }
        }
    }
}
