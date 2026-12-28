pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import Quickshell.Wayland
import inir
import inir.services
import inir.modules.common
import inir.modules.ansi.style

// The desktop starting, told as a system tells it: the wallpaper in letters, a line for each thing as it is ready, and
// the time and the greeting once it is. The last line waits for the desktop itself. A key or a click goes straight there.
Scope {
    id: root

    property real line: 0           // how many lines have been written
    property bool leaving: false
    readonly property string greeting: DateTime.greeting
    readonly property string name: SystemInfo.displayName || SystemInfo.username
    readonly property string detail: [
        Config.options?.bootGreeting?.showDate ?? true ? Translation.locale.toString(new Date(), "dddd d MMMM") : "",
    ].concat((Config.options?.bootGreeting?.showWeather ?? true) && Weather.enabled && String(Weather.data?.temp ?? "") !== ""
        ? [Weather.data.temp, Tui.say(Weather.describeWeather(Weather.data?.wCode, Weather.isNightNow())), Tui.say(Weather.rainLabel)] : []).filter(part => part.length > 0).join(" · ")
    readonly property var steps: [
        { name: Translation.tr("System"), what: SystemInfo.distroName },
        { name: Translation.tr("Screen"), what: Quickshell.screens.map(screen => screen.name + " " + screen.width + "x" + screen.height).join(", ") },
        { name: Translation.tr("Colours"), swatches: true },
        { name: Translation.tr("Network"), what: Network.online ? Network.ethernet ? "ethernet" : Network.networkName || "wifi" : Translation.tr("Offline") },
        { name: Translation.tr("Desktop"), what: "Shima, ANSi", waits: true }
    ]
    // The time and the greeting are written after the last line.
    readonly property int many: root.steps.length + 2

    function finish(): void {
        if (root.leaving) return
        writing.stop()
        root.leaving = true
        out.start()
    }
    // The desktop opens once it stands under the greeting: on its timing alone it opened onto a wallpaper with no bar.
    property bool held: false
    function finishWhenReady(): void {
        root.held = !GlobalStates.desktopReady
        if (!root.held) root.finish()
    }
    Connections {
        target: GlobalStates
        enabled: root.held
        function onDesktopReadyChanged(): void { if (GlobalStates.desktopReady) root.finish() }
    }
    SequentialAnimation {
        id: writing
        running: true
        PauseAnimation { duration: Tui.ms(180) }
        NumberAnimation { target: root; property: "line"; to: root.many; duration: Tui.motion > 0 ? 1500 : 0 }
        // All is written: the shell builds the desktop under a still greeting from here.
        ScriptAction { script: GlobalStates.bootGreetingStill = true }
        PauseAnimation { duration: Tui.motion > 0 ? 900 : 2250 }
        ScriptAction { script: root.finishWhenReady() }
    }
    Timer {
        id: out
        interval: Tui.ms(Tui.opening === "dissolve" ? 420 : 240)
        onTriggered: { GlobalStates.bootGreetingOpen = false; GlobalStates.bootGreetingDone = true }
    }

    Variants {
        model: Quickshell.screens
        PanelWindow {
            id: win
            required property var modelData
            readonly property bool primary: (win.modelData?.name ?? "") === (GlobalStates.primaryScreen?.name ?? "")
            screen: win.modelData
            color: "transparent"
            exclusionMode: ExclusionMode.Ignore
            anchors { top: true; bottom: true; left: true; right: true }
            WlrLayershell.namespace: "quickshell:boot-greeting"
            WlrLayershell.layer: WlrLayer.Overlay
            WlrLayershell.keyboardFocus: win.primary && !root.leaving && !PolkitService.active ? WlrKeyboardFocus.Exclusive : WlrKeyboardFocus.None
            // Leaving, the desktop under it takes clicks already.
            mask: Region { item: root.leaving ? null : stage }

            TReveal {
                id: stage
                anchors.fill: parent
                open: !root.leaving
                upward: root.leaving
                Rectangle { anchors.fill: parent; color: Tui.bg }
                TPicture {
                    anchors.fill: parent
                    source: Wallpapers.stillUrlFor(Wallpapers.desktopWallpaperPath(WallpaperListener.getMonitorName(win.modelData)))
                    kind: "letters"
                    answers: false
                    opacity: ready ? 0.34 : 0
                    Behavior on opacity { NumberAnimation { duration: Tui.ms(600) } }
                }
                TScan { anchors.fill: parent }
                TFrame {
                    id: pane
                    readonly property int inner: Math.min(64, Tui.cols(win.width) - 8)
                    visible: win.primary
                    width: (inner + 4) * Tui.cw
                    height: (root.steps.length + 12) * Tui.ch
                    x: Tui.snapW((parent.width - width) / 2)
                    y: Tui.snapH((parent.height - height) / 2)
                    ground: true
                    groundColor: Tui.bg
                    focused: true
                    title: SystemInfo.username + "@" + SystemInfo.hostname
                    raw: true
                    padY: 1
                    Repeater {
                        model: root.steps.length
                        Item {
                            id: step
                            required property int index
                            readonly property var said: root.steps[step.index] ?? ({})
                            readonly property bool done: root.line >= step.index + 0.7 && (!step.said.waits || GlobalStates.desktopReady)
                            y: step.index * Tui.ch
                            width: parent.width
                            height: Tui.ch
                            visible: root.line > step.index
                            TText { say: "["; color: Tui.dim }
                            TText { x: Tui.cw; width: Tui.cw * 4; say: step.done ? " ok " : " .. "; color: step.done ? Tui.green : Tui.yellow; font.bold: true }
                            TText { x: Tui.cw * 5; say: "]"; color: Tui.dim }
                            TText { x: Tui.cw * 7; width: Tui.cw * 12; label: true; say: step.said.name ?? "" }
                            TText { x: Tui.cw * 20; width: parent.width - x; say: String(step.said.what ?? ""); color: Tui.soft }
                            Row {
                                x: Tui.cw * 20
                                visible: step.said.swatches === true
                                Repeater { model: 8; Rectangle { required property int index; width: Tui.cw * 3; height: Tui.ch; color: Tui.sixteen[index === 0 ? 8 : index] } }
                            }
                        }
                    }
                    TBig {
                        y: (root.steps.length + 1) * Tui.ch
                        visible: root.line > root.steps.length
                        text: DateTime.time
                        size: 1
                    }
                    TText {
                        id: hello
                        y: (root.steps.length + 5) * Tui.ch
                        visible: root.line > root.steps.length + 1
                        width: Math.min(implicitWidth, parent.width - Tui.cw * 2)
                        say: "> " + Tui.say(root.greeting) + (root.name.length > 0 ? ", " + root.name : "")
                        font.bold: true
                    }
                    TCursor { x: hello.width + Tui.cw; y: hello.y; visible: hello.visible }
                    TText { y: hello.y + Tui.ch; visible: hello.visible; x: Tui.cw * 2; width: parent.width - x; say: root.detail; color: Tui.soft }
                }
                MouseArea { anchors.fill: parent; onClicked: root.finish() }
                Item {
                    focus: win.primary && !root.leaving
                    Keys.onPressed: event => { event.accepted = true; root.finish() }
                }
            }
        }
    }
}
