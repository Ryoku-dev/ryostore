import QtQuick
import "../../../../../.."
import "../../../../../../services"
import "../../../../../common/widgets"
import "../../../../modes"

/** The mode that is on, in its own colour and shape; what is left of it round the rim when it has an end. */
MarkerPill {
    id: mode
    // Its last words are said after it is gone.
    readonly property var shown: Modes.activeMode ?? GlobalStates.modeFlashPayload
    readonly property string colorKey: mode.shown?.color ?? ""

    symbol: mode.shown?.icon ?? "tune"
    shape: MaterialShape.Shape[mode.shown?.shape || "Cookie12Sided"] ?? MaterialShape.Shape.Cookie12Sided
    text: Modes.activeMode?.name ?? ""
    markerColor: ModeUi.accent(mode.colorKey)
    markerInk: ModeUi.onAccent(mode.colorKey)
    rimColor: mode.markerColor
    progress: {
        DateTime.time;
        const span = Modes.activeEndsAt - Modes.activeSince;
        return Modes.activeMode && Modes.activeEndsAt > 0 && span > 0
            ? Math.max(0, Math.min(1, (Modes.activeEndsAt - Date.now()) / span)) : -1;
    }
}
