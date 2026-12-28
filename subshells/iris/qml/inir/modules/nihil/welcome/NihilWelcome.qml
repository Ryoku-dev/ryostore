pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Effects
import Quickshell
import Quickshell.Wayland
import inir
import inir.services
import inir.modules.common
import inir.modules.nihil.style

// NiHiL's welcome at startup: the desktop goes soft behind the glass, and the lock's ring of sixty ticks fills round the
// greeting while the shell settles. Then the ring opens out, the picture comes into focus and the desktop is there. A
// key or a click goes straight to it.
Scope {
    id: root

    property real veil: 0   // the glass coming over the desktop
    property real words: 0  // the greeting
    property real fill: 0   // the ring's ticks lit
    property real clear: 0  // 0 the welcome, 1 the desktop whole
    property bool leaving: false
    readonly property bool motion: NihilStyle.motion > 0

    readonly property string greeting: DateTime.greeting
    readonly property string name: SystemInfo.displayName || SystemInfo.username
    readonly property bool showDate: Config.options?.bootGreeting?.showDate ?? true
    readonly property bool showWeather: (Config.options?.bootGreeting?.showWeather ?? true) && Weather.enabled
        && String(Weather.data?.temp ?? "") !== ""
    readonly property string detail: [
        root.showDate ? Translation.locale.toString(new Date(), "dddd d MMMM") : "",
        root.showWeather ? Weather.withRain(Weather.data.temp, true) + "  " + Weather.describeWeather(Weather.data?.wCode, Weather.isNightNow()) : ""
    ].filter(part => part.length > 0).join("   ·   ")

    function finish(): void {
        if (root.leaving)
            return
        root.leaving = true
        arrival.stop()
        departure.start()
    }

    // The desktop opens once it stands under the welcome: on its timing alone it opened onto a wallpaper with no bar.
    property bool held: false
    function finishWhenReady(): void {
        root.held = !GlobalStates.desktopReady
        if (!root.held)
            root.finish()
    }
    Connections {
        target: GlobalStates
        enabled: root.held
        function onDesktopReadyChanged(): void {
            if (GlobalStates.desktopReady)
                root.finish()
        }
    }

    SequentialAnimation {
        id: arrival
        running: true
        NumberAnimation { target: root; property: "veil"; to: 1; duration: NihilStyle.ms(240); easing.type: Easing.OutCubic }
        ParallelAnimation {
            NumberAnimation { target: root; property: "words"; to: 1; duration: NihilStyle.ms(520); easing.type: Easing.OutCubic }
            NumberAnimation { target: root; property: "fill"; to: 1; duration: root.motion ? 1800 : 0; easing.type: Easing.InOutCubic }
        }
        // The ring is full: the shell builds the desktop under a still welcome from here.
        ScriptAction { script: GlobalStates.bootGreetingStill = true }
        // Still, the greeting stays as long as the ring would take to fill.
        PauseAnimation { duration: root.motion ? 450 : 2250 }
        ScriptAction { script: root.finishWhenReady() }
    }

    SequentialAnimation {
        id: departure
        ParallelAnimation {
            NumberAnimation { target: root; property: "veil"; to: 1; duration: NihilStyle.ms(120) }
            NumberAnimation { target: root; property: "fill"; to: 1; duration: NihilStyle.ms(160); easing.type: Easing.OutCubic }
            NumberAnimation { target: root; property: "words"; to: 0; duration: NihilStyle.ms(200); easing.type: Easing.InCubic }
            NumberAnimation { target: root; property: "clear"; to: 1; duration: NihilStyle.ms(640); easing.type: Easing.InOutCubic }
        }
        ScriptAction {
            script: {
                GlobalStates.bootGreetingOpen = false
                GlobalStates.bootGreetingDone = true
            }
        }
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
            WlrLayershell.keyboardFocus: win.primary && !root.leaving && !PolkitService.active
                ? WlrKeyboardFocus.Exclusive : WlrKeyboardFocus.None
            // Leaving, the desktop under it takes clicks already.
            mask: Region { item: root.leaving ? null : stage }

            Item {
                id: stage
                anchors.fill: parent
                // In over the desktop at once; out over the last third of the focus pull, once the picture is sharp.
                opacity: Math.min(root.veil, 1 - Math.max(0, (root.clear - 0.62) / 0.38))

                readonly property real ringRadius: Math.round(Math.min(stage.height * 0.24, stage.width * 0.18))
                readonly property real ringCentre: Math.round(stage.height * 0.45)

                // Opaque under the picture: the blur fades its edges, and the desktop must not show through them.
                Rectangle {
                    anchors.fill: parent
                    color: NihilStyle.background
                    opacity: 1 - root.clear
                }
                Image {
                    id: wall
                    anchors.fill: parent
                    // The blur's soft edge stays off screen, and the picture settles onto the wallpaper as it sharpens.
                    anchors.margins: NihilStyle.blur ? Math.round(-64 * (1 - root.clear)) : 0
                    source: Wallpapers.stillUrlFor(Wallpapers.desktopWallpaperPath(WallpaperListener.getMonitorName(win.modelData)))
                    fillMode: Image.PreserveAspectCrop
                    asynchronous: true
                    sourceSize.width: Math.round(win.width / 2)
                    sourceSize.height: Math.round(win.height / 2)
                    visible: !NihilStyle.blur
                }
                MultiEffect {
                    anchors.fill: wall
                    visible: NihilStyle.blur
                    source: wall
                    blurEnabled: true
                    blurMax: 64
                    blur: 1 - root.clear
                    saturation: -0.2 * (1 - root.clear)
                }
                // The glass, in the scheme's own tone, so the words read over any picture.
                Rectangle {
                    anchors.fill: parent
                    color: NihilStyle.scrim
                    opacity: 1 - root.clear
                }

                Item {
                    id: centre
                    visible: win.primary
                    anchors.fill: parent
                    // Leaving, the ring opens out past the greeting and goes.
                    opacity: Math.max(0, 1 - root.clear * 1.6)

                    NRing {
                        id: ring
                        x: Math.round(stage.width / 2 - width / 2)
                        y: stage.ringCentre - stage.ringRadius
                        width: stage.ringRadius * 2
                        height: width
                        ticks: 60
                        level: root.fill
                        fillColor: NihilStyle.accent
                        scale: 1 + root.clear * 0.35
                    }

                    Column {
                        x: Math.round(stage.width / 2 - width / 2)
                        y: Math.round(stage.ringCentre - height / 2)
                        width: stage.ringRadius * 1.4
                        spacing: NihilStyle.s(6)
                        opacity: root.words
                        transform: Translate { y: Math.round((1 - root.words) * NihilStyle.s(10)) }

                        NDisplay {
                            width: parent.width
                            horizontalAlignment: Text.AlignHCenter
                            fontSizeMode: Text.HorizontalFit
                            minimumPixelSize: NihilStyle.s(22)
                            size: Math.max(NihilStyle.s(28), Math.round(stage.ringRadius * 0.2))
                            text: root.greeting
                        }
                        NText {
                            width: parent.width
                            visible: root.name.length > 0
                            horizontalAlignment: Text.AlignHCenter
                            text: root.name
                            font.pixelSize: NihilStyle.textLarge
                            font.weight: Font.Light
                            color: NihilStyle.textSecondary
                        }
                    }

                    NText {
                        x: Math.round(stage.width / 2 - width / 2)
                        y: ring.y + ring.height + NihilStyle.s(28)
                        width: Math.min(implicitWidth, stage.width - NihilStyle.s(64))
                        visible: root.detail.length > 0
                        horizontalAlignment: Text.AlignHCenter
                        text: root.detail
                        figures: true
                        color: NihilStyle.textSecondary
                        opacity: Math.max(0, root.words * 1.6 - 0.6)
                    }
                }

                MouseArea {
                    anchors.fill: parent
                    onClicked: root.finish()
                }
                Item {
                    anchors.fill: parent
                    focus: win.primary && !root.leaving
                    Keys.onPressed: event => {
                        event.accepted = true
                        root.finish()
                    }
                }
            }
        }
    }
}
