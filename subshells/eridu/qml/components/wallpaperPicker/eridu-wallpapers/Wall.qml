import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Wayland
import Quickshell.Widgets as Q
import Ryoku.Ui.Singletons
import shell.services as Ryoku
import "../../../kit"

// The poster wall: the chosen wallpaper fills the screen, the library leans along the bottom.
PanelWindow {
    id: win
    property bool open: false
    signal closeAsked()
    signal gone()
    color: "transparent"
    anchors { left: true; right: true; top: true; bottom: true }
    exclusionMode: ExclusionMode.Ignore
    WlrLayershell.layer: WlrLayer.Overlay
    WlrLayershell.namespace: "eridu-wallpapers"
    WlrLayershell.keyboardFocus: win.open ? WlrKeyboardFocus.Exclusive : WlrKeyboardFocus.None
    mask: Region { item: win.open ? all : null }

    readonly property string home: Quickshell.env("HOME")
    function real_(p) { return String(p || "").replace(/^~/, home) }

    // ---- Ryogami's library
    property var library: []
    property bool read: false
    property string current: ""
    FileView {
        path: (Quickshell.env("XDG_CACHE_HOME") || win.home + "/.cache") + "/ryogami/wallpaper/index.json"
        watchChanges: true; printErrors: false
        onFileChanged: reload()
        onLoaded: {
            let all = [];
            try { all = Object.values(JSON.parse(text())) } catch (e) {}
            win.library = all.filter(e => e && e.path && (e.type === "static" || e.type === "video"))
                .map(e => ({ path: win.real_(e.path), name: String(e.name || e.path).replace(/^.*\//, "").replace(/\.[^.]+$/, ""), thumb: win.real_(e.thumb || e.thumb_sm || (e.type === "static" ? e.path : "")), video: e.type === "video", hue: Number(e.hue ?? 99), fav: !!e.favourite, tags: String(e.tags || "") }))
                .sort((a, b) => a.name.localeCompare(b.name, undefined, { numeric: true }));
            win.read = true;
            win.home_();
        }
        onLoadFailed: win.read = true
    }
    FileView {
        path: (Quickshell.env("XDG_STATE_HOME") || win.home + "/.local/state") + "/ryoku-wallpaper"
        watchChanges: true; printErrors: false
        onFileChanged: reload()
        onLoaded: { win.current = text().trim(); win.home_() }
    }
    FileView {
        id: policyFile
        path: (Quickshell.env("XDG_CONFIG_HOME") || win.home + "/.config") + "/ryoku/ryogami.json"
        watchChanges: true; printErrors: false
        onFileChanged: reload()
        onLoaded: { try { win.follow = (JSON.parse(text()).theme?.policy || "wallpaper") === "wallpaper" } catch (e) {} }
    }
    property bool follow: true

    // ---- what is listed
    property int tab: 0
    property int hue: -1          // -1 any
    property string query: ""
    readonly property var hues: [ [-1, "#F4F4F4"], [0, "#D93A3A"], [1, "#E0812F"], [2, "#E0C22F"], [4, "#3FBF4F"], [6, "#2F8FD9"], [9, "#8A3FD9"], [10, "#D03FC0"], [99, "#7A7A7A"] ]
    readonly property var groups: [ [0], [1], [2], [3, 4, 5], [6, 7, 8], [9], [10, 11], [99] ]
    function sameHue(h) { return win.hue < 0 || (win.groups.find(g => g.includes(win.hue)) || [win.hue]).includes(h) }
    readonly property var list: library.filter(e => (tab !== 1 || e.fav) && (tab !== 2 || e.video) && sameHue(e.hue)
        && (query === "" || (e.name + " " + e.tags).toLowerCase().includes(query.toLowerCase())))
    property int at: 0
    readonly property var chosen: list[at] ?? null
    property bool moved: false
    function home_() { if (!moved) { const i = list.findIndex(e => e.path === current); at = Math.max(0, i) } }
    onListChanged: { at = Math.max(0, Math.min(at, list.length - 1)); if (query !== "" || tab || hue >= 0) at = 0; else { moved = false; home_() } }
    function go(n) { if (!list.length) return; moved = true; at = Math.max(0, Math.min(list.length - 1, n)) }

    // the desktop wears what is chosen until it is applied or left
    property bool applied: false
    onChosenChanged: if (moved) peek.restart()
    Timer { id: peek; interval: 220; onTriggered: if (win.open && win.chosen && !win.applied) Ryoku.WallpaperApply.preview(win.chosen.path, "") }
    function revert() { peek.stop(); if (!applied) Ryoku.WallpaperApply.clearPreview() }
    function apply() {
        if (!chosen || applied) return;
        applied = true; peek.stop();
        Ryoku.WallpaperApply.apply(chosen.path, "");
        leave.start();
    }
    function wear() { applied = true; peek.stop(); Stagehand.wear(); leave.start() }
    Timer { id: leave; interval: 260; onTriggered: win.closeAsked() }
    onOpenChanged: if (open) { applied = false; moved = false; search.clear(); home_(); search.forceActiveFocus() } else { leave.stop(); revert() }
    Component.onCompleted: { born = true; search.forceActiveFocus() }
    Component.onDestruction: revert()

    property bool born: false
    property real k: born && open ? 1 : 0
    Behavior on k { NumberAnimation { duration: win.open ? Look.ms(300) : Look.ms(160); easing.type: Easing.BezierSpline; easing.bezierCurve: win.open ? Look.enter : Look.leave; onRunningChanged: if (!running && !win.open) win.gone() } }

    Item {
        id: all
        anchors.fill: parent
        readonly property real u: Math.min(1, width / Look.px(1500), height / Look.px(900))

        // ---- the chosen one, big, crossfading
        Item {
            anchors.fill: parent
            opacity: win.k
            Rectangle { anchors.fill: parent; color: Look.void_ }
            Image {
                id: under
                anchors.fill: parent; fillMode: Image.PreserveAspectCrop; asynchronous: true; cache: false
                sourceSize: Qt.size(win.width, win.height)
            }
            Image {
                id: over
                anchors.fill: parent; fillMode: Image.PreserveAspectCrop; asynchronous: true
                sourceSize: Qt.size(win.width, win.height)
                source: win.chosen ? "file://" + (win.chosen.video ? win.chosen.thumb : win.chosen.path) : ""
                onStatusChanged: if (status === Image.Ready) fade.restart()
                NumberAnimation { id: fade; target: over; property: "opacity"; from: 0; to: 1; duration: Look.ms(200); onFinished: under.source = over.source }
            }
            Rectangle {
                anchors { left: parent.left; right: parent.right; bottom: parent.bottom }
                height: parent.height * 0.62
                gradient: Gradient { GradientStop { position: 0; color: "transparent" } GradientStop { position: 0.62; color: "#D8000000" } GradientStop { position: 1; color: "#F5000000" } }
            }
            Rectangle { width: parent.width; height: Look.px(200); gradient: Gradient { GradientStop { position: 0; color: "#D0000000" } GradientStop { position: 1; color: "transparent" } } }
        }
        MouseArea { anchors.fill: parent; onClicked: search.forceActiveFocus(); onWheel: w => win.go(win.at + (w.angleDelta.y > 0 || w.angleDelta.x > 0 ? -1 : 1)) }

        Closer { x: Look.px(26); y: Look.px(24) - (1 - win.k) * Look.px(90); onClicked: win.closeAsked() }

        // ---- top: tabs, colours, search
        Column {
            anchors.horizontalCenter: parent.horizontalCenter
            y: Look.px(24) - (1 - win.k) * Look.px(120)
            spacing: Look.px(12)
            Tabs {
                anchors.horizontalCenter: parent.horizontalCenter
                width: Look.px(480)
                model: [I18n.tr("All"), I18n.tr("Favourites"), I18n.tr("Live")]
                index: win.tab
                onChosen: i => { win.tab = i; search.forceActiveFocus() }
            }
            Capsule {
                anchors.horizontalCenter: parent.horizontalCenter
                width: dots.width + Look.px(28); height: Look.px(38); rim: Look.px(3)
                Row {
                    id: dots
                    anchors.centerIn: parent; spacing: Look.px(10)
                    Repeater {
                        model: win.hues
                        Rectangle {
                            required property var modelData
                            readonly property bool on: win.hue === modelData[0]
                            width: Look.px(on ? 30 : 18); height: Look.px(18); radius: height / 2
                            color: modelData[1]
                            border.width: on ? Look.px(3) : 0; border.color: Look.volt
                            Behavior on width { NumberAnimation { duration: Look.snap } }
                            Accessible.role: Accessible.Button; Accessible.name: modelData[0] < 0 ? I18n.tr("Any colour") : I18n.tr("Colour filter")
                            Say { visible: parent.modelData[0] < 0 && !parent.on; anchors.centerIn: parent; voice: "micro"; size: 10; text: "∗"; color: "#000000" }
                            MouseArea { anchors.fill: parent; anchors.margins: -Look.px(5); cursorShape: Qt.PointingHandCursor; onClicked: { win.hue = parent.modelData[0]; search.forceActiveFocus() } }
                        }
                    }
                }
            }
        }
        Capsule {
            anchors { right: parent.right; rightMargin: Look.px(26) }
            y: Look.px(24) - (1 - win.k) * Look.px(90)
            width: Look.px(300) * Math.max(0.8, all.u); height: Look.px(46); dotted: true
            rimColor: search.text !== "" ? Look.volt : Look.rim
            Icon { x: Look.px(16); anchors.verticalCenter: parent.verticalCenter; name: "search"; size: 20; color: Look.steel }
            TextInput {
                id: search
                anchors { fill: parent; leftMargin: Look.px(46); rightMargin: Look.px(18) }
                verticalAlignment: TextInput.AlignVCenter; clip: true
                color: Look.paper; selectionColor: Look.voltA; selectedTextColor: Look.onVolt
                font.family: "Poppins"; font.weight: Font.Bold; font.pixelSize: Look.px(16)
                Accessible.name: I18n.tr("Search wallpapers")
                onTextChanged: win.query = text
                onAccepted: win.apply()
                Keys.onEscapePressed: win.closeAsked()
                Keys.onLeftPressed: win.go(win.at - 1)
                Keys.onRightPressed: win.go(win.at + 1)
                Keys.onUpPressed: win.go(win.at - 5)
                Keys.onDownPressed: win.go(win.at + 5)
                Keys.onTabPressed: win.tab = (win.tab + 1) % 3
                Keys.onBacktabPressed: win.tab = (win.tab + 2) % 3
                Say { visible: search.text === ""; anchors.verticalCenter: parent.verticalCenter; voice: "act"; size: 15; color: Look.mute; text: I18n.tr("Find a wallpaper") }
            }
        }

        // ---- the wall
        Item {
            id: foot
            anchors { left: parent.left; right: parent.right; bottom: parent.bottom; bottomMargin: -(1 - win.k) * height }
            height: Look.px(500) * all.u

            Item {
                width: parent.width / all.u; height: Look.px(500)
                scale: all.u; transformOrigin: Item.TopLeft

                Column {
                    x: Look.px(60); y: -Look.px(20)
                    visible: win.chosen !== null
                    Say { voice: "title"; size: 34; font.weight: Font.ExtraBold; color: "#ffffff"; text: win.chosen?.name ?? ""; width: Math.min(implicitWidth, Look.px(900)) }
                    Row {
                        spacing: Look.px(6)
                        Count { value: win.at + 1; digits: String(win.list.length).length; size: 17; color: "#ffffff" }
                        Say { voice: "digits"; size: 17; color: Look.mute; text: "/ " + win.list.length }
                    }
                }

                ListView {
                    id: wall
                    y: Look.px(56); width: parent.width; height: Look.px(340)
                    orientation: ListView.Horizontal
                    spacing: Look.px(14)
                    model: win.list.length
                    currentIndex: win.at
                    interactive: false
                    highlightRangeMode: ListView.ApplyRange
                    leftMargin: Look.px(60); rightMargin: Look.px(60)
                    preferredHighlightBegin: width / 2 - Look.px(115); preferredHighlightEnd: width / 2 + Look.px(115)
                    highlightMoveDuration: Look.quick
                    cacheBuffer: Look.px(600)
                    delegate: Item {
                        id: card
                        required property int index
                        readonly property var w: win.list[index] ?? ({})
                        readonly property bool on: index === win.at
                        readonly property real lean: 0.18
                        width: Look.px(230); height: Look.px(340)
                        z: on ? 2 : 0
                        Accessible.role: Accessible.Button; Accessible.name: w.name ?? ""
                        Item {
                            id: pane
                            width: Look.px(230); height: Look.px(card.on ? 320 : 280)
                            y: card.on ? Look.px(6) : Look.px(48)
                            Behavior on y { NumberAnimation { duration: Look.quick; easing.type: Easing.OutBack } }
                            Behavior on height { NumberAnimation { duration: Look.quick; easing.type: Easing.OutBack } }
                            transform: Matrix4x4 { matrix: Qt.matrix4x4(1, -card.lean, 0, card.lean * Look.px(160), 0, 1, 0, 0, 0, 0, 1, 0, 0, 0, 0, 1) }
                            Rectangle { anchors.fill: parent; radius: Look.px(20); color: card.on ? Look.volt : "#000000"; antialiasing: true }
                            Rectangle { anchors.fill: parent; anchors.margins: Look.px(card.on ? 6 : 1.5); radius: Look.px(16); color: card.on ? "#000000" : area.containsMouse ? Look.rimHi : Look.rim; antialiasing: true }
                            Q.ClippingRectangle {
                                color: "#161616"
                                anchors.fill: parent; anchors.margins: Look.px(card.on ? 9 : 6)
                                radius: Look.px(13)
                                // upright picture inside the leaning window
                                Image {
                                    height: pane.height - Look.px(card.on ? 18 : 12); width: Look.px(230) + card.lean * height
                                    transform: Matrix4x4 { matrix: Qt.matrix4x4(1, card.lean, 0, -card.lean * height, 0, 1, 0, 0, 0, 0, 1, 0, 0, 0, 0, 1) }
                                    x: 0
                                    source: card.w.thumb ? "file://" + card.w.thumb : ""
                                    sourceSize.height: Look.px(340); asynchronous: true; fillMode: Image.PreserveAspectCrop
                                }
                            }
                        }
                        Rectangle {
                            visible: card.w.video === true
                            x: Look.px(14); y: Look.px(294); width: Look.px(30); height: width; radius: width / 2; color: "#D0000000"
                            Icon { anchors.centerIn: parent; name: "play_arrow"; size: 20; color: "#ffffff" }
                        }
                        Slab {
                            visible: card.w.path === win.current
                            width: Look.px(88); height: Look.px(28); radius: Look.px(5); lean: 0.3; color: Look.voltA
                            x: parent.width - width + Look.px(30); y: card.on ? -Look.px(2) : Look.px(40); rotation: 5
                            Say { anchors.centerIn: parent; voice: "act"; size: 13; text: I18n.tr("IN USE"); color: Look.onVolt }
                        }
                        MouseArea {
                            id: area
                            anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor
                            onClicked: { if (card.on) win.apply(); else win.go(card.index); search.forceActiveFocus() }
                            onWheel: w => win.go(win.at + (w.angleDelta.y > 0 ? -1 : 1))
                        }
                    }
                }

                Empty {
                    visible: win.read && win.list.length === 0
                    anchors { horizontalCenter: parent.horizontalCenter; top: wall.top; topMargin: Look.px(50) }
                    width: Look.px(640); height: Look.px(230)
                    size: 52
                    text: win.library.length ? I18n.tr("NOTHING MATCHES") : I18n.tr("NO WALLPAPERS YET")
                }

                Row {
                    anchors.horizontalCenter: parent.horizontalCenter
                    y: Look.px(422); spacing: Look.px(16)
                    Act { height: Look.px(54); icon: "auto_awesome"; text: I18n.tr("Use Eridu's own look"); onClicked: win.wear() }
                    Act { width: Look.px(420); height: Look.px(54); primary: true; enabled_: win.chosen !== null; icon: "check"; text: win.chosen && win.chosen.path === win.current ? I18n.tr("Keep this one") : I18n.tr("Apply"); onClicked: win.apply() }
                    Capsule {
                        width: match.width + Look.px(40); height: Look.px(54)
                        Row {
                            id: match
                            anchors.centerIn: parent; spacing: Look.px(12)
                            Say { anchors.verticalCenter: parent.verticalCenter; voice: "act"; size: 16; text: I18n.tr("Match colours") }
                            Flip {
                                anchors.verticalCenter: parent.verticalCenter
                                label: I18n.tr("Match colours to the wallpaper")
                                on: win.follow
                                onToggled: v => { win.follow = v; Quickshell.execDetached(["ryogami", "settings", "set", "theme.policy", v ? "wallpaper" : "off"]); search.forceActiveFocus() }
                            }
                        }
                    }
                }
            }
        }
    }
    }
