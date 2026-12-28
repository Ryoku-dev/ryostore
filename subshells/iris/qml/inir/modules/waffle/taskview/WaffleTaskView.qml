pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Effects
import Quickshell
import Quickshell.Wayland
import inir
import inir.services
import inir.modules.common
import inir.modules.waffle.looks
import inir.modules.waffle.state

Scope {
    id: root

    // Previews are cached and cleaned up automatically when windows close
    // No need to clear on TaskView close - improves performance on re-open

    function openTaskView(): void {
        if (WaffleState.taskViewOpen) return
        // Open INSTANTLY - previews load progressively in background
        WaffleState.openTaskView("")
    }

    // Keep the surface only while its existing exit fade is visible. Input is
    // released as soon as the intent closes, not when the animation finishes.
    property bool lingering: false
    Loader {
        id: panelLoader
        active: WaffleState.taskViewOpen || root.lingering
        onLoaded: root.lingering = WaffleState.taskViewOpen
        sourceComponent: PanelWindow {
            id: panelWindow
            screen: Quickshell.screens.find(s => s.name === WaffleState.taskViewOutput) ?? GlobalStates.focusedScreen
            exclusiveZone: 0
            WlrLayershell.namespace: "quickshell:wTaskView"
            WlrLayershell.layer: WlrLayer.Overlay
            WlrLayershell.keyboardFocus: PolkitService.active || !WaffleState.taskViewOpen
                ? WlrKeyboardFocus.None : WlrKeyboardFocus.Exclusive
            mask: WaffleState.taskViewOpen ? null : emptyRegion
            Region { id: emptyRegion }
            color: "transparent"

            anchors {
                top: true
                bottom: true
                left: true
                right: true
            }

            // Wallpaper source for blur
            Image {
                id: wallpaperSource
                anchors.fill: parent
                source: {
                    const wBg = Config.options?.waffles?.background ?? {}
                    const path = (wBg.useMainWallpaper ?? true)
                        ? Config.options?.background?.wallpaperPath ?? ""
                        : wBg.wallpaperPath ?? Config.options?.background?.wallpaperPath ?? ""
                    return Wallpapers.stillUrlFor(path)
                }
                fillMode: Image.PreserveAspectCrop
                // Blur source: decode at the screen's pixels, not the file's
                sourceSize: Qt.size(
                    Math.ceil((panelWindow.screen?.width ?? 1920) * Math.max(1, panelWindow.devicePixelRatio ?? 1)),
                    Math.ceil((panelWindow.screen?.height ?? 1080) * Math.max(1, panelWindow.devicePixelRatio ?? 1)))
                visible: false
            }

            // Click outside to close - but not during drag
            MouseArea {
                anchors.fill: parent
                enabled: WaffleState.taskViewOpen
                acceptedButtons: Qt.LeftButton
                z: -1  // Below everything so workspace clicks work
                onClicked: mouse => {
                    if (content.isDragging) return
                    WaffleState.taskViewOpen = false
                }
            }

            // Waffle Next: the whole desktop sinks behind frosted glass, the desktops float on it
            Item {
                id: blurStrip
                anchors.fill: parent
                clip: true

                // Entry animation - respects GameMode
                opacity: 0

                Component.onCompleted: {
                    if (Lattice.motion) {
                        stripEntryAnim.start()
                    } else {
                        opacity = 1
                        contentScale.xScale = contentScale.yScale = 1
                    }
                }

                Connections {
                    target: WaffleState
                    function onTaskViewOpenChanged(): void {
                        if (WaffleState.taskViewOpen) {
                            stripExitAnim.stop()
                            if (Lattice.motion) stripEntryAnim.restart()
                            else {
                                blurStrip.opacity = 1
                                contentScale.xScale = contentScale.yScale = 1
                            }
                        } else {
                            stripEntryAnim.stop()
                            if (Lattice.motion) stripExitAnim.restart()
                            else root.lingering = false
                        }
                    }
                }
                NumberAnimation {
                    id: stripExitAnim
                    target: blurStrip
                    property: "opacity"
                    to: 0
                    duration: Lattice.calm
                    easing.type: Easing.BezierSpline
                    easing.bezierCurve: Lattice.decelerate
                    onFinished: if (!WaffleState.taskViewOpen) root.lingering = false
                }

                ParallelAnimation {
                    id: stripEntryAnim
                    NumberAnimation {
                        target: blurStrip
                        property: "opacity"
                        to: 1
                        duration: Lattice.brisk
                        easing.type: Easing.BezierSpline
                        easing.bezierCurve: Lattice.decelerate
                    }
                    NumberAnimation {
                        target: contentScale
                        properties: "xScale,yScale"
                        to: 1
                        duration: Lattice.slow
                        easing.type: Easing.BezierSpline
                        easing.bezierCurve: Lattice.decelerate
                    }
                }

                // Blurred wallpaper background
                ShaderEffectSource {
                    id: blurSource
                    anchors.fill: parent
                    sourceItem: wallpaperSource
                    visible: false
                }

                MultiEffect {
                    anchors.fill: parent
                    source: blurSource
                    blurEnabled: Appearance.effectsEnabled
                    blur: 0.8
                    blurMax: 68
                    saturation: 0.5
                }

                Rectangle {
                    anchors.fill: parent
                    color: Lattice.glass && wallpaperSource.status === Image.Ready ? Qt.alpha(Lattice.backdropTint, 0.55) : Lattice.backdropTint
                }
            }

            WaffleTaskViewContent {
                id: content
                outputScreen: panelWindow.screen
                anchors.centerIn: blurStrip
                transform: Scale { id: contentScale; origin.x: content.width / 2; origin.y: content.height / 2; xScale: 0.96; yScale: 0.96 }
                enabled: WaffleState.taskViewOpen
                focus: WaffleState.taskViewOpen
                onClosed: WaffleState.taskViewOpen = false
            }
        }
    }

}
