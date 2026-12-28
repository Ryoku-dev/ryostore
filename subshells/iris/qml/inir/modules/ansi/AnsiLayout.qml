import QtQuick
import inir.modules.common
import inir.modules.ansi.bar
import inir.services

// ANSi's surfaces for ShellLayoutController: a status line on the top edge and one on the bottom.
QtObject {
    readonly property var surfaces: [{
        id: "ansiBar", families: ["ansi"], kind: "edge", labelKey: "Status line", icon: "toolbar", layoutScope: "enabledOutputs",
        slots: ["top", "bottom"], editableProperties: [], collisionPolicy: "validated", resetScopes: ["surface", "family"]
    }]
    readonly property var rebuilds: ["ansiBar"]
    readonly property var bar: Config.options?.ansi?.bar
    readonly property string slot: (bar?.top?.enable ?? true) ? "top" : "bottom"

    function surfaceState(surfaceId: string, desc: var, outputName: string): var {
        if (surfaceId !== "ansiBar") return null
        return { ok: true, id: surfaceId, slot: slot, scope: desc.layoutScope, outputName: outputName, enabledOutputs: bar?.screenList ?? [], source: "ansi.bar" }
    }
    function moveSurface(surfaceId: string, to: string): bool {
        if (surfaceId !== "ansiBar" || !["top", "bottom"].includes(to)) return false
        if (to === slot) return true
        AnsiBars.swap()
        return true
    }
    function resetSlot(surfaceId: string): string { return surfaceId === "ansiBar" ? "top" : "" }
    function desktopInsets(outputName: string, result: var): var {
        for (const edge of ["bottom", "top"]) {
            const room = AnsiBars.kept(edge, outputName)
            if (room <= 0) continue
            result.barEdge = edge
            result.barThickness = room
            ShellLayoutController.applyInset(result, edge, room)
        }
        return result
    }
}
