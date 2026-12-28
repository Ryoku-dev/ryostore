import QtQuick
import Quickshell
import inir
import inir.modules.common
import inir.modules.waffle.looks

QtObject {
    readonly property QtObject style: WaffleShared {}
    function insets(screen: var): var {
        const insets = ({ left: 0, top: 0, right: 0, bottom: 0 })
        const bar = Config.options?.waffles?.bar
        const outputs = Array.from(bar?.screenList ?? [])
        const name = screen?.name ?? ""
        const listed = outputs.length === 0 || outputs.includes(name)
            || !outputs.some(output => Quickshell.screens.some(s => s?.name === output))
        if ((Config.options?.enabledPanels ?? []).includes("wBar") && (GlobalStates.barOpen ?? true) && listed)
            insets[(bar?.bottom ?? true) ? "bottom" : "top"] = Looks.barReach(screen)
        return insets
    }
}
