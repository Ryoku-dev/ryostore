pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import inir.modules.common
import inir.modules.ansi.style
import inir.modules.ansi.state
import inir.modules.ansi.bar
import inir.modules.ansi.board
import inir.modules.ansi.gallery
import inir.modules.ansi.launcher
import inir.modules.ansi.modules

// What opens over the desktop: the board, the command line, or one module beside the part of the bar that asked for it.
Scope {
    id: root
    readonly property string view: AnsiState.view
    property string held: ""
    property string heldOutput: ""
    onViewChanged: root.follow()
    Connections { target: AnsiState; function onOutputChanged(): void { root.follow() } }
    Component.onCompleted: root.follow()
    function follow(): void { if (root.view.length > 0) { root.held = root.view; root.heldOutput = AnsiState.output } }
    function gone(): void { if (root.view.length === 0) root.held = "" }

    LazyLoader {
        active: root.held.length > 0
        component: TWindow {
            id: window
            readonly property bool asked: root.view.length > 0
            readonly property string output: root.heldOutput
            readonly property var board: Config.options?.ansi?.board
            open: window.asked
            screen: Quickshell.screens.find(screen => screen.name === root.heldOutput) ?? Quickshell.screens[0]
            namespace: "ansi-stage"
            shown: root.held.length > 0
            veil: AnsiState.view === "pane" || AnsiState.view === "leader" || AnsiState.view === "gallery" && AnsiState.gallery !== "map" ? 0 : Tui.clamp(Number(window.board?.veil ?? 0.3), 0, 0.9)
            blurs: root.held === "board" ? boardRegions : root.held === "gallery" ? gallery.item?.blurs ?? [] : root.held === "launcher" ? (launcher.item?.blurs ? [launcher.item.region] : []) : root.held === "leader" ? (leader.item?.blurs ? [leader.item.region] : []) : pane.item?.blurs ? [pane.item.region] : []
            readonly property var boardRegions: board.item ? board.item.reveals.filter(item => item.blurs).map(item => item.region) : []
            onDismissed: if (!(root.view === "board" && board.item?.stepOut())) AnsiState.close()
            // Beside the line, the line stays in reach: one press goes from a pane to another.
            mask: root.held === "pane" ? offLines : null
            Region { id: offLines; y: window.roomTop; width: window.width; height: window.roomHeight }

            readonly property int roomTop: AnsiBars.room("top", window.output)
            readonly property int roomBottom: AnsiBars.room("bottom", window.output)
            readonly property int roomHeight: window.height - window.roomTop - window.roomBottom

            Timer { interval: Tui.ms(420) + 60; running: !window.asked; onTriggered: root.gone() }

            Loader {
                id: board
                active: root.held === "board"
                focus: active
                readonly property string place: Tui.oneOf(window.board?.place ?? "center", ["center", "drop", "full"])
                readonly property int margin: Tui.cw * 2
                width: Tui.snapW(place === "full" ? window.width - margin * 2 : Tui.clamp((window.width) * Number(window.board?.width ?? 0.78), Math.min(Tui.cw * 100, window.width - margin * 2), window.width - margin * 2))
                height: Tui.snapH(place === "full" ? window.roomHeight - Tui.ch : Tui.clamp(window.roomHeight * Number(window.board?.height ?? 0.74), Math.min(Tui.ch * 32, window.roomHeight - Tui.ch), window.roomHeight - Tui.ch))
                x: Math.round((window.width - width) / 2)
                y: window.roomTop + (place === "drop" ? 0 : Math.round((window.roomHeight - height) / 2))
                sourceComponent: Board { open: window.asked && root.view === "board"; onFinished: AnsiState.close() }
                onLoaded: item.forceActiveFocus()
            }
            Loader {
                id: launcher
                active: root.held === "launcher"
                focus: active
                anchors.fill: parent
                sourceComponent: Launcher { open: window.asked && root.view === "launcher"; top0: window.roomTop; bottom0: window.roomBottom; onFinished: AnsiState.close() }
                onLoaded: item.forceActiveFocus()
            }
            Loader {
                id: leader
                active: root.held === "leader"
                focus: active
                x: Tui.cw
                y: window.roomTop
                width: Tui.snapW(window.width - Tui.cw * 2)
                height: window.roomHeight - (AnsiBars.on("bottom", window.output) ? 0 : Math.round(Tui.ch / 2))
                sourceComponent: LeaderStrip { open: window.asked && root.view === "leader"; onFinished: AnsiState.close() }
                onLoaded: item.forceActiveFocus()
            }
            Loader {
                id: gallery
                active: root.held === "gallery"
                focus: active
                anchors.fill: parent
                sourceComponent: AnsiGallery { focus: true; open: window.asked && root.view === "gallery"; top0: window.roomTop; bottom0: window.roomBottom; onFinished: AnsiState.close() }
                onLoaded: item.forceActiveFocus()
            }
            Loader {
                id: pane
                active: root.held === "pane" && AnsiState.pane.length > 0
                focus: active
                sourceComponent: TReveal {
                    id: reveal
                    readonly property var spec: ModuleList.find(AnsiState.pane)
                    readonly property bool atBar: AnsiState.anchor >= 0
                    readonly property bool low: AnsiState.edge === "bottom"
                    // As tall as what it holds, drawn row by row when that changes.
                    readonly property int most: Tui.rows(window.roomHeight) - 3
                    property int tall: Tui.clamp(host.pane?.asks > 0 ? host.pane.asks : reveal.spec?.rows ?? 12, 3, Math.min(reveal.most, 28))
                    Behavior on tall { enabled: reveal.shown && Tui.motion > 0; NumberAnimation { duration: Tui.ms(140); easing.type: Easing.OutCubic } }
                    open: window.asked && root.view === "pane" && host.pane !== null
                    upward: reveal.atBar && reveal.low
                    width: Math.min(((reveal.spec?.cols ?? 40) + 4) * Tui.cw, Tui.snapW(window.width - Tui.cw * 2))
                    height: (reveal.tall + 2) * Tui.ch
                    x: reveal.atBar ? Math.round(Tui.clamp(AnsiState.anchor - width / 2, Tui.cw, window.width - width - Tui.cw)) : Math.round((window.width - width) / 2)
                    y: !reveal.atBar ? window.roomTop + Math.round((window.roomHeight - height) / 2) : reveal.low ? window.height - window.roomBottom - height : window.roomTop
                    FocusScope {
                        id: keys
                        anchors.fill: parent
                        focus: true
                        Component.onCompleted: forceActiveFocus()
                        Keys.onPressed: event => {
                            if (event.key === Qt.Key_Escape || (event.text === "q" && !(host.pane?.typing ?? false))) { AnsiState.close(); event.accepted = true; return }
                            event.accepted = host.key(event)
                        }
                        MouseArea { anchors.fill: parent; acceptedButtons: Qt.AllButtons }
                        ModuleHost {
                            id: host
                            anchors.fill: parent
                            ground: true
                            module: AnsiState.pane
                            live: reveal.open
                            focused: true
                            footerRight: (window.board?.hints ?? true) ? Tui.say(host.pane?.hints ?? "") : ""
                            onLetGo: keys.forceActiveFocus()
                            onDone: AnsiState.close()
                        }
                    }
                }
            }
            TScan { anchors.fill: parent; visible: strength > 0 && window.asked && root.held !== "pane" && root.held !== "gallery" }
        }
    }
}
