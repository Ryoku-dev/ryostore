import QtQuick
import QtQuick.Shapes
import shell.services
import "lib/shapes.js" as Shapes

// The music pill: a second, smaller plank beside the dock, as thick as the dock
// and in the same style language. Cover, title, artist and the three transport
// buttons; on a side edge the words run down the pill. It comes and goes with the
// style's own motion. Nothing here magnifies.
Item {
    id: pill

    required property var look
    required property string edge
    required property var track
    // Room for the words along the pill, chosen by the dock to fit the edge.
    property real textLength: pill.look.pillTextMax
    // Whether music is on: false sends the pill away.
    property bool on: false
    // Whether it is on screen for real: false when hidden, off, or framed by the
    // Stage Editor. The playback clock follows it.
    property bool live: true

    readonly property bool horizontal: pill.look.horizontal
    readonly property real length: pill.look.pillFixed + pill.textLength
    readonly property bool hovered: pointer.hovered
    readonly property real reveal: way.reveal

    readonly property bool runes: pill.look.has("runes")
    readonly property real side: pill.look.iconSize
    // Where the content starts across the pill: in line with the app icons.
    readonly property real crossAt: pill.edge === "top" || pill.edge === "left" ? pill.look.band : pill.look.pad
    readonly property real wordsAt: pill.look.pillLead + pill.side + pill.look.pillBreak
    readonly property real buttonsAt: pill.wordsAt + pill.textLength + pill.look.pillBreak

    width: pill.horizontal ? pill.length : pill.look.depth
    height: pill.horizontal ? pill.look.depth : pill.length
    visible: way.reveal > 0

    function playReveal() { way.replay(); }

    Entrance {
        id: way
        look: pill.look
        on: pill.on
        inMs: pill.look.appearMs
        outMs: pill.look.pillOutMs
    }

    HoverHandler {
        id: pointer
        enabled: pill.on
    }

    // ── a new track: the words and the sleeve come in again ─────────────
    property real change: 1
    NumberAnimation {
        id: turn
        target: pill
        property: "change"
        from: 0
        to: 1
        duration: pill.look.appearMs
        easing.type: pill.look.appearCurve
    }
    readonly property string title: pill.track.title
    onTitleChanged: {
        turn.stop();
        pill.change = 1;
        if (pill.look.appearMs > 0 && way.reveal >= 1)
            turn.start();
    }

    // ── the playback clock, only while the tick marks show ──────────────
    readonly property bool showTicks: pill.runes && pill.side >= 30 && !pill.track.radio && pill.track.duration > 0
    readonly property bool wantsClock: pill.live && pill.on && pill.showTicks
    onWantsClockChanged: pill.track.hold(pill, pill.wantsClock)
    Component.onCompleted: pill.track.hold(pill, pill.wantsClock)
    Component.onDestruction: pill.track.hold(pill, false)

    // facet: a part shows once the 45-degree front has passed it
    function gate(along) {
        if (!pill.look.facet || way.reveal >= 1)
            return 1;
        const front = way.reveal * (pill.length + pill.look.depth);
        return Math.max(0, Math.min(1, (front - along - pill.look.depth / 2) / pill.look.px(30) + 0.5));
    }

    // "cut": a straight edge unrolls the pill from the end beside the dock
    Item {
        id: wipe
        readonly property bool running: pill.look.cut && way.reveal < 1
        clip: wipe.running
        width: wipe.running && pill.horizontal ? Math.round(pill.width * way.reveal) : pill.width
        height: wipe.running && !pill.horizontal ? Math.round(pill.height * way.reveal) : pill.height

        Item {
            id: body
            width: pill.width
            height: pill.height

            // "settle": rises from the edge while it fades in
            readonly property real sink: pill.look.settle ? (1 - way.reveal) * pill.look.px(18) : 0
            opacity: pill.look.settle ? way.reveal : 1
            transform: Translate {
                x: pill.edge === "left" ? -body.sink : pill.edge === "right" ? body.sink : 0
                y: pill.edge === "top" ? -body.sink : pill.edge === "bottom" ? body.sink : 0
            }

            Slab {
                anchors.fill: parent
                look: pill.look
                edge: pill.edge
                floating: pill.look.floating
                reveal: pill.look.facet ? way.reveal : 1
                alongX: pill.horizontal
            }

            // ── ink: two washes, a little spatter ───────────────────────
            Item {
                id: inkLayer
                visible: pill.look.has("ink")
                anchors.fill: parent
                function wash(along, across, ra, rc, salt) {
                    const a = pill.length * along, c = pill.look.depth * across;
                    const rl = pill.length * ra, rt = pill.look.depth * rc;
                    return pill.horizontal ? Shapes.blob(a, c, rl, rt, salt, 0.72, 0.34)
                        : Shapes.blob(c, a, rt, rl, salt, 0.72, 0.34);
                }
                Shape {
                    anchors.fill: parent
                    preferredRendererType: Shape.CurveRenderer
                    ShapePath {
                        fillColor: pill.look.alpha(pill.look.secondary, 0.13)
                        strokeColor: "transparent"
                        PathSvg { path: pill.look.has("ink") ? inkLayer.wash(0.20, 0.46, 0.17, 0.40, 61) : "M 0 0" }
                    }
                    ShapePath {
                        fillColor: pill.look.alpha(pill.look.secondary, 0.09)
                        strokeColor: "transparent"
                        PathSvg { path: pill.look.has("ink") ? inkLayer.wash(0.80, 0.56, 0.14, 0.34, 83) : "M 0 0" }
                    }
                    ShapePath {
                        fillColor: pill.look.alpha(pill.look.accent, 0.28)
                        strokeColor: "transparent"
                        PathSvg {
                            path: pill.look.has("ink") ? Shapes.speckles(pill.width, pill.height, 6, 97,
                                pill.look.px(7), pill.look.k * 0.9) : "M 0 0"
                        }
                    }
                }
            }

            // ── cut: a few equal dots at the start ──────────────────────
            Grid {
                id: matrix
                visible: pill.look.has("halftone")
                readonly property real step: Math.max(5, pill.look.px(7))
                columns: pill.horizontal ? 2 : 5
                x: Math.round(((pill.horizontal ? pill.look.pillLead : pill.width) - columns * step) / 2)
                y: Math.round(((pill.horizontal ? pill.height : pill.look.pillLead)
                    - (pill.horizontal ? 5 : 2) * step) / 2)
                Repeater {
                    model: pill.look.has("halftone") ? 10 : 0
                    delegate: Item {
                        width: matrix.step
                        height: matrix.step
                        Rectangle {
                            anchors.centerIn: parent
                            width: Math.max(1.6, 2.4 * pill.look.k)
                            height: width
                            radius: width / 2
                            color: pill.look.alpha(pill.look.secondary, 0.38)
                        }
                    }
                }
            }
            // ── facet: brackets, three runes, a short ruler ─────────────
            Brackets {
                visible: pill.look.has("brackets")
                anchors.fill: parent
                look: pill.look
                inset: Math.max(2, pill.look.px(3))
                arm: pill.look.px(8)
                startOpacity: pill.gate(0)
                endOpacity: pill.gate(pill.length)
            }
            Grid {
                visible: pill.runes
                columns: pill.horizontal ? 1 : 3
                spacing: pill.horizontal ? 0 : pill.look.px(2)
                x: Math.round(((pill.horizontal ? pill.look.pillLead : pill.width) - width) / 2
                    + (pill.horizontal ? pill.look.px(2) : 0))
                y: Math.round(((pill.horizontal ? pill.height : pill.look.pillLead) - height) / 2
                    + (pill.horizontal ? 0 : pill.look.px(2)))
                opacity: pill.gate(0)
                Repeater {
                    model: pill.runes ? Math.min(3, pill.look.glyphs.length) : 0
                    delegate: Text {
                        required property int index
                        text: pill.look.glyphs.charAt(index)
                        font.family: pill.look.runeFamily
                        font.pixelSize: Math.max(6, pill.look.px(9))
                        color: pill.look.alpha(pill.look.accent, 0.60)
                    }
                }
            }
            Repeater {
                model: pill.look.has("ruler") ? 4 : 0
                delegate: Rectangle {
                    required property int index
                    // clear of the cut when it takes the free side's last corner
                    readonly property bool cornerCut: !pill.look.diagonal
                        || pill.edge === "bottom" || pill.edge === "right"
                    readonly property real along: pill.length
                        - (cornerCut ? pill.look.chamfer + pill.look.px(2) : pill.look.px(12))
                        - (3 - index) * pill.look.px(4)
                    readonly property real reach: Math.max(2, pill.look.px(index % 3 === 0 ? 6 : 3))
                    readonly property real line: Math.max(1, Math.round(pill.look.k))
                    width: pill.horizontal ? line : reach
                    height: pill.horizontal ? reach : line
                    x: pill.horizontal ? along : pill.edge === "left" ? pill.width - width : 0
                    y: !pill.horizontal ? along : pill.edge === "top" ? pill.height - height : 0
                    color: pill.look.alpha(pill.look.accent, 0.50)
                    opacity: pill.gate(pill.length)
                }
            }

            // ── cover ───────────────────────────────────────────────────
            Cover {
                look: pill.look
                url: pill.track.art
                side: pill.side
                cut: pill.look.px(11)
                x: pill.horizontal ? pill.look.pillLead : pill.crossAt
                y: pill.horizontal ? pill.crossAt : pill.look.pillLead
                opacity: pill.gate(pill.look.pillLead + pill.side / 2)
                    * (pill.look.cut ? 1 : pill.change)
            }

            // ── title and artist, turned to run down a side edge ────────
            Item {
                id: words
                x: pill.horizontal ? pill.wordsAt : pill.crossAt
                y: pill.horizontal ? pill.crossAt : pill.wordsAt
                width: pill.horizontal ? pill.textLength : pill.side
                height: pill.horizontal ? pill.side : pill.textLength
                clip: true
                opacity: pill.gate(pill.wordsAt + pill.textLength / 2) * (pill.look.cut ? 1 : pill.change)
                // "settle": a new title rises into place
                transform: Translate { y: pill.look.settle ? (1 - pill.change) * pill.look.px(7) : 0 }

                Column {
                    anchors.centerIn: parent
                    width: pill.textLength
                    rotation: pill.horizontal ? 0 : 90
                    spacing: pill.look.px(1)

                    Text {
                        // "cut": a new title is uncovered from its start
                        width: pill.look.cut ? Math.min(parent.width, Math.ceil(implicitWidth)) * pill.change
                            : parent.width
                        text: pill.look.cut ? pill.look.label(pill.track.title) : pill.track.title
                        textFormat: Text.PlainText
                        maximumLineCount: 1
                        elide: pill.change < 1 && pill.look.cut ? Text.ElideNone : Text.ElideRight
                        clip: pill.look.cut && pill.change < 1
                        color: pill.look.text
                        font.family: pill.look.family
                        font.pixelSize: Math.max(9, pill.look.px(pill.look.settle ? 13 : 12))
                        font.weight: pill.look.cut ? Font.Bold : pill.look.settle ? Font.Normal : Font.DemiBold
                        font.letterSpacing: pill.look.letterSpacing * 0.3 * pill.look.k
                    }
                    Text {
                        visible: pill.track.artist.length > 0 && pill.side >= 26
                        width: parent.width
                        text: pill.track.artist
                        textFormat: Text.PlainText
                        maximumLineCount: 1
                        elide: Text.ElideRight
                        color: pill.look.alpha(pill.look.text, 0.76)
                        font.family: pill.look.family
                        font.pixelSize: Math.max(8, pill.look.px(10))
                        font.weight: pill.look.settle ? Font.Light : Font.Normal
                        font.letterSpacing: pill.look.settle ? pill.look.k : 0
                    }
                    // progress as ticks, lit up to where the track is
                    Row {
                        id: ticks
                        visible: pill.showTicks
                        readonly property real step: Math.max(4, pill.look.px(6))
                        readonly property int count: Math.max(4, Math.floor(pill.textLength / step))
                        readonly property int lit: pill.track.duration > 0
                            ? Math.round(count * Math.max(0, Math.min(1, pill.track.position / pill.track.duration))) : 0
                        topPadding: pill.look.px(3)
                        spacing: step - Math.max(1, Math.round(pill.look.k))
                        Repeater {
                            model: ticks.visible ? ticks.count : 0
                            delegate: Item {
                                required property int index
                                width: Math.max(1, Math.round(pill.look.k))
                                height: Math.max(3, pill.look.px(6))
                                Rectangle {
                                    anchors.bottom: parent.bottom
                                    width: parent.width
                                    height: parent.index % 4 === 0 ? parent.height : Math.round(parent.height * 0.6)
                                    color: parent.index < ticks.lit ? pill.look.accent
                                        : pill.look.alpha(pill.look.text, 0.28)
                                }
                            }
                        }
                    }
                }
            }

            // ── transport ───────────────────────────────────────────────
            Grid {
                columns: pill.horizontal ? 3 : 1
                spacing: pill.look.pillSpace
                horizontalItemAlignment: Grid.AlignHCenter
                verticalItemAlignment: Grid.AlignVCenter
                x: pill.horizontal ? pill.buttonsAt : pill.crossAt + Math.round((pill.side - width) / 2)
                y: pill.horizontal ? pill.crossAt + Math.round((pill.side - height) / 2) : pill.buttonsAt
                opacity: pill.gate(pill.buttonsAt + pill.look.pillTransport / 2)

                MediaButton {
                    look: pill.look
                    width: pill.look.pillButton
                    height: width
                    glyph: "previous"
                    usable: pill.track.canPrevious
                    onAct: pill.track.previous()
                }
                MediaButton {
                    look: pill.look
                    width: pill.look.pillMain
                    height: width
                    main: true
                    glyph: pill.track.playing ? "pause" : "play"
                    usable: pill.track.canToggle
                    onAct: pill.track.toggle()
                }
                MediaButton {
                    look: pill.look
                    width: pill.look.pillButton
                    height: width
                    glyph: "next"
                    usable: pill.track.canNext
                    onAct: pill.track.next()
                }
            }

            LightBar {
                anchors.fill: parent
                look: pill.look
                sweep: way.sweep
                cut: pill.look.chamfer
                thick: pill.look.px(20)
                alongX: pill.horizontal
            }
        }
    }
}
