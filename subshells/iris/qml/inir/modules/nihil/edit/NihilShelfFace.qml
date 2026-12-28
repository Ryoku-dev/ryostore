pragma ComponentBehavior: Bound

import QtQuick
import inir
import inir.services
import inir.modules.common
import inir.modules.shared.background.widgets
import inir.modules.nihil.style

QtObject {
    id: face

    readonly property real d: NihilStyle.scale
    readonly property color ink: NihilStyle.text
    readonly property color subtext: NihilStyle.textSecondary
    readonly property color muted: NihilStyle.textTertiary
    readonly property color accent: NihilStyle.accent
    readonly property color inkOnAccent: NihilStyle.accentText
    readonly property color fillQuiet: NihilStyle.fill
    readonly property color fillActive: NihilStyle.fillHover
    readonly property color fillOn: NihilStyle.fillPressed
    readonly property color raised: NihilStyle.fillPressed
    readonly property color hairline: NihilStyle.border
    readonly property color hairlineStrong: NihilStyle.outline
    readonly property color danger: NihilStyle.danger
    readonly property string fontMain: NihilStyle.fontFamily
    readonly property real typeMeta: NihilStyle.textCaption
    readonly property real typeBody: NihilStyle.textSmall
    readonly property real plateRadius: NihilStyle.radiusCard
    readonly property var morphCurve: [0.2, 0, 0, 1, 1, 1]
    readonly property int feedbackEasing: Easing.OutCubic
    function duration(ms: int): int { return NihilStyle.ms(ms) }
    function pressScale(s: real): real { return s }
    function weight(w: int): int { return w }

    function nameOf(key: string): string { return DesktopWidgetRegistry.has(key) ? Translation.tr(DesktopWidgetRegistry.nameOf(key)) : key }

    function fold(text: string): string { return String(text ?? "").toLowerCase().normalize("NFD").replace(/[̀-ͯ]/g, "") }
    function prepare(entry: var): var {
        entry.folded = face.fold(entry.name + " " + entry.english)
        entry.tokens = face.fold([entry.name, entry.english, entry.words].join(" ")).split(/[^a-z0-9]+/).filter(t => t.length > 0)
        return entry
    }
    function score(query: string, entry: var): real {
        const words = face.fold(query).split(/[^a-z0-9]+/).filter(w => w.length > 0)
        if (words.length === 0) return 0
        let sum = 0
        for (const word of words) {
            let best = 0
            if (entry.folded.startsWith(word)) best = 3
            else if (entry.tokens.some(t => t.startsWith(word))) best = 2
            else if (entry.folded.indexOf(word) >= 0) best = 1
            if (best === 0) return 0
            sum += best
        }
        return sum / words.length
    }

    readonly property var pages: [
        { value: "widgets", label: Translation.tr("Widgets") },
        { value: "look", label: Translation.tr("Style") },
        { value: "presets", label: Translation.tr("Presets") }
    ]
    property var shelf: null
    function pageOf(page: string): Component { return page === "look" ? lookPage : null }
    readonly property Component lookPage: Component { NihilEditLook {} }

    readonly property Component head: Component {
        Item {
            id: head
            property var shelf: null
            implicitHeight: stack.implicitHeight
            function focusSearch(): void {
                head.shelf?.goTo("widgets")
                search.take()
            }
            function dropSearch(): void { head.forceActiveFocus() }

            Column {
                id: stack
                width: parent.width
                spacing: NihilStyle.s(10)
                NField {
                    id: search
                    width: parent.width
                    visible: head.shelf?.onWidgets ?? true
                    glyph: "search"
                    clearable: true
                    placeholder: Translation.tr("Search widgets")
                    value: GlobalStates.widgetSearchText
                    onEdited: text => GlobalStates.widgetSearchText = text
                    onTypingChanged: if (head.shelf) head.shelf.searchFocused = search.typing
                    onStepped: by => head.shelf?.move(by)
                    onEntered: head.shelf?.takeHighlighted()
                    Keys.onEscapePressed: head.shelf?.escapeSearch()
                    Accessible.name: Translation.tr("Search widgets")
                }
                Flow {
                    width: parent.width
                    spacing: NihilStyle.s(4)
                    visible: (head.shelf?.onWidgets ?? false) && !(head.shelf?.query.length > 0)
                    Repeater {
                        model: head.shelf?.categories ?? []
                        delegate: NButton {
                            required property var modelData
                            label: modelData.label
                            implicitHeight: NihilStyle.s(30)
                            radius: height / 2
                            tone: "transparent"
                            highlighted: head.shelf?.category === modelData.value
                            onClicked: head.shelf?.pick(modelData.value)
                        }
                    }
                }
            }
        }
    }
}
