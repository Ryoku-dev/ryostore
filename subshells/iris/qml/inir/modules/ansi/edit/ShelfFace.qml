pragma ComponentBehavior: Bound

import QtQuick
import inir
import inir.services
import inir.modules.shared.background.widgets
import inir.modules.ansi.style

// How ANSi dresses the shared gallery of widgets (WidgetShelf): its colours, its letters and its head.
QtObject {
    id: face

    readonly property real d: Tui.ch / 19
    readonly property color ink: Tui.fg
    readonly property color subtext: Tui.soft
    readonly property color muted: Tui.dim
    readonly property color accent: Tui.accent
    readonly property color inkOnAccent: Tui.inkOnAccent
    readonly property color fillQuiet: Qt.alpha(Tui.fg, 0.04)
    readonly property color fillActive: Tui.cursorRow
    readonly property color fillOn: Qt.alpha(Tui.accent, 0.1)
    readonly property color raised: Tui.bg
    readonly property color hairline: Tui.line
    readonly property color hairlineStrong: Tui.dim
    readonly property color danger: Tui.red
    readonly property string fontMain: Tui.fontFamily
    readonly property real typeMeta: Tui.fontSize
    readonly property real typeBody: Tui.fontSize
    readonly property real plateRadius: 0
    readonly property real discRadius: 0
    // Signs in letters; a widget nobody has seen yet stands by the first one of its name.
    readonly property Component mark: Component {
        Item {
            readonly property var sign: parent
            readonly property bool big: (sign?.name ?? "").length > 0
            implicitWidth: big ? letter.width : word.implicitWidth
            implicitHeight: big ? letter.height : word.implicitHeight
            TBig { id: letter; visible: parent.big; text: visible ? String(parent.sign?.name ?? "").slice(0, 1) : ""; tone: Tui.dim }
            TText { id: word; visible: !parent.big; say: ({ check: "x", add: "+", edit: "~", close: "x", "delete": "x" })[parent.sign?.symbol] ?? "·"; color: parent.sign?.ink ?? Tui.fg; font.bold: true }
        }
    }
    readonly property var morphCurve: [0.2, 0, 0, 1, 1, 1]
    readonly property int feedbackEasing: Easing.OutCubic
    function duration(ms: int): int { return Tui.ms(ms) }
    function pressScale(value: real): real { return 1 }
    function weight(value: int): int { return value >= Font.DemiBold ? Font.Bold : Font.Normal }

    function nameOf(key: string): string { return Tui.say(DesktopWidgetRegistry.has(key) ? Translation.tr(DesktopWidgetRegistry.nameOf(key)) : key) }
    function fold(text: string): string { return String(text ?? "").toLowerCase().normalize("NFD").replace(/[\u0300-\u036f]/g, "") }
    function entry(key: string, name: string, english: string, category: string, glyph: string, tint: var, words: string): var {
        return { key, name, english, category, glyph, tint, words, folded: face.fold(name + " " + english),
            tokens: face.fold([name, english, words].join(" ")).split(/[^a-z0-9]+/).filter(token => token.length > 0) }
    }
    readonly property var entries: DesktopWidgetRegistry.entriesFor(Plugins.active).map(item => {
        const key = item.key, category = DesktopWidgetRegistry.categoryOf(key)
        return face.entry(key, face.nameOf(key), DesktopWidgetRegistry.nameOf(key), category, DesktopWidgetRegistry.glyph(key), DesktopWidgetRegistry.tint(key),
            [key, DesktopWidgetRegistry.keywordsOf(key), face.shelf?.categoryNames[category] ?? "", category].join(" "))
    }).concat((CustomWidgets.ready ? CustomWidgets.widgets : []).map(custom => face.entry("custom." + custom.id, Tui.say(custom.name), custom.name,
        DesktopWidgetRegistry.customCategory(custom), custom.icon || "widgets", DesktopWidgetRegistry.customTint, DesktopWidgetRegistry.customWords(custom))))
    function score(query: string, entry: var): real {
        const words = face.fold(query).split(/[^a-z0-9]+/).filter(word => word.length > 0)
        const marks = words.map(word => entry.folded.startsWith(word) ? 3 : entry.tokens.some(token => token.startsWith(word)) ? 2 : entry.folded.includes(word) ? 1 : 0)
        return marks.length === 0 || marks.includes(0) ? 0 : marks.reduce((sum, mark) => sum + mark, 0) / marks.length
    }

    property var shelf: null
    function pageOf(page: string): Component { return null }
    readonly property Component head: Component {
        Item {
            id: head
            property var shelf: null
            implicitHeight: head.shelf?.onWidgets ? Tui.ch * 2 + aisles.height : 0
            function focusSearch(): void { head.shelf?.goTo("widgets"); search.take() }
            function dropSearch(): void { aisles.forceActiveFocus() }
            TField {
                id: search
                width: parent.width
                visible: head.shelf?.onWidgets ?? false
                focus: false
                prompt: "/ "
                placeholder: Translation.tr("Search widgets")
                text: GlobalStates.widgetSearchText
                input.activeFocusOnTab: true
                onEdited: text => GlobalStates.widgetSearchText = text
                input.onActiveFocusChanged: if (head.shelf) head.shelf.searchFocused = search.input.activeFocus
                onStepped: by => head.shelf?.move(by * (head.shelf?.columns ?? 1))
                Keys.onLeftPressed: head.shelf?.move(-1)
                Keys.onRightPressed: head.shelf?.move(1)
                onEntered: head.shelf?.takeHighlighted()
            }
            TSegmented {
                id: aisles
                y: Tui.ch + Math.round(Tui.ch / 2)
                width: parent.width
                visible: (head.shelf?.onWidgets ?? false)
                wraps: true
                enabled: !(head.shelf?.query.length > 0)
                opacity: enabled ? 1 : 0.4
                options: head.shelf?.categories ?? []
                current: head.shelf?.category
                accessibleName: Translation.tr("Categories")
                onPicked: value => head.shelf?.pick(value)
                Keys.onDownPressed: search.take()
            }
        }
    }
}
