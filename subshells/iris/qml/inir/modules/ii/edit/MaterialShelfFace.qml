pragma ComponentBehavior: Bound

import QtQuick
import inir
import inir.services
import inir.modules.common
import inir.modules.common.widgets
import inir.modules.common.functions
import inir.modules.shared.background.widgets

// Material's face on the shared widget gallery: its surfaces and type, a search field, filter chips for the kinds of
// widget, the pages beside the gallery; widgets are found by the start of a word in their name, keywords or kind.
QtObject {
    id: face

    readonly property real d: 1
    readonly property color ink: Appearance.colors.colOnLayer1
    readonly property color subtext: Appearance.colors.colSubtext
    readonly property color muted: ColorUtils.applyAlpha(Appearance.colors.colSubtext, 0.7)
    readonly property color accent: Appearance.colors.colPrimary
    readonly property color inkOnAccent: Appearance.colors.colOnPrimary
    readonly property color fillQuiet: SettingsMaterialPreset.tileColor
    readonly property color fillActive: SettingsMaterialPreset.tileHoverColor
    readonly property color fillOn: Appearance.colors.colSecondaryContainer
    readonly property color raised: SettingsMaterialPreset.controlColor
    readonly property color hairline: Appearance.colors.colOutlineVariant
    readonly property color hairlineStrong: Appearance.colors.colOutline
    readonly property color danger: Appearance.colors.colError
    readonly property string fontMain: Appearance.font.family.main
    readonly property real typeMeta: Appearance.font.pixelSize.smaller
    readonly property real typeBody: Appearance.font.pixelSize.small
    readonly property real plateRadius: Appearance.rounding.normal
    readonly property var morphCurve: Appearance.animation.elementMove.bezierCurve
    readonly property int feedbackEasing: Easing.OutCubic
    function duration(ms: int): int { return Appearance.animationsEnabled ? ms : 0 }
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

    property string outputName: ""
    readonly property var pages: [
        { value: "widgets", label: Translation.tr("Widgets"), glyph: "widgets" },
        { value: "look", label: Translation.tr("Look"), glyph: "format_paint" },
        { value: "style", label: Translation.tr("Style"), glyph: "palette" },
        { value: "presets", label: Translation.tr("Presets"), glyph: "bookmarks" }
    ]
    function pageOf(page: string): Component { return page === "look" ? face.lookPage : page === "style" ? face.stylePage : null }
    readonly property Component lookPage: Component { MaterialEditLook {} }
    readonly property Component stylePage: Component { MaterialEditStyle {} }

    readonly property Component head: Component {
        Item {
            id: head
            property var shelf: null
            readonly property bool onWidgets: head.shelf?.onWidgets ?? true
            implicitHeight: head.onWidgets ? (chips.visible ? chips.y + chips.height : tools.height) : 0
            visible: head.onWidgets
            function focusSearch(): void { searchInput.forceActiveFocus() }
            function dropSearch(): void { searchInput.focus = false }

            // M3 filter chips: the chosen one tonal with a check, the rest outlined.
            component Chip: RippleButton {
                id: chip
                property string label
                property bool chosen: false
                implicitHeight: 28
                implicitWidth: chipLabel.implicitWidth + (chip.chosen ? 32 : 18)
                buttonRadius: Appearance.rounding.small
                colBackground: chip.chosen ? Appearance.colors.colSecondaryContainer : "transparent"
                colBackgroundHover: chip.chosen ? Appearance.colors.colSecondaryContainerHover : Appearance.colors.colLayer2Hover
                colRipple: chip.chosen ? Appearance.colors.colSecondaryContainerActive : Appearance.colors.colLayer2Active
                Behavior on implicitWidth { NumberAnimation { duration: face.duration(200); easing.type: Easing.BezierSpline; easing.bezierCurve: Appearance.animationCurves.expressiveFastSpatial } }
                Accessible.name: chip.label
                contentItem: Item {
                    Rectangle {
                        anchors.fill: parent
                        radius: Appearance.rounding.small
                        color: "transparent"
                        border.width: chip.chosen ? 0 : 1
                        border.color: Appearance.colors.colOutlineVariant
                    }
                    Row {
                        anchors.centerIn: parent
                        spacing: 4
                        MaterialSymbol {
                            anchors.verticalCenter: parent.verticalCenter
                            visible: chip.chosen
                            text: "check"
                            iconSize: 15
                            color: Appearance.colors.colOnSecondaryContainer
                        }
                        StyledText {
                            id: chipLabel
                            anchors.verticalCenter: parent.verticalCenter
                            text: chip.label
                            font.pixelSize: Appearance.font.pixelSize.smaller
                            font.weight: Font.Medium
                            color: chip.chosen ? Appearance.colors.colOnSecondaryContainer : Appearance.colors.colOnLayer1
                        }
                    }
                }
            }
            // They wrap, so every kind shows whole; a search looks through all of them.
            Flow {
                id: chips
                y: tools.height + 10
                width: head.width
                spacing: 4
                visible: (head.shelf?.query.length ?? 0) === 0 && (head.shelf?.categories?.length ?? 0) > 2
                Repeater {
                    model: head.shelf?.categories ?? []
                    delegate: Chip {
                        required property var modelData
                        label: modelData.label
                        chosen: head.shelf?.category === modelData.value
                        onClicked: head.shelf.pick(modelData.value)
                    }
                }
            }

            Item {
                id: tools
                width: head.width
                height: 40
            }
            Rectangle {
                id: searchBox
                anchors.left: parent.left
                anchors.right: barKey.left
                anchors.rightMargin: 6
                height: tools.height
                radius: Appearance.rounding.full
                color: SettingsMaterialPreset.tileColor
                border.width: searchInput.activeFocus ? 2 : 0
                border.color: Appearance.colors.colPrimary
                MaterialSymbol {
                    id: searchGlyph
                    anchors.left: parent.left
                    anchors.leftMargin: 14
                    anchors.verticalCenter: parent.verticalCenter
                    text: "search"
                    iconSize: 18
                    color: Appearance.colors.colSubtext
                }
                TextInput {
                    cursorDelegate: TextCursor {}
                    id: searchInput
                    anchors.left: searchGlyph.right
                    anchors.leftMargin: 6
                    anchors.right: parent.right
                    anchors.rightMargin: 12
                    anchors.verticalCenter: parent.verticalCenter
                    text: GlobalStates.widgetSearchText
                    onTextEdited: GlobalStates.widgetSearchText = searchInput.text
                    onActiveFocusChanged: if (head.shelf) head.shelf.searchFocused = searchInput.activeFocus
                    color: Appearance.colors.colOnLayer2
                    selectionColor: Appearance.colors.colPrimaryContainer
                    selectedTextColor: Appearance.colors.colOnPrimaryContainer
                    font.family: Appearance.font.family.main
                    font.pixelSize: Appearance.font.pixelSize.smaller
                    clip: true
                    Accessible.name: Translation.tr("Search widgets")
                    Keys.onPressed: event => {
                        if (event.key === Qt.Key_Down || (event.key === Qt.Key_Tab && !(event.modifiers & Qt.ShiftModifier))) head.shelf.move(1)
                        else if (event.key === Qt.Key_Up || event.key === Qt.Key_Backtab) head.shelf.move(-1)
                        else if (event.key === Qt.Key_Return || event.key === Qt.Key_Enter) head.shelf.takeHighlighted()
                        else if (event.key === Qt.Key_Escape) head.shelf.escapeSearch()
                        else return
                        event.accepted = true
                    }
                    StyledText {
                        anchors.verticalCenter: parent.verticalCenter
                        visible: searchInput.text.length === 0 && !searchInput.inputMethodComposing
                        text: Translation.tr("Search widgets")
                        color: Appearance.colors.colSubtext
                        font.pixelSize: Appearance.font.pixelSize.smaller
                    }
                }
                TapHandler { onTapped: searchInput.forceActiveFocus() }
                HoverHandler { cursorShape: Qt.IBeamCursor }
            }

            component ToolKey: RippleButton {
                id: toolKey
                property string glyph
                property string name
                implicitWidth: 36
                implicitHeight: 36
                buttonRadius: Appearance.rounding.full
                colBackground: "transparent"
                colBackgroundHover: Appearance.colors.colLayer2Hover
                Accessible.name: toolKey.name
                contentItem: MaterialSymbol {
                    anchors.centerIn: parent
                    text: toolKey.glyph
                    iconSize: 19
                    color: Appearance.colors.colOnLayer1
                }
                StyledToolTip { text: toolKey.name }
            }
            ToolKey {
                id: barKey
                anchors.right: settingsKey.left
                anchors.verticalCenter: tools.verticalCenter
                glyph: "dashboard_customize"
                name: Translation.tr("Bar and dock")
                onClicked: {
                    GlobalStates.setWidgetEditMode(false)
                    ShellEditSession.enter(face.outputName)
                }
            }
            // A Settings window would sit over the card: the mode ends with it.
            ToolKey {
                id: settingsKey
                anchors.right: parent.right
                anchors.verticalCenter: tools.verticalCenter
                glyph: "tune"
                name: Translation.tr("Widget settings")
                onClicked: { GlobalStates.setWidgetEditMode(false); GlobalStates.openSettingsAt("widgets") }
            }
        }
    }
}
