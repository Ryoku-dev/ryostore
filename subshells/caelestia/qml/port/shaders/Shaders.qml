pragma Singleton

import Quickshell
import "../../config"

// Ryogami draws the wallpaper and its transitions; upstream's shader only runs in Nexus's
// preview, where every transition is the crossfade (upstream falls back to it too).
Singleton {
    readonly property url passthrough: ""
    readonly property var crossfade: ({
            url: Qt.resolvedUrl("crossfade.frag.qsb"),
            duration: Tokens.anim.durations.large,
            easing: Tokens.anim.expressiveSlowEffects
        })
}
