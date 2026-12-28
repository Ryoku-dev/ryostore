pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import Quickshell.Wayland
import inir.services
import inir.modules.ansi.style

// The screens as they stand on the desk, each at its own shape with the wallpaper in it: a press picks the one the options
// under it are for, a drag moves it and it comes to rest against another. Beside them, what the one picked can do.
FocusScope {
    id: root
    property bool active: false
    signal pointed()
    readonly property string help: root.several ? Translation.tr("Left and right pick a screen, Shift and the arrows move it. The options under it are for the one picked.") : ""
    readonly property var screens: { CompositorConfig.revision; return CompositorConfig.activeOutputs }
    readonly property var idle: { CompositorConfig.revision; return CompositorConfig.outputs.filter(out => out.enabled === false) }
    readonly property bool several: CompositorConfig.outputs.length > 1
    readonly property var chosen: { CompositorConfig.revision; return CompositorConfig.output }
    readonly property var facts: { CompositorConfig.revision; return CompositorConfig.displayFacts(root.chosen) }
    readonly property var rects: root.screens.map(out => Object.assign({ name: String(out.name) }, CompositorConfig.logicalRect(out)))
    readonly property var bounds: {
        const all = root.rects.length > 0 ? root.rects : [{ x: 0, y: 0, width: 16, height: 9 }]
        const x = Math.min(...all.map(one => one.x)), y = Math.min(...all.map(one => one.y))
        return { x: x, y: y, width: Math.max(1, Math.max(...all.map(one => one.x + one.width)) - x), height: Math.max(1, Math.max(...all.map(one => one.y + one.height)) - y) }
    }
    readonly property real air: root.several ? 1.3 : 1
    readonly property real unit: Math.min(desk.width / (root.bounds.width * root.air), desk.height / (root.bounds.height * root.air))
    property var landing: null
    property bool naming: false
    implicitHeight: Tui.ch * 12
    focus: true
    function pick(name: string): void { CompositorConfig.applyDisplay("screen", name) }
    function next(by: int): bool {
        const all = CompositorConfig.outputs, at = all.findIndex(out => out.name === root.chosen?.name) + by
        if (at < 0 || at >= all.length) return false
        root.pick(all[at].name)
        return true
    }
    Keys.onPressed: event => {
        const shift = event.modifiers & Qt.ShiftModifier, side = ({ [Qt.Key_Left]: "left", [Qt.Key_Right]: "right", [Qt.Key_Up]: "above", [Qt.Key_Down]: "below" })[event.key]
        if (!root.several) return
        if (shift && side) CompositorConfig.place(side)
        else if (side === "left" || side === "right") root.next(side === "left" ? -1 : 1)
        else if (event.key === Qt.Key_I) names.restart()
        else return
        event.accepted = true
    }

    Rectangle { visible: root.several && root.active; width: 2; height: desk.height; color: Tui.accent }
    Item {
        id: desk
        x: Tui.cw * 2
        readonly property real room: Tui.snapW(Math.min(root.width * 0.62, Tui.cw * 76))
        width: root.several ? desk.room : Math.min(desk.room, Tui.snapW(desk.height * root.bounds.width / root.bounds.height))
        height: Tui.ch * 11
        Repeater {
            model: root.rects.map(one => one.name)
            Item {
                id: one
                required property string modelData
                readonly property var rect: root.rects.find(rect => rect.name === one.modelData) ?? ({ x: 0, y: 0, width: 16, height: 9 })
                readonly property var out: root.screens.find(out => out.name === one.modelData) ?? null
                readonly property bool here: root.chosen?.name === one.modelData
                property real carryX: 0
                property real carryY: 0
                x: Math.round((desk.width - root.bounds.width * root.unit) / 2 * (root.several ? 1 : 0) + (one.rect.x - root.bounds.x) * root.unit + one.carryX)
                y: Math.round((desk.height - root.bounds.height * root.unit) / 2 * (root.several ? 1 : 0) + (one.rect.y - root.bounds.y) * root.unit + one.carryY)
                z: hand.pressed ? 2 : one.here ? 1 : 0
                width: Math.max(Tui.cw * 8, Tui.snapW(one.rect.width * root.unit))
                height: Math.max(Tui.ch * 3, Tui.snapH(one.rect.height * root.unit))
                TFrame {
                    anchors.fill: parent
                    ground: true
                    groundColor: Tui.bg
                    kind: Tui.frame === "none" ? "light" : Tui.frame
                    focused: one.here
                    padX: 0
                    raw: true
                    title: CompositorConfig.screenName(one.out)
                    footerRight: one.out ? CompositorConfig.resolutionLabel(one.out) : ""
                    TPicture { anchors.fill: parent; source: Wallpapers.effectiveWallpaperUrl; kind: Tui.wallpaper; grain: 0.5; answers: false; opacity: one.here || hand.pressed ? 1 : 0.45 }
                }
                MouseArea {
                    id: hand
                    property point from
                    property bool carried: false
                    anchors.fill: parent
                    hoverEnabled: true
                    cursorShape: root.several ? pressed ? Qt.ClosedHandCursor : Qt.OpenHandCursor : Qt.ArrowCursor
                    Accessible.role: Accessible.RadioButton
                    Accessible.name: CompositorConfig.screenName(one.out)
                    Accessible.checked: one.here
                    onPressed: mouse => { root.pointed(); hand.from = hand.mapToItem(desk, mouse.x, mouse.y); hand.carried = false }
                    onPositionChanged: mouse => {
                        if (!hand.pressed || !root.several || CompositorConfig.jayActive) return
                        const at = hand.mapToItem(desk, mouse.x, mouse.y)
                        if (!hand.carried && Math.hypot(at.x - hand.from.x, at.y - hand.from.y) < 6) return
                        hand.carried = true
                        one.carryX = at.x - hand.from.x
                        one.carryY = at.y - hand.from.y
                        root.landing = CompositorConfig.settle(root.rects, one.modelData, one.rect.x + one.carryX / root.unit, one.rect.y + one.carryY / root.unit)
                    }
                    onReleased: {
                        if (hand.carried && root.landing) CompositorConfig.arrange(root.landing)
                        root.landing = null
                        one.carryX = 0
                        one.carryY = 0
                        root.pick(one.modelData)
                    }
                    onCanceled: { root.landing = null; one.carryX = 0; one.carryY = 0 }
                }
            }
        }
    }
    Column {
        x: desk.x + desk.width + Tui.cw * 2
        width: root.width - x - Tui.cw
        TText { width: parent.width; say: CompositorConfig.screenName(root.chosen); color: Tui.accent; font.bold: true }
        TText {
            readonly property real inches: CompositorConfig.inchesOf(root.chosen)
            width: parent.width
            say: [inches > 0 ? Math.round(inches) + '"' : "", String(root.chosen?.name ?? "")].filter(word => word.length > 0 && word !== CompositorConfig.screenName(root.chosen)).join("  ")
            color: Tui.soft
        }
        Item { width: 1; height: Tui.ch }
        Repeater {
            model: root.facts
            Item {
                id: fact
                required property var modelData
                width: parent.width
                height: Tui.ch * (label.implicitWidth + told.implicitWidth + Tui.cw * 2 > width ? 2 : 1)
                TText { id: label; width: Math.min(implicitWidth, parent.width); label: true; say: fact.modelData.label; color: Tui.dim }
                TText { id: told; anchors.right: parent.right; anchors.bottom: parent.bottom; label: true; say: fact.modelData.value + (fact.modelData.status ? ", " + fact.modelData.status : ""); color: fact.modelData.state === "active" ? Tui.green : Tui.fg }
            }
        }
        // The ones that are off have no place on the desk.
        Repeater {
            model: root.idle
            TButton { required property var modelData; focusable: false; plain: true; raw: true; on: root.chosen?.name === modelData.name; label: CompositorConfig.screenName(modelData) + " · " + Translation.tr("Off"); onClicked: { root.pointed(); root.pick(modelData.name) } }
        }
        TButton { visible: root.several; focusable: false; hot: "i"; label: Translation.tr("Which is which"); onClicked: names.restart() }
    }

    // Each screen says its name for a moment.
    Timer { id: names; interval: 2600 }
    Variants {
        model: names.running ? Quickshell.screens : []
        PanelWindow {
            id: plate
            required property var modelData
            readonly property var out: CompositorConfig.outputs.find(out => out.name === plate.modelData.name) ?? null
            screen: plate.modelData
            color: "transparent"
            exclusionMode: ExclusionMode.Ignore
            anchors { bottom: true; left: true }
            margins { bottom: Tui.ch * 4; left: Tui.cw * 6 }
            implicitWidth: said.width + Tui.cw * 6
            implicitHeight: Tui.ch * 7
            mask: Region {}
            WlrLayershell.layer: WlrLayer.Overlay
            WlrLayershell.namespace: "quickshell:ansi-screens"
            TFrame {
                anchors.fill: parent
                ground: true
                groundColor: Tui.bg
                focused: true
                raw: true
                title: CompositorConfig.screenName(plate.out)
                TBig { id: said; x: Tui.cw; y: Tui.ch; text: plate.modelData.name.toUpperCase(); tone: Tui.accent }
            }
        }
    }
}
