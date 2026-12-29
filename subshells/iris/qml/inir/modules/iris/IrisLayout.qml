import QtQuick
import inir
import inir.modules.common
import inir.services
import inir.modules.iris.style
import inir.modules.iris.frame

// The room iRiS's chrome takes on the desktop, for ShellLayoutController: the Island and the
// Dock on the edges IrisFrame gives them, the frame's band on every edge.
QtObject {
    id: root

    // What the shell edit mode would snapshot for Undo and Revert (iRiS has no surfaces in that mode yet).
    readonly property var editKeys: ["iris.bar", "iris.dock"]

    function density(): real {
        return Math.max(0.8, Math.min(1.35, Number(Config.options?.iris?.appearance?.density ?? 1)))
    }

    function bandWidth(): real {
        const iris = Config.options?.iris ?? {}
        if (!(iris.surround?.enable ?? false))
            return 0
        return Math.max(1, Math.round(Number(iris.surround?.thickness ?? 10) * density()))
    }

    // Where widgets rest: a breath inside the frame's band (inside the screen's edge with no frame), so one pushed into
    // a corner docks in it instead of running under the band.
    function breath(): real {
        return Math.round(12 * density())
    }
    function frameBand(): real {
        return bandWidth() + breath()
    }

    function desktopInsets(outputName: string, result: var): var {
        const iris = Config.options?.iris ?? {}
        const density = root.density()
        const barEdge = IrisFrame.islandEdge
        result.barEdge = barEdge
        if (ShellLayoutController.panelEnabled("irisBar")
                && ShellLayoutController.outputEnabled(iris.bar?.screenList ?? [], outputName)
                && (GlobalStates.barOpen ?? true)) {
            const height = Math.max(32, Math.round(Number(iris.bar?.height ?? 42) * density))
            const margin = (iris.bar?.notch ?? false) ? 0 : Math.round(Number(iris.bar?.margin ?? 8) * density)
            result.barThickness = height + margin * 2
            ShellLayoutController.applyInset(result, barEdge, result.barThickness)
        }
        if (iris.dock?.enable ?? true) {
            result.dockEdge = IrisFrame.dockEdge
            const icon = Math.max(28, Math.min(64, Number(iris.dock?.iconSize ?? 40))) * density
            const gap = (iris.dock?.notch ?? false) ? 0 : 10 * density
            result.dockThickness = Math.round(icon + 18 * density + gap * 2)
            ShellLayoutController.applyInset(result, result.dockEdge, result.dockThickness)
        }
        const band = bandWidth()
        for (const edge of ["left", "top", "right", "bottom"])
            result[edge] = Math.max(result[edge], band)
        return result
    }
}
