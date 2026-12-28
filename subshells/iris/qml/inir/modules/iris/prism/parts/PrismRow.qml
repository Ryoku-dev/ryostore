import QtQuick
import inir
import inir.services
import inir.modules.common
import inir.modules.iris.components
import inir.modules.iris.pieces
import inir.modules.iris.settings
import inir.modules.iris.widgets
import inir.modules.iris.prism.core
import inir.modules.iris.prism.model
import inir.modules.iris.prism.controls

// One setting inside its group's card: its name and what it does, the control, and a pin. What needs room (a folded
// choice's chips, the layout cards, pieces, a piece's marks, a curve, a list the row edits in place, a gallery) is laid
// out under the line, in place. Every kind of iRiS Settings row has its Prism face here.
// Two faces (Raell Tech's page, his 11-14): a line (name at the left, control at the right) and, for two fields side by
// side in a card, `stacked` (name over the control, which takes the whole width).
Item {
    id: root
    property bool ready: false
    readonly property bool reading: root.visible || !root.ready
    Component.onCompleted: root.ready = true
    required property var row
    property bool editable: true
    property bool searchResults: false
    property bool stacked: false
    // A narrow card (a folder on the shelf): a field's control goes under its name, a switch stays at the line's end,
    // and the line's end only holds what it shows.
    property bool compact: false
    // Inside a folder: the study's tighter line.
    property bool dense: false
    // The group's master row under a head that already says its name: the control alone, the row's whole width.
    property bool headless: false
    // One half of two switches sharing a line: the names stand on one level and each switch beside its name's first line,
    // so a half with a description and one without still read as one line.
    property bool paired: false
    // An open choice keeps its place under the name: its chips fold open under the line, the pill never jumps up
    // over what the row says.
    readonly property bool tall: root.headless || root.stacked || (root.compact && (root.below === "" || root.below === "chips")
        && ["range", "hue", "text", "choice"].includes(root.kind))
    property real controlWidth: PrismTheme.dp(280)
    property bool flash: false
    // Search and Changes: a press on the row's name or its place opens it where it lives; the control still answers here.
    signal openRequested()

    readonly property var spec: root.row.spec ?? ({})
    readonly property string kind: String(root.row.kind ?? "")
    readonly property var retained: ({ value: undefined, choices: [], changed: false, restorable: false, locked: false, note: "", home: NaN, about: "" })
    function retain(key: string, value: var): var { root.retained[key] = value; return value }
    readonly property var value: root.reading ? root.retain("value", PrismModel.read(root.row)) : root.retained.value
    readonly property var choices: root.reading ? root.retain("choices", PrismModel.choicesOf(root.row)) : root.retained.choices
    readonly property bool changed: root.reading ? root.retain("changed", PrismModel.changed(root.row)) : root.retained.changed
    readonly property bool restorable: root.reading ? root.retain("restorable", PrismModel.restorable(root.row)) : root.retained.restorable
    readonly property bool locked: root.reading ? root.retain("locked", PrismModel.locked(root.row)) : root.retained.locked
    readonly property string note: root.reading ? root.retain("note", PrismModel.note(root.row) || (root.locked ? Translation.tr("Unavailable") : "")) : root.retained.note
    readonly property bool writable: root.editable && !root.locked
    // Read from the row's spec each time: a description that follows live state (a compositor's refusal) stays current.
    readonly property string about: root.reading ? root.retain("about", String(root.spec.description ?? root.row.detail ?? "")) : root.retained.about
    readonly property bool hovered: hover.hovered
    property bool open: false
    Timer { id: restoreLater; interval: 0; onTriggered: PrismModel.restoreRow(root.row) }

    // A colour pick: every choice (but at most one, a "custom") carries the colour it gives.
    readonly property bool sheets: root.kind === "choice" && root.spec.cards === "material"
    readonly property bool swatched: !root.sheets && root.kind === "choice" && root.choices.length > 1
        && root.choices.filter(choice => choice.swatch !== undefined && choice.swatch !== null).length >= root.choices.length - 1
        && root.told
    // Discs only say something when they differ: shades of one colour (a scheme's styles, a mode's blacks) are picked by name.
    readonly property bool told: {
        const seen = []
        let twins = 0
        for (const choice of root.choices) {
            if (choice.swatch === undefined || choice.swatch === null) continue
            const c = Qt.color(choice.swatch)
            if (seen.some(o => Math.abs(o.r - c.r) + Math.abs(o.g - c.g) + Math.abs(o.b - c.b) < 0.3)) twins += 1
            else seen.push(c)
        }
        return twins * 2 < root.choices.length
    }
    // A colour role (Accent, Highlight, Signal): its sources and colours laid out under its name as one palette.
    readonly property bool paletted: root.kind === "choice" && root.spec.sources === true && root.choices.length > 1
    // Past what the line's end holds they are laid out under it, each with its name.
    readonly property bool manySwatches: root.swatched && (root.choices.length - 1) * PrismTheme.dp(26) + PrismTheme.dp(96) > root.controlWidth
    readonly property bool listed: root.kind === "pieces" || Boolean(root.spec.flags)
    readonly property bool moded: root.kind === "designs" || root.sheets || root.kind === "choice" && !root.swatched && IrisOptions.moded(root.spec, root.choices)
    // A face's cards: only the faces this computer has (its own default always).
    readonly property var faces: {
        if (!root.spec.previewFont) return []
        const installed = Qt.fontFamilies()
        return root.choices.filter(choice => Array.isArray(choice.values) || String(choice.value ?? "") === "" || installed.includes(String(choice.value)))
    }
    // What goes under the line, if anything.
    readonly property string below: {
        if (root.listed) return "pieces"
        if (root.kind === "choice" && root.spec.cards === "island" && root.choices.length > 0) return "faces"
        if (root.kind === "choice" && root.spec.cards === "design" && root.choices.length > 0) return "designs"
        if (root.kind === "choice" && root.choices.length > 1 && root.choices.every(choice => choice.palette)) return "palettes"
        if (root.kind === "choice" && root.spec.previewFont && root.faces.length > 1) return "typefaces"
        if (root.paletted) return "palette"
        if (root.kind === "choice" && root.manySwatches) return "swatches"
        if (root.moded) return "modes"
        // A group's own choice under a head that says its name: its choices laid out, one press each, not a lone pill.
        if (root.kind === "choice" && !root.swatched && (root.open || root.headless)) return "chips"
        if (root.kind === "list" && root.spec.view) return "view"
        if (["icon", "curve", "niriMotion", "widgets", "themes"].includes(root.kind)) return root.kind
        return ""
    }
    // What stands at the line's end.
    readonly property string inline: {
        if (root.kind === "switch") return "switch"
        if (root.kind === "range") return "range"
        if (root.kind === "hue") return "hue"
        if (root.kind === "text") return "text"
        if (root.kind === "action") return "action"
        if (root.kind === "zone") return "zone"
        if (root.kind === "choice" && root.spec.cards === "island" && root.choices.length > 0) return "now"
        if (root.below === "designs") return ""
        if (root.below === "palettes") return "now"
        // A face's whole installed list stays one press away at the end; a pairing is only its cards.
        if (root.below === "typefaces") return root.spec.installedFonts === true ? "fonts" : "now"
        if (root.paletted) return ""
        if (root.kind === "choice" && root.swatched) return root.manySwatches ? "" : "swatches"
        if (root.moded) return ""
        if (root.kind === "choice" && root.headless && root.below === "chips") return ""
        if (root.kind === "choice" && root.choices.length > 1) return "choice"
        if (root.kind === "choice" || root.kind === "list" || root.listed) return "now"
        return ""
    }

    readonly property real foldHeight: slot.active ? slot.height + PrismTheme.dp(16) : 0
    // Keep the line's intrinsic geometry exact. Only an explicit fold toggled
    // by the user animates its extra room; page builds and resize must not
    // start hundreds of independent layout animations.
    property bool foldTransition: false
    onOpenChanged: {
        if (!root.foldTransition) root.foldTransition = true
        foldRest.restart()
    }
    Timer { id: foldRest; interval: PrismTheme.ms(220); onTriggered: root.foldTransition = false }
    property real shownFoldHeight: root.foldHeight
    Behavior on shownFoldHeight {
        enabled: root.foldTransition
        NumberAnimation { duration: PrismTheme.ms(220); easing.type: Easing.OutCubic }
    }
    // Beside another stacked row: the taller of the two words, so both controls stand on one line.
    property real mate: 0
    readonly property real nameHeight: name.implicitHeight
    readonly property real wordsHeight: Math.max(root.nameHeight, root.mate)
    implicitHeight: line.height + root.shownFoldHeight
    HoverHandler { id: hover }
    // Only a search result's label acts as a link. Ordinary rows stay quiet under the pointer;
    // the control and its pin/reset own feedback. Search arrival still marks the whole row once.
    PrismFade {
        id: plate
        x: -PrismTheme.dp(10)
        y: PrismTheme.dp(3)
        width: root.width + PrismTheme.dp(20)
        height: line.height - PrismTheme.dp(6)
        radius: PrismTheme.dp(14)
        border.width: placeArea.activeFocus ? 1 : 0
        border.color: PrismTheme.navVoice
        tone: root.flash ? PrismTheme.washNear(PrismTheme.accent) : PrismTheme.fillHover
        far: 0
        // A view drawn under its name (the keyboard) is the thing itself: a plate over the name alone read as a stray bar.
        // A group's own control under its head is the thing itself too: no plate over it.
        // Only the line lights it: a pointer resting on the gallery under the name is on the gallery, not the row.
        opacity: root.flash || placeArea.activeFocus || (root.searchResults && lineHover.hovered && !root.headless) ? 1 : 0
        visible: opacity > 0
        Behavior on opacity { NumberAnimation { duration: PrismTheme.ms(root.flash ? 120 : root.hovered ? 140 : 420); easing.type: Easing.OutCubic } }
    }

    Item {
        id: line
        width: parent.width
        // The control fills a flat line's height and sets a tall one's, so the flat height stands on its own: read through
        // the line, a row turning tall as its width shrinks (a colour pick's discs no longer fitting) re-entered it.
        readonly property real base: root.compact || root.dense ? PrismTheme.dp(48) : PrismTheme.dp(58)
        // The name's first line, and where it stands in a pair: centred in the base line, whatever follows under it.
        readonly property real firstLine: label.implicitHeight / Math.max(1, label.lineCount)
        readonly property real pairTop: Math.round((line.base - line.firstLine) / 2)
        readonly property real flat: root.paired ? Math.max(line.base, line.pairTop + name.implicitHeight + PrismTheme.dp(10))
            : Math.max(line.base, name.implicitHeight + PrismTheme.dp(20))
        height: root.headless ? (control.height > 0 ? PrismTheme.dp(6) + control.height + PrismTheme.dp(10) : PrismTheme.dp(4))
            : root.tall
            ? PrismTheme.dp(12) + root.wordsHeight + PrismTheme.dp(10) + control.height + PrismTheme.dp(14)
            : line.flat
        HoverHandler { id: lineHover }

        MouseArea {
            id: placeArea
            visible: root.searchResults
            anchors.left: parent.left
            anchors.right: name.right
            anchors.top: parent.top
            anchors.bottom: parent.bottom
            hoverEnabled: true
            cursorShape: Qt.PointingHandCursor
            Accessible.role: Accessible.Link
            Accessible.name: Translation.tr("Open %1").arg(Translation.tr(root.row.label))
            Accessible.onPressAction: root.openRequested()
            activeFocusOnTab: activeFocus || root.searchResults
            Keys.onReturnPressed: root.openRequested()
            Keys.onSpacePressed: root.openRequested()
            onClicked: root.openRequested()
        }
        Column {
            id: name
            visible: !root.headless
            anchors.left: parent.left
            anchors.right: root.tall ? parent.right : control.left
            anchors.rightMargin: root.tall ? 0 : PrismTheme.dp(16)
            y: root.tall ? PrismTheme.dp(12) : root.paired ? line.pairTop : Math.round((parent.height - height) / 2)
            spacing: PrismTheme.dp(2)
            PrismText {
                id: label
                // Room after the name for the pin and the way back, so they never stand on the control.
                width: parent.width - tail.room
                text: Translation.tr(root.row.label)
                font.pixelSize: PrismTheme.row
                font.weight: Font.Medium
                // A long language takes a second line, never a cut name ("Apps em tela cheia desenham direto…", 11-14).
                wrapMode: Text.Wrap
                maximumLineCount: undefined
                elide: Text.ElideNone
            }
            PrismText {
                width: parent.width
                visible: text.length > 0
                text: Translation.tr(root.about)
                prose: true
            }
            Loader {
                active: root.note.length > 0
                visible: active
                width: parent.width
                sourceComponent: Row {
                    spacing: PrismTheme.dp(6)
                    PrismGlyph {
                        id: noteMark
                        text: root.locked ? "lock" : "info"
                        color: PrismTheme.ink2
                        iconSize: PrismTheme.dp(14)
                        y: PrismTheme.dp(2)
                    }
                    PrismText {
                        width: Math.max(0, parent.width - noteMark.width - parent.spacing)
                        text: root.note
                        prose: true
                        font.weight: Font.Medium
                    }
                }
            }
        }
        Item {
            id: control
            // Stacked: under the name, as wide as the row.
            // The control stands flush at the line's end (B · Carpeta); the pin waits after the name.
            x: root.tall ? 0 : parent.width - width
            y: root.headless ? PrismTheme.dp(6) : root.tall ? name.y + root.wordsHeight + PrismTheme.dp(10) : 0
            width: root.headless || root.tall ? parent.width : root.compact ? Math.max(PrismTheme.dp(40), kind.item ? kind.item.implicitWidth : 0) : root.controlWidth
            height: root.tall ? (kind.item ? kind.item.height : 0) : root.paired ? line.base : line.flat
            enabled: root.writable
            // The switch already owns its disabled appearance; don't attenuate it a second time.
            opacity: enabled || root.inline === "switch" ? 1 : 0.55
            Loader {
                id: kind
                // Placed by x, never by anchors that flip with `tall`: a card first laid out narrow (tall) and then wide
                // held both anchors for a moment, the Loader kept that width and stretched a folded pill over the words.
                x: root.tall ? 0 : parent.width - (kind.item ? kind.item.width : 0)
                anchors.verticalCenter: parent.verticalCenter
                active: root.inline.length > 0
                sourceComponent: ({ switch: switchKind, range: rangeKind, hue: hueKind, text: textKind, action: actionKind,
                    zone: zoneKind, now: nowKind, swatches: swatchKind, choice: choiceKind, fonts: fontsKind })[root.inline] ?? null
            }
        }

        // The way back to the factory value when the row has left it, and the pin: right after the name, on its first
        // line. A changed row says so in the accent at rest (a dot, as Classic and Studio mark it); pointed, the dot
        // opens into the way back.
        Row {
            id: tail
            // Reserve the reset slot before a change so neither the label nor the control moves after writing.
            readonly property real room: (pin.visible ? PrismTheme.dp(24) : 0) + PrismTheme.dp(28)
            visible: !root.headless
            x: name.x + Math.min(label.implicitWidth, label.width) + PrismTheme.dp(2)
            y: name.y + Math.round((Math.min(label.height, PrismTheme.dp(20)) - PrismTheme.dp(24)) / 2)
            spacing: 0
            Loader {
                id: back
                width: PrismTheme.dp(24); height: PrismTheme.dp(24)
                active: root.restorable && root.writable
                sourceComponent: Item {
                    id: reset
                    readonly property bool open: root.hovered || resetArea.containsMouse || resetArea.activeFocus
                    Rectangle {
                        anchors.centerIn: parent
                        width: reset.open ? parent.width : PrismTheme.dp(6)
                        height: width
                        radius: width / 2
                        color: !reset.open ? PrismTheme.accent : resetArea.pressed || resetArea.containsMouse ? PrismTheme.accentPlate : "transparent"
                        Behavior on width { NumberAnimation { duration: PrismTheme.ms(140); easing.type: Easing.OutCubic } }
                        Behavior on color { enabled: !Recolour.moving; ColorAnimation { duration: PrismTheme.ms(140); easing.type: Easing.OutCubic } }
                    }
                    PrismGlyph {
                        anchors.centerIn: parent
                        text: "restart_alt"
                        iconSize: PrismTheme.dp(16)
                        color: PrismTheme.accentInk
                        opacity: reset.open ? 1 : 0
                        Behavior on opacity { NumberAnimation { duration: PrismTheme.ms(120); easing.type: Easing.OutCubic } }
                    }
                    MouseArea {
                        id: resetArea
                        anchors.fill: parent
                        hoverEnabled: true
                        cursorShape: Qt.PointingHandCursor
                        Accessible.role: Accessible.Button
                        activeFocusOnTab: enabled && visible
                        Accessible.name: Translation.tr("Reset %1").arg(Translation.tr(root.row.label))
                        Accessible.onPressAction: restoreLater.restart()
                        Keys.onSpacePressed: restoreLater.restart()
                        Keys.onReturnPressed: restoreLater.restart()
                        onClicked: restoreLater.restart()
                        Rectangle {
                            visible: resetArea.activeFocus
                            anchors.fill: parent
                            radius: width / 2
                            color: "transparent"
                            border.width: Math.max(1, PrismTheme.dp(2))
                            border.color: PrismTheme.navVoice
                        }
                    }
                }
            }
            PrismGlyph {
                id: pin
                width: PrismTheme.dp(24); height: PrismTheme.dp(24)
                text: "keep"
                visible: PrismModel.pinnable(root.row)
                readonly property bool pinned: PrismModel.pinned(root.row)
                filled: pinned
                iconSize: PrismTheme.dp(16)
                color: pinned ? PrismTheme.accent : pinArea.containsMouse ? PrismTheme.ink : PrismTheme.ink3
                opacity: pinned || root.hovered || pinArea.activeFocus ? 1 : 0
                MouseArea {
                    id: pinArea
                    anchors.fill: parent
                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor
                    activeFocusOnTab: enabled && visible
                    Accessible.role: Accessible.Button
                    Accessible.name: (pin.pinned ? Translation.tr("Unpin") : Translation.tr("Pin")) + " · " + Translation.tr(root.row.label)
                    Accessible.checkable: true
                    Accessible.checked: pin.pinned
                    Accessible.onPressAction: PrismModel.togglePin(root.row)
                    Keys.onSpacePressed: PrismModel.togglePin(root.row)
                    Keys.onReturnPressed: PrismModel.togglePin(root.row)
                    onClicked: PrismModel.togglePin(root.row)
                    Rectangle {
                        visible: pinArea.activeFocus
                        anchors.fill: parent
                        radius: width / 2
                        color: "transparent"
                        border.width: Math.max(1, PrismTheme.dp(2))
                        border.color: PrismTheme.navVoice
                    }
                }
            }
        }
    }

    // Under the line: the row's own room.
    // What is laid out under the line folds open inside its own clip, so the row itself never clips its hover plate.
    Item {
        id: fold
        // The ring round a chosen card stands outside it: the clip leaves it room.
        readonly property real halo: PrismTheme.dp(6)
        readonly property real room: Math.max(0, root.height - line.height)
        x: -fold.halo
        y: line.height - fold.halo
        width: root.width + 2 * fold.halo
        height: fold.room > 0 ? fold.room + fold.halo : 0
        clip: true
        Loader {
            id: slot
            active: root.below.length > 0
            enabled: root.writable
            opacity: root.writable ? 1 : 0.55
            anchors.top: parent.top
            anchors.topMargin: fold.halo
            anchors.left: parent.left
            // A gallery of faces or whole looks takes the row's whole width (twice the columns, half the scroll);
            // everything else sits under the row's name.
            readonly property bool full: ["faces", "designs", "themes", "palettes", "typefaces", "widgets"].includes(root.below)
            anchors.leftMargin: fold.halo + (slot.full ? 0 : name.x)
            width: root.width - (slot.full ? 0 : name.x)
            height: item ? item.implicitHeight : 0
            sourceComponent: ({ pieces: piecesBelow, modes: modesBelow, faces: facesBelow, designs: designsBelow, swatches: swatchesBelow, chips: chipsBelow, palette: paletteBelow,
                palettes: palettesBelow, typefaces: typefacesBelow,
                view: viewBelow, icon: iconBelow, curve: curveBelow, niriMotion: niriBelow, widgets: widgetsBelow, themes: themesBelow })[root.below] ?? null
        }
    }

    // ── At the line's end.
    Component {
        id: nowKind
        PrismText {
            text: root.kind === "list" ? String(IrisOptions.say(root.spec, root.value) || "") : PrismModel.say(root.row, root.value)
            color: PrismTheme.ink2
            font.pixelSize: PrismTheme.body
            font.weight: Font.DemiBold
        }
    }
    Component {
        id: switchKind
        PrismSwitch {
            Accessible.name: Translation.tr(root.row.label)
            checked: Boolean(root.value)
            onToggled: value => PrismModel.write(root.row, value)
        }
    }
    Component {
        id: rangeKind
        // A group that is this level alone (Night Light's warmth, the Dock's icon size): its figure stands large over a
        // fader as wide as the card, the B · Carpeta study's "5600 K". Anywhere else, the fader with its figure at the end.
        Column {
            id: level
            readonly property bool figured: root.headless
            readonly property string said: PrismModel.figure(root.row, slider.live)
            // "6000 K" reads as the number, large, and its unit beside it, small.
            readonly property var parts: /^([−+-]?[\d.,\s]*\d)\s*(.*)$/.exec(said) ?? [said, said, ""]
            width: figured ? control.width : slider.width
            spacing: PrismTheme.dp(4)
            Row {
                visible: parent.figured
                spacing: PrismTheme.dp(6)
                PrismText {
                    id: big
                    text: level.parts[1]
                    figures: true
                    font.pixelSize: PrismTheme.dp(34)
                    font.weight: Font.Bold
                    font.letterSpacing: -PrismTheme.dp(34) * 0.02
                }
                PrismText {
                    anchors.baseline: big.baseline
                    text: level.parts[2]
                    color: PrismTheme.ink2
                    font.pixelSize: PrismTheme.body
                    font.weight: Font.DemiBold
                }
            }
            PrismSlider {
                id: slider
                Accessible.name: Translation.tr(root.row.label)
                width: parent.figured ? parent.width : root.tall ? root.controlWidth : Math.min(PrismTheme.dp(240), root.controlWidth)
                from: Number(root.spec.min ?? 0)
                to: Number(root.spec.max ?? 100)
                stepSize: Number(root.spec.step ?? 1)
                value: Number(root.value ?? 0)
                home: root.reading ? root.retain("home", PrismModel.home(root.row)) : root.retained.home
                glyph: parent.figured ? "" : root.row.glyph ?? ""
                label: parent.figured ? "" : PrismModel.figure(root.row, slider.live)
                onMoved: value => PrismModel.preview(root.row, value)
                onCommitted: value => PrismModel.write(root.row, value)
            }
        }
    }
    Component {
        id: hueKind
        PrismHue {
            Accessible.name: Translation.tr(root.row.label)
            width: root.headless ? control.width : root.tall ? root.controlWidth : Math.min(PrismTheme.dp(240), root.controlWidth)
            value: Number(root.value ?? 0)
            onMoved: value => PrismModel.preview(root.row, value)
            onCommitted: value => PrismModel.write(root.row, value)
        }
    }
    Component {
        id: choiceKind
        PrismChoice {
            id: choice
            Accessible.name: Translation.tr(root.row.label)
            // Segments may run the row's width; a folded pill keeps its own.
            width: root.tall && !choice.folded ? root.controlWidth : implicitWidth
            choices: root.choices
            current: root.value
            most: root.spec.most ?? 4
            room: root.controlWidth
            open: root.open
            onPicked: value => PrismModel.write(root.row, value)
            onToggleOpen: root.open = !root.open
        }
    }
    Component {
        id: swatchKind
        PrismSwatches {
            choices: root.choices.map(choice => ({ label: choice.label, value: choice.value, colour: choice.swatch ?? PrismTheme.ink3 }))
            current: root.value
            room: root.controlWidth
            onPicked: value => PrismModel.write(root.row, value)
        }
    }
    Component {
        id: textKind
        PrismField {
            Accessible.name: Translation.tr(root.row.label)
            secret: root.spec.secret === true
            width: root.tall ? root.controlWidth : Math.min(PrismTheme.dp(220), root.controlWidth)
            text: String(root.value ?? "")
            placeholder: Translation.tr(String(root.spec.placeholder ?? ""))
            onCommitted: text => PrismModel.write(root.row, text.trim())
        }
    }
    Component {
        id: actionKind
        PrismPill {
            tone: "quiet"
            glyph: String(root.spec.buttonGlyph ?? "")
            text: Translation.tr(String(root.spec.button ?? root.row.label))
            onClicked: PrismModel.write(root.row, null)
        }
    }
    // Where a bubble rests: the choice in words, then the screen drawn small with its places.
    Component {
        id: zoneKind
        Grid {
            id: zone
            readonly property string base: String(root.spec.path).replace(/\.place$/, "")
            readonly property string said: Translation.tr(String(root.choices.find(choice => choice.value === root.value)?.label ?? ""))
            // The group's own place: the screen leads, as wide as the row lets it, its place said under it.
            columns: root.headless ? 1 : 2
            columnSpacing: PrismTheme.dp(12)
            rowSpacing: PrismTheme.dp(10)
            verticalItemAlignment: Grid.AlignVCenter
            PrismText {
                visible: !root.headless
                text: zone.said
                color: PrismTheme.ink2
                font.pixelSize: PrismTheme.small
            }
            PrismZone {
                width: root.headless ? Math.min(control.width, PrismTheme.dp(460)) : implicitWidth
                big: root.headless
                place: String(root.value ?? "")
                fx: { const _ = PrismModel.revision; return Number(Config.getNestedValue(zone.base + ".fx", 0.5)) }
                fy: { const _ = PrismModel.revision; return Number(Config.getNestedValue(zone.base + ".fy", 0.5)) }
                hasIsland: root.choices.some(choice => choice.value === "island")
                label: Translation.tr(root.row.label)
                onPlaced: place => PrismModel.write(root.row, place)
                onPlacedFree: (x, y) => {
                    const updates = {}
                    updates[zone.base + ".fx"] = Math.round(x * 1000) / 1000
                    updates[zone.base + ".fy"] = Math.round(y * 1000) / 1000
                    updates[root.spec.path] = "free"
                    Config.setNestedValues(updates)
                }
            }
            PrismText {
                visible: root.headless
                text: zone.said
                font.pixelSize: PrismTheme.dp(15)
                font.weight: Font.DemiBold
            }
        }
    }

    // ── Under the line.
    Component {
        id: piecesBelow
        PrismPieces {
            width: slot.width
            choices: root.choices
            // A config list reaches QML as a sequence, not an Array: Array.isArray read every one as empty, so no chip
            // showed as on and a tap wrote a list of that one alone (his familyCycle went to Material only, 11-07).
            picked: root.value && typeof root.value === "object" ? Array.from(root.value) : []
            ordered: !root.spec.flags
            onChanged: next => PrismModel.write(root.row, next)
        }
    }
    Component {
        id: modesBelow
        PrismModes {
            width: slot.width
            choices: root.choices
            current: root.value
            wide: root.spec.wide === true
            path: String(root.spec.path ?? "")
            onPicked: value => PrismModel.write(root.row, value)
        }
    }
    Component {
        id: facesBelow
        PrismIslandFaces {
            width: slot.width
            choices: root.choices
            current: root.value
            onPicked: value => PrismModel.write(root.row, value)
        }
    }
    Component {
        id: designsBelow
        PrismDesigns {
            width: slot.width
            choices: root.choices
            current: root.value
            onPicked: value => PrismModel.write(root.row, value)
        }
    }
    Component {
        id: palettesBelow
        PrismPalettes {
            width: slot.width
            choices: root.choices
            current: root.value
            onPicked: value => PrismModel.write(root.row, value)
        }
    }
    // The faces worth a card; under them, while the pill at the line's end is open, every face this computer has.
    Component {
        id: typefacesBelow
        Column {
            width: slot.width
            spacing: PrismTheme.dp(14)
            PrismTypefaces {
                width: parent.width
                choices: root.faces
                current: root.value
                sample: String(root.spec.path ?? "").includes("numbers") ? "24" : "Ag"
                onPicked: value => PrismModel.write(root.row, value)
            }
            Loader {
                active: root.open && root.spec.installedFonts === true
                visible: active
                width: parent.width
                sourceComponent: Component {
                    PrismFonts {
                        current: root.value
                        onPicked: value => { PrismModel.write(root.row, value); root.open = false }
                    }
                }
            }
        }
    }
    // At the end of a face's line: the face it wears when no card shows it, else a way to the others.
    Component {
        id: fontsKind
        PrismPill {
            readonly property bool carded: root.faces.some(choice => String(choice.value ?? "") === String(root.value ?? ""))
            tone: "quiet"
            glyph: root.open ? "close" : "search"
            text: carded ? Translation.tr("Other font…") : String(root.value ?? "")
            onClicked: root.open = !root.open
        }
    }
    Component {
        id: swatchesBelow
        PrismSwatches {
            width: slot.width
            chart: true
            choices: root.choices.map(choice => ({ label: choice.label, value: choice.value, colour: choice.swatch ?? PrismTheme.ink3 }))
            current: root.value
            onPicked: value => PrismModel.write(root.row, value)
        }
    }
    Component {
        id: paletteBelow
        PrismSwatches {
            width: slot.width
            palette: true
            choices: root.choices.map(choice => ({ label: choice.label, value: choice.value, colour: choice.swatch ?? PrismTheme.ink3 }))
            current: root.value
            onPicked: value => PrismModel.write(root.row, value)
        }
    }
    Component {
        id: chipsBelow
        PrismChips {
            width: slot.width
            choices: root.choices
            current: root.value
            // The chips stay out after a pick, so the next try is one press away (his 11-07); the row's chevron folds them.
            onPicked: value => PrismModel.write(root.row, value)
        }
    }
    Component {
        id: iconBelow
        PrismIcons {
            width: slot.width
            glyphs: root.spec.glyphs ?? []
            current: String(root.value ?? "")
            ownGlyph: IrisPieces.defaultGlyph(String(root.spec.piece ?? ""))
            onPicked: glyph => PrismModel.write(root.row, glyph)
        }
    }
    Component {
        id: curveBelow
        Item {
            width: slot.width
            implicitHeight: curve.implicitHeight
            PrismCurve {
                id: curve
                width: Math.min(parent.width, implicitWidth)
                value: root.value ?? [0.16, 1, 0.3, 1]
                onCommitted: value => PrismModel.write(root.row, value)
            }
        }
    }
    // A list the row edits in place (pinned apps, devices, calendars): its own view, the row only frames it.
    Component {
        id: viewBelow
        Loader {
            width: slot.width
            source: root.spec.view
            // The view reads its own spec (Output and Input share one view).
            onLoaded: if (item && "spec" in item) item.spec = root.spec
        }
    }
    Component { id: niriBelow; IrisNiriMotionGallery { width: slot.width } }
    Component { id: widgetsBelow; IrisWidgetGallery { width: slot.width } }
    Component { id: themesBelow; PrismPresets { width: slot.width } }
}
