pragma ComponentBehavior: Bound

import QtQuick
import inir
import inir.services
import inir.modules.waffle.looks

QtObject {
    id: face

    readonly property real d: Lattice.scale
    readonly property color ink: Lattice.text
    readonly property color subtext: Lattice.textSecondary
    readonly property color muted: Lattice.textTertiary
    readonly property color accent: Lattice.accent
    readonly property color inkOnAccent: Lattice.accentInk
    readonly property color fillQuiet: Lattice.fill
    readonly property color fillActive: Lattice.fillHover
    readonly property color fillOn: Lattice.selected
    readonly property color raised: Lattice.layerHover
    readonly property color hairline: Lattice.strokeControl
    readonly property color hairlineStrong: Lattice.strokeSurface
    readonly property color danger: Lattice.critical
    readonly property string fontMain: Lattice.font
    readonly property real typeMeta: Lattice.caption
    readonly property real typeBody: Lattice.body
    readonly property real plateRadius: Lattice.radiusCard
    readonly property var morphCurve: [0.2, 0, 0, 1, 1, 1]
    readonly property int feedbackEasing: Easing.OutCubic

    function duration(ms: int): int { return Lattice.ms(ms) }
    function pressScale(s: real): real { return 1 }
    function weight(w: int): int { return w }

    function fold(text: string): string {
        return String(text ?? "").toLowerCase().normalize("NFD").replace(/[\u0300-\u036f]/g, "")
    }

    function prepare(entry: var): var {
        entry.folded = face.fold(entry.name)
        entry.tokens = face.fold([entry.name, entry.english, entry.words].join(" ")).split(/[^a-z0-9]+/).filter(t => t.length > 0)
        return entry
    }

    function score(query: string, entry: var): real {
        const words = face.fold(query).split(/\s+/).filter(w => w.length > 0)
        if (!words.length) return 0
        let sum = 0
        for (const word of words) {
            const points = entry.folded === word ? 5 : entry.folded.startsWith(word) ? 4
                : entry.tokens.some(t => t.startsWith(word)) ? 3
                : entry.tokens.some(t => t.includes(word)) ? 2 : 0
            if (!points) return 0
            sum += points
        }
        return sum / words.length
    }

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
                spacing: Lattice.space3

                LField {
                    id: search
                    width: parent.width
                    visible: head.shelf?.onWidgets ?? true
                    placeholder: Translation.tr("Search widgets")
                    glyph: "search"
                    clearable: true
                    navigates: true
                    value: GlobalStates.widgetSearchText
                    onEdited: text => GlobalStates.widgetSearchText = text
                    onEntered: head.shelf?.takeHighlighted()
                    onStepped: by => head.shelf?.move(by)
                    onEscaped: head.shelf?.escapeSearch()
                    onTypingChanged: if (head.shelf) head.shelf.searchFocused = typing
                }

                Grid {
                    width: parent.width
                    columns: 3
                    spacing: Lattice.space1
                    visible: (head.shelf?.onWidgets ?? false) && !(head.shelf?.query.length > 0)
                    Repeater {
                        model: head.shelf?.categories ?? []
                        delegate: LButton {
                            required property var modelData
                            width: Math.max(0, Math.floor((stack.width - Lattice.space1 * 2) / 3))
                            height: Lattice.controlHeight
                            kind: "subtle"
                            text: modelData.label
                            checkable: true
                            checked: head.shelf?.category === modelData.value
                            onClicked: head.shelf?.pick(modelData.value)
                        }
                    }
                }
            }
        }
    }
}
