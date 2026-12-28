pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import inir
import inir.services
import inir.services.deferred
import inir.modules.common
import inir.modules.common.functions
import inir.modules.ansi.style

// The way out: a boot menu. A letter does it at once, the arrows and Enter do it slowly.
Scope {
    id: root
    readonly property bool open: GlobalStates.sessionOpen
    readonly property var options: Config.options?.ansi?.power
    readonly property bool wide: root.options?.look === "row"
    readonly property bool pictured: root.wide || (root.options?.drawing ?? true)
    property bool held: false
    onOpenChanged: if (root.open) root.held = true
    Component.onCompleted: root.held = root.open
    LazyLoader {
        active: root.held
        component: TWindow {
            id: window
            open: root.open
            screen: GlobalStates.focusedScreen ?? Quickshell.screens[0]
            namespace: "ansi-power"
            shown: reveal.shown
            veil: Tui.clamp(Number(root.options?.veil ?? 0.55), 0, 0.9)
            blurs: reveal.blurs ? [reveal.region] : []
            onDismissed: GlobalStates.sessionOpen = false
            readonly property var ways: [
                { key: "l", drawing: "lock", word: Translation.tr("Lock"), run: () => Session.lock() },
                { key: "s", drawing: "moon", word: Translation.tr("Sleep"), run: () => Session.suspend() }
            ].concat(Session.showHibernateAction ? [{ key: "h", drawing: "snowflake", word: Translation.tr("Hibernate"), run: () => Session.hibernate() }] : [], [
                { key: "o", drawing: "door", word: Translation.tr("Sign out"), run: () => Session.logout() },
                { key: "r", drawing: "again", word: Translation.tr("Restart"), run: () => Session.reboot() },
                { key: "p", drawing: "off", word: Translation.tr("Shut down"), danger: true, run: () => Session.poweroff() }
            ])
            readonly property string warning: SessionWarnings.packageManagerRunning ? Translation.tr("Your package manager is running")
                : SessionWarnings.downloadRunning ? Translation.tr("There might be a download in progress") : ""
            function go(at: int): void { GlobalStates.sessionOpen = false; window.ways[at].run() }
            TReveal {
                id: reveal
                open: root.open
                // The words, and beside them what the one in hand looks like.
                readonly property int wordCols: Math.max(12, Math.min(26, window.ways.reduce((most, way) => Math.max(most, way.word.length), 0))) + 8
                readonly property int tile: Math.max(20, reveal.wordCols - 4)
                width: root.wide ? Tui.cw * (Math.min(window.ways.length, Math.floor((Tui.cols(window.width) - 4) / reveal.tile)) * reveal.tile + 2) : Tui.cw * Math.max(reveal.wordCols + (root.pictured ? 26 : 8), frame.title.length + frame.status.length + 11)
                height: root.wide ? Tui.ch * (grid.lines * 10 + (window.warning.length > 0 ? 5 : 3)) : Tui.ch * (window.ways.length * 2 + (window.warning.length > 0 ? 6 : 4))
                x: Math.round((window.width - width) / 2)
                y: Math.round((window.height - height) / 2)
                onGone: root.held = false
                FocusScope {
                    anchors.fill: parent
                    focus: true
                    Component.onCompleted: { SessionWarnings.refresh(); forceActiveFocus() }
                    Keys.onPressed: event => {
                        event.accepted = true
                        if (event.key === Qt.Key_Escape || event.text === "q") { GlobalStates.sessionOpen = false; return }
                        if (event.key === Qt.Key_Tab) { list.wraps = true; list.step(1); return }
                        if (event.key === Qt.Key_Backtab) { list.step(-1); return }
                        const at = window.ways.findIndex(way => way.key === event.text.toLowerCase())
                        if (at >= 0) { window.go(at); return }
                        // Side by side the arrows go by the row.
                        if (root.wide && [Qt.Key_Left, Qt.Key_H].includes(event.key)) { list.step(-1); return }
                        if (root.wide && [Qt.Key_Right, Qt.Key_L].includes(event.key)) { list.step(1); return }
                        list.key(event)
                    }
                    MouseArea { anchors.fill: parent; acceptedButtons: Qt.AllButtons }
                    TFrame {
                        id: frame
                        anchors.fill: parent
                        ground: true
                        focused: true
                        padX: 0
                        padY: 1
                        title: SystemInfo.username + "@" + SystemInfo.hostname
                        status: Tui.say(Translation.tr("Up for %1")).arg(DateTime.uptimeDisplay)
                        footerRight: Tui.say("esc " + Translation.tr("Stay"))
                        pressable: true
                        onHinted: GlobalStates.sessionOpen = false
                        Flow {
                            id: grid
                            readonly property int across: Math.max(1, Math.floor((Tui.cols(reveal.width) - 2) / reveal.tile))
                            readonly property int lines: Math.ceil(window.ways.length / grid.across)
                            visible: root.wide
                            width: parent.width
                            Repeater {
                                model: root.wide ? window.ways : []
                                THand {
                                    id: tile
                                    required property var modelData
                                    required property int index
                                    readonly property bool here: list.currentIndex === tile.index
                                    readonly property color tone: tile.modelData.danger ? Tui.red : Tui.accent
                                    width: reveal.tile * Tui.cw
                                    height: Tui.ch * 10
                                    onMoved: list.currentIndex = tile.index
                                    onClicked: window.go(tile.index)
                                    Accessible.role: Accessible.Button
                                    Accessible.name: tile.modelData.word
                                    TSprite { x: Tui.snapW((parent.width - width) / 2); y: Tui.ch; name: tile.modelData.drawing; tone: tile.here ? tile.tone : Tui.dim }
                                    Rectangle { x: Tui.cw; y: Tui.ch * 8; width: parent.width - Tui.cw * 2; height: Tui.ch; color: tile.here ? tile.tone : "transparent" }
                                    TText {
                                        x: Tui.cw
                                        y: Tui.ch * 8
                                        width: parent.width - Tui.cw * 2
                                        horizontalAlignment: Text.AlignHCenter
                                        say: tile.modelData.key + "  " + Tui.say(tile.modelData.word)
                                        font.bold: tile.here
                                        color: tile.here ? Tui.inkOn(tile.tone) : Tui.fg
                                    }
                                }
                            }
                        }
                        TList {
                            id: list
                            visible: !root.wide
                            wraps: true
                            width: parent.width
                            height: window.ways.length * 2 * Tui.ch
                            interactive: false
                            total: window.ways.length
                            onUsed: index => window.go(index)
                            delegate: Item {
                                id: way
                                required property int index
                                // The list lets a row go a moment after the ways do: hibernation is known late.
                                readonly property var spec: window.ways[way.index] ?? window.ways[0]
                                readonly property bool here: list.currentIndex === way.index
                                width: list.width
                                height: Tui.ch * 2
                                THand {
                                    id: hand
                                    x: Tui.cw * 3
                                    width: reveal.wordCols * Tui.cw
                                    height: Tui.ch
                                    y: Math.round(Tui.ch / 2)
                                    onMoved: list.currentIndex = way.index
                                    onClicked: window.go(way.index)
                                    Accessible.role: Accessible.Button
                                    Accessible.name: way.spec.word
                                    Rectangle { anchors.fill: parent; color: way.here ? (way.spec.danger ? Tui.red : Tui.accent) : "transparent" }
                                    TText { x: Tui.cw * 2; say: way.spec.key; font.bold: true; color: way.here ? Tui.inkOn(way.spec.danger ? Tui.red : Tui.accent) : Tui.accent }
                                    TText { x: Tui.cw * 6; label: true; say: way.spec.word; font.bold: way.here; color: way.here ? Tui.inkOn(way.spec.danger ? Tui.red : Tui.accent) : Tui.fg }
                                }
                            }
                        }
                        TSprite {
                            visible: root.pictured && !root.wide
                            x: (reveal.wordCols + 5) * Tui.cw
                            y: Tui.snapH((list.height - height) / 2) + Math.round(Tui.ch / 2)
                            name: window.ways[list.currentIndex]?.drawing ?? ""
                        }
                        TText { anchors.bottom: parent.bottom; width: parent.width; horizontalAlignment: Text.AlignHCenter; visible: window.warning.length > 0; label: true; say: window.warning; color: Tui.yellow }
                    }
                }
            }
        }
    }
}
