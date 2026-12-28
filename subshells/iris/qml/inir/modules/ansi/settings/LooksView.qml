pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import inir.services
import inir.modules.common
import inir.modules.ansi.style
import inir.modules.ansi.state
import "../state/Presets.js" as Presets
import "Options.js" as Options

// Whole looks to wear: the ones ANSi brings, each drawn as itself, and the ones the person keeps. A look travels as a
// line of text, to give away or to bring one in.
FocusScope {
    id: root

    required property var host
    readonly property var option: null
    readonly property var saved: Array.from(Config.options?.ansi?.saved ?? [])
    readonly property var looks: Presets.list.map(item => ({ id: item.id, name: Translation.tr(item.label), note: Translation.tr(item.note), values: Presets.values(item.id) }))
        .concat(root.saved.map((item, i) => ({ id: "", at: i, own: true, name: String(item.name ?? ""), note: "", values: Object.assign({}, Presets.base, item.values ?? {}) })))
    property int at: Math.max(0, root.looks.findIndex(look => root.isWorn(look)))
    readonly property int columns: Math.max(1, Math.floor((Tui.cols(root.width) - 1) / 35))
    property string said: ""
    readonly property string help: root.said.length > 0 ? root.said : root.looks[root.at]?.note || (root.looks[root.at]?.own ? Translation.tr("Delete removes it") : "")
    property bool naming: false

    function isWorn(look: var): bool {
        return Object.keys(look.values).every(key => { const now = root.host.read(key); return typeof now === "number" ? Math.abs(now - look.values[key]) < 0.001 : now === look.values[key] })
    }
    function wear(at: int): void {
        const look = root.looks[at]
        if (!look) return
        root.at = at
        root.said = ""
        if (look.own) root.host.writeAll(look.values); else AnsiState.wearPreset(look.id)
    }
    function now(): var { const values = {}; for (const key of Presets.kept) values[key] = root.host.read(key); return values }
    function keep(name: string): void {
        root.naming = false
        if (name.trim().length > 0) Config.setNestedValue("ansi.saved", root.saved.filter(item => item.name !== name.trim()).concat([{ name: name.trim(), values: root.now() }]))
        keys.forceActiveFocus()
    }
    function remove(at: int): void {
        const look = root.looks[at]
        if (look?.own) Config.setNestedValue("ansi.saved", root.saved.filter((item, i) => i !== look.at))
    }
    // One of each, at random: what each option offers is what Settings lists.
    function surprise(): void {
        const values = Object.assign({}, Presets.base)
        const one = list => list[Math.floor(Math.random() * list.length)]
        for (const row of Options.allRows()) if (row.type === "choice" && Presets.keys.includes(row.key) && !row.key.startsWith("dress.")) values[row.key] = one(row.options).value
        values["look.heat"] = Math.random() < 0.6
        values["look.gap"] = one([0, 0, 1])
        values["look.scanlines"] = one([0, 0, 0, 0.4])
        root.host.writeAll(values)
        root.said = Translation.tr("If it is a good one, keep it")
    }
    // As text it says only what is not how every look starts.
    function copy(): void { const all = root.now(), said = {}; for (const key of Object.keys(all)) if (!/^(dress|look\.tones|sound)\./.test(key) || all[key] !== Presets.base[key]) said[key] = all[key]; Quickshell.clipboardText = "ansi " + JSON.stringify(said); root.said = Translation.tr("This look is on the clipboard, as text") }
    function paste(): void {
        const text = String(Quickshell.clipboardText ?? "").trim()
        let read = null
        try { read = JSON.parse(text.slice(text.indexOf("{"))) } catch (e) {}
        const values = {}
        for (const key of Presets.kept) if (read && typeof read[key] === typeof root.host.factory(key)) values[key] = read[key]
        if (Object.keys(values).length < 5) { root.said = Translation.tr("There is no look on the clipboard"); return }
        root.host.writeAll(Object.assign({}, Presets.base, values))
        root.said = ""
    }
    onAtChanged: { root.said = ""; root.show() }
    function show(): void {
        const item = posters.itemAt(root.at)
        if (!item) return
        const y = shelf.y + item.y
        page.contentY = Math.max(0, Math.min(Math.max(0, page.contentHeight - page.height), y < page.contentY + Tui.ch * 2 ? y - Tui.ch * 2 : y + item.height > page.contentY + page.height ? y + item.height - page.height : page.contentY))
    }

    Item {
        id: keys
        focus: true
        activeFocusOnTab: true
        Accessible.role: Accessible.List
        Accessible.name: Translation.tr("Looks") + ", " + (root.looks[root.at]?.name ?? "")
        Keys.onPressed: event => {
            const step = ({ [Qt.Key_Left]: -1, [Qt.Key_Right]: 1, [Qt.Key_Up]: -root.columns, [Qt.Key_Down]: root.columns, [Qt.Key_H]: -1, [Qt.Key_L]: 1, [Qt.Key_K]: -root.columns, [Qt.Key_J]: root.columns })[event.key]
            if (step !== undefined) { if (root.at + step >= 0 && root.at + step < root.looks.length) root.at += step }
            else if (event.key === Qt.Key_Return || event.key === Qt.Key_Enter || event.key === Qt.Key_Space) root.wear(root.at)
            else if (event.key === Qt.Key_Delete) root.remove(root.at)
            else if (event.key === Qt.Key_S) root.naming = true
            else if (event.key === Qt.Key_R) root.surprise()
            else if (event.key === Qt.Key_C) root.copy()
            else if (event.key === Qt.Key_V) root.paste()
            else return
            event.accepted = true
        }
    }
    Flow {
        id: deeds
        x: Tui.cw * 2
        width: root.width - x
        visible: !root.naming
        spacing: Tui.cw
        TButton { focusable: false; hot: "s"; label: Translation.tr("Keep this look"); onClicked: root.naming = true }
        TButton { focusable: false; hot: "r"; label: Translation.tr("Surprise me"); onClicked: root.surprise() }
        TButton { focusable: false; hot: "c"; label: Translation.tr("Copy"); onClicked: root.copy() }
        TButton { focusable: false; hot: "v"; label: Translation.tr("Paste"); onClicked: root.paste() }
    }
    Loader {
        x: Tui.cw * 2
        y: deeds.y
        width: Math.min(root.width - x, Tui.cw * 60)
        active: root.naming
        sourceComponent: TField {
            prompt: Tui.say(Translation.tr("Name")) + ": "
            onEntered: root.keep(text)
            Keys.onEscapePressed: { root.naming = false; keys.forceActiveFocus() }
            Component.onCompleted: input.forceActiveFocus()
        }
    }
    Flickable {
        id: page
        y: deeds.y + deeds.height + Tui.ch
        width: root.width
        height: root.height - y
        contentHeight: shelf.height
        clip: true
        boundsBehavior: Flickable.StopAtBounds
        pixelAligned: true
        Grid {
            id: shelf
            x: Tui.cw
            columns: root.columns
            columnSpacing: Tui.cw
            rowSpacing: Math.round(Tui.ch / 2)
            Repeater {
                id: posters
                model: root.looks.length
                Poster {
                    required property int index
                    readonly property var look: root.looks[index] ?? ({ name: "", values: {} })
                    width: Math.min(Math.floor((Tui.cols(root.width) - 1) / root.columns) - 1, 44) * Tui.cw
                    name: look.name
                    own: look.own === true
                    values: look.values
                    worn: root.isWorn(look)
                    lit: keys.activeFocus && root.at === index
                    onClicked: { keys.forceActiveFocus(); root.wear(index) }
                }
            }
        }
    }
}
