pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import Quickshell.Wayland
import inir
import inir.services
import inir.services.deferred
import inir.modules.common
import inir.modules.common.widgets
import inir.modules.iris.state
import inir.modules.iris.style
import inir.modules.iris.components
import inir.modules.iris.frame
import inir.modules.iris.widgets
import inir.modules.iris.palette
import inir.modules.iris.album.kit

// Home: Album's launcher, the desktop's own page pulled up over it. The wallpaper stays exactly where it is and what is
// under it rises: the day at its foot, the words' field, what plays, and then a shelf for everything the computer has at
// hand. The field always has the keys: a letter turns the page into what it finds, and none turns it back.
PanelWindow {
    id: root

    readonly property bool open: IrisState.homeOpen
    readonly property real d: IrisStyle.density
    readonly property real edge: Math.round(Math.max(28 * root.d, Math.min(72 * root.d, root.width * 0.04)))
    readonly property real risen: Math.max(0, Math.min(1, rise.value))
    property bool arranging: false
    // Words typed, and how far the page has turned into what they find.
    readonly property bool finding: root.open && LauncherSearch.query.length > 0
    property real turned: root.finding ? 1 : 0
    Behavior on turned { enabled: IrisStyle.motionEnabled; NumberAnimation { duration: IrisStyle.duration(340); easing.type: Easing.BezierSpline; easing.bezierCurve: IrisStyle.moveCurve } }

    IrisOutputHold { id: hold; wanted: GlobalStates.focusedScreen; live: root.visible }
    screen: hold.output
    visible: root.open || rise.value > 0.004
    color: "transparent"
    anchors { left: true; right: true; top: true; bottom: true }
    exclusionMode: ExclusionMode.Ignore
    WlrLayershell.namespace: "quickshell:iris-home"
    WlrLayershell.layer: WlrLayer.Overlay
    WlrLayershell.keyboardFocus: PolkitService.active || GlobalStates.filePickerOpen || IrisState.menusUp > 0 ? WlrKeyboardFocus.None : root.open ? WlrKeyboardFocus.Exclusive : WlrKeyboardFocus.None
    mask: Region { item: root.open ? page : null }

    IrisSpring { id: rise; surface: "panels"; intent: "auto"; minimum: 0; to: root.open && entrance.entered ? 1 : 0 }
    IrisEntrance { id: entrance; open: root.open; progress: rise.value }
    Component.onCompleted: { root.standOver(); data.recent = Wallpapers.recentWallpapers.slice() }
    onOpenChanged: {
        if (!root.open) return
        root.arranging = false
        flick.contentY = 0
        data.recent = Wallpapers.recentWallpapers.slice()
        bar.input.forceActiveFocus()
    }
    function close(): void { IrisState.closeHome() }
    // Its place among the overlay windows, so a menu over it draws its plate over it.
    function standOver(): void { IrisFrame.stackOverlay("home", root.screen?.name ?? "", root.visible) }
    onVisibleChanged: { root.standOver(); if (!root.visible) LauncherSearch.query = "" }
    onScreenChanged: root.standOver()
    Component.onDestruction: IrisFrame.stackOverlay("home", "", false)

    AlbumHomeData { id: data; live: root.visible; onLeave: root.close() }
    IrisSearchModel {
        id: brain
        screen: root.screen
        here: root.open
        resultLimit: brain.clipboardMode ? 24 : 14
        onInputWanted: bar.input.forceActiveFocus()
    }
    // How a rising page shows its picture: the desktop's own ground, closing over it.
    component Melt: GradientStop { property real held: 0; color: Qt.alpha(ground.lit, held + (1 - held) * root.turned) }

    FocusScope {
        id: page
        anchors.fill: parent
        focus: true
        Keys.onPressed: event => {
            if (event.key === Qt.Key_Escape) {
                if (LauncherSearch.query.length > 0) LauncherSearch.query = ""
                else if (root.arranging) root.arranging = false
                else root.close()
                event.accepted = true
                return
            }
            // A letter typed while the arrows walk a shelf goes to the field, and the keys with it.
            if (bar.input.activeFocus || event.modifiers & (Qt.ControlModifier | Qt.AltModifier | Qt.MetaModifier) || !/^[^\s\x00-\x1f\x7f]+$/.test(event.text)) return
            bar.input.forceActiveFocus()
            bar.input.insert(bar.input.length, event.text)
            event.accepted = true
        }

        // The wallpaper as the desktop has it, so opening moves nothing but the page.
        IrisImage {
            id: picture
            width: root.width
            height: root.height
            y: -Math.round(flick.contentY * 0.4)
            source: IrisTone.wallpaper
            opacity: Math.max(entrance.warmth, Math.min(1, root.risen * 3))
        }
        // Under glass the page is the same picture out of focus, seen through a thinner ground.
        Loader {
            anchors.fill: parent
            active: IrisTone.glassy
            opacity: ground.opacity > 0 ? Math.min(1, root.risen * 2) : 0
            sourceComponent: IrisMelt { art: root.visible ? IrisTone.wallpaper : ""; full: true; grain: 0.25; mute: 0; least: Math.round(48 * root.d) }
        }
        Item {
            id: ground
            readonly property real thick: IrisTone.glassy ? Math.max(IrisStyle.glassTint, IrisTone.light ? 0.62 : 0.5) : 1 // iris-literal: with the picture's own wash, what an ink needs
            layer.enabled: IrisTone.glassy
            width: root.width
            height: root.height
            y: Math.round((1 - root.risen) * root.height * 0.6)
            opacity: Math.max(entrance.warmth, Math.min(1, root.risen * 2)) * ground.thick
            // Where the picture ends its colour goes on in the page for a while, and then the page is its own.
            readonly property color lit: Qt.tint(IrisTone.ground, Qt.alpha(IrisTone.glow, (IrisTone.light ? 0.22 : 0.3) * (1 - root.turned)))
            // By day the picture is washed in paper from its top: a dark one melting into white leaves a band of dirt.
            readonly property real washed: IrisTone.light ? 0.8 : 0
            readonly property real meltAt: Math.round(head.height * 0.16 - flick.contentY)
            readonly property real solidAt: Math.round(head.height * 0.94 - flick.contentY)
            Rectangle {
                y: ground.meltAt
                width: parent.width
                height: ground.solidAt - ground.meltAt
                visible: ground.solidAt > 0
                gradient: Gradient {
                    Melt { position: 0; held: ground.washed }
                    Melt { position: 0.24; held: IrisTone.light ? 0.88 : 0.26 }
                    // The date stands about here: a picture with writing of its own must be gone under it.
                    Melt { position: 0.42; held: IrisTone.light ? 0.96 : 0.72 }
                    Melt { position: 0.7; held: IrisTone.light ? 1 : 0.92 }
                    GradientStop { position: 1; color: ground.lit }
                }
            }
            Rectangle {
                y: Math.max(0, ground.solidAt)
                width: parent.width
                height: parent.height * 1.6 - y
                color: IrisTone.ground
            }
            Rectangle {
                y: ground.solidAt
                width: parent.width
                height: Math.round(560 * root.d)
                gradient: Gradient {
                    GradientStop { position: 0; color: ground.lit }
                    GradientStop { position: 0.4; color: Qt.tint(IrisTone.ground, Qt.alpha(ground.lit, 0.52)) }
                    GradientStop { position: 1; color: IrisTone.ground }
                }
            }
            Rectangle { width: parent.width; height: Math.max(0, ground.meltAt); color: ground.lit; opacity: ground.washed + (1 - ground.washed) * root.turned }
            // The page is lit by the picture it came out of.
            AlbumGlow {
                width: parent.width
                height: parent.height
                strength: (IrisTone.light ? 0.4 : 0.62) * root.turned
            }
        }

        Flickable {
            id: flick
            width: root.width
            height: root.height
            y: Math.round((1 - root.risen) * root.height * 0.42)
            opacity: Math.max(entrance.warmth, IrisStyle.contentAt(root.risen) * Math.max(0, 1 - root.turned * 1.8))
            visible: opacity > 0
            interactive: !root.finding
            contentWidth: width
            contentHeight: sheet.height
            flickableDirection: Flickable.VerticalFlick
            boundsBehavior: Flickable.StopAtBounds
            IrisScrollFeel {}
            NumberAnimation { id: glide; target: flick; property: "contentY"; duration: IrisStyle.duration(420); easing.type: Easing.BezierSpline; easing.bezierCurve: IrisStyle.moveCurve }
            function reveal(item: Item): void {
                const y = item.mapToItem(flick.contentItem, 0, 0).y
                const pad = Math.round(40 * root.d)
                glide.stop()
                glide.to = Math.max(0, Math.min(flick.contentHeight - flick.height, Math.max(y + item.height + pad - flick.height, Math.min(flick.contentY, y - pad))))
                glide.start()
            }
            MouseArea { width: flick.contentWidth; height: Math.max(flick.contentHeight, flick.height); onClicked: { bar.input.forceActiveFocus(); if (mouseY < head.height * 0.5) root.close() } }

            Column {
                id: sheet
                width: flick.width
                Item {
                    id: head
                    width: parent.width
                    height: Math.round(Math.max(260 * root.d, root.height * 0.34))
                    Column {
                        x: root.edge
                        anchors.bottom: parent.bottom
                        anchors.bottomMargin: Math.round(36 * root.d) + bar.height
                        width: Math.min(parent.width - 2 * root.edge - (now.visible ? now.width + Math.round(40 * root.d) : 0), Math.round(900 * root.d))
                        spacing: Math.round(2 * root.d)
                        readonly property date at: DateTime.clock.date
                        AlbumWords {
                            width: parent.width
                            text: IrisFaceData.capitalized(Translation.locale.toString(parent.at, "dddd d MMMM"))
                            color: IrisTone.ink
                            font.pixelSize: IrisStyle.typeHeadline
                        }
                        AlbumWords {
                            width: parent.width
                            voice: "page"
                            text: DateTime.greetingAt(parent.at)
                            color: IrisTone.ink
                            font.pixelSize: Math.round(36 * root.d) // iris-literal: the page's one title, over a picture
                        }
                        AlbumWords {
                            width: parent.width
                            readonly property string temp: String(Weather.data?.temp ?? "")
                            visible: Weather.enabled && temp.length > 0 && !temp.startsWith("--")
                            text: [temp, String(Weather.data?.description ?? "")].filter(part => part.length > 0).join(" · ")
                            color: IrisTone.ink2
                            font.pixelSize: IrisStyle.typeHeadline
                        }
                    }
                    AlbumHomeNow {
                        id: now
                        live: root.open
                        anchors.right: parent.right
                        anchors.rightMargin: root.edge
                        anchors.bottom: parent.bottom
                        anchors.bottomMargin: Math.round(28 * root.d)
                    }
                }
                Column {
                    id: shelves
                    width: parent.width
                    spacing: Math.round(18 * root.d)
                    readonly property bool active: activeFocus
                    // The shelves in sight are built with the page, the rest one by one once it has arrived.
                    property int built: Math.max(1, Math.round((root.height - head.height) / Math.round(270 * root.d)))
                    Timer { interval: 50; repeat: true; running: entrance.arrived && shelves.built < data.known.length; onTriggered: shelves.built++ }
                    // The next shelf that can be walked, from the one at `from`.
                    function step(from: int, way: int, x: real): void {
                        for (let i = from + way; i >= 0 && i < list.count; i += way) {
                            const shelf = list.itemAt(i)
                            if (!shelf?.activeFocusOnTab) continue
                            shelf.enter(x)
                            return
                        }
                        if (way < 0) { bar.input.forceActiveFocus(); glide.stop(); glide.to = 0; glide.start() }
                    }
                    move: Transition { NumberAnimation { property: "y"; duration: IrisStyle.duration(320); easing.type: Easing.OutCubic } }
                    Repeater {
                        id: list
                        model: ScriptModel { values: root.arranging ? data.order : data.order.filter(id => data.shows(id)) }
                        delegate: AlbumShelf {
                            id: shelf
                            required property string modelData
                            required property int index
                            width: shelves.width
                            kind: shelf.modelData
                            shelf: data.shelf(shelf.modelData)
                            edge: root.edge
                            arranging: root.arranging
                            shown: data.shows(shelf.modelData)
                            built: shelf.index < shelves.built || root.arranging
                            first: shelf.index === 0
                            last: shelf.index === list.count - 1
                            onMoved: step => data.move(shelf.modelData, step)
                            onToggled: data.toggle(shelf.modelData)
                            onStepped: (way, x) => shelves.step(shelf.index, way, x)
                            onFocused: flick.reveal(shelf)
                        }
                    }
                }
                Item { width: 1; height: Math.round(40 * root.d) }
            }
        }

        AlbumFindings {
            id: findings
            width: Math.min(root.width - 2 * root.edge, Math.round(1240 * root.d))
            x: Math.round((root.width - width) / 2)
            y: bar.y + bar.height + Math.round((8 + 24 * (1 - root.turned)) * root.d)
            height: root.height - y
            visible: root.turned > 0.3
            opacity: Math.max(0, (root.turned - 0.4) / 0.6) * IrisStyle.contentAt(root.risen)
            live: root.finding
            search: brain
        }
        AlbumSearchBar {
            id: bar
            readonly property real rest: flick.y + head.height - height - Math.round(24 * root.d) - flick.contentY
            readonly property real wide: Math.min(root.width - 2 * root.edge - (now.visible ? now.width + Math.round(40 * root.d) : 0), Math.round(520 * root.d))
            x: Math.round(root.edge + (findings.x - root.edge) * root.turned)
            y: Math.round(rest + (Math.round(32 * root.d) - rest) * root.turned)
            width: Math.round(wide + (findings.listWidth - wide) * root.turned)
            visible: y + height > 0
            opacity: Math.max(entrance.warmth, IrisStyle.contentAt(root.risen))
            search: brain
            focus: true
            onWalked: shelves.step(-1, 1, root.edge)
        }

        Row {
            anchors.right: parent.right
            anchors.rightMargin: root.edge
            y: Math.round(24 * root.d)
            spacing: Math.round(8 * root.d)
            opacity: IrisStyle.contentAt(root.risen)
            component Key: AlbumMark {
                id: key
                ink: IrisTone.ink
                size: Math.round(21 * root.d)
                Rectangle { anchors.fill: parent; z: -1; radius: Math.round(width * 0.28); color: Qt.alpha(IrisTone.ground, 0.6) }
                Loader { anchors.fill: parent; active: true; sourceComponent: StyledToolTip { text: key.label; position: "bottom"; extraVisibleCondition: key.containsMouse } }
            }
            Key { visible: !root.finding; glyph: root.arranging ? "check" : "swap_vert"; label: root.arranging ? Translation.tr("Done") : Translation.tr("Arrange the shelves"); onClicked: root.arranging = !root.arranging }
            Key { glyph: "settings"; label: Translation.tr("Settings"); onClicked: data.go(() => GlobalStates.settingsOverlayOpen = true) }
            Key { glyph: "close"; label: Translation.tr("Close"); onClicked: root.close() }
        }
    }
}
