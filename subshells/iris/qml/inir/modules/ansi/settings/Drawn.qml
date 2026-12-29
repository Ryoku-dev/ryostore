pragma ComponentBehavior: Bound

import QtQuick
import inir.services
import inir.modules.common
import inir.modules.common.functions
import inir.modules.ansi.style
import inir.modules.ansi.bar
import inir.modules.ansi.dock

// The looks of one option side by side, each drawn as what it gives, on your wallpaper where a picture is the subject.
Flow {
    id: root

    property string art: ""
    property var options: []
    property var current
    property string name: ""
    property bool lit: false
    signal picked(var value)
    Accessible.role: Accessible.List
    Accessible.name: root.name

    // Cells across and down of a sample.
    readonly property var room: ({ palette: [14, 2], accent: [8, 1], frame: [12, 3], title: [17, 3], gauge: [14, 1], graph: [16, 3], digits: [15, 3], clock: [15, 3], picture: [18, 5],
        colours: [18, 5], cursor: [11, 1], bar: [20, 3], separator: [13, 1], workspaces: [14, 1], dockStyle: [18, 3], dockGround: [18, 3], dockMarks: [18, 3], motion: [18, 5], sound: [18, 5], moves: [18, 4], width: [18, 5], tiling: [18, 5], scene: [16, 5], sprite: [8, 3], switcher: [16, 5], gallery: [16, 5] })[root.art] ?? [12, 1]
    readonly property var wave: Array.from({ length: 64 }, (_, i) => 0.42 + 0.3 * Math.sin(i / 4) + 0.2 * Math.sin(i / 1.7))
    rightPadding: 0
    spacing: Tui.cw * 2

    Repeater {
        model: root.options
        THand {
            id: tile
            required property var modelData
            readonly property string value: String(tile.modelData.value)
            readonly property bool on: tile.value === String(root.current)
            width: Math.max(root.room[0], tile.modelData.label.length + 2) * Tui.cw
            height: (root.room[1] + 1) * Tui.ch
            onClicked: root.picked(tile.modelData.value)
            Accessible.role: Accessible.RadioButton
            Accessible.name: tile.modelData.label
            Accessible.checked: tile.on
            Rectangle { anchors.fill: parent; color: tile.over && !tile.on ? Tui.hover : "transparent" }
            Loader {
                x: Math.floor((parent.width / Tui.cw - root.room[0]) / 2) * Tui.cw
                width: root.room[0] * Tui.cw
                height: root.room[1] * Tui.ch
                property string value: tile.value
                sourceComponent: ({ palette: palette, accent: accent, frame: frame, title: title, gauge: gauge, graph: graph, digits: digits, clock: clock, picture: picture,
                    colours: colours, cursor: cursor, bar: bar, separator: separator, workspaces: workspaces, dockStyle: dock, dockGround: dock, dockMarks: dock, motion: motion, sound: heard, moves: moves, width: widths, tiling: tiling, scene: scene, sprite: sprite, switcher: switcher, gallery: gallery })[root.art] ?? null
                onLoaded: { item.value = Qt.binding(() => tile.value); item.awake = Qt.binding(() => tile.over) }
            }
            Rectangle {
                y: root.room[1] * Tui.ch
                width: parent.width
                height: Tui.ch
                color: tile.on ? Tui.accent : "transparent"
            }
            TText {
                y: root.room[1] * Tui.ch
                width: parent.width
                horizontalAlignment: Text.AlignHCenter
                label: true
                elide: Text.ElideNone
                say: tile.modelData.label
                color: tile.on ? Tui.inkOnAccent : tile.over ? Tui.fg : Tui.soft
                font.bold: tile.on
                font.underline: tile.on && root.lit
            }
        }
    }

    component Sample: Item { property string value: ""; property bool awake: false }
    Component { id: palette; Sample {
        id: tones
        readonly property var made: Tui.made(tones.value.length > 0 ? tones.value : "terminal")
        Rectangle { anchors.fill: parent; color: tones.made.ground }
        TText { x: Tui.cw; say: "$ ansi"; color: tones.made.ink }
        Row { x: Tui.cw; y: Tui.ch; Repeater { model: tones.made.hues; Rectangle { required property color modelData; width: Tui.cw * 2; height: Math.round(Tui.ch * 0.6); color: modelData } } }
    } }
    Component { id: accent; Sample { id: tone; Rectangle { anchors.fill: parent; anchors.topMargin: 2; anchors.bottomMargin: 2; color: Tui.accentOf(tone.value, Tui.wearing) } } }
    Component { id: frame; Sample { id: kind; TFrame { anchors.fill: parent; kind: kind.value; tone: Tui.soft; TText { say: kind.value === "none" ? "ls -l" : "ls"; color: Tui.dim } } } }
    Component { id: title; Sample { id: head; TFrame { anchors.fill: parent; titleKind: head.value; tone: Tui.soft; titleTone: Tui.fg; title: Translation.tr("Clock") } } }
    Component { id: gauge; Sample { id: level; TGauge { width: parent.width; kind: level.value; value: 0.62 } } }
    Component { id: graph; Sample { id: line; TGraph { anchors.fill: parent; kind: line.value; values: root.wave } } }
    Component { id: digits; Sample { id: figure; TBig { anchors.centerIn: parent; kind: figure.value; text: "12:4" } } }
    Component { id: clock; Sample {
        id: time
        TBig { visible: time.value === "digits"; anchors.centerIn: parent; text: "12:4" }
        Grid {
            visible: time.value === "binary"
            anchors.centerIn: parent
            columns: 4
            spacing: 3
            // 12:47, each figure down its column.
            Repeater { model: [0, 0, 0, 0, 0, 0, 1, 1, 0, 1, 0, 1, 1, 0, 0, 1]; Rectangle { required property int modelData; width: Tui.cw * 2; height: Math.floor(Tui.ch * 0.6); color: modelData ? Tui.accent : Tui.track } }
        }
        Column { visible: time.value === "bars"; anchors.centerIn: parent; spacing: Math.round(Tui.ch / 2); Repeater { model: [0.5, 0.78]; TGauge { required property real modelData; width: Tui.cw * 14; value: modelData } } }
    } }
    Component { id: picture; Sample { id: cells; TPicture { anchors.fill: parent; source: Wallpapers.effectiveWallpaperUrl; kind: cells.value === "look" ? Tui.pictures : cells.value || "halves"; answers: false } } }
    Component { id: motion; Sample {
        id: alive
        TPicture { id: under; anchors.fill: parent; source: Wallpapers.effectiveWallpaperUrl; kind: Tui.wallpaper; grain: Tui.wallpaperGrain; answers: false }
        TAlive { anchors.fill: parent; written: under; motion: alive.value || "none" }
    } }
    // Any one key of the sound as it would be, the rest as they are.
    Component { id: heard; Sample {
        id: loud
        readonly property var keys: ({ form: ["columns", "wave", "ring", "ripples", "tear", "mosaic"], fill: ["light", "solid", "shades", "dots", "letters", "line"],
            edge: ["bottom", "top", "left", "right", "both", "middle"], tint: ["picture", "accent", "ink", "heat", "hues", "own"] })
        readonly property var asked: { const one = {}; for (const key of Object.keys(loud.keys)) if (loud.keys[key].includes(loud.value)) one[key] = loud.value; return one }
        TPicture { id: below; anchors.fill: parent; source: Wallpapers.effectiveWallpaperUrl; kind: Tui.wallpaper; grain: 0.5; answers: false }
        TAlive { anchors.fill: parent; written: below; motion: "sound"; sample: true; way: Object.assign({}, Tui.sound, { rate: 15 }, loud.asked) }
    } }
    // How a window arrives, as a line that rises, and a window that keeps doing it under the pointer.
    Component { id: moves; Sample {
        id: moving
        readonly property var preset: NiriAnimationPresets.preset(moving.value)
        readonly property var open: moving.preset?.types?.["window-open"] ?? null
        readonly property var slide: moving.preset?.types?.["horizontal-view-movement"] ?? null
        property real time: 0
        TGraph { width: parent.width; height: Tui.ch * 3; kind: "line"; heat: false; tone: Tui.fg; most: 1.3; values: Array.from({ length: 36 }, (_, i) => moving.slide ? NiriAnimationPresets.springValue(moving.slide, i / 36 * 0.36) : i / 36) }
        Rectangle { y: Tui.ch * 3 + 2; width: Tui.cw * 5; height: Tui.ch - 5; x: Math.round((parent.width - width) * Math.min(1.08, way)); color: Tui.accent
            readonly property real way: { const lap = moving.time % 2.4; return !moving.slide ? 0 : lap < 1.2 ? NiriAnimationPresets.springValue(moving.slide, lap) : 1 - NiriAnimationPresets.springValue(moving.slide, lap - 1.2) } }
        FrameAnimation { running: moving.awake && Tui.motion > 0; onTriggered: moving.time += frameTime }
    } }
    component Desk: Sample {
        id: desk
        property var panes: []      // [x, y, width, height, how lit], of the whole
        TPicture { anchors.fill: parent; source: Wallpapers.effectiveWallpaperUrl; kind: Tui.wallpaper; grain: 0.5; answers: false; opacity: 0.7 }
        Repeater {
            model: desk.panes
            Rectangle {
                required property var modelData
                x: Math.round(3 + modelData[0] * (desk.width - 6)) + 1
                y: Math.round(3 + modelData[1] * (desk.height - 6)) + 1
                width: Math.round(modelData[2] * (desk.width - 6)) - 2
                height: Math.round(modelData[3] * (desk.height - 6)) - 2
                color: modelData[4] ? Tui.accent : Tui.bg
                border.width: 1
                border.color: modelData[4] ? Tui.accent : Tui.soft
            }
        }
    }
    Component { id: widths; Desk { id: share; readonly property real part: Number(share.value) || 0.5; panes: [[0, 0, share.part, 1, 1]].concat(share.part < 0.9 ? [[share.part, 0, Math.min(share.part, 1 - share.part), 1, 0]] : []) } }
    Component { id: tiling; Desk { id: tiled; panes: ({ scrolling: [[0, 0, 0.42, 1, 0], [0.42, 0, 0.42, 1, 1], [0.84, 0, 0.16, 1, 0]], dwindle: [[0, 0, 0.5, 1, 1], [0.5, 0, 0.5, 0.5, 0], [0.5, 0.5, 0.25, 0.5, 0], [0.75, 0.5, 0.25, 0.5, 0]],
        master: [[0, 0, 0.6, 1, 1], [0.6, 0, 0.4, 0.34, 0], [0.6, 0.34, 0.4, 0.33, 0], [0.6, 0.67, 0.4, 0.33, 0]], monocle: [[0, 0, 1, 1, 1]], stacking: [[0.02, 0.05, 0.55, 0.6, 0], [0.3, 0.3, 0.6, 0.65, 1]] })[tiled.value] ?? [[0, 0, 1, 1, 1]] } }
    Component { id: scene; Sample {
        id: view
        TPicture { anchors.fill: parent; visible: view.value === "none"; source: Wallpapers.effectiveWallpaperUrl; kind: "letters"; answers: false }
        TScene { anchors.fill: parent; visible: view.value.length > 0 && view.value !== "none"; scene: view.value; grain: 0.5 }
    } }
    Component { id: sprite; Sample {
        id: art
        TPicture { anchors.fill: parent; anchors.margins: 1; visible: art.value === "you"; source: visible ? Directories.avatarSourceAt(0) : ""; grain: 0.5; kind: "halves"; answers: false }
        TSprite { visible: !["you", "none"].includes(art.value); name: art.value; grain: 0.5 }
        Rectangle { visible: art.value === "none"; anchors.verticalCenter: parent.verticalCenter; width: parent.width; height: 1; color: Tui.line }
    } }
    // Three windows as each one lays them out.
    Component { id: switcher; Sample {
        id: tab
        readonly property int u: Math.floor(Tui.ch / 2)
        component Leaf: Rectangle {
            property bool on: false
            color: on ? Tui.accent : Tui.bg
            border.width: 1
            border.color: on ? Tui.accent : Tui.soft
        }
        TPicture { anchors.fill: parent; source: Wallpapers.effectiveWallpaperUrl; kind: "picture"; answers: false; opacity: 0.6 }
        Repeater {
            model: tab.value === "panes" ? 4 : 0
            Leaf { required property int index; on: index === 1; x: (index % 2 ? 8.25 : 1.75) * Tui.cw; y: tab.u * (index < 2 ? 1 : 5.25); width: Tui.cw * 6; height: tab.u * 3.75 }
        }
        Leaf { visible: tab.value === "list"; x: Tui.cw * 2; y: tab.u; width: parent.width - Tui.cw * 4; height: tab.u * 8 }
        Repeater {
            model: tab.value === "list" ? 3 : 0
            Rectangle { required property int index; x: Tui.cw * 3; y: tab.u * (2 + index * 2.25); width: Tui.cw * (index === 1 ? 10 : [5, 0, 7][index]); height: Math.round(tab.u * 1.3); color: index === 1 ? Tui.accent : Tui.dim }
        }
        Repeater {
            model: tab.value === "stack" ? 3 : 0
            Leaf { required property int index; on: index === 2; x: Tui.cw * (5.5 - index * 1.75); y: tab.u * (1 + index * 1.25); width: Tui.cw * 8.5; height: tab.u * 5.5 }
        }
        Repeater {
            model: tab.value === "reel" ? 3 : 0
            Leaf { required property int index; on: index === 1; x: Tui.cw * [0.25, 4.5, 12.25][index]; y: tab.u * (index === 1 ? 1.75 : 3); width: Tui.cw * (index === 1 ? 7 : 3.5); height: tab.u * (index === 1 ? 6.5 : 4) }
        }
        Leaf { visible: tab.value === "icons"; x: Tui.cw; y: tab.u * 2.5; width: parent.width - Tui.cw * 2; height: tab.u * 5 }
        Repeater {
            model: tab.value === "icons" ? 4 : 0
            Rectangle { required property int index; x: Tui.cw * (2 + index * 3.1); y: tab.u * 3.75; width: Tui.cw * 2.4; height: tab.u * 2.4; color: index === 1 ? Tui.accent : Tui.dim }
        }
        Leaf { visible: tab.value === "tree"; x: Tui.cw * 2; y: tab.u; width: parent.width - Tui.cw * 4; height: tab.u * 8 }
        Repeater {
            model: tab.value === "tree" ? [[0, 2], [1, 7], [1, 5], [0, 2], [1, 6]] : []
            Item {
                required property var modelData
                required property int index
                x: Tui.cw * 3
                y: tab.u * (1.75 + index * 1.35)
                Rectangle { x: modelData[0] * Tui.cw * 1.5; width: Tui.cw * modelData[1]; height: tab.u; color: index === 1 ? Tui.accent : modelData[0] ? Tui.dim : Tui.soft }
                Rectangle { visible: modelData[0] === 1; x: Tui.cw * 0.5; y: tab.u * 0.5; width: Tui.cw * 0.7; height: 1; color: Tui.soft }
            }
        }
        Rectangle { visible: tab.value === "line"; width: parent.width; height: Tui.ch; color: Tui.bg }
        Repeater {
            model: tab.value === "line" ? 3 : 0
            Rectangle { required property int index; x: Tui.cw * (1 + index * 5); y: Math.round((Tui.ch - height) / 2); width: Tui.cw * 4; height: Math.round(tab.u * 1.1); color: index === 1 ? Tui.accent : Tui.dim }
        }
        Leaf { visible: tab.value === "none"; on: true; anchors.centerIn: parent; width: Tui.cw * 10; height: tab.u * 6.5 }
        // Niri's: a row of the windows themselves, the one chosen on a light.
        Rectangle { visible: tab.value === "niri"; x: Tui.cw * 5; y: tab.u * 2.25; width: Tui.cw * 6; height: tab.u * 5.5; radius: 5; color: Qt.alpha(Tui.accent, 0.6) }
        Repeater {
            model: tab.value === "niri" ? 3 : 0
            Rectangle { required property int index; x: Tui.cw * (0.5 + index * 5); y: tab.u * 3; width: Tui.cw * 5 - 4; height: tab.u * 4; radius: 3; color: Tui.bg; border.width: 1; border.color: Tui.soft }
        }
    } }
    // The wallpaper as each picker shows it among others.
    Component { id: gallery; Sample {
        id: way
        readonly property int u: Math.floor(Tui.ch / 2)
        clip: true
        Rectangle { anchors.fill: parent; color: Tui.bg }
        TPicture { visible: way.value === "slats" || way.value === "tuner"; anchors.fill: parent; source: Wallpapers.effectiveWallpaperUrl; kind: Tui.wallpaper; grain: Tui.wallpaperGrain; answers: false }
        Rectangle { visible: way.value === "slats"; x: Tui.cw * 4 - 2; y: way.u * 5 - 2; width: Tui.cw * 8 + 4; height: way.u * 4.5 + 4; color: Tui.bg; border.width: 1; border.color: Tui.accent }
        Image { visible: way.value === "slats"; x: Tui.cw * 4; y: way.u * 5; width: Tui.cw * 8; height: way.u * 4.5; source: visible ? Wallpapers.effectiveWallpaperUrl : ""; sourceSize.width: 160; asynchronous: true; fillMode: Image.PreserveAspectCrop }
        Repeater {
            model: way.value === "slats" ? [2.5, 1.25, 0.25, 12.5, 14, 15.25] : []
            Rectangle { required property real modelData; required property int index; x: Tui.cw * modelData; y: way.u * 5 + (index % 3) * 3 + 2; width: Tui.cw * (index % 3 === 0 ? 1 : 0.75); height: way.u * 4.5 - (index % 3) * 6 - 4; color: Tui.hues[index]; border.width: 1; border.color: Tui.bg }
        }
        Repeater {
            model: way.value === "map" ? 40 : 0
            Rectangle {
                required property int index
                readonly property int col: Math.floor(index / 5)
                x: col * Tui.cw * 2
                y: Math.round((index % 5) * way.height / 5)
                width: Tui.cw * 2 - 1
                height: Math.round(way.height / 5) - 1
                color: Qt.hsva(col / 8, col === 7 ? 0 : 0.62, 0.95 - (index % 5) * 0.17, 1)
            }
        }
        Rectangle { visible: way.value === "tuner"; x: Tui.cw * 11; y: way.u * 0.75; width: Tui.cw * 4; height: Tui.ch; color: Tui.bg; TText { x: Math.floor(Tui.cw / 2); say: "012"; color: Tui.accent; font.bold: true; elide: Text.ElideNone } }
        Rectangle { visible: way.value === "tuner"; y: way.height - Tui.ch * 1.5; width: parent.width; height: Tui.ch * 1.5; color: Tui.bg }
        Repeater {
            model: way.value === "tuner" ? 16 : 0
            Rectangle { required property int index; x: index * Tui.cw + 2; width: Tui.cw - 4; height: Math.round(Tui.ch * (index % 5 === 3 ? 1.1 : 0.7)); y: way.height - height - 3; color: index === 8 ? Tui.accent : Tui.hues[(index * 5) % 6] }
        }
        Column { visible: way.value === "list"; x: Tui.cw; y: way.u; spacing: Math.round(way.u * 0.7); Repeater { model: [5, 3.5, 5, 4.5]; Rectangle { required property real modelData; required property int index; width: Tui.cw * (index === 1 ? 6 : modelData); height: Math.round(way.u * 1.2); color: index === 1 ? Tui.accent : Tui.dim } } }
        TPicture { visible: way.value === "list"; x: Tui.cw * 8; y: way.u; width: Tui.cw * 7; height: way.height - way.u * 2; source: Wallpapers.effectiveWallpaperUrl; answers: false }
    } }
    Component { id: colours; Sample { id: inks; TPicture { anchors.fill: parent; source: Wallpapers.effectiveWallpaperUrl; colours: inks.value || "own"; answers: false } } }
    Component { id: cursor; Sample { id: block; TText { id: typed; x: Tui.cw * 2; say: "$ ls"; color: Tui.soft } TCursor { x: Tui.cw * 7; y: Tui.lead; kind: block.value; running: false } } }
    Component { id: bar; Sample {
        id: side
        readonly property int tall: Math.round(Tui.ch * 0.8)
        TPicture { anchors.fill: parent; source: Wallpapers.effectiveWallpaperUrl; kind: "picture"; answers: false; opacity: 0.6 }
        Rectangle { visible: side.value === "strip"; width: parent.width; height: side.tall; color: Tui.bg }
        TBox { visible: side.value === "float"; tight: true; x: Tui.cw; y: Math.round(Tui.ch * 0.3); width: parent.width - Tui.cw * 2; height: Tui.ch; paint: Tui.bg; tone: Tui.soft }
        Repeater {
            model: side.value === "blocks" ? [[1, 4], [8, 4], [15, 4]] : []
            TBox { required property var modelData; tight: true; x: modelData[0] * Tui.cw; width: modelData[1] * Tui.cw; y: Math.round(Tui.ch * 0.3); height: Tui.ch; paint: Tui.bg; tone: Tui.soft }
        }
        Row {
            x: Tui.cw * 2
            y: Math.round(side.value === "strip" ? side.tall / 2 - 2 : Tui.ch * 0.8 - 2)
            spacing: Tui.cw * 5
            Repeater { model: 3; Rectangle { width: Tui.cw * 2; height: 4; color: Tui.accent } }
        }
    } }
    // The dock itself with three of its apps, on the wallpaper.
    Component { id: dock; Sample {
        id: shelf
        TPicture { anchors.fill: parent; source: Wallpapers.effectiveWallpaperUrl; kind: "picture"; answers: false; opacity: 0.6 }
        DockShelf {
            anchors.centerIn: parent
            width: implicitWidth
            height: implicitHeight
            enabled: false
            edge: "bottom"
            room: parent.width - Tui.cw
            cells: 3
            most: look === "names" ? 1 : 3
            prompt: false
            sample: true
            look: root.art === "dockStyle" ? shelf.value : "icons"
            ground: root.art === "dockGround" ? shelf.value : "frame"
            marks: root.art === "dockMarks" ? shelf.value : "line"
        }
    } }
    Component { id: separator; Sample {
        id: seam
        readonly property var ends: ({ pipe: "cpu | mem", space: "cpu   mem", slash: "cpu / mem", dot: "cpu · mem", bracket: "[ cpu ][ mem ]" })
        TText { visible: seam.value !== "arrow"; anchors.horizontalCenter: parent.horizontalCenter; elide: Text.ElideNone; say: seam.ends[seam.value] ?? ""; color: Tui.fg }
        Repeater {
            model: seam.value === "arrow" ? [["mem", 6, 0.1], ["cpu", 0, 0.2]] : []
            Rectangle {
                id: piece
                required property var modelData
                x: modelData[1] * Tui.cw
                width: Tui.cw * (modelData[1] > 0 ? 6 : 5)
                height: Tui.ch
                color: ColorUtils.mix(Tui.fg, Tui.bg, modelData[2])
                TText { x: Tui.cw * (piece.modelData[1] > 0 ? 2 : 1); elide: Text.ElideNone; say: piece.modelData[0] }
                TArrow { x: parent.width; width: Tui.cw; height: Tui.ch; tone: parent.color }
            }
        }
    } }
    Component { id: workspaces; Sample {
        id: spaces
        Row {
            anchors.horizontalCenter: parent.horizontalCenter
            spacing: spaces.value === "dots" ? Tui.cw : 0
            Repeater {
                model: spaces.value === "names" ? ["web", "dev"] : ["1", "2", "3"]
                Rectangle {
                    required property string modelData
                    required property int index
                    readonly property bool here: index === 0
                    readonly property bool dot: spaces.value === "dots"
                    anchors.verticalCenter: parent.verticalCenter
                    width: dot ? (here ? 3 : 1) * Tui.cw : (modelData.length + 2) * Tui.cw
                    height: dot ? Math.round(Tui.ch * 0.4) : Tui.ch
                    color: here ? Tui.accent : dot ? Tui.line : "transparent"
                    TText { visible: !parent.dot; x: Tui.cw; elide: Text.ElideNone; say: parent.modelData; color: parent.here ? Tui.inkOnAccent : Tui.soft }
                }
            }
        }
    } }
}
