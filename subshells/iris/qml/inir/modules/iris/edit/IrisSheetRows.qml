pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Layouts
import QtQuick.Templates as T
import Quickshell
import inir
import inir.services
import inir.modules.common
import inir.modules.common.widgets
import inir.modules.shared.background.widgets
import inir.modules.iris.settings
import inir.modules.iris.widgets.sheet
import inir.modules.iris.prism.core
import inir.modules.iris.prism.controls
import inir.modules.iris.prism.parts

// A widget's rows from its manifest as lines of Prism's chart in the edit sheet (the host numbers them after its own):
// a switch is the ON/OFF pill, a level the white-fill pill with its figure, a choice the segmented pill (past four, or
// past its room, it folds and lays its chips under the line, or hands them to `fold` where there is no room under it),
// words a field (`wide` puts it below its label), an action the whole line with its arrow. A kind the chart has no
// control for (a list of pieces) is drawn by Settings' own row. A spec's `caption` is said under its name.
ColumnLayout {
    id: root

    property var specs: []
    property int firstNumber: 1
    property bool optionPage: false
    property string heading: ""
    property string outputName: ""
    function localRow(spec: var): bool { return !!spec.batchKey || (!!spec.widget && root.outputName.length > 0) }
    function read(spec: var): var {
        return root.localRow(spec) ? DesktopWidgetOptions.read(spec, root.outputName) : IrisOptions.currentValue(spec)
    }
    function track(spec: var): void {
        if (root.optionPage) DesktopEditHistory.trackBasePaths(spec.bundle ?? (spec.path ? [spec.path] : []))
    }
    function commit(spec: var, value: var): void {
        if (root.localRow(spec)) DesktopWidgetOptions.write(spec, value, root.outputName)
        else {
            root.track(spec)
            IrisOptions.commit(spec, value)
        }
    }
    // Set by a host with no room under a line (the edit shelf): a folded choice's chips open there instead.
    property var fold: null
    readonly property var lines: {
        Config.revision
        const shown = root.specs.filter(spec => spec.batchKey || (root.localRow(spec) ? spec.showIf(root.outputName) : IrisOptions.shown(spec)))
        return shown.map((spec, i) => Object.assign({ modelKey: String(spec.path ?? spec.label), number: root.firstNumber + i,
            last: i === shown.length - 1 }, spec))
    }
    readonly property var drawn: ["switch", "choice", "range", "text", "action"]
    Layout.fillWidth: true
    spacing: 0

    component ColorButton: T.Button {
        id: button
        implicitWidth: implicitContentWidth + 2 * horizontalPadding
        implicitHeight: PrismTheme.dp(32)
        horizontalPadding: PrismTheme.dp(12)
        hoverEnabled: true
        background: PrismKey {
            hovered: button.hovered || button.visualFocus
            down: button.down
        }
        contentItem: PrismText {
            text: button.text
            horizontalAlignment: Text.AlignHCenter
            verticalAlignment: Text.AlignVCenter
            font.pixelSize: PrismTheme.small
            font.weight: Font.DemiBold
        }
    }

    Repeater {
        model: ScriptModel { objectProp: "modelKey"; values: root.lines }
        delegate: Loader {
            id: slot
            required property var modelData
            Layout.fillWidth: true
            sourceComponent: !root.drawn.includes(slot.modelData.kind) || (root.optionPage && ["design", "material"].includes(slot.modelData.cards)) ? settingKind : lineKind

            Component {
                id: settingKind
                IrisSetting {
                    spec: slot.modelData
                    last: slot.modelData.last
                    desktopEditor: root.optionPage
                    heading: root.heading
                }
            }
            Component {
                id: lineKind
                SheetLine {
                    id: line
                    readonly property var spec: slot.modelData
                    readonly property bool widgetRow: root.localRow(line.spec)
                    readonly property string optionId: line.widgetRow ? DesktopWidgetOptions.optionId(line.spec, root.outputName) : ""
                    readonly property var value: {
                        Config.revision
                        return root.read(line.spec)
                    }
                    readonly property bool mixed: !!line.spec.batchKey && line.value === undefined
                    readonly property bool livePath: String(line.spec.path ?? "").length > 0 && !line.spec.bundle
                    readonly property bool wideText: line.spec.kind === "text" && line.spec.wide === true
                    readonly property bool colorPicker: line.spec.kind === "text" && line.spec.colorPicker === true
                    readonly property bool available: !line.spec.locked || !line.spec.locked()
                    readonly property bool islandFaces: root.optionPage && line.spec.cards === "island"
                    readonly property bool moded: line.spec.kind === "choice" && IrisOptions.moded(line.spec, IrisOptions.choicesOf(line.spec))
                    property bool open: false
                    number: root.optionPage ? 0 : line.spec.number
                    label: Translation.tr(String(line.spec.label ?? ""))
                    readonly property bool coloured: line.spec.kind === "choice" && (line.spec.choices?.[0]?.colour ?? "").length > 0
                    detail: {
                        Config.revision
                        if (line.mixed && line.spec.kind !== "range") return Translation.tr("Mixed")
                        if (line.spec.picks) return DesktopWidgetOptions.captionOf(line.spec, root.outputName)
                        if (!line.available && line.spec.note) return String(line.spec.note() ?? "")
                        if (line.spec.caption) return Translation.tr(String(line.spec.caption))
                        if (root.optionPage && line.spec.description) return Translation.tr(String(line.spec.description))
                        return line.widgetRow && Quickshell.screens.length > 1 && !DesktopWidgetOptions.instanceOption(line.spec)
                            ? Translation.tr("All monitors") : ""
                    }
                    onRestore: {
                        if (line.widgetRow) DesktopEditHistory.revertOption(line.optionId)
                        else if (line.available) {
                            root.track(line.spec)
                            IrisOptions.restore([line.spec])
                        }
                    }
                    tappable: line.available && line.spec.kind === "action"
                    glyph: line.spec.kind === "action" ? "arrow_forward" : ""
                    onTapped: line.spec.picks ? DesktopWidgetOptions.pick(line.spec, root.outputName) : line.spec.run?.()
                    changed: line.available && (line.widgetRow ? DesktopEditHistory.optionChanged(line.optionId) : IrisOptions.modified(line.spec))
                    rule: !line.wideText && (!line.spec.last || line.open)
                    Loader {
                        id: kind
                        active: line.spec.kind !== "action" && !line.wideText && !line.islandFaces && !line.moded
                        enabled: line.available
                        opacity: enabled ? 1 : 0.42
                        sourceComponent: line.spec.kind === "switch" ? switchKind : line.spec.kind === "range" ? rangeKind
                            : line.colorPicker ? pickerKind : line.spec.kind === "text" ? textKind : line.coloured ? colourKind : choiceKind
                    }
                    under: Loader {
                        active: line.islandFaces || line.moded || line.wideText || (line.open && (kind.item?.folded ?? false))
                        visible: active
                        enabled: line.available
                        width: parent?.width ?? 0
                        sourceComponent: line.islandFaces ? islandKind : line.moded ? modesKind : line.wideText ? textKind : line.coloured ? swatchesUnder : chipsUnder
                    }
                    Component {
                        id: modesKind
                        PrismModes {
                            choices: IrisOptions.choicesOf(line.spec)
                            current: line.value
                            wide: line.spec.wide === true
                            path: String(line.spec.path ?? "")
                            onPicked: value => root.commit(line.spec, value)
                        }
                    }
                    Component {
                        id: islandKind
                        PrismIslandFaces {
                            choices: IrisOptions.choicesOf(line.spec)
                            current: line.value
                            compact: true
                            onPicked: value => root.commit(line.spec, value)
                        }
                    }
                    Component {
                        id: chipsUnder
                        PrismChips {
                            choices: IrisOptions.choicesOf(line.spec)
                            current: line.value
                            onPicked: value => root.commit(line.spec, value)
                        }
                    }
                    Component {
                        id: swatchesUnder
                        PrismSwatches {
                            chart: true
                            choices: line.spec.choices
                            current: line.value
                            onPicked: value => root.commit(line.spec, value)
                        }
                    }
                    // A colour: the one in use as a disc with its name; its swatches open under the line.
                    Component {
                        id: colourKind
                        Item {
                            id: ink
                            readonly property bool folded: true
                            readonly property var chosen: line.spec.choices.find(choice => String(choice.value).toLowerCase() === String(line.value).toLowerCase()) ?? null
                            implicitWidth: disc.width + PrismTheme.dp(8) + named.implicitWidth
                            implicitHeight: PrismTheme.dp(32)
                            Rectangle {
                                id: disc
                                anchors.verticalCenter: parent.verticalCenter
                                width: PrismTheme.dp(22)
                                height: width
                                radius: width / 2
                                color: String(line.value ?? "").length > 0 ? String(line.value) : "transparent"
                                border.width: 1
                                border.color: Qt.alpha(PrismTheme.ink, 0.28)
                            }
                            PrismText {
                                id: named
                                anchors.left: disc.right
                                anchors.leftMargin: PrismTheme.dp(8)
                                anchors.verticalCenter: parent.verticalCenter
                                text: ink.chosen ? Translation.tr(String(ink.chosen.label)) : String(line.value ?? "")
                                color: PrismTheme.ink2
                                font.pixelSize: PrismTheme.small
                            }
                            HoverHandler { cursorShape: Qt.PointingHandCursor }
                            TapHandler { onTapped: line.open = !line.open }
                        }
                    }

                    Component {
                        id: switchKind
                        PrismSwitch {
                            Accessible.name: line.label
                            checked: line.spec.invert ? !line.value : Boolean(line.value)
                            onToggled: value => root.commit(line.spec, line.spec.invert ? !value : value)
                        }
                    }
                    Component {
                        id: choiceKind
                        PrismChoice {
                            Accessible.name: line.label
                            choices: IrisOptions.choicesOf(line.spec)
                            current: line.value
                            room: PrismTheme.dp(196)
                            open: line.open
                            onPicked: value => root.commit(line.spec, value)
                            onToggleOpen: {
                                if (root.fold) root.fold(line.spec)
                                else line.open = !line.open
                            }
                        }
                    }
                    Component {
                        id: rangeKind
                        PrismSlider {
                            wheelEnabled: false
                            id: level
                            Accessible.name: line.label
                            implicitWidth: PrismTheme.dp(150)
                            from: Number(line.spec.min ?? 0)
                            to: Number(line.spec.max ?? 100)
                            stepSize: Number(line.spec.step ?? 1)
                            value: Number(line.value ?? line.spec.fallback ?? 0)
                            glyph: String(line.spec.glyph ?? "")
                            label: line.mixed && !level.held ? Translation.tr("Mixed") : IrisOptions.rangeText(line.spec, level.live)
                            // A widget's own option is also previewed on the widget itself: its keys may live in the
                            // screen's record, where a Config preview does not reach it.
                            readonly property var drawer: {
                                const widget = DesktopEditStage.inspected?.widget ?? null
                                return line.spec.widget && widget?.configEntryName === line.spec.widget ? widget : null
                            }
                            onMoved: value => {
                                if (!line.livePath || line.spec.batchKey) return
                                if (line.widgetRow) {
                                    if (DesktopWidgetOptions.instanceOption(line.spec))
                                        level.drawer?.previewValue(String(line.spec.key), value)
                                } else {
                                    root.track(line.spec)
                                    IrisOptions.hold(line.spec)
                                    Config.previewNestedValue(line.spec.path, value)
                                }
                            }
                            onCommitted: value => {
                                const drawer = level.drawer
                                root.commit(line.spec, value)
                                drawer?.settlePreview()
                            }
                        }
                    }
                    Component {
                        id: pickerKind
                        Row {
                            id: pickerRow
                            readonly property string hex: String(line.value ?? "").trim()
                            readonly property bool custom: /^#[0-9a-f]{6}$/i.test(pickerRow.hex)
                            spacing: PrismTheme.dp(6)

                            ColorButton {
                                id: pick
                                text: pickerRow.custom ? Translation.tr("Edit") : Translation.tr("Choose")
                                Accessible.name: line.label + ": " + pick.text
                                // The edit layer can retain key focus under the chooser. Cancel it before the
                                // editor's Escape shortcut clears the whole widget selection.
                                Keys.onShortcutOverride: event => {
                                    if (dialog.visible && event.key === Qt.Key_Escape) event.accepted = true
                                }
                                Keys.onEscapePressed: event => {
                                    if (dialog.visible) dialog.close()
                                    else event.accepted = false
                                }
                                onClicked: {
                                    dialog.selectedColor = pickerRow.custom ? Qt.color(pickerRow.hex) : PrismTheme.accent
                                    dialog.open()
                                }
                                contentItem: Row {
                                    spacing: PrismTheme.dp(6)
                                    Rectangle {
                                        visible: pickerRow.custom
                                        anchors.verticalCenter: parent.verticalCenter
                                        width: PrismTheme.dp(14)
                                        height: width
                                        radius: width / 2
                                        color: pickerRow.custom ? Qt.color(pickerRow.hex) : "transparent"
                                        border.width: 1
                                        border.color: PrismTheme.line
                                    }
                                    PrismGlyph {
                                        visible: !pickerRow.custom
                                        anchors.verticalCenter: parent.verticalCenter
                                        text: "palette"
                                        iconSize: PrismTheme.dp(16)
                                        color: PrismTheme.ink2
                                    }
                                    PrismText {
                                        anchors.verticalCenter: parent.verticalCenter
                                        text: pick.text
                                        font.pixelSize: PrismTheme.small
                                        font.weight: Font.DemiBold
                                    }
                                }
                            }
                            ColorButton {
                                visible: pickerRow.custom
                                text: Translation.tr("Automatic")
                                Accessible.name: line.label + ": " + text
                                onClicked: root.commit(line.spec, "")
                            }
                            ColorPickerDialog {
                                id: dialog
                                title: line.label
                                onAccepted: root.commit(line.spec, dialog.selectedColor.toString())
                            }
                        }
                    }
                    Component {
                        id: textKind
                        PrismField {
                            implicitWidth: PrismTheme.dp(150)
                            textSize: line.wideText ? PrismTheme.body : PrismTheme.small
                            outlined: true
                            Accessible.name: line.label
                            secret: line.spec.secret === true
                            text: String(line.value ?? "")
                            placeholder: String(line.spec.placeholder ?? "")
                            onCommitted: text => root.commit(line.spec, text.trim())
                        }
                    }
                }
            }
        }
    }
}
