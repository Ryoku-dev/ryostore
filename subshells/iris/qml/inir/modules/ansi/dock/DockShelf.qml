pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import inir.modules.common
import inir.services
import inir.modules.ansi.style

// The dock's own body: the apps the person keeps, a line, and the others that are open, along the foot or a side of the
// screen. It is as thick as an icon and its frame, no more.
Item {
    id: root

    property real room: 0
    readonly property var options: Config.options?.ansi?.dock
    // Settings draws samples of it with other values.
    property string edge: Tui.oneOf(root.options?.edge ?? "bottom", ["bottom", "left", "right"])
    property string look: Tui.oneOf(root.options?.style ?? "icons", ["icons", "clear", "letters", "names"])
    property string ground: Tui.oneOf(root.options?.ground ?? "frame", ["frame", "bare", "none"])
    property string marks: Tui.oneOf(root.options?.marks ?? "line", ["line", "dots", "fill", "none"])
    property string colours: Tui.oneOf(root.options?.colours ?? "look", ["look", "own", "ink"])
    property int cells: Math.round(Tui.clamp(Number(root.options?.iconSize ?? 4), 2, 8))
    property int most: 0            // how many apps, 0 for all
    property bool sample: false     // draws the first two as open
    property bool prompt: root.options?.launcher ?? false
    readonly property int pixel: Tui.iconPixel(root.options?.grain ?? "fine")
    readonly property int gap: Math.round(Tui.clamp(Number(root.options?.gap ?? 1), 0, 4) * Tui.cw)

    readonly property bool upright: root.edge !== "bottom"
    readonly property int icon: root.look === "letters" ? Tui.cw * 2 : root.cells * Tui.cw
    readonly property int line: root.ground === "frame" ? Tui.cw : 0
    readonly property int pad: Math.round(Tui.cw * (root.look === "names" || root.look === "letters" ? 0.4 : 0.6))
    readonly property int across: root.look === "names" ? (root.upright ? root.widest : Tui.ch) : root.look === "letters" && !root.upright ? Tui.ch : root.icon
    readonly property int thick: root.across + (root.pad + root.line) * 2
    // What a tile is drawn with, as plain values: a tile outlives the dock by a moment, and would read a dock already gone.
    readonly property var traits: ({ sample: root.sample, apps: root.sample ? root.apps : [], look: root.look, marks: root.marks, ground: root.ground, colours: root.colours, edge: root.edge,
        upright: root.upright, icon: root.icon, gap: root.gap, line: root.line, thick: root.thick, pixel: root.pixel })
    property int widest: Tui.cw * 6
    function measure(): void {
        let wide = Tui.cw * 6
        for (let i = 0; i < rep.count; i++) wide = Math.max(wide, rep.itemAt(i)?.item?.wide ?? 0)
        root.widest = wide
    }

    // Once the names are laid out.
    Timer { id: later; interval: 0; onTriggered: root.measure() }

    readonly property var apps: {
        const show = root.options?.show ?? "all"
        const all = TaskbarApps.apps.filter(app => app.appId === "SEPARATOR" ? show === "all" : show === "kept" ? app.pinned : show === "open" ? app.toplevels.length > 0 : true)
        const real = all.filter((app, i) => app.appId !== "SEPARATOR" || i > 0 && i < all.length - 1)
        return root.most > 0 ? real.filter(app => app.appId !== "SEPARATOR").slice(0, root.most) : real
    }
    readonly property bool empty: root.apps.length === 0 && !root.prompt
    // The app under the pointer, and where its middle is.
    property string pointed: ""
    property real pointedAt: 0
    property var pointedApp: null
    signal menuAsked(var app, real at)
    signal launcherAsked()

    readonly property int ends: root.line + Math.round(Tui.cw / 2)
    readonly property int length: Math.min(root.room > 0 ? root.room : 100000, (root.upright ? run.implicitHeight : run.implicitWidth) + root.ends * 2)
    implicitWidth: root.upright ? root.thick : root.length
    implicitHeight: root.upright ? root.length : root.thick

    // A press beside it, at the very edge of the screen, reaches the app it is level with.
    function pressAt(at: real, button: int): void {
        const on = at - root.ends + (root.upright ? flick.contentY : flick.contentX)
        for (let i = 0; i < rep.count; i++) {
            const slot = rep.itemAt(i)
            const from = root.upright ? slot.y : slot.x
            if (on >= from && on < from + (root.upright ? slot.height : slot.width)) { slot.item?.press?.(button); return }
        }
    }
    // Where a carried app would go: before the kept app at this place, "" for after them all.
    property string carried: ""
    property string before: ""
    property real landing: 0
    function carry(app: string, at: real): void {
        root.carried = app
        let next = "", mark = 0
        for (let i = 0; i < rep.count; i++) {
            const slot = rep.itemAt(i)
            if (!slot?.modelData.pinned) continue
            const from = root.upright ? slot.y : slot.x
            const extent = root.upright ? slot.height : slot.width
            if (at < from + extent / 2) { next = slot.modelData.appId; mark = from; break }
            mark = from + extent
        }
        root.before = next
        root.landing = mark
    }
    function drop(): void {
        const app = root.carried
        root.carried = ""
        if (app.length > 0 && app !== root.before) TaskbarApps.movePin(app, root.before)
    }

    readonly property var wear: Tui.dress("dock")
    TBox { anchors.fill: parent; visible: root.ground === "frame"; tight: true; part: "dock" }
    Rectangle { anchors.fill: parent; visible: root.ground === "bare"; color: root.wear.ground }
    MouseArea { anchors.fill: parent; acceptedButtons: Qt.RightButton; onClicked: mouse => root.menuAsked(null, root.upright ? mouse.y : mouse.x) }
    Flickable {
        id: flick
        x: root.upright ? 0 : root.ends
        y: root.upright ? root.ends : 0
        width: root.upright ? root.thick : root.width - root.ends * 2
        height: root.upright ? root.height - root.ends * 2 : root.thick
        contentWidth: root.upright ? width : run.implicitWidth
        contentHeight: root.upright ? run.implicitHeight : height
        interactive: root.upright ? contentHeight > height : contentWidth > width
        clip: interactive
        Grid {
            id: run
            rows: root.upright ? -1 : 1
            columns: root.upright ? 1 : -1
            // The prompt that opens the launcher.
            THand {
                id: key
                visible: root.prompt
                implicitWidth: root.upright ? root.thick : Math.max(root.icon, Tui.cw * 2) + root.gap
                implicitHeight: root.upright ? Math.max(Tui.ch, root.icon) + root.gap : root.thick
                onClicked: root.launcherAsked()
                Accessible.role: Accessible.Button
                Accessible.name: Translation.tr("Launcher")
                onOverChanged: { if (key.over) { root.pointed = Translation.tr("Launcher"); root.pointedAt = root.ends + (root.upright ? key.height : key.width) / 2 } else if (root.pointed === Translation.tr("Launcher")) root.pointed = "" }
                Rectangle { visible: root.ground === "none"; anchors.centerIn: parent; width: Tui.cw * 4; height: Tui.ch; color: Tui.ground }
                TText { x: root.look === "names" && root.upright ? root.line + Tui.cw : Math.round((parent.width - width) / 2); anchors.verticalCenter: parent.verticalCenter; say: ">_"; elide: Text.ElideNone; font.bold: true; color: key.over ? Tui.fg : Tui.accent }
            }
            Repeater {
                id: rep
                model: ScriptModel { values: root.apps; objectProp: "appId" }
                onItemAdded: later.restart()
                onItemRemoved: later.restart()
                Loader {
                    id: slot
                    required property var modelData
                    sourceComponent: slot.modelData.appId === "SEPARATOR" ? seam : tile
                    onLoaded: later.restart()
                    Component {
                        id: tile
                        DockTile {
                            id: app
                            app: slot.modelData
                            shelf: root.traits
                            readonly property real middle: root.ends + (root.upright ? slot.y + app.height / 2 - flick.contentY : slot.x + app.width / 2 - flick.contentX)
                            onOverChanged: { if (app.over) { root.pointedAt = app.middle; root.pointed = app.title; root.pointedApp = slot.modelData } else if (root.pointed === app.title) { root.pointed = ""; root.pointedApp = null } }
                            onMenuAsked: root.menuAsked(slot.modelData, app.middle)
                            onCarriedTo: at => root.carry(slot.modelData.appId, at + (root.upright ? slot.y : slot.x))
                            onDropped: root.drop()
                        }
                    }
                    Component {
                        id: seam
                        Item {
                            implicitWidth: root.upright ? root.thick : Tui.cw
                            implicitHeight: root.upright ? Tui.cw : root.thick
                            Rectangle {
                                anchors.centerIn: parent
                                width: root.upright ? root.across : 1
                                height: root.upright ? 1 : root.across
                                color: Tui.line
                            }
                        }
                    }
                }
            }
        }
        // Where the carried app lands.
        Rectangle {
            visible: root.carried.length > 0
            x: root.upright ? root.line + root.pad : Math.round(root.landing - 1)
            y: root.upright ? Math.round(root.landing - 1) : root.line + root.pad
            width: root.upright ? root.across : 2
            height: root.upright ? 2 : root.across
            color: Tui.accent
        }
    }
}
