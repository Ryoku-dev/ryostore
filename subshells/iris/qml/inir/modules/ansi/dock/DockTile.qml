import QtQuick
import inir.modules.common
import inir.services
import inir.modules.ansi.style

// One app of the dock: its icon in cells (it clears under the pointer), the icon as it is, two letters or its name. Its
// open windows are marked on the line of the dock.
THand {
    id: root

    required property var app
    required property var shelf
    readonly property var windows: root.shelf.sample ? ([[{ activated: true }, {}], [{}]][root.shelf.apps.indexOf(root.app)] ?? []) : root.app.toplevels ?? []
    readonly property int current: root.windows.findIndex(win => win?.activated === true)
    readonly property string title: AppSearch.lookupDesktopEntry(root.app.appId)?.name ?? root.app.appId
    readonly property bool named: root.shelf.look === "names"
    readonly property bool filled: root.shelf.marks === "fill" && root.current >= 0
    readonly property int along: root.named ? (root.shelf.upright ? Tui.ch : word.implicitWidth + Tui.cw * 2) : root.shelf.icon
    readonly property int span: root.along + (root.named && root.shelf.upright ? 0 : root.shelf.gap)
    // What it takes across a dock of names that stands upright.
    readonly property int wide: word.implicitWidth + Tui.cw * 2
    property bool carried: false
    property bool took: false       // this press became a move, so its end is no click
    property point from: Qt.point(0, 0)
    signal menuAsked()
    signal carriedTo(real at)
    signal dropped()

    acceptedButtons: Qt.LeftButton | Qt.MiddleButton | Qt.RightButton
    preventStealing: root.carried
    implicitWidth: root.shelf.upright ? root.shelf.thick : root.span
    implicitHeight: root.shelf.upright ? root.span : root.shelf.thick

    function launch(): void { const entry = AppSearch.lookupDesktopEntry(root.app.appId); if (entry) AppSearch.launchEntry(entry) }
    // The next window of the app, or the app itself when it has none.
    function step(by: int): void {
        if (root.windows.length === 0) return
        root.windows[root.current < 0 ? 0 : (root.current + by + root.windows.length) % root.windows.length]?.activate()
    }
    function press(button: int): void {
        if (button === Qt.RightButton) root.menuAsked()
        else if (button === Qt.MiddleButton || root.windows.length === 0) root.launch()
        else if (root.away.length > 0 && (root.current < 0 || root.windows.length === root.away.length)) MinimizedWindows.restore(root.away[root.away.length - 1])
        else if (root.current >= 0 && root.windows.length === 1 && (Config.options?.ansi?.dock?.clickMinimizes ?? true) && MinimizedWindows.actionReady) MinimizedWindows.minimize()
        else root.step(1)
    }
    readonly property var away: root.shelf.sample ? [] : Array.from(MinimizedWindows.minimizedIds ?? []).filter(id => String(MinimizedWindows.minimizedWindows[id]?.appId ?? "").toLowerCase() === String(root.app.appId).toLowerCase())
    onPressed: mouse => { root.took = false; root.from = Qt.point(mouse.x, mouse.y) }
    // A kept app is carried along the dock to another place.
    onMouseXChanged: root.carry()
    onMouseYChanged: root.carry()
    function carry(): void {
        if (!(root.pressedButtons & Qt.LeftButton) || !root.app.pinned) return
        const by = root.shelf.upright ? root.mouseY - root.from.y : root.mouseX - root.from.x
        if (!root.carried && Math.abs(by) < Tui.cw) return
        root.carried = root.took = true
        root.carriedTo(root.shelf.upright ? root.y + root.mouseY : root.x + root.mouseX)
    }
    onReleased: if (root.carried) { root.carried = false; root.dropped() }
    onCanceled: root.carried = false
    onClicked: mouse => { if (!root.took) root.press(mouse.button) }
    onWheel: wheel => { if (wheel.angleDelta.y !== 0) root.step(wheel.angleDelta.y > 0 ? -1 : 1) }
    Accessible.role: Accessible.Button
    Accessible.name: root.title + (root.windows.length > 0 ? ", " + Translation.tr("%1 windows").arg(root.windows.length) : "")
    Accessible.onPressAction: root.press(Qt.LeftButton)

    Rectangle {
        anchors.fill: parent
        anchors.leftMargin: root.shelf.upright ? root.shelf.line : 0
        anchors.rightMargin: anchors.leftMargin
        anchors.topMargin: root.shelf.upright ? 0 : root.shelf.line
        anchors.bottomMargin: anchors.topMargin
        // Words on the bare wallpaper bring their own ground.
        readonly property color rest: root.shelf.ground === "none" && (root.named || root.shelf.look === "letters") ? Tui.ground : "transparent"
        color: root.filled ? Tui.accent : root.pressed ? Tui.cursorRow : root.over || root.shelf.marks === "fill" && root.windows.length > 0 ? (root.shelf.ground === "none" ? Tui.cursorRow : Tui.hover) : rest
    }
    Item {
        id: face
        // A column of names starts at one place.
        x: root.named && root.shelf.upright ? root.shelf.line + Tui.cw : Math.round((parent.width - width) / 2)
        y: Math.round((parent.height - height) / 2)
        width: root.named ? word.implicitWidth : root.shelf.icon
        height: root.named ? Tui.ch : root.shelf.icon
        opacity: root.carried ? 0.4 : 1
        TText {
            id: word
            visible: root.named
            readonly property int most: root.shelf.sample ? 8 : 18
            say: root.title.length > word.most ? root.title.slice(0, word.most - 1) + "…" : root.title
            color: root.filled ? Tui.inkOnAccent : root.windows.length > 0 || root.over ? Tui.fg : Tui.dim
            font.bold: root.current >= 0
            elide: Text.ElideNone
        }
        TAppIcon {
            anchors.centerIn: parent
            visible: root.shelf.look === "letters" || icon.wanted && (icon.source.toString().length === 0 || icon.failed)
            style: "letters"
            name: root.title
            letterTone: root.filled ? Tui.inkOnAccent : root.windows.length > 0 || root.over ? hue : Tui.dim
        }
        TPicture {
            id: icon
            readonly property bool wanted: root.shelf.look === "icons" || root.shelf.look === "clear"
            anchors.centerIn: parent
            // Whole cells, or the last of them would be cut.
            width: root.shelf.look === "icons" ? Math.floor(root.shelf.icon / pixel) * pixel : root.shelf.icon
            height: width
            visible: icon.wanted
            source: icon.wanted ? AppSearch.getIconSource(root.app.appId, "application-x-executable") : ""
            // Half blocks in every look: an icon this small needs whole cells to be told apart.
            kind: root.shelf.look === "clear" ? "picture" : "halves"
            pixel: root.shelf.pixel
            colours: Tui.iconColours(root.shelf.colours)
            see: true
            answers: false
            clear: root.over
        }
    }
    // Its windows, on the line of the dock that is nearest the edge of the screen.
    Grid {
        id: marks
        readonly property int thin: Math.max(2, Math.round(Tui.ch / 7))
        readonly property int off: Math.round((root.shelf.line > 0 ? Tui.cw / 2 : marks.thin / 2 + 1) - marks.thin / 2)
        visible: root.windows.length > 0 && (root.shelf.marks === "line" || root.shelf.marks === "dots")
        rows: root.shelf.upright ? -1 : 1
        columns: root.shelf.upright ? 1 : -1
        spacing: marks.thin
        x: !root.shelf.upright ? Math.round((parent.width - width) / 2) : root.shelf.edge === "left" ? marks.off : parent.width - width - marks.off
        y: root.shelf.upright ? Math.round((parent.height - height) / 2) : parent.height - height - marks.off
        Repeater {
            model: root.shelf.marks === "dots" ? Math.min(4, root.windows.length) : 1
            Rectangle {
                required property int index
                readonly property bool lit: root.current >= 0 && (root.shelf.marks === "line" || root.current === index || index === 3 && root.current > 3)
                readonly property int extent: root.shelf.marks === "dots" ? marks.thin : lit ? Math.max(Tui.cw * 2, Math.round(root.along * 0.7)) : Tui.cw
                width: root.shelf.upright ? marks.thin : extent
                height: root.shelf.upright ? extent : marks.thin
                // All of them put away: only a trace.
                color: lit ? Tui.accent : root.away.length >= root.windows.length ? Tui.line : Tui.soft
            }
        }
    }
}
