pragma ComponentBehavior: Bound

import QtQuick
import inir.services
import inir.modules.ansi.style

// A colour on one line: the look's own, its colours to take one from, and a colour of your own written or mixed. Left and
// Right walk them, Enter opens the mixer: hue, strength and light, and the colours of your wallpaper.
Column {
    id: root

    property string value: ""
    property color shown: Tui.tint(root.value, Tui.fg)   // what it comes out as
    property bool own: false            // only a colour of your own: a palette is made of nothing else
    property bool lit: false
    property string name: ""
    property bool mixing: false
    signal picked(string value)
    signal pointed()
    signal done()                       // the keys go back to the row

    readonly property bool custom: root.value.startsWith("#")
    readonly property var names: root.own ? [] : [["accent", "Accent"], ["ink", "Ink"], ["soft", "Soft"], ["red", "Red"], ["yellow", "Yellow"], ["green", "Green"], ["cyan", "Cyan"], ["blue", "Blue"], ["magenta", "Magenta"]]
    readonly property var steps: [""].concat(root.names.map(pair => pair[0]))
    readonly property int swatch: Tui.cols(root.width) < 60 ? 2 : 3
    function walk(by: int): void {
        if (root.own) { root.use(); return }
        const at = root.steps.indexOf(root.value)
        root.picked(root.steps[(at < 0 ? (by > 0 ? 0 : root.steps.length - 1) : at + by + root.steps.length) % root.steps.length])
    }
    function use(): void {
        root.mixing = !root.mixing
        if (root.mixing) root.read()
        if (root.mixing && root.lit) hue.slider.forceActiveFocus(); else root.done()
    }
    // The three figures are kept apart from the colour: one without strength has no hue to come back to.
    property real h: 0
    property real s: 0
    property real l: 0
    function read(): void {
        const c = root.shown
        if (c.hslSaturation > 0.01) root.h = Math.max(0, c.hslHue)
        root.s = c.hslSaturation
        root.l = c.hslLightness
    }
    function mix(): void { root.picked(String(Qt.hsla(root.h, root.s, root.l, 1)).slice(0, 7)) }

    Accessible.role: Accessible.List
    Accessible.name: root.name

    Row {
        height: Tui.ch
        // Most rows are as the look has them: that is said in plain ink, and it is a key once there is something to go back from.
        THand {
            id: plain
            readonly property bool on: root.value.length === 0
            width: Math.max(9, words.say.length + 1) * Tui.cw
            height: Tui.ch
            Accessible.role: Accessible.RadioButton
            Accessible.name: words.say
            Accessible.checked: plain.on
            onClicked: { root.pointed(); root.picked("") }
            Rectangle { anchors.fill: parent; anchors.rightMargin: Tui.cw; color: plain.over && !plain.on ? Tui.hover : "transparent" }
            TText { id: words; elide: Text.ElideNone; label: true; say: Translation.tr("Default"); color: plain.on ? (root.lit ? Tui.accent : Tui.fg) : plain.over ? Tui.fg : Tui.dim; font.bold: plain.on && root.lit }
        }
        Repeater {
            model: root.names
            THand {
                id: tile
                required property var modelData
                readonly property bool on: root.value === tile.modelData[0]
                readonly property color paint: Tui.tint(tile.modelData[0], Tui.fg)
                width: root.swatch * Tui.cw
                height: Tui.ch
                Accessible.role: Accessible.RadioButton
                Accessible.name: Translation.tr(tile.modelData[1])
                Accessible.checked: tile.on
                onClicked: { root.pointed(); root.picked(tile.modelData[0]) }
                Rectangle { anchors.fill: parent; anchors.topMargin: tile.on || tile.over ? 0 : Math.round(Tui.ch * 0.2); anchors.bottomMargin: anchors.topMargin; color: tile.paint }
                TText { visible: tile.on; anchors.horizontalCenter: parent.horizontalCenter; elide: Text.ElideNone; say: "x"; font.bold: true; font.underline: root.lit; color: Tui.inkOn(tile.paint) }
            }
        }
        Item { width: Tui.cw; height: 1 }
        // One of your own: its colour, and it written out.
        THand {
            id: mine
            width: Tui.cw * 3
            height: Tui.ch
            Accessible.role: Accessible.Button
            Accessible.name: Translation.tr("Mix")
            onClicked: { root.pointed(); root.use() }
            Rectangle { anchors.fill: parent; anchors.topMargin: mine.over || root.mixing ? 0 : Math.round(Tui.ch * 0.2); anchors.bottomMargin: anchors.topMargin; color: root.shown }
            TText { visible: root.custom; anchors.horizontalCenter: parent.horizontalCenter; elide: Text.ElideNone; say: "x"; font.bold: true; color: Tui.inkOn(root.shown) }
        }
        Item { width: Tui.cw; height: 1 }
        Item {
            width: Tui.cw * 8
            height: Tui.ch
            Rectangle { y: Tui.ch - 1; width: parent.width; height: 1; color: line.input.activeFocus ? Tui.accent : Tui.line }
            TField {
                id: line
                width: parent.width
                prompt: ""
                raw: true
                name: root.name
                text: root.custom ? root.value : ""
                placeholder: String(root.shown).slice(0, 7)
                input.maximumLength: 7
                input.activeFocusOnTab: false
                input.onActiveFocusChanged: if (input.activeFocus) root.pointed(); else line.keep()
                onEntered: { line.keep(); root.done() }
                Keys.onEscapePressed: { line.back(); root.done() }
                function back(): void { line.text = Qt.binding(() => root.custom ? root.value : "") }
                function keep(): void {
                    const asked = line.text.trim().replace("#", "")
                    if (/^[0-9a-f]{6}$/i.test(asked) && "#" + asked.toLowerCase() !== root.value) root.picked("#" + asked.toLowerCase())
                    line.back()
                }
            }
        }
        // The square of your own does the same, so a narrow row goes without the word.
        TButton { visible: root.width >= plain.width + (root.names.length * root.swatch + 13) * Tui.cw + implicitWidth; plain: true; focusable: false; label: Translation.tr("Mix"); on: root.mixing; onClicked: { root.pointed(); root.use() } }
    }
    component Figure: Item {
        id: figure
        property string word: ""
        property real of: 0
        property real most: 1
        property alias slider: slider
        property Item before: null
        property Item after: null
        signal turned(real value)
        visible: root.mixing
        width: root.width
        height: Tui.ch
        focus: true
        TText { label: true; say: figure.word; color: slider.activeFocus ? Tui.accent : Tui.soft }
        TSlider {
            id: slider
            focus: true
            x: Tui.cw * 13
            width: Tui.cw * 24
            from: 0
            to: figure.most
            stepSize: 1
            value: Math.round(figure.of * figure.most)
            name: figure.word
            fillColor: root.shown
            onMoved: value => figure.turned(value / figure.most)
            Keys.onUpPressed: event => { if (figure.before) figure.before.slider.forceActiveFocus(); else event.accepted = false }
            Keys.onDownPressed: event => { if (figure.after) figure.after.slider.forceActiveFocus(); else event.accepted = false }
            Keys.onEscapePressed: root.use()
            Keys.onReturnPressed: root.use()
        }
        TText { x: Tui.cw * 38; say: Math.round(figure.of * figure.most) + (figure.most === 360 ? "°" : "%"); color: Tui.soft }
    }
    Figure { id: hue; word: Translation.tr("Hue"); most: 360; of: root.h; after: strength; onTurned: value => { root.h = value; if (root.s < 0.05) root.s = 0.6; root.mix() } }
    Figure { id: strength; word: Translation.tr("Saturation"); most: 100; of: root.s; before: hue; after: light; onTurned: value => { root.s = value; root.mix() } }
    Figure { id: light; word: Translation.tr("Lightness"); most: 100; of: root.l; before: strength; onTurned: value => { root.l = value; root.mix() } }
    Row {
        visible: root.mixing
        height: Tui.ch
        TText { width: Tui.cw * 13; label: true; say: Translation.tr("Wallpaper"); color: Tui.soft }
        Repeater {
            model: root.mixing ? Array.from({ length: 16 }, (_, i) => String(Tui.term(i, Tui.sixteen[i])).slice(0, 7)).filter((tone, i, all) => all.indexOf(tone) === i) : []
            THand {
                id: sample
                required property string modelData
                width: Tui.cw * 2
                height: Tui.ch
                Accessible.role: Accessible.Button
                Accessible.name: sample.modelData
                onClicked: { root.pointed(); root.picked(sample.modelData); root.read() }
                Rectangle { anchors.fill: parent; anchors.topMargin: sample.over ? 0 : Math.round(Tui.ch * 0.2); anchors.bottomMargin: anchors.topMargin; color: sample.modelData }
            }
        }
    }
}
