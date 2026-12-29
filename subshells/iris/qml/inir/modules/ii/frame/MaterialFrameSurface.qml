pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import Quickshell.Wayland
import inir
import inir.modules.common
import inir.modules.common.widgets
import inir.services
import inir.modules.ii.frame

Variants {
    model: Quickshell.screens

    delegate: Scope {
        id: output
        required property ShellScreen modelData
        readonly property string outputName: modelData?.name ?? ""
        readonly property var bar: MaterialFrame.bars[outputName] ?? null
        readonly property var dock: MaterialFrame.docks[outputName] ?? null
        readonly property real editProgress: DesktopEditStage.progressFor(output.outputName)
        readonly property var sidebarBodies: ["left", "right"]
            .map(edge => MaterialFrame.sidebars[output.outputName + "/" + edge]?.framedBody)
            .filter(body => !!body)

        function held(edge: string): real {
            return Math.ceil(Math.max(MaterialFrame.barEdge === edge ? (output.bar?.framedReserve ?? 0) : 0,
                MaterialFrame.dockEdge === edge ? (output.dock?.framedReserve ?? 0) : 0))
        }

        function reserve(edge: string): real {
            return Math.max(MaterialFrame.reserveSpace ? Math.ceil(MaterialFrame.band) : 0, output.held(edge))
        }

        function depth(edge: string): real {
            return Math.max(MaterialFrame.band, !MaterialFrame.groupedBar && MaterialFrame.barEdge === edge
                ? (output.bar?.framedDepth ?? 0) : 0)
        }

        // The frame is mapped before the transparent interactive windows. Its
        // input region is empty, including the rounded joints and screen corners.
        PanelWindow {
            id: frame
            screen: output.modelData
            anchors { top: true; right: true; bottom: true; left: true }
            exclusionMode: ExclusionMode.Ignore
            color: "transparent"
            WlrLayershell.namespace: "quickshell:material-frame"
            WlrLayershell.layer: WlrLayer.Top
            WlrLayershell.keyboardFocus: WlrKeyboardFocus.None
            mask: Region {}

            readonly property var held: ({ top: output.held("top"), right: output.held("right"),
                bottom: output.held("bottom"), left: output.held("left") })

            Component.onCompleted: MaterialFrame.register("frames", output.outputName, frame)
            Component.onDestruction: MaterialFrame.unregister("frames", output.outputName, frame)

            readonly property string backend: Appearance.blurBackendFor("bar", Appearance.blurTopology.islandsUnion)
            readonly property bool nativeBlurActive: frame.backend === "compositor"
            readonly property bool wallpaperBlurActive: frame.backend === "wallpaper"
            WallpaperFrostSource {
                id: frameFrost
                active: frame.wallpaperBlurActive && outline.visible && !GlobalStates.screenLocked
                blurMax: Appearance.liquidEverywhere ? Math.max(2, Math.round(LiquidStyle.blur)) : 64
                blur: Appearance.liquidEverywhere ? (LiquidStyle.blur > 0 ? 1 : 0) : 1
                saturation: Appearance.liquidEverywhere ? 0 : Appearance.aurora.backdropSaturation
            }
            // Keep the blur under the last painted frame of the edit transition. Lock still clears it immediately.
            BackgroundEffect.blurRegion: !GlobalStates.screenLocked && outline.visible && CompositorService.blurRegions && nativeBlurActive ? nativeRegion : null
            MaterialContourRegion {
                id: nativeRegion
                contour: outline
                enabled: CompositorService.blurRegions && frame.nativeBlurActive
                clipWidth: frame.width
                clipHeight: frame.height
            }
            MaterialFrameContour {
                id: outline
                anchors.fill: parent
                visible: outline.opacity > 0
                opacity: GlobalStates.screenLocked ? 0 : 1 - output.editProgress
                wallpaperFill: frameFrost.ready ? frameFrost.texture : null
                fill: frame.wallpaperBlurActive && frameFrost.ready
                    ? Qt.alpha(MaterialFrame.fill, Appearance.liquidEverywhere ? LiquidStyle.tint : 1 - Appearance.aurora.overlayTransparentize)
                    : Appearance.glassTint(MaterialFrame.fill, frame.nativeBlurActive)
                glassEdge: frame.nativeBlurActive || frameFrost.ready
                joinRadius: MaterialFrame.join
                capRadius: MaterialFrame.body
                barBodies: output.bar?.framedBodies ?? []
                sidebarBodies: output.sidebarBodies
                corner: MaterialFrame.curve
                topDepth: output.depth("top")
                rightDepth: output.depth("right")
                bottomDepth: output.depth("bottom")
                leftDepth: output.depth("left")
                dockEdge: MaterialFrame.dockEdge
                dockDepth: output.dock?.framedDepth ?? 0
                dockSpan: output.dock?.framedSpan ?? 0
            }
        }

        // Reservations and painting are independent, just as an unpinned
        // dock may overlay a window without moving it.
        component Reservation: PanelWindow {
            id: stub
            required property string edge
            screen: output.modelData
            color: "transparent"
            implicitWidth: 1
            implicitHeight: 1
            exclusiveZone: output.reserve(stub.edge)
            WlrLayershell.namespace: "quickshell:material-frame-reserve-" + stub.edge
            WlrLayershell.layer: WlrLayer.Background
            WlrLayershell.keyboardFocus: WlrKeyboardFocus.None
            anchors {
                top: stub.edge === "top"
                right: stub.edge === "right"
                bottom: stub.edge === "bottom"
                left: stub.edge === "left"
            }
            mask: Region {}
        }

        Reservation { edge: "top" }
        Reservation { edge: "right" }
        Reservation { edge: "bottom" }
        Reservation { edge: "left" }
    }
}
