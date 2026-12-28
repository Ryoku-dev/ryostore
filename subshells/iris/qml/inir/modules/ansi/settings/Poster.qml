import QtQuick
import inir.services
import inir.modules.common.functions
import inir.modules.ansi.style

// A whole look, drawn as itself: its line, its title, its figures, gauges and graph, and your wallpaper written its way.
THand {
    id: root

    property string name: ""
    property var values: ({})
    property bool own: false        // the name is the person's
    property bool worn: false
    property bool lit: false
    readonly property var made: Tui.made(String(root.values["look.palette"] ?? "terminal"))
    readonly property color accent: Tui.accentOf(String(root.values["look.accent"] ?? "wallpaper"), root.made)
    readonly property color soft: ColorUtils.mix(root.made.ink, root.made.ground, 0.6)
    readonly property color line: ColorUtils.mix(root.made.ink, root.made.ground, 0.32)
    readonly property string letterCase: String(root.values["look.letterCase"] ?? "lower")
    function say(text: string): string { return root.letterCase === "lower" ? text.toLowerCase() : root.letterCase === "upper" ? text.toUpperCase() : text }
    readonly property var wave: Array.from({ length: 40 }, (_, i) => 0.4 + 0.3 * Math.sin(i / 3) + 0.2 * Math.sin(i / 1.3))

    readonly property int first: frame.rows > 5 ? 4 : 3

    implicitWidth: Tui.cw * 34
    implicitHeight: Tui.ch * 9
    Accessible.role: Accessible.RadioButton
    Accessible.name: root.name
    Accessible.checked: root.worn

    TFrame {
        id: frame
        anchors.fill: parent
        ground: true
        groundColor: root.made.ground
        kind: String(root.values["look.frame"] ?? "round")
        titleKind: String(root.values["look.title"] ?? "line")
        titleSide: String(root.values["look.titleAlign"] ?? "left")
        raw: true
        title: root.own ? root.name : root.say(root.name)
        tone: root.lit || root.over ? root.accent : root.line
        titleTone: root.worn ? root.accent : root.made.ink
        footerRight: root.worn ? root.say(Translation.tr("In use")) : ""
        TBig { id: figure; text: "12:45"; kind: String(root.values["look.digits"] ?? "block"); tone: root.accent }
        Repeater {
            // A low poster keeps the lines that fit under the figures.
            model: [["cpu", 0.42], ["mem", 0.7]].slice(0, Math.max(0, frame.rows - root.first))
            Item {
                required property var modelData
                required property int index
                y: (root.first + index) * Tui.ch
                TText { say: root.say(parent.modelData[0]); color: root.soft; elide: Text.ElideNone }
                TGauge { x: Tui.cw * 4; width: Tui.cw * 13; kind: String(root.values["look.gauge"] ?? "blocks"); value: parent.modelData[1]; tone: root.accent; track: root.line; quiet: root.soft }
            }
        }
        TGraph { visible: frame.rows > 6; y: Tui.ch * 6; width: Tui.cw * 17; height: Tui.ch; kind: String(root.values["look.graph"] ?? "braille"); values: root.wave; heat: false; tone: root.accent }
        TPicture {
            x: Tui.cw * 18
            width: Math.max(0, Tui.snapW(parent.width - x))
            height: Math.min(Tui.ch * 7, parent.height)
            source: Wallpapers.effectiveWallpaperUrl
            answers: false
            kind: String(root.values["look.pictures"] ?? "halves")
            colours: root.made.phosphor || root.values["look.palette"] === "mono" ? "ink" : String(root.values["look.pictureColours"] ?? "own")
            ground: root.made.ground
            ink: Tui.penOf(root.made, root.accent)
            hues: root.made.hues
            light: root.made.ink
            weak: root.soft
        }
    }
    TScan { anchors.fill: parent; strength: Number(root.values["look.scanlines"] ?? 0) }
}
