pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Effects
import QtQuick.Layouts
import Quickshell
import inir
import inir.services
import inir.services.deferred
import inir.modules.common
import inir.modules.common.functions
import inir.modules.common.models
import inir.modules.common.widgets
import inir.modules.iris.frame
import inir.modules.iris.style
import inir.modules.iris.components
import inir.modules.iris.dock
import inir.modules.iris.pieces
import inir.modules.iris.settings
import inir.modules.iris.state

// Spotlight lives in the chassis window of its output, so its body, its content and the Island it grows
// from are one surface: drawn and moved in the same frame.
IrisSearchModel {
    id: root
    // The place a look is worn by (`iris.appearance.places.spotlight`).
    readonly property string irisPlace: "spotlight"

    // Album's launcher is Home: Spotlight stays away while it is.
    listed: String(root.options?.starts ?? "dock") === "apps"
    here: !IrisState.homeLaunches && (root.screen?.name ?? "") === (GlobalStates.focusedScreen?.name ?? "")
    readonly property bool present: root.here && (GlobalStates.searchOpen || (content.item?.progress ?? 0) > 0)
    readonly property bool armed: root.here && GlobalStates.searchOpen && (content.item?.armed ?? false)

    function edgeClear(edge: string): real {
        let held = IrisFrame.insetOn(edge, root.screen?.name ?? "")
        if ((Config.options?.iris?.dock?.enable ?? true) && IrisFrame.dockEdge === edge)
            held = Math.max(held, IrisFrame.band + IrisFrame.dockBand + IrisFrame.dockMargin)
        return held - IrisFrame.band + IrisFrame.musicReach(edge) + Math.round(12 * IrisStyle.density)
    }

    readonly property var island: IrisState.islandGeometry?.[root.screen?.name ?? ""] ?? null
    readonly property bool fromIsland: String(root.options?.opens ?? "floating") === "island"
        && root.island !== null && root.island.width > 0
    readonly property bool islandBottom: root.island?.bottomEdge ?? false
    readonly property string islandSide: root.island?.vertical ? String(root.island.edge) : ""
    readonly property bool joinsEdge: root.fromIsland && IrisFrame.notch
    readonly property bool joinsFrame: root.joinsEdge && IrisFrame.framed

    visible: root.present

    function focusInput(): void {
        Qt.callLater(() => content.item?.focusInput())
    }

    onInputWanted: root.focusInput()
    onVisibleChanged: if (!visible) LauncherSearch.query = ""

    MouseArea {
        anchors.fill: parent
        anchors.margins: -IrisFrame.band
        enabled: root.armed
        onClicked: GlobalStates.searchOpen = false
    }

    // Built on open and kept ten minutes after the close, then let go: resident on every output, it held ~750 objects
    // for a launcher that opens on one.
    KeepWarm {
        id: keep
        wanted: root.here && GlobalStates.searchOpen
        busy: (content.item?.progress ?? 0) > 0
        keepMs: 600000
    }

    Loader {
        id: content
        anchors.fill: parent
        focus: true
        active: keep.warm
        onLoaded: if (root.here && GlobalStates.searchOpen) root.focusInput()
        // A Design that brings its own Spotlight shows it here; the search, keys and selection stay this file's.
        readonly property string scene: IrisDesign.skin("spotlight")
        sourceComponent: content.scene.length > 0 ? designSpotlight : spotlightComponent
    }

    Component {
        id: designSpotlight
        Loader {
            readonly property real progress: item?.progress ?? 0
            readonly property bool armed: item?.armed ?? false
            readonly property Item surfaceItem: item?.surfaceItem ?? null
            function focusInput(): void { item?.focusInput() }
            focus: true
            source: content.scene
            onLoaded: item.palette = root
        }
    }

    Component {
        id: spotlightComponent

        Item {
            id: stage
            readonly property alias progress: surface.progress
            readonly property alias armed: surface.armed
            readonly property Item surfaceItem: surface
            readonly property real d: IrisStyle.density
            property bool confirmWipe: false
            function focusInput(): void { input.forceActiveFocus() }

            Timer {
                id: wipeDisarm
                interval: 3000
                onTriggered: stage.confirmWipe = false
            }


            IrisMorphSurface {
                id: surface
                compositorBlurred: true
                open: root.here && GlobalStates.searchOpen
                settles: true
                motionSurface: "spotlight"
                fieldBacked: true
                chassisKey: "spotlight"
                chassisJoin: {
                    if (!root.joinsEdge) return {}
                    const grow = root.islandBottom ? "bottom" : "top"
                    if (root.joinsFrame) return { id: "spotlight", joins: "frame", fuse: IrisStyle.fuseEdge, grow: grow }
                    const k = IrisStyle.fuseEdge, deep = Math.max(8, k)
                    return { id: "spotlight", joins: "spotlightEdge", fuse: k, grow: grow,
                        edge: { x: -2 * k, y: root.islandBottom ? root.height + 1 : -deep - 1, width: root.width + 4 * k, height: deep,
                            radius: 0, paints: true, fuse: 0, id: "spotlightEdge", glass: IrisStyle.surfaceGlass("spotlight") } }
                }
                readonly property real dissolve: root.fromIsland ? IrisStyle.ramp(surface.progress, 0, 0.14) : 1
                origin: root.fromIsland ? ({ x: root.island.x - IrisFrame.band, y: root.island.y - IrisFrame.band,
                    width: root.island.width, height: root.island.height, radius: Math.min(root.island.width, root.island.height) / 2 }) : null
                originShare: root.fromIsland ? 1 : IrisStyle.absorbShare
                color: root.fromIsland ? ColorUtils.applyAlpha(IrisStyle.bodySurface, surface.dissolve) : IrisStyle.surface
                light: root.fromIsland ? "transparent" : IrisStyle.surfaceLight("spotlight", IrisStyle.wallpaperLight)
                lightFrom: IrisFrame.islandEdge
                radius: IrisStyle.surfaceRadius("spotlight", IrisStyle.radiusPanel)
                width: Math.max(320, Math.min(root.width - 32, Math.max(480, Number(root.options?.width ?? 640) * stage.d)))
                x: !root.fromIsland ? (root.width - width) / 2
                    : root.islandSide === "left" ? Math.round(root.island.x - IrisFrame.band)
                    : root.islandSide === "right" ? Math.round(root.island.x - IrisFrame.band + root.island.width - width)
                    : Math.round(Math.max(8, Math.min(root.width - width - 8, root.island.x - IrisFrame.band + root.island.width / 2 - width / 2)))
                y: !root.fromIsland ? Math.max(72, Math.round(root.height * 0.2))
                    : root.islandSide.length > 0 ? Math.round(Math.max(8, Math.min(root.height - height - 8,
                        root.island.y - IrisFrame.band + root.island.height / 2 - height / 2)))
                    : root.islandBottom ? Math.round(root.island.y - IrisFrame.band + root.island.height - height)
                    : Math.round(root.island.y - IrisFrame.band)
                readonly property real room: {
                    const top = root.edgeClear("top")
                    const bottom = root.edgeClear("bottom")
                    if (root.fromIsland && root.islandSide.length > 0) return root.height - top - bottom
                    if (root.fromIsland && root.islandBottom) return root.island.y - IrisFrame.band + root.island.height - top
                    const y = root.fromIsland ? root.island.y - IrisFrame.band : Math.max(72, Math.round(root.height * 0.2))
                    return root.height - y - bottom
                }
                height: Math.min(body.implicitHeight, Math.max(Math.round(160 * stage.d), surface.room))
                onClosed: LauncherSearch.query = ""
                onSettledChanged: if (surface.settled && surface.open) stage.focusInput()
                // The chassis holds the keys only while this is up, so the window is inactive when it opens: the
                // keyboard lands a beat after the layer grabs it, and on a cold open nothing here holds focus yet,
                // so the first letters typed at once had nowhere to land. As the window wakes, take them.
                Connections {
                    target: stage.Window.window
                    function onActiveChanged(): void {
                        if (stage.Window.window?.active && root.here && GlobalStates.searchOpen) stage.focusInput()
                    }
                }
                Behavior on height {
                    enabled: surface.settled
                    NumberAnimation { duration: IrisStyle.duration(150); easing.type: Easing.BezierSpline; easing.bezierCurve: IrisStyle.morphCurve }
                }

                MouseArea { anchors.fill: parent }

                GridLayout {
                    id: body
                    readonly property bool fieldLast: root.fromIsland && root.islandBottom
                    anchors.left: parent.left
                    anchors.right: parent.right
                    anchors.top: parent.top
                    height: surface.height
                    columns: 1
                    rowSpacing: 0
                    columnSpacing: 0

                    Item {
                        id: head
                        Layout.row: body.fieldLast ? 3 : 0
                        Layout.fillWidth: true
                        implicitHeight: headSkin.active ? Number(headSkin.item?.implicitHeight ?? 0) : Math.round(68 * stage.d)
                        // What a Design reads to draw the head its own way (the `spotlightHead` part). It draws around
                        // the query; the field, its keys and its focus stay here, placed and set in type by what the
                        // part answers (inputLeft, inputRight, inputOffset, inputSize, inputFamily, inputWeight,
                        // inputSpacing, inputColour, placeholderColour, selectionColour, selectedTextColour, rule*).
                        readonly property string query: LauncherSearch.query
                        readonly property var mode: modeToken.mode
                        readonly property bool browsing: root.browsing
                        readonly property bool actionMode: root.actionMode
                        readonly property bool clipboardMode: root.clipboardMode
                        readonly property int count: root.clipboardMode ? root.clipboardTotal : root.visibleResults.length
                        readonly property bool last: body.fieldLast
                        readonly property var look: headSkin.item

                        IrisSkin {
                            id: headSkin
                            part: "spotlightHead"
                            host: head
                        }

                        MaterialSymbol {
                            id: searchGlyph
                            visible: !headSkin.active
                            anchors.left: parent.left
                            anchors.leftMargin: 24 * stage.d
                            anchors.verticalCenter: parent.verticalCenter
                            text: "search"
                            iconSize: Math.round(22 * stage.d)
                            color: input.text.length > 0 ? IrisStyle.accent : IrisStyle.subtext
                            Behavior on color { enabled: !Recolour.moving; ColorAnimation { duration: IrisStyle.duration(120); easing.type: IrisStyle.feedbackEasing } }
                        }
                        Rectangle {
                            id: modeToken
                            readonly property var modes: {
                                const prefix = Config.options?.search?.prefix ?? ({})
                                return [
                                    { key: prefix.clipboard ?? ";", label: Translation.tr("Clipboard"), glyph: "content_paste" },
                                    { key: prefix.math ?? "=", label: Translation.tr("Calculator"), glyph: "calculate" },
                                    { key: prefix.action ?? "/", label: Translation.tr("Actions"), glyph: "bolt" },
                                    { key: prefix.emojis ?? ":", label: Translation.tr("Emoji"), glyph: "mood" },
                                    { key: prefix.webSearch ?? "?", label: Translation.tr("Web"), glyph: "travel_explore" },
                                    { key: prefix.shellCommand ?? "$", label: Translation.tr("Command"), glyph: "terminal" }
                                ]
                            }
                            readonly property var mode: modeToken.modes.find(m => String(m.key).length > 0 && LauncherSearch.query.startsWith(m.key)) ?? null
                            visible: modeToken.mode !== null && !headSkin.active
                            anchors.right: parent.right
                            anchors.rightMargin: 16 * stage.d
                            anchors.verticalCenter: parent.verticalCenter
                            height: Math.round(26 * stage.d)
                            width: modeRow.implicitWidth + Math.round(20 * stage.d)
                            radius: IrisStyle.capsule(height)
                            color: IrisStyle.tintFill(IrisStyle.accent)
                            Row {
                                id: modeRow
                                anchors.centerIn: parent
                                spacing: 5 * stage.d
                                MaterialSymbol {
                                    anchors.verticalCenter: parent.verticalCenter
                                    text: modeToken.mode?.glyph ?? ""
                                    fill: 1
                                    iconSize: Math.round(14 * stage.d)
                                    color: IrisStyle.accent
                                }
                                IrisText {
                                    anchors.verticalCenter: parent.verticalCenter
                                    text: modeToken.mode?.label ?? ""
                                    color: IrisStyle.accent
                                    font.pixelSize: IrisStyle.typeMeta
                                    font.weight: IrisStyle.weight(Font.DemiBold)
                                }
                            }
                        }
                        TextInput {
                            cursorDelegate: TextCursor { accent: IrisStyle.accent }
                            id: input
                            anchors.left: parent.left
                            anchors.leftMargin: head.look ? Number(head.look.inputLeft ?? 0) : searchGlyph.x + searchGlyph.width + 12 * stage.d
                            anchors.right: parent.right
                            anchors.rightMargin: head.look ? Number(head.look.inputRight ?? 0)
                                : modeToken.visible ? modeToken.width + 36 * stage.d : 20 * stage.d
                            anchors.verticalCenter: parent.verticalCenter
                            anchors.verticalCenterOffset: head.look ? Number(head.look.inputOffset ?? 0) : 0
                            text: LauncherSearch.query
                            color: head.look?.inputColour ?? IrisStyle.text
                            selectionColor: head.look?.selectionColour ?? IrisStyle.accentContainer
                            selectedTextColor: head.look?.selectedTextColour ?? IrisStyle.inkOnAccentContainer
                            font.family: head.look?.inputFamily ?? IrisStyle.fontMain
                            font.pixelSize: head.look?.inputSize ?? IrisStyle.typeTitleLarge
                            font.weight: head.look?.inputWeight ?? IrisStyle.weight(Font.Normal)
                            font.letterSpacing: head.look?.inputSpacing ?? 0
                            clip: true
                            focus: true
                            onTextChanged: if (LauncherSearch.query !== text) LauncherSearch.query = text
                            Keys.onPressed: event => root.handleKey(event)

                            IrisText {
                                anchors.verticalCenter: parent.verticalCenter
                                visible: input.text.length === 0 && !input.inputMethodComposing
                                text: Translation.tr("Apps, settings, actions…")
                                color: head.look?.placeholderColour ?? IrisStyle.muted
                                font.family: input.font.family
                                font.pixelSize: input.font.pixelSize
                                font.weight: head.look ? input.font.weight : IrisStyle.weight(Font.Normal)
                                font.letterSpacing: input.font.letterSpacing
                            }
                        }
                    }

                    Rectangle {
                        Layout.row: body.fieldLast ? 2 : 1
                        Layout.fillWidth: true
                        Layout.leftMargin: head.look ? Number(head.look.ruleInset ?? 0) : 24 * stage.d
                        Layout.rightMargin: Layout.leftMargin
                        implicitHeight: head.look ? Number(head.look.ruleWeight ?? 1) : 1
                        visible: results.visible || browse.visible
                        color: head.look?.ruleColour ?? IrisStyle.hairline
                    }

                    ColumnLayout {
                        id: browse
                        Layout.row: body.fieldLast ? 1 : 2
                        Layout.fillWidth: true
                        visible: root.browsing && (root.suggestions.length > 0 || hints.visible)
                        spacing: 0

                        Item {
                            id: suggestionsHead
                            visible: root.suggestions.length > 0
                            Layout.fillWidth: true
                            Layout.topMargin: 16 * stage.d
                            implicitHeight: suggestionsTab.active ? Number(suggestionsTab.item?.implicitHeight ?? 0) : suggestionsLabel.implicitHeight
                            // A section's name, which a Design may set as its own mark (the `sectionTab` part).
                            readonly property string title: Translation.tr("Suggestions")
                            readonly property var tint: null
                            readonly property bool first: true
                            IrisSkin {
                                id: suggestionsTab
                                part: "sectionTab"
                                host: suggestionsHead
                            }
                            IrisText {
                                id: suggestionsLabel
                                visible: !suggestionsTab.active
                                x: 24 * stage.d
                                text: suggestionsHead.title
                                color: IrisStyle.muted
                                font.pixelSize: IrisStyle.typeMeta
                                font.weight: IrisStyle.weight(Font.DemiBold)
                            }
                        }

                        Item {
                            id: tiles
                            visible: root.suggestions.length > 0
                            Layout.fillWidth: true
                            Layout.leftMargin: 16 * stage.d
                            Layout.rightMargin: 16 * stage.d
                            Layout.topMargin: 6 * stage.d
                            // The row spans the sheet from five apps up; fewer sit in its middle at that width.
                            readonly property real tileWidth: width / Math.max(5, Math.min(8, root.suggestions.length))
                            // Icon, dot and the name; a second line only while one of the names needs it.
                            // Recounted by the tiles: a binding over itemAt() never hears a label wrap.
                            property bool wraps: false
                            function recount(): void {
                                let wraps = false
                                for (let i = 0; i < tileRepeater.count; ++i)
                                    if ((tileRepeater.itemAt(i)?.lines ?? 1) > 1) wraps = true
                                tiles.wraps = wraps
                            }
                            Timer { id: recountLater; interval: 0; onTriggered: tiles.recount() }
                            implicitHeight: Math.round((tiles.wraps ? 108 : 92) * stage.d)

                            Row {
                                x: Math.round((tiles.width - width) / 2)
                                height: tiles.height
                                Repeater {
                                    id: tileRepeater
                                    onItemAdded: tiles.recount()
                                    // The removed tile still answers itemAt() during the signal.
                                    onItemRemoved: recountLater.restart()
                                    // Keyed by app: suggestions rebuild on every window event.
                                    model: ScriptModel {
                                        objectProp: "appId"
                                        values: root.browsing ? root.suggestions : []
                                    }
                                    MouseArea {
                                        id: tile
                                        required property var modelData
                                        required property int index
                                        readonly property var live: root.suggestions[tile.index] ?? tile.modelData
                                        readonly property int lines: tileLabel.lineCount
                                        onLinesChanged: tiles.recount()
                                        width: tiles.tileWidth
                                        height: tiles.height
                                        hoverEnabled: true
                                        cursorShape: root.pointerSelectionArmed ? Qt.PointingHandCursor : Qt.BlankCursor
                                        Accessible.role: Accessible.Button
                                        Accessible.name: tile.modelData.name
                                        onPositionChanged: event => {
                                            if (root.armPointerSelection(tile, event) && root.selectedIndex !== tile.index)
                                                root.selectedIndex = tile.index
                                        }
                                        onClicked: {
                                            root.pointerSelectionArmed = true
                                            root.selectedIndex = tile.index
                                            root.executeSelected()
                                        }

                                        // The chosen app's plate holds its own icon and name, whatever its neighbours' names take.
                                        Rectangle {
                                            anchors.horizontalCenter: parent.horizontalCenter
                                            y: Math.round(4 * stage.d)
                                            width: Math.min(tile.width - 4 * stage.d, Math.round(96 * stage.d))
                                            height: Math.round(tileLabel.y + tileLabel.contentHeight + 8 * stage.d) - y
                                            radius: IrisStyle.concentric(surface.radius, 18 * stage.d, IrisStyle.radiusRow)
                                            color: IrisStyle.rowSelectionFill
                                            opacity: tile.chosen ? 1 : 0
                                            Behavior on opacity { NumberAnimation { duration: IrisStyle.duration(120); easing.type: IrisStyle.feedbackEasing } }
                                        }
                                        SmartAppIcon {
                                            id: tileIcon
                                            anchors.horizontalCenter: parent.horizontalCenter
                                            y: 12 * stage.d
                                            icon: tile.modelData.iconName
                                            fallback: "application-x-executable"
                                            iconSize: Math.round(46 * stage.d)
                                            scale: tile.pressed ? IrisStyle.pressScale(0.92) : 1
                                            Behavior on scale { NumberAnimation { duration: IrisStyle.feedbackDuration; easing.type: IrisStyle.feedbackEasing } }
                                        }
                                        readonly property bool chosen: root.selectedIndex === tile.index
                                        // Its place as a part number (an indexed Design): Alt and the figure open it.
                                        IrisText {
                                            visible: IrisStyle.indexed && tile.index < 9
                                            x: 8 * stage.d
                                            y: 6 * stage.d
                                            text: IrisStyle.indexLabel(tile.index)
                                            defaultFont: IrisStyle.fontNumbers
                                            font.pixelSize: IrisStyle.typeFootnote
                                            font.weight: IrisStyle.weight(Font.Bold)
                                            font.features: { "tnum": 1 }
                                            color: tile.chosen ? IrisStyle.rowSelectionDetail : IrisStyle.textTertiary
                                        }
                                        Rectangle {
                                            anchors.horizontalCenter: parent.horizontalCenter
                                            anchors.top: tileIcon.bottom
                                            anchors.topMargin: 3 * stage.d
                                            visible: tile.live.running
                                            width: 4 * stage.d
                                            height: width
                                            radius: IrisStyle.capsule(width)
                                            color: tile.chosen ? IrisStyle.rowSelectionDetail : IrisStyle.textTertiary
                                        }
                                        IrisText {
                                            id: tileLabel
                                            anchors.left: parent.left
                                            anchors.right: parent.right
                                            anchors.leftMargin: 4 * stage.d
                                            anchors.rightMargin: 4 * stage.d
                                            anchors.top: tileIcon.bottom
                                            anchors.topMargin: 10 * stage.d
                                            horizontalAlignment: Text.AlignHCenter
                                            // An AppImage's version ("limusic (1.1.0)") is not its name; a long name takes a
                                            // second line at the same size ("Visual Studio / Code") before it elides.
                                            text: String(tile.modelData.name ?? "").replace(/\s*\(v?\d[^)]*\)\s*$/, "")
                                            wrapMode: Text.Wrap
                                            maximumLineCount: 2
                                            elide: Text.ElideRight
                                            font.pixelSize: IrisStyle.typeFootnote
                                            color: tile.chosen ? IrisStyle.rowSelectionLabel : IrisStyle.subtext
                                        }
                                    }
                                }
                            }
                        }

                        IrisHairline {
                            visible: hints.visible
                            Layout.fillWidth: true
                            Layout.leftMargin: 24 * stage.d
                            Layout.rightMargin: 24 * stage.d
                            Layout.topMargin: 12 * stage.d
                        }

                        GridLayout {
                            id: hints
                            columns: 3
                            columnSpacing: 8 * stage.d
                            rowSpacing: 4 * stage.d
                            visible: root.options?.showHints ?? true
                            Layout.fillWidth: true
                            Layout.leftMargin: 16 * stage.d
                            Layout.rightMargin: 16 * stage.d
                            Layout.topMargin: 12 * stage.d
                            Layout.bottomMargin: 20 * stage.d
                            Repeater {
                                model: {
                                    const prefix = Config.options?.search?.prefix ?? ({})
                                    return [
                                        { key: prefix.clipboard ?? ";", label: Translation.tr("Clipboard") },
                                        { key: prefix.math ?? "=", label: Translation.tr("Calculator") },
                                        { key: prefix.action ?? "/", label: Translation.tr("Actions") },
                                        { key: prefix.emojis ?? ":", label: Translation.tr("Emoji") },
                                        { key: prefix.webSearch ?? "?", label: Translation.tr("Web") },
                                        { key: prefix.shellCommand ?? "$", label: Translation.tr("Command") }
                                    ]
                                }
                                IrisButton {
                                    id: hint
                                    required property var modelData
                                    Layout.fillWidth: true
                                    Layout.preferredWidth: 1
                                    implicitHeight: Math.round(34 * stage.d)
                                    buttonRadius: IrisStyle.concentric(surface.radius, 16 * stage.d, IrisStyle.radiusRow)
                                    buttonRadiusPressed: hint.buttonRadius
                                    // A Design's skin draws it as its quiet button (its own pointer marks).
                                    quiet: hint.skinned
                                    colBackground: "transparent"
                                    colBackgroundHover: hint.skinned ? "transparent" : IrisStyle.fillHover
                                    Accessible.name: hint.modelData.label
                                    onClicked: { LauncherSearch.query = hint.modelData.key; stage.focusInput() }
                                    RowLayout {
                                        id: hintRow
                                        anchors.fill: parent
                                        anchors.leftMargin: 10 * stage.d
                                        anchors.rightMargin: 10 * stage.d
                                        spacing: 8 * stage.d
                                        // The key: a keycap; in a Design of plain marks, the key's outline.
                                        Rectangle {
                                            Layout.alignment: Qt.AlignVCenter
                                            Layout.preferredWidth: Math.max(20 * stage.d, keyText.implicitWidth + 8 * stage.d)
                                            Layout.preferredHeight: Math.round(20 * stage.d)
                                            radius: IrisStyle.radiusMicro
                                            color: IrisStyle.lineMarks ? "transparent" : hint.buttonHovered ? IrisStyle.tintFillHover(IrisStyle.accent) : IrisStyle.fill
                                            border.width: IrisStyle.lineMarks ? Math.max(1, Math.round(stage.d)) : 0
                                            border.color: hint.buttonHovered ? IrisStyle.text : IrisStyle.textTertiary
                                            Behavior on color { enabled: !Recolour.moving; ColorAnimation { duration: IrisStyle.duration(110); easing.type: IrisStyle.feedbackEasing } }
                                            IrisText {
                                                id: keyText
                                                anchors.centerIn: parent
                                                text: hint.modelData.key
                                                color: hint.buttonHovered ? (IrisStyle.lineMarks ? IrisStyle.text : IrisStyle.accent) : IrisStyle.subtext
                                                font.family: Appearance.font.family.monospace
                                                font.pixelSize: IrisStyle.typeMeta
                                                font.weight: IrisStyle.weight(Font.Bold)
                                            }
                                        }
                                        IrisText {
                                            Layout.alignment: Qt.AlignVCenter
                                            Layout.fillWidth: true
                                            elide: Text.ElideRight
                                            text: hint.modelData.label
                                            color: hint.buttonHovered ? IrisStyle.text : IrisStyle.subtext
                                            font.pixelSize: IrisStyle.typeMeta
                                            font.weight: IrisStyle.weight(Font.Medium)
                                        }
                                    }
                                }
                            }
                        }
                    }

                    Item {
                        id: results
                        Layout.row: body.fieldLast ? 0 : 3
                        Layout.fillWidth: true
                        visible: !root.browsing
                        // Compute the exact natural height without creating offscreen rows.
                        readonly property var rowMetrics: {
                            let y = Math.round(8 * stage.d)
                            const rows = []
                            for (let i = 0; i < root.keyedResults.length; ++i) {
                                const entry = root.keyedResults[i]
                                const header = !root.wholeList && (i === 0 || root.sectionAt(i) !== root.sectionAt(i - 1))
                                const head = header ? Math.round((i === 0 ? 24 : 30) * stage.d) : 0
                                const height = root.clipboardMode ? Math.round(52 * stage.d)
                                    : Math.round((i === 0 && entry.type === Translation.tr("Math") ? 66
                                        : i === 0 && !root.wholeList ? 58 : root.actionMode || entry.fuzzy ? 48 : 40) * stage.d)
                                rows.push({ y: y, rowY: head, rowHeight: height })
                                y += head + height
                            }
                            return { rows: rows, height: y + Math.round(8 * stage.d) }
                        }
                        readonly property real contentHeight: root.keyedResults.length ? rowMetrics.height : miss.implicitHeight + Math.round(30 * stage.d)
                        // The list of every app keeps its size while words narrow it, and ends on a whole row.
                        implicitHeight: root.listed && !root.clipboardMode && !root.actionMode
                            ? 2 * Math.round(8 * stage.d) + (root.resultLimit + 2) * Math.round(40 * stage.d) : results.contentHeight
                        Layout.fillHeight: true
                        Layout.minimumHeight: Math.min(results.implicitHeight, Math.round(96 * stage.d))
                        function reveal(index: int): void {
                            const target = results.rowMetrics.rows[index]
                            if (!target) return
                            const top = target.y + (index === 0 ? 0 : target.rowY)
                            const bottom = target.y + target.rowY + target.rowHeight
                            let to = resultsFlick.contentY
                            if (top < resultsFlick.contentY) to = Math.max(0, top - 8 * stage.d)
                            else if (bottom > resultsFlick.contentY + resultsFlick.height)
                                to = Math.min(resultsFlick.contentHeight - resultsFlick.height, bottom - resultsFlick.height + 8 * stage.d)
                            if (Math.abs(to - resultsFlick.contentY) < 1) return
                            if (!IrisStyle.motionEnabled) { resultsFlick.contentY = to; return }
                            revealGlide.to = to
                            revealGlide.restart()
                        }
                        NumberAnimation {
                            id: revealGlide
                            target: resultsFlick
                            property: "contentY"
                            duration: IrisStyle.duration(180)
                            easing.type: IrisStyle.feedbackEasing
                        }
                        Connections {
                            target: root
                            function onSelectedIndexChanged(): void { results.reveal(root.selectedIndex) }
                        }
                        Connections {
                            target: LauncherSearch
                            function onQueryChanged(): void { revealGlide.stop(); resultsFlick.contentY = 0 }
                        }

                        Flickable {
                            IrisScrollFeel {}
                            id: resultsFlick
                            anchors.fill: parent
                            contentWidth: width
                            contentHeight: results.contentHeight
                            clip: true
                            interactive: contentHeight > height + 1
                            onContentYChanged: if (contentY + height > contentHeight - 120 * stage.d) root.loadMoreClipboard()

                            Rectangle {
                                id: highlight
                                readonly property var target: results.rowMetrics.rows[root.selectedIndex] ?? null
                                visible: target !== null
                                x: 8 * stage.d
                                width: parent.width - 16 * stage.d
                                y: target ? target.y + target.rowY : 0
                                height: target?.rowHeight ?? 0
                                radius: IrisStyle.concentric(surface.radius, 8 * stage.d, IrisStyle.radiusRow)
                                color: IrisStyle.rowSelectionFill
                                IrisSkin { part: "listMark"; host: highlight }
                                Behavior on y { NumberAnimation { duration: IrisStyle.duration(110); easing.type: IrisStyle.feedbackEasing } }
                                Behavior on height { NumberAnimation { duration: IrisStyle.duration(110); easing.type: IrisStyle.feedbackEasing } }
                            }

                            IrisEmpty {
                                id: miss
                                x: Math.round(20 * stage.d)
                                y: Math.round(10 * stage.d)
                                width: Math.max(0, parent.width - 2 * x)
                                visible: root.visibleResults.length === 0
                                extent: Math.round(74 * stage.d)
                                text: root.actionMode ? Translation.tr("Nothing by that name. Fewer letters find more.")
                                    : Translation.tr("No results. Try fewer letters, or / for every action.")
                            }

                            // Keep only the viewport and a small margin alive, with exact offsets.
                            // The model changes at row boundaries, not on every scroll pixel.
                            readonly property int firstRow: {
                                const low = contentY - 96 * stage.d
                                const rows = results.rowMetrics.rows
                                let i = 0
                                while (i < rows.length && rows[i].y + rows[i].rowY + rows[i].rowHeight < low) ++i
                                return i
                            }
                            readonly property int endRow: {
                                // Layout can briefly take its natural height before the chassis
                                // clamps it. Never instantiate the full result set in that pass.
                                const high = contentY + Math.min(height, Math.max(0, surface.room)) + 96 * stage.d
                                const rows = results.rowMetrics.rows
                                let i = firstRow
                                while (i < rows.length && rows[i].y <= high) ++i
                                return i
                            }
                            Repeater {
                                id: resultRepeater
                                model: ScriptModel {
                                    objectProp: "rowKey"
                                    values: root.keyedResults.slice(resultsFlick.firstRow, resultsFlick.endRow)
                                }
                                Column {
                                    id: result
                                    required property var modelData
                                    required property int index
                                    readonly property int resultIndex: modelData.resultIndex
                                    readonly property bool topHit: result.resultIndex === 0 && !root.clipboardMode && !root.wholeList
                                    readonly property bool mathHit: result.topHit && result.modelData?.type === Translation.tr("Math")
                                    readonly property bool clipImage: root.clipboardMode
                                        && Cliphist.entryIsImage(String(result.modelData?.rawValue ?? ""))
                                    readonly property bool selected: root.selectedIndex === result.resultIndex
                                    readonly property var mark: root.clipboardMode
                                        ? root.clipMark(String(result.modelData?.name ?? ""))
                                        : ({ glyph: "", tint: result.modelData?.tint ?? root.kindTint(String(result.modelData?.type ?? "")) })
                                    readonly property bool showHeader: !root.wholeList && (result.resultIndex === 0
                                        || root.sectionAt(result.resultIndex) !== root.sectionAt(result.resultIndex - 1))
                                    readonly property real rowY: row.y
                                    readonly property real rowHeight: row.height
                                    width: resultsFlick.width
                                    y: results.rowMetrics.rows[result.resultIndex]?.y ?? 0

                                    Item {
                                        id: sectionHead
                                        visible: result.showHeader
                                        width: parent.width
                                        height: results.rowMetrics.rows[result.resultIndex]?.rowY ?? 0
                                        // A section's name, which a Design may set as its own mark (the `sectionTab`
                                        // part): its line colour is the area's in "/", the kind's elsewhere, none
                                        // for the top hit and the clipboard.
                                        readonly property string title: root.sectionAt(result.resultIndex)
                                        readonly property var tint: root.clipboardMode || result.topHit ? null
                                            : root.actionMode ? (result.modelData?.areaTint ?? null)
                                            : root.kindTint(String(result.modelData?.type ?? ""))
                                        readonly property bool first: result.resultIndex === 0
                                        IrisSkin {
                                            id: sectionTab
                                            part: "sectionTab"
                                            host: sectionHead
                                        }
                                        IrisText {
                                            visible: !sectionTab.active
                                            x: 20 * stage.d
                                            height: parent.height
                                            verticalAlignment: Text.AlignBottom
                                            bottomPadding: 5 * stage.d
                                            text: root.sectionAt(result.resultIndex)
                                            color: IrisStyle.muted
                                            font.pixelSize: IrisStyle.typeMeta
                                            font.weight: IrisStyle.weight(Font.DemiBold)
                                        }
                                        IrisButton {
                                            visible: root.clipboardMode && result.resultIndex === 0
                                            anchors.right: parent.right
                                            anchors.rightMargin: 12 * stage.d
                                            anchors.bottom: parent.bottom
                                            anchors.bottomMargin: 2 * stage.d
                                            implicitHeight: Math.round(22 * stage.d)
                                            quiet: !stage.confirmWipe
                                            danger: stage.confirmWipe
                                            text: stage.confirmWipe ? Translation.tr("Clear everything?") : Translation.tr("Clear all")
                                            onClicked: {
                                                if (!stage.confirmWipe) {
                                                    stage.confirmWipe = true
                                                    wipeDisarm.restart()
                                                    return
                                                }
                                                stage.confirmWipe = false
                                                Cliphist.wipe()
                                                root.selectedIndex = 0
                                            }
                                        }
                                    }

                                    MouseArea {
                                        id: row
                                        x: 8 * stage.d
                                        width: parent.width - 16 * stage.d
                                        height: results.rowMetrics.rows[result.resultIndex]?.rowHeight ?? 0
                                        hoverEnabled: true
                                        cursorShape: root.pointerSelectionArmed ? Qt.PointingHandCursor : Qt.BlankCursor
                                        Accessible.role: Accessible.Button
                                        Accessible.name: String(result.modelData?.name ?? "")
                                        onPositionChanged: event => {
                                            if (root.armPointerSelection(row, event) && !result.selected)
                                                root.selectedIndex = result.resultIndex
                                        }
                                        onClicked: {
                                            root.pointerSelectionArmed = true
                                            root.selectedIndex = result.resultIndex
                                            root.executeSelected()
                                        }

                                        RowLayout {
                                            anchors.fill: parent
                                            anchors.leftMargin: 12 * stage.d
                                            anchors.rightMargin: 14 * stage.d
                                            spacing: 12 * stage.d

                                            // Its place as a part number (an indexed Design): Alt and the figure open it.
                                            IrisText {
                                                visible: IrisStyle.indexed
                                                Layout.alignment: Qt.AlignVCenter
                                                Layout.preferredWidth: codeWidth.advanceWidth
                                                Layout.rightMargin: -4 * stage.d
                                                text: IrisStyle.indexLabel(result.resultIndex)
                                                defaultFont: IrisStyle.fontNumbers
                                                font.pixelSize: IrisStyle.typeMeta
                                                font.weight: IrisStyle.weight(Font.Bold)
                                                font.features: { "tnum": 1 }
                                                color: result.selected ? IrisStyle.rowSelectionInk : IrisStyle.textTertiary
                                                TextMetrics {
                                                    id: codeWidth
                                                    font.family: IrisStyle.fontNumbers
                                                    font.pixelSize: IrisStyle.typeMeta
                                                    font.weight: IrisStyle.weight(Font.Bold)
                                                    text: "00"
                                                }
                                            }

                                            Item {
                                                id: lead
                                                readonly property real size: Math.round((result.topHit ? 34 : 26) * stage.d)
                                                Layout.alignment: Qt.AlignVCenter
                                                Layout.preferredWidth: root.clipboardMode ? Math.round(64 * stage.d) : Math.round(34 * stage.d)
                                                Layout.preferredHeight: root.clipboardMode ? Math.round(40 * stage.d) : lead.size

                                                Rectangle {
                                                    anchors.fill: parent
                                                    visible: root.clipboardMode
                                                    radius: IrisStyle.radiusRow
                                                    color: IrisStyle.fillQuiet
                                                    Loader {
                                                        id: thumbLoader
                                                        anchors.centerIn: parent
                                                        active: result.clipImage
                                                        sourceComponent: CliphistImage {
                                                            entry: String(result.modelData?.rawValue ?? "")
                                                            maxWidth: lead.width - Math.round(4 * stage.d)
                                                            maxHeight: lead.height - Math.round(4 * stage.d)
                                                            color: "transparent"
                                                            radius: IrisStyle.radiusChip
                                                        }
                                                    }
                                                    MaterialSymbol {
                                                        anchors.centerIn: parent
                                                        visible: !result.clipImage
                                                        text: result.mark.glyph
                                                        iconSize: Math.round(19 * stage.d)
                                                        color: result.mark.tint
                                                    }
                                                }

                                                Item {
                                                    visible: !root.clipboardMode
                                                    anchors.left: parent.left
                                                    anchors.verticalCenter: parent.verticalCenter
                                                    width: lead.size
                                                    height: lead.size
                                                    Loader {
                                                        anchors.fill: parent
                                                        active: result.modelData?.iconType === LauncherSearchResult.IconType.System
                                                        sourceComponent: SmartAppIcon {
                                                            icon: result.modelData?.iconName ?? "application-x-executable"
                                                            fallback: "application-x-executable"
                                                            iconSize: lead.size
                                                        }
                                                    }
                                                    Loader {
                                                        anchors.centerIn: parent
                                                        active: result.modelData?.iconType === LauncherSearchResult.IconType.Text
                                                        sourceComponent: IrisText {
                                                            text: result.modelData?.iconName ?? ""
                                                            // A text mark (an emoji, a symbol) is a glyph: it fills its lead as an icon would.
                                                            font.pixelSize: Math.round(lead.size * 0.75)
                                                        }
                                                    }
                                                    IrisSquircle {
                                                        anchors.fill: parent
                                                        visible: result.modelData?.iconType !== LauncherSearchResult.IconType.System
                                                            && result.modelData?.iconType !== LauncherSearchResult.IconType.Text
                                                        tint: result.mark.tint
                                                        glyph: result.modelData?.iconName || "search"
                                                        glyphShare: 0.58
                                                    }
                                                }
                                            }

                                            ColumnLayout {
                                                Layout.fillWidth: true
                                                spacing: 1
                                                IrisText {
                                                    Layout.fillWidth: true
                                                    readonly property bool emphasise: !root.clipboardMode && !result.mathHit
                                                        && result.modelData?.fontType !== LauncherSearchResult.FontType.Monospace
                                                    textFormat: emphasise || result.mathHit ? Text.StyledText : Text.PlainText
                                                    color: result.selected ? IrisStyle.rowSelectionLabel : IrisStyle.text
                                                    // A Design of plain marks keeps its caution colour for caution: the sign is set in the ink.
                                                    readonly property color equals: !IrisStyle.lineMarks ? IrisStyle.secondaryAccent
                                                        : result.selected ? IrisStyle.rowSelectionDetail : IrisStyle.textTertiary
                                                    text: result.clipImage ? Translation.tr("Image")
                                                        : result.mathHit
                                                            ? "<font color='" + equals + "'>=</font> " + root.escapeHtml(String(result.modelData?.name ?? ""))
                                                        : emphasise ? root.emphasised(String(result.modelData?.name ?? ""),
                                                            result.selected ? IrisStyle.rowSelectionDetail : IrisStyle.textSecondary)
                                                        : String(result.modelData?.name ?? "")
                                                    // A sum's answer is a figure; the top hit is the one name that leads; every
                                                    // other result is read by its match, set heavier than the rest of the name.
                                                    font.family: result.mathHit ? IrisStyle.fontNumbers
                                                        : result.modelData?.fontType === LauncherSearchResult.FontType.Monospace
                                                        ? Appearance.font.family.monospace : IrisStyle.fontMain
                                                    font.features: result.mathHit ? ({ "tnum": 1 }) : ({})
                                                    font.pixelSize: result.mathHit ? IrisStyle.typeDisplay : result.topHit ? IrisStyle.typeHeadline : IrisStyle.typeBody
                                                    font.weight: result.mathHit ? IrisStyle.figureWeight : IrisStyle.weight(result.topHit ? Font.DemiBold : Font.Normal)
                                                    font.letterSpacing: result.mathHit ? IrisStyle.tracking(IrisStyle.typeDisplay) : 0
                                                    elide: Text.ElideRight
                                                }
                                                IrisText {
                                                    Layout.fillWidth: true
                                                    visible: (result.topHit || root.actionMode || Boolean(result.modelData?.fuzzy)) && text.length > 0
                                                    text: result.mathHit ? root.settled
                                                        : result.modelData?.comment || result.modelData?.genericName || result.modelData?.type || ""
                                                    color: result.selected ? IrisStyle.rowSelectionDetail : IrisStyle.subtext
                                                    font.pixelSize: IrisStyle.typeMeta
                                                    elide: Text.ElideRight
                                                }
                                            }

                                            IrisText {
                                                visible: text.length > 0
                                                text: result.clipImage && thumbLoader.item
                                                    ? thumbLoader.item.imageWidth + " × " + thumbLoader.item.imageHeight : ""
                                                color: IrisStyle.textTertiary
                                                font.pixelSize: IrisStyle.typeMeta
                                                font.features: { "tnum": 1 }
                                            }
                                            IrisIconButton {
                                                visible: root.clipboardMode && (result.selected || row.containsMouse)
                                                Layout.preferredWidth: Math.round(26 * stage.d)
                                                Layout.preferredHeight: Math.round(26 * stage.d)
                                                materialIcon: "delete"
                                                iconSize: Math.round(16 * stage.d)
                                                foreground: result.selected ? IrisStyle.rowSelectionLabel : IrisStyle.text
                                                Accessible.name: Translation.tr("Delete from history")
                                                onClicked: {
                                                    Cliphist.deleteEntry(String(result.modelData?.rawValue ?? ""))
                                                    root.selectedIndex = Math.max(0, Math.min(root.selectedIndex, root.visibleResults.length - 2))
                                                }
                                            }
                                            MaterialSymbol {
                                                visible: Boolean(result.modelData?.pick) && result.modelData.isOn()
                                                text: "check"
                                                iconSize: Math.round(18 * stage.d)
                                                color: result.selected ? IrisStyle.rowSelectionInk : IrisStyle.accent
                                            }
                                            IrisSwitch {
                                                visible: typeof result.modelData?.isOn === "function" && !result.modelData?.pick
                                                on: visible && result.modelData.isOn()
                                                name: String(result.modelData?.name ?? "")
                                                onToggled: {
                                                    root.selectedIndex = result.resultIndex
                                                    root.executeSelected()
                                                }
                                            }
                                            IrisText {
                                                visible: result.selected && text.length > 0 && typeof result.modelData?.isOn !== "function"
                                                text: String(result.modelData?.verb ?? "")
                                                color: IrisStyle.rowSelectionDetail
                                                font.pixelSize: IrisStyle.typeMeta
                                            }
                                            Rectangle {
                                                visible: result.selected
                                                Layout.preferredWidth: Math.round(24 * stage.d)
                                                Layout.preferredHeight: Math.round(20 * stage.d)
                                                radius: IrisStyle.radiusChip
                                                color: IrisStyle.lineMarks ? "transparent" : IrisStyle.fill
                                                border.width: IrisStyle.lineMarks ? Math.max(1, Math.round(stage.d)) : 0
                                                border.color: IrisStyle.rowSelectionLabel
                                                MaterialSymbol {
                                                    anchors.centerIn: parent
                                                    text: "keyboard_return"
                                                    iconSize: Math.round(14 * stage.d)
                                                    color: IrisStyle.rowSelectionLabel
                                                }
                                            }
                                        }
                                    }
                                }
                            }
                        }
                    }
                }
            }
        }
    }

}
