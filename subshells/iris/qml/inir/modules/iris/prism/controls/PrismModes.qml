pragma ComponentBehavior: Bound
import QtQuick
import Quickshell.Widgets
import inir.services
import inir.modules.common
import inir.modules.common.glyph
import inir.modules.iris.style
import inir.modules.iris.prism.core
import inir.modules.iris.prism.fx
import "../../settings/IrisSketches.js" as Sketches
import "../../../common/glyph/GlyphArt.js" as Glyphs

// A few choices as cards: each shows what it does (the screen with the thing in its place, the path it moves along, the
// design's panes) in its own dark well, its name under it. The chosen one takes the accent's wash and its check.

Column {
    id: root
    property var choices: []
    property var current
    property bool wide: false
    // A narrow page (Edit Mode's side): smaller pictures, more of them on a line.
    property bool compact: false
    signal picked(var value)
    property int pointed: -1
    // Album's pick: the picture ringed, its name under its middle, and nothing else said until it is asked.
    readonly property bool plain: PrismTheme.tones !== null && PrismTheme.tones !== undefined && !root.patterns
    spacing: PrismTheme.dp(10)

    // The key these choices set: a place, an edge or a movement is drawn as what it does.
    property string path: ""
    readonly property bool pointer: root.path === "appearance.glyph.hand"
    readonly property bool patterns: root.pointer || root.path === "background.effects.glyphs.pattern"
    readonly property bool renderers: root.path === "background.effects.glyphs.mode"
    readonly property url wallpaper: Wallpapers.stillUrlFor(String(Wallpapers.effectiveWallpaperPath ?? ""))
    function placeOf(choice: var): var { return (choice.sketch?.length ?? 0) > 0 ? null : Sketches.scene(root.path, choice.value) }
    function pathOf(choice: var): var {
        if (root.path === "iris.appearance.theme.curve")
            return Sketches.bezierPath(IrisStyle.curves[choice.value] ?? Array.from(Config.options?.iris?.appearance?.theme?.curvePoints ?? IrisStyle.curves.expressive))
        const style = root.path === "iris.appearance.morph" ? IrisStyle.morphStyles[choice.value] : null
        return !style ? [] : style.curve ? Sketches.bezierPath(IrisStyle.directCurve) : Sketches.springPath(style.emerge.response, style.emerge.bounce ?? 0, 2.4)
    }

    readonly property real gap: PrismTheme.dp(10)
    readonly property real inset: PrismTheme.dp(5)
    readonly property real aspect: root.renderers ? 0.52 : root.patterns ? (root.across < 6 ? 0.36 : 0.52) : root.wide ? 0.34 : 0.62
    readonly property real least: root.patterns ? PrismTheme.dp(108) * IrisStyle.typeScale : root.wide ? PrismTheme.dp(176) : PrismTheme.dp(root.compact ? 86 : 112)
    readonly property real most: root.wide ? PrismTheme.dp(250) : PrismTheme.dp(168)
    property real named: PrismTheme.dp(16)
    readonly property int fit: Math.max(1, Math.floor((root.width + root.gap) / (root.least + root.gap)))
    readonly property int across: Math.max(1, Math.ceil(root.choices.length / Math.ceil(root.choices.length / root.fit)))
    readonly property real filled: Math.floor((root.width - root.gap * (root.across - 1)) / root.across)
    readonly property real cardWidth: root.renderers || root.patterns || root.choices.length > root.across ? root.filled : Math.min(root.most, root.filled)
    readonly property int chosen: root.choices.findIndex(choice => JSON.stringify(choice.value) === JSON.stringify(root.current))
    readonly property int shown: root.pointed >= 0 ? root.pointed : root.chosen

    function step(from: int, by: int): void {
        const to = from + by
        if (to < 0 || to >= root.choices.length) return
        cards.itemAt(to)?.forceActiveFocus()
    }

    // One still for all six swatches. A video uses its published poster, never another decoder.
    Image {
        id: sample
        visible: false
        width: Math.max(1, root.cardWidth - 2 * root.inset)
        height: Math.round(width * root.aspect)
        source: (root.patterns || root.renderers) && root.visible ? root.wallpaper : ""
        sourceSize.width: PrismTheme.dp(root.pointer ? 960 : 480)
        fillMode: Image.PreserveAspectCrop
        asynchronous: true
    }

    ShaderEffectSource {
        id: swatch
        visible: false
        sourceItem: root.patterns && sample.status === Image.Ready ? sample : null
        smooth: true
        mipmap: true
    }
    Loader {
        width: root.width
        active: root.pointer && root.visible
        visible: active
        height: active ? Math.min(PrismTheme.dp(156), Math.round(width * 0.28)) : 0
        sourceComponent: ClippingRectangle {
            radius: PrismTheme.cardRadius
            color: PrismTheme.night
            Item {
                id: scene
                anchors.fill: parent
                PrismFlow { anchors.fill: parent; visible: still.status !== Image.Ready; tint: "blue"; seed: 0.57 }
                Image { id: still; anchors.fill: parent; source: sample.source; sourceSize: sample.sourceSize; asynchronous: true; fillMode: Image.PreserveAspectCrop }
            }
            GlyphField {
                anchors.fill: parent
                source: scene
                surface: "preview"
                active: PrismTheme.motion
                tint: PrismTheme.accent
                warmth: IrisStyle.secondaryAccent
                hand: root.current === "auto" ? Glyph.familyHand : String(root.current ?? "")
            }
        }
    }

    Grid {
        columns: root.across
        spacing: root.gap
        Repeater {
            id: cards
            model: root.choices
            delegate: Item {
                id: card
                required property var modelData
                required property int index
                readonly property bool chosen: card.index === root.chosen
                readonly property bool sketched: (card.modelData.sketch?.length ?? 0) > 0
                readonly property var place: root.placeOf(card.modelData)
                readonly property var course: root.pathOf(card.modelData)
                // A material is shown as a sheet of itself over the person's wallpaper.
                readonly property bool sheet: !card.sketched && card.modelData.swatch !== undefined && card.modelData.swatch !== null
                function pick(): void { if (!card.chosen) root.picked(card.modelData.value) }
                readonly property bool awake: area.containsMouse || card.activeFocus
                implicitWidth: root.cardWidth
                implicitHeight: well.height + root.inset + Math.ceil(root.named) + PrismTheme.dp(18)
                activeFocusOnTab: true
                Accessible.role: Accessible.RadioButton
                Accessible.name: words.text
                Accessible.description: Translation.tr(String(card.modelData.detail ?? ""))
                PrismHint { say: root.plain ? Translation.tr(String(card.modelData.detail ?? "")) : ""; extraVisibleCondition: area.containsMouse }
                Accessible.checked: card.chosen
                Accessible.onPressAction: card.pick()
                Keys.onReturnPressed: card.pick()
                Keys.onSpacePressed: card.pick()
                Keys.onLeftPressed: root.step(card.index, -1)
                Keys.onRightPressed: root.step(card.index, 1)
                Keys.onUpPressed: root.step(card.index, -root.across)
                Keys.onDownPressed: root.step(card.index, root.across)
                onActiveFocusChanged: {
                    if (card.activeFocus) root.pointed = card.index
                    else if (root.pointed === card.index && !area.containsMouse) root.pointed = -1
                }

                Rectangle {
                    anchors.fill: parent
                    radius: PrismTheme.dp(15)
                    visible: !root.plain
                    color: area.pressed ? PrismTheme.fillPress : card.awake ? PrismTheme.fillHover : "transparent"
                    Behavior on color { enabled: !Recolour.moving; ColorAnimation { duration: PrismTheme.ms(160); easing.type: Easing.OutCubic } }
                }
                // Chosen, the accent rises from the card's foot, where its name stands.
                Rectangle {
                    anchors.fill: parent
                    radius: PrismTheme.dp(15)
                    opacity: card.chosen && !root.plain ? 1 : 0
                    visible: opacity > 0
                    gradient: Gradient {
                        GradientStop { position: 0; color: PrismTheme.wash(PrismTheme.accent) }
                        GradientStop { position: 1; color: PrismTheme.washNear(PrismTheme.accent) }
                    }
                    Behavior on opacity { NumberAnimation { duration: PrismTheme.ms(200); easing.type: Easing.OutCubic } }
                }
                // The picture's own well, the night in every scheme as the screen it stands for; a sketch on Album's page is
                // printed on the page's own stock.
                ClippingRectangle {
                    id: well
                    x: root.inset
                    y: root.inset
                    width: card.width - 2 * root.inset
                    height: Math.round(width * root.aspect)
                    radius: PrismTheme.dp(10)
                    color: card.sketched && PrismTheme.tones ? PrismTheme.tones.key : PrismTheme.night
                    Image {
                        visible: card.place !== null || card.sheet
                        anchors.fill: parent
                        source: visible ? root.wallpaper : ""
                        sourceSize.width: PrismTheme.dp(240)
                        fillMode: Image.PreserveAspectCrop
                        asynchronous: true
                        opacity: card.sheet ? 1 : 0.5
                    }
                    Loader {
                        active: card.sheet
                        x: Math.round(well.width * 0.2)
                        y: Math.round(well.height * 0.24)
                        width: well.width
                        height: well.height
                        sourceComponent: Rectangle {
                            id: body
                            readonly property color words: PrismTheme.lum(body.color) > 0.5 ? PrismTheme.night : PrismTheme.paper
                            radius: PrismTheme.dp(9)
                            color: card.modelData.swatch
                            border.width: 1
                            border.color: Qt.alpha(body.words, 0.09)
                            Column {
                                x: Math.round(well.width * 0.12)
                                y: Math.round(well.height * 0.17)
                                spacing: PrismTheme.dp(5)
                                Repeater {
                                    model: [0.34, 0.5, 0.42]
                                    Rectangle {
                                        required property real modelData
                                        required property int index
                                        width: Math.round(well.width * modelData)
                                        height: PrismTheme.dp(index === 0 ? 5 : 4)
                                        radius: height / 2
                                        color: index === 2 ? PrismTheme.glow : Qt.alpha(body.words, index === 0 ? 0.9 : 0.36)
                                    }
                                }
                            }
                        }
                    }
                    Loader {
                        anchors.fill: parent
                        active: String(card.modelData.picture ?? "").length > 0
                        sourceComponent: Image {
                            source: card.modelData.picture
                            sourceSize.width: PrismTheme.dp(480)
                            fillMode: Image.PreserveAspectCrop
                            asynchronous: true
                            mipmap: true
                        }
                    }
                    PrismSketch {
                        visible: card.sketched || card.place !== null
                        anchors.fill: parent
                        anchors.margins: card.sketched ? PrismTheme.dp(7) : 0
                        ink: card.sketched && PrismTheme.tones ? PrismTheme.ink : PrismTheme.paper
                        shapes: card.sketched ? card.modelData.sketch : card.place ?? []
                    }
                    Loader {
                        anchors.fill: parent
                        active: card.course.length > 0
                        sourceComponent: PrismPath { points: card.course; running: card.awake }
                    }
                    Loader {
                        anchors.fill: parent
                        active: root.patterns && sample.status === Image.Ready
                        sourceComponent: GlyphBreeze {
                            picture: swatch
                            specimen: true
                            accent: PrismTheme.accent
                            hand: card.modelData.value === "auto" ? (root.pointer ? Glyph.familyHand : Glyph.hand) : card.modelData.value
                            scaleFactor: 1.48
                            strength: 1.15
                        }
                    }
                    Loader {
                        anchors.fill: parent
                        active: root.renderers && sample.status === Image.Ready
                        sourceComponent: GlyphArt {
                            readonly property var options: Config.options.background.effects.glyphs
                            picture: sample
                            live: card.awake && PrismTheme.motion
                            cached: true
                            frameLimit: 20
                            defaultHand: Glyph.hand
                            breeze: card.modelData.value === "breeze" ? options : null
                            source: breeze || options.source === "wallpaper" ? "picture" : options.source
                            word: options.word
                            theme: [PrismTheme.night, PrismTheme.accent, PrismTheme.paper, IrisStyle.secondaryAccent]
                            settings: Glyphs.settings(key => options[key] ?? Glyphs.wallpaperFallback(Glyphs.option(key)))
                        }
                    }
                    Loader {
                        anchors.fill: parent
                        active: sample.status !== Image.Ready && !card.modelData.picture && !card.sketched && !card.sheet && card.place === null && card.course.length === 0
                        sourceComponent: PrismLight {
                            night: true
                            glyph: String(card.modelData.glyph ?? "radio_button_unchecked")
                            seed: 0.2 + card.index * 0.37
                            centre: Qt.point(0.5, 0.54)
                            reach: 0.92
                            awake: card.chosen || card.awake
                        }
                    }
                }
                Rectangle {
                    visible: card.activeFocus && !root.plain
                    anchors.fill: parent
                    radius: PrismTheme.dp(15)
                    color: "transparent"
                    border.width: PrismTheme.dp(2)
                    border.color: PrismTheme.accent
                }
                Rectangle {
                    visible: root.plain && (card.chosen || card.activeFocus)
                    anchors.fill: well
                    anchors.margins: -PrismTheme.dp(3)
                    radius: well.radius + PrismTheme.dp(3)
                    color: "transparent"
                    border.width: PrismTheme.dp(2)
                    border.color: card.activeFocus && !card.chosen ? PrismTheme.ink2 : PrismTheme.accent
                }
                PrismText {
                    id: words
                    x: root.plain ? 0 : PrismTheme.dp(11)
                    horizontalAlignment: root.plain ? Text.AlignHCenter : Text.AlignLeft
                    y: well.y + well.height + PrismTheme.dp(8)
                    width: root.plain ? card.width : card.width - x - (tick.visible && !root.patterns ? PrismTheme.dp(30) : PrismTheme.dp(9))
                    text: Translation.tr(String(card.modelData.label ?? ""))
                    color: card.chosen || card.awake ? PrismTheme.ink : PrismTheme.ink2
                    font.pixelSize: PrismTheme.small
                    font.weight: Font.DemiBold
                    wrapMode: root.patterns ? Text.Wrap : Text.WordWrap
                    maximumLineCount: 2
                    elide: Text.ElideRight
                    onImplicitHeightChanged: root.named = Math.max(root.named, words.implicitHeight)
                }
                Rectangle {
                    id: tick
                    visible: card.chosen && !root.plain
                    x: card.width - width - PrismTheme.dp(9)
                    y: root.patterns ? well.y + PrismTheme.dp(4) : words.y + Math.round((Math.min(words.height, PrismTheme.dp(16)) - height) / 2)
                    width: PrismTheme.dp(17)
                    height: width
                    radius: width / 2
                    color: PrismTheme.accent
                    PrismGlyph {
                        anchors.centerIn: parent
                        text: "check"
                        glyphWeight: Font.Bold
                        iconSize: PrismTheme.dp(13)
                        color: PrismTheme.inkAccent
                    }
                }
                MouseArea {
                    id: area
                    anchors.fill: parent
                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor
                    onContainsMouseChanged: {
                        if (area.containsMouse) root.pointed = card.index
                        else if (root.pointed === card.index && !card.activeFocus) root.pointed = -1
                    }
                    onClicked: card.pick()
                }
            }
        }
    }

    Item {
        width: root.width
        height: childrenRect.height
        visible: !root.plain && root.choices.some(choice => String(choice.detail ?? "").length > 0)
        Repeater {
            model: root.choices
            delegate: PrismText {
                required property var modelData
                required property int index
                width: root.width
                text: Translation.tr(String(modelData.detail ?? ""))
                color: PrismTheme.ink2
                font.pixelSize: PrismTheme.small
                wrapMode: Text.WordWrap
                opacity: root.shown === index ? 1 : 0
                Behavior on opacity { NumberAnimation { duration: PrismTheme.ms(140); easing.type: Easing.OutCubic } }
            }
        }
    }
}
