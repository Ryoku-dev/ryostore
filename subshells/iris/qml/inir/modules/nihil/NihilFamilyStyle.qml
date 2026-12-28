import QtQuick
import Quickshell
import inir
import inir.modules.common
import inir.modules.nihil.style

// What NiHiL hands the base as its part `style`: its tokens for shared surfaces, and the room its bar takes.
QtObject {
    readonly property QtObject style: NihilShared {}

    function insets(screen: var): var {
        const insets = ({ left: 0, top: 0, right: 0, bottom: 0 })
        const panel = Config.options?.nihil?.panel
        const outputs = Array.from(panel?.screenList ?? [])
        const listed = outputs.length === 0 || outputs.includes(screen?.name ?? "")
        if ((Config.options?.enabledPanels ?? []).includes("nBar") && (Config.options?.nihil?.modules?.panel ?? true)
                && (GlobalStates.barOpen ?? true) && !GlobalStates.widgetEditMode && listed
                && (panel?.visibility ?? "always") === "always")
            insets[NihilStyle.barEdge] = NihilStyle.barSpace
        return insets
    }
}
