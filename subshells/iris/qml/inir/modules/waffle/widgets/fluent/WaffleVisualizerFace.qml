pragma ComponentBehavior: Bound

import QtQuick
import inir.services
import inir.modules.common.functions
import inir.modules.common.widgets
import inir.modules.shared.background.widgets.visualizer
import inir.modules.waffle.looks

// The spectrum on NiHiL's glass, drawn as the visualizer's options set it, in the face's accent (or the album's colours).
// It runs to the plate's edges; Medium and Large name what plays above it, and with nothing playing the face says so.
WaffleWidgetFace {
    id: root

    readonly property var player: MprisController.activePlayer
    readonly property string paletteMode: String(root.widget.paletteMode ?? "cava")
    readonly property var colors: root.paletteMode === "album" ? root.widget.spectrumPalette
        : root.paletteMode === "primary" ? [root.accent]
        : [root.accent, ColorUtils.mix(root.accent, root.foreground, 0.55)]
    readonly property bool headed: !root.small && Boolean(root.player)

    FaceHead {
        id: head
        face: root
        visible: root.headed
        glyph: "pulse"
        title: MprisController.titleOf(root.player) || Translation.tr("Visualizer")
        trailing: MprisController.artistOf(root.player)
    }

    LiveLayer {
        id: live
        x: -root.padding
        y: root.headed ? head.height + root.dp(root.large ? 14 : 8) : -root.padding
        width: root.width
        height: root.height - root.padding - y
        visible: Boolean(root.player)
        live: root.widget.motionActive && root.widget.fieldLive
        content: Component {
            VisualizerField {
                widget: root.widget
                colors: root.colors
                color: root.accent
                coverColor: root.fill
                coverInk: root.foregroundSecondary
                inset: 0
                plateRadius: root.clear ? -1 : root.radius
                topRadius: root.headed || root.clear ? -1 : root.radius
            }
        }
    }

    FaceBlank {
        visible: !root.player
        face: root
        glyph: "pulse"
        title: Translation.tr("Nothing playing")
        detail: root.small ? "" : Translation.tr("Play something and it moves here")
    }
}
