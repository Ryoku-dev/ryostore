import QtQuick
import QtQuick.Shapes
import shell.services
import "styles"
import "lib/shapes.js" as Shapes
import Ryoku.Ui.Singletons
import "lib/strings.js" as Strings
import "styles/i18n.js" as Translate

// The music card that opens over the pill: large cover, title, artist, album,
// progress with times and seek, the transport and the player's name, laid out and
// moved in the style's way. It is drawn on a 288 x 448 sheet and scaled by
// `unit`. No border and no shadow.
Item {
    id: card

    required property var look
    required property string edge
    required property var track
    property bool open: false

    readonly property bool hovered: pointer.hovered
    readonly property bool dragging: bar.drag >= 0
    readonly property real reveal: way.reveal
    readonly property real unit: card.look.cardScale
    function u(n) { return Math.round(n * card.unit); }
    function f(n) { return Math.max(8, Math.round(n * card.unit)); }

    readonly property bool cut: card.look.cut
    readonly property bool facet: card.look.facet
    readonly property bool settle: card.look.settle
    readonly property bool runes: card.look.has("runes")
    readonly property bool sideways: card.edge === "left" || card.edge === "right"
    readonly property real bigCut: card.u(28)

    width: card.look.cardWidth
    height: card.look.cardHeight
    visible: way.reveal > 0

    Entrance {
        id: way
        look: card.look
        on: card.open
        inMs: card.look.cardInMs
        outMs: card.look.cardOutMs
    }

    HoverHandler {
        id: pointer
        enabled: card.open
    }

    // ── the song's clock, only while the card shows ─────────────────────
    readonly property bool wantsClock: way.reveal > 0
    onWantsClockChanged: card.track.hold(card, card.wantsClock)
    Component.onCompleted: card.track.hold(card, card.wantsClock)
    Component.onDestruction: card.track.hold(card, false)

    readonly property bool radio: card.track.radio
    readonly property real duration: card.track.duration
    readonly property real position: card.track.position
    readonly property bool seekable: card.track.present && card.duration > 0 && card.track.player !== null
        && card.track.player.canSeek
    function clock(seconds) { return card.duration > 0 ? Music.stamp(seconds) : "--:--"; }

    // facet: a part shows once the 45-degree front has passed its middle
    function gate(cx, cy) {
        if (!card.facet || way.reveal >= 1)
            return 1;
        const front = way.reveal * (card.width + card.height);
        return Math.max(0, Math.min(1, (front - (card.u(cx) - card.u(cy) + card.height)) / card.u(48) + 0.5));
    }

    // "cut": a straight edge unrolls the card away from the dock
    Item {
        id: wipe
        readonly property bool running: card.cut && way.reveal < 1
        clip: wipe.running
        width: wipe.running && card.sideways ? Math.round(card.width * way.reveal) : card.width
        height: wipe.running && !card.sideways ? Math.round(card.height * way.reveal) : card.height
        x: card.edge === "right" ? card.width - width : 0
        y: card.edge === "bottom" ? card.height - height : 0

        Item {
            id: face
            x: -wipe.x
            y: -wipe.y
            width: card.width
            height: card.height

            // "settle": drifts up from the pill, growing a little as it fades in
            readonly property real drift: card.settle ? (1 - way.reveal) * card.u(24) : 0
            opacity: card.settle ? way.reveal : 1
            scale: card.settle ? 0.95 + 0.05 * way.reveal : 1
            transformOrigin: card.edge === "bottom" ? Item.Bottom : card.edge === "top" ? Item.Top
                : card.edge === "left" ? Item.Left : Item.Right
            transform: Translate {
                x: card.edge === "left" ? -face.drift : card.edge === "right" ? face.drift : 0
                y: card.edge === "top" ? -face.drift : card.edge === "bottom" ? face.drift : 0
            }

            Slab {
                anchors.fill: parent
                look: card.look
                radius: card.u(card.look.cardRadius)
                cut: card.bigCut
                // a breath of ink lifts the card off a window of the same colour
                fill: Qt.tint(card.look.surface, card.look.alpha(card.look.text, 0.035))
                reveal: card.facet ? way.reveal : 1
            }

            // ── settle: washes, spatter and a large faint glyph ─────────
            Item {
                visible: card.look.has("ink")
                anchors.fill: parent
                Shape {
                    anchors.fill: parent
                    preferredRendererType: Shape.CurveRenderer
                    ShapePath {
                        fillColor: card.look.alpha(card.look.secondary, 0.12)
                        strokeColor: "transparent"
                        PathSvg {
                            path: card.look.has("ink") ? Shapes.blob(card.u(206), card.u(96), card.u(76),
                                card.u(84), 11, 0.70, 0.36) : "M 0 0"
                        }
                    }
                    ShapePath {
                        fillColor: card.look.alpha(card.look.secondary, 0.08)
                        strokeColor: "transparent"
                        PathSvg {
                            path: card.look.has("ink") ? Shapes.blob(card.u(78), card.u(352), card.u(70),
                                card.u(82), 23, 0.68, 0.38) : "M 0 0"
                        }
                    }
                    ShapePath {
                        fillColor: card.look.alpha(card.look.accent, 0.34)
                        strokeColor: "transparent"
                        PathSvg {
                            path: card.look.has("ink") ? Shapes.speckles(card.width, card.u(250), 16, 31,
                                card.u(14), card.unit * 1.3) : "M 0 0"
                        }
                    }
                    ShapePath {
                        fillColor: card.look.alpha(card.look.secondary, 0.30)
                        strokeColor: "transparent"
                        PathSvg {
                            path: card.look.has("ink") ? Shapes.speckles(card.width, card.height, 22, 47,
                                card.u(14), card.unit) : "M 0 0"
                        }
                    }
                }
                Text {
                    text: card.look.glyphs.charAt(0)
                    x: card.width - width - card.u(10)
                    y: card.height - height - card.u(2)
                    font.family: card.look.cjkSerif
                    font.pixelSize: card.f(112)
                    color: card.look.alpha(card.look.secondary, 0.11)
                }
            }

            // ── facet: brackets, a ruler along the top, a filet ─────────
            Brackets {
                visible: card.look.has("brackets")
                anchors.fill: parent
                look: card.look
                inset: card.u(6)
                arm: card.u(14)
                startOpacity: card.gate(0, 0)
                endOpacity: card.gate(240, 200)
            }
            Repeater {
                model: card.look.has("ruler") ? 12 : 0
                delegate: Rectangle {
                    required property int index
                    width: Math.max(1, Math.round(card.unit))
                    height: card.u(index % 4 === 0 ? 7 : 4)
                    x: card.width - card.bigCut - card.u(8) - (11 - index) * card.u(5)
                    y: 0
                    color: card.look.alpha(card.look.accent, 0.55)
                    opacity: card.gate(220, 8)
                }
            }
            Rectangle {
                visible: card.facet
                x: card.bigCut
                y: card.height - height
                width: Math.round((card.width - card.bigCut) * way.reveal)
                height: Math.max(2, card.u(2))
                color: card.look.accent
            }

            // ── header: the style's own word, and the player ────────────
            Row {
                x: card.u(card.runes ? 26 : 20)
                y: card.u(15)
                height: card.u(20)
                spacing: card.u(7)
                opacity: card.gate(50, 25)

                Shape {
                    visible: card.look.ink
                    anchors.verticalCenter: parent.verticalCenter
                    width: card.u(11)
                    height: width
                    preferredRendererType: Shape.CurveRenderer
                    ShapePath {
                        fillColor: card.look.accent
                        strokeColor: "transparent"
                        PathSvg {
                            path: card.look.ink ? Shapes.blob(card.u(5.5), card.u(5.5), card.u(5.2),
                                card.u(5), 7, 0.76, 0.40) : "M 0 0"
                        }
                    }
                }
                Text {
                    anchors.verticalCenter: parent.verticalCenter
                    text: card.runes ? "ᛋᛟᛝ" : card.cut ? "再生中" : "音楽"
                    font.family: card.runes ? card.look.runeFamily : card.cut ? card.look.cjkSans : card.look.cjkSerif
                    font.pixelSize: card.f(card.runes ? 13 : 12)
                    font.weight: card.cut ? Font.Bold : Font.Normal
                    font.letterSpacing: card.u(card.settle ? 4 : 2)
                    color: card.facet ? card.look.accent : card.look.text
                }
                // equal dots after the word
                Repeater {
                    model: card.cut ? 5 : 0
                    delegate: Rectangle {
                        anchors.verticalCenter: parent.verticalCenter
                        width: Math.max(2, card.u(3))
                        height: width
                        radius: width / 2
                        color: card.look.alpha(card.look.secondary, 0.65)
                    }
                }
            }
            Text {
                objectName: "sourcePick"
                // with more than one player a click goes to the next
                readonly property string shown: (MediaSource.several && MediaSource.automatic ? "Auto · " : "")
                    + card.track.source
                x: card.width - width - card.u(card.runes ? 36 : 20)
                y: card.u(15) + (card.u(20) - height) / 2
                width: Math.min(implicitWidth, card.u(118))
                text: (card.settle ? shown : shown.toUpperCase()) + (MediaSource.several ? "  ⇄" : "")
                textFormat: Text.PlainText
                elide: Text.ElideRight
                maximumLineCount: 1
                color: card.look.alpha(card.look.text, 0.74)
                font.family: card.look.family
                font.pixelSize: card.f(10)
                font.weight: card.cut ? Font.Bold : card.settle ? Font.Light : Font.Medium
                font.letterSpacing: card.u(card.settle ? 1.5 : 2)
                opacity: card.gate(220, 25)
                MouseArea {
                    anchors.fill: parent
                    anchors.margins: -card.u(8)
                    enabled: MediaSource.several
                    cursorShape: enabled ? Qt.PointingHandCursor : Qt.ArrowCursor
                    onClicked: MediaSource.cycle()
                }
            }

            // ── the sleeve ──────────────────────────────────────────────
            // settle: a second, paler blot spreads behind it
            Shape {
                visible: card.look.ink
                x: sleeve.x
                y: sleeve.y
                width: sleeve.side
                height: sleeve.side
                preferredRendererType: Shape.CurveRenderer
                ShapePath {
                    fillColor: card.look.alpha(card.look.accent, 0.20)
                    strokeColor: "transparent"
                    PathSvg {
                        path: {
                            if (!card.look.ink)
                                return "M 0 0";
                            const grow = 0.7 + 0.3 * way.reveal;
                            return Shapes.blob(sleeve.side * 0.46, sleeve.side * 0.55, sleeve.side * 0.52 * grow,
                                sleeve.side * 0.47 * grow, 53, 0.80, 0.32) + " "
                                + Shapes.blob(sleeve.side * 1.01, sleeve.side * 0.80, card.u(5), card.u(4.5), 4, 0.7, 0.4)
                                + " " + Shapes.blob(sleeve.side * 0.99, sleeve.side * 0.92, card.u(2.5), card.u(2.5), 9,
                                    0.7, 0.4)
                                + " " + Shapes.blob(-card.u(6), sleeve.side * 0.16, card.u(3.5), card.u(3), 8, 0.7, 0.4);
                        }
                    }
                }
            }
            Cover {
                id: sleeve
                look: card.look
                url: card.track.art
                side: card.u(card.settle ? 190 : 188)
                cut: card.u(30)
                seed: 41
                x: card.cut ? card.u(20) : Math.round((card.width - side) / 2)
                y: card.u(46)
                opacity: card.gate(144, 140)
            }
            // facet: brackets standing off the sleeve's square corners
            Brackets {
                visible: card.runes
                x: sleeve.x - card.u(7)
                y: sleeve.y - card.u(7)
                width: sleeve.side + card.u(14)
                height: width
                look: card.look
                inset: 0
                arm: card.u(18)
                startOpacity: card.gate(60, 60)
                endOpacity: card.gate(220, 220)
            }

            // cut: katakana down the free column, dots, and the seal
            Column {
                visible: card.cut
                x: card.u(222)
                y: card.u(46)
                width: card.u(46)
                opacity: card.gate(245, 100)
                Repeater {
                    model: card.cut ? ["オ", "ン", "ガ", "ク"] : []
                    delegate: Text {
                        required property string modelData
                        width: parent.width
                        height: card.u(25)
                        horizontalAlignment: Text.AlignHCenter
                        text: modelData
                        font.family: card.look.cjkSans
                        font.weight: Font.Bold
                        font.pixelSize: card.f(20)
                        color: card.look.accent
                    }
                }
                Item { width: 1; height: card.u(8) }
                Grid {
                    x: Math.round((parent.width - width) / 2)
                    columns: 3
                    spacing: card.u(5)
                    Repeater {
                        model: card.cut ? 9 : 0
                        delegate: Rectangle {
                            width: Math.max(2, card.u(3))
                            height: width
                            radius: width / 2
                            color: card.look.alpha(card.look.secondary, 0.50)
                        }
                    }
                }
            }
            Hanko {
                visible: card.look.has("hanko") && card.look.glyphs.length > 0
                look: card.look
                side: card.u(40)
                x: card.u(225)
                y: card.u(46) + sleeve.side - side
                opacity: card.gate(245, 210)
            }

            // facet: runes down one side of the sleeve, ticks down the other
            Column {
                visible: card.runes
                x: card.u(14)
                y: sleeve.y + Math.round((sleeve.side - height) / 2)
                width: card.u(16)
                spacing: card.u(8)
                opacity: card.gate(22, 140)
                Repeater {
                    model: card.runes ? card.look.glyphs.length : 0
                    delegate: Text {
                        required property int index
                        width: parent.width
                        horizontalAlignment: Text.AlignHCenter
                        text: card.look.glyphs.charAt(index)
                        font.family: card.look.runeFamily
                        font.pixelSize: card.f(13)
                        color: card.look.alpha(card.look.accent, 0.65)
                    }
                }
            }
            Repeater {
                model: card.runes ? 21 : 0
                delegate: Rectangle {
                    required property int index
                    width: card.u(index % 5 === 0 ? 11 : 6)
                    height: Math.max(1, Math.round(card.unit))
                    x: card.width - card.u(14) - width
                    y: sleeve.y + card.u(14) + index * card.u(8)
                    color: card.look.alpha(card.look.accent, 0.45)
                    opacity: card.gate(266, 140)
                }
            }

            // settle: the glyphs written small down the right side
            Column {
                visible: card.look.ink
                x: card.u(256)
                y: card.u(58)
                spacing: card.u(4)
                Repeater {
                    model: card.look.ink ? card.look.glyphs.length : 0
                    delegate: Text {
                        required property int index
                        text: card.look.glyphs.charAt(index)
                        font.family: card.look.cjkSerif
                        font.pixelSize: card.f(15)
                        color: card.look.alpha(card.look.text, 0.55)
                    }
                }
            }

            // ── title, artist, album ────────────────────────────────────
            Rectangle {
                visible: card.cut
                x: card.u(20)
                y: card.u(244)
                width: card.u(32)
                height: Math.max(2, card.u(3))
                color: card.look.accent
            }
            Item {
                id: words
                x: card.u(20)
                y: card.u(card.cut ? 252 : 244)
                width: card.width - card.u(40)
                height: card.u(card.cut ? 82 : 90)
                clip: true
                opacity: card.gate(144, 285)
                readonly property int side: card.cut ? Text.AlignLeft : Text.AlignHCenter

                Column {
                    anchors.verticalCenter: card.cut ? undefined : parent.verticalCenter
                    width: parent.width
                    spacing: card.u(2)
                    Text {
                        width: parent.width
                        text: card.cut ? card.look.label(card.track.title) : card.track.title
                        textFormat: Text.PlainText
                        wrapMode: Text.WrapAtWordBoundaryOrAnywhere
                        maximumLineCount: 2
                        elide: Text.ElideRight
                        horizontalAlignment: words.side
                        lineHeight: 0.96
                        color: card.look.text
                        font.family: card.look.family
                        font.pixelSize: card.f(card.cut ? 19 : card.settle ? 19 : 17)
                        font.weight: card.cut ? Font.Bold : card.settle ? Font.Light : Font.DemiBold
                        font.letterSpacing: card.u(card.facet ? 1.4 : 0.6)
                    }
                    Text {
                        visible: text.length > 0
                        width: parent.width
                        text: card.track.artist
                        textFormat: Text.PlainText
                        maximumLineCount: 1
                        elide: Text.ElideRight
                        horizontalAlignment: words.side
                        color: card.look.alpha(card.look.text, 0.86)
                        font.family: card.look.family
                        font.pixelSize: card.f(13)
                        font.weight: card.cut ? Font.DemiBold : card.settle ? Font.Light : Font.Normal
                        font.letterSpacing: card.u(card.settle ? 1.5 : 0.4)
                    }
                    Text {
                        visible: text.length > 0
                        width: parent.width
                        text: card.track.album
                        textFormat: Text.PlainText
                        maximumLineCount: 1
                        elide: Text.ElideRight
                        horizontalAlignment: words.side
                        color: card.look.alpha(card.look.text, 0.68)
                        font.family: card.look.family
                        font.pixelSize: card.f(11)
                        font.weight: card.settle ? Font.Light : Font.Normal
                        font.italic: card.settle
                        font.letterSpacing: card.u(0.6)
                    }
                }
            }

            // ── progress and times; a live broadcast has neither ────────
            SeekBar {
                id: bar
                visible: !card.radio
                x: card.u(20)
                y: card.u(338)
                width: card.width - card.u(40)
                look: card.look
                unit: card.unit
                fraction: card.duration > 0 ? card.position / card.duration : 0
                usable: card.open && card.seekable
                opacity: card.gate(144, 348)
                onSought: at => card.track.seek(at)
            }
            Text {
                visible: !card.radio
                x: card.u(20)
                y: card.u(360)
                text: card.clock(bar.drag >= 0 ? bar.drag * card.duration : card.position)
                color: card.look.text
                font.family: card.look.family
                font.pixelSize: card.f(10)
                font.weight: card.cut ? Font.Bold : Font.Normal
                font.features: ({ "tnum": 1 })
                font.letterSpacing: card.u(1)
                opacity: card.gate(40, 366)
            }
            Text {
                visible: !card.radio
                x: card.width - card.u(20) - width
                y: card.u(360)
                text: card.clock(card.duration)
                color: card.look.alpha(card.look.text, 0.74)
                font.family: card.look.family
                font.pixelSize: card.f(10)
                font.weight: card.cut ? Font.Bold : Font.Normal
                font.features: ({ "tnum": 1 })
                font.letterSpacing: card.u(1)
                opacity: card.gate(248, 366)
            }
            Row {
                visible: card.radio
                x: Math.round((card.width - width) / 2)
                y: card.u(348)
                spacing: card.u(8)
                opacity: card.gate(144, 355)
                Rectangle {
                    anchors.verticalCenter: parent.verticalCenter
                    width: card.u(7)
                    height: width
                    radius: card.facet ? 0 : width / 2
                    rotation: card.facet ? 45 : 0
                    color: card.look.accent
                }
                Text {
                    text: Translate.tr(Strings.CATALOG, I18n.lang, "LIVE")
                    color: card.look.text
                    font.family: card.look.family
                    font.pixelSize: card.f(12)
                    font.weight: Font.Bold
                    font.letterSpacing: card.u(4)
                }
            }

            // ── transport ───────────────────────────────────────────────
            Row {
                x: Math.round((card.width - width) / 2)
                y: card.u(386)
                height: card.u(46)
                spacing: card.u(card.cut ? 10 : 18)
                opacity: card.gate(144, 408)
                MediaButton {
                    anchors.verticalCenter: parent.verticalCenter
                    look: card.look
                    width: card.u(card.cut ? 44 : 38)
                    height: card.u(card.cut ? 44 : 38)
                    glyph: "previous"
                    usable: card.track.canPrevious
                    onAct: card.track.previous()
                }
                MediaButton {
                    anchors.verticalCenter: parent.verticalCenter
                    look: card.look
                    width: card.u(card.cut ? 72 : 46)
                    height: card.u(card.cut ? 44 : 46)
                    main: true
                    glyph: card.track.playing ? "pause" : "play"
                    usable: card.track.canToggle
                    onAct: card.track.toggle()
                }
                MediaButton {
                    anchors.verticalCenter: parent.verticalCenter
                    look: card.look
                    width: card.u(card.cut ? 44 : 38)
                    height: card.u(card.cut ? 44 : 38)
                    glyph: "next"
                    usable: card.track.canNext
                    onAct: card.track.next()
                }
            }

            LightBar {
                anchors.fill: parent
                look: card.look
                sweep: way.sweep
                cut: card.bigCut
                thick: card.u(44)
            }
        }
    }
}
