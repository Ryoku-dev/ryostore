import QtQuick
import Quickshell.Io
import inir.modules.common
import inir.modules.common.functions
import inir.services

// What the family that is on wants the apps to wear. Ryoku's daemon lays it over its own palette for the apps alone
// (docs/subshells.md, "Colours for the apps"), while Shima is the subshell. Upstream wrote the apps' files itself.
Item {
    id: root

    readonly property bool wallpaperTheme: ThemeService.isAutoTheme
    readonly property var family: root.wallpaperTheme || FamilyStyle.overTheme ? FamilyStyle.appPalette : null
    // iRiS's own solve, in the file IrisAppsSync keeps.
    readonly property var iris: {
        if (ThemeService.panelFamily !== "iris" || !root.wallpaperTheme) return null
        try { return JSON.parse(irisFile.text()) } catch (e) { return null }
    }

    readonly property var colors: {
        const out = {}, hex = MaterialThemeLoader.colorToHex
        // A colour with alpha, laid on what is behind it: app files hold whole colours.
        const solid = (value, under) => { const c = Qt.color(value); return c.a >= 0.999 ? c : ColorUtils.mix(c, under, c.a) }
        // iRiS names its roles in camel case; the daemon's templates read snake case.
        const put = roles => { for (const name in roles) out[name.replace(/[A-Z]/g, c => "_" + c.toLowerCase())] = hex(Qt.color(roles[name])) }
        const accent = (tone, ink) => put({
            primary: tone, on_primary: ink, secondary: tone, on_secondary: ink, surface_tint: tone,
            primary_fixed: tone, primary_fixed_dim: tone, secondary_fixed: tone, secondary_fixed_dim: tone
        })
        const c = root.family
        if (c) {
            const l0 = Qt.color(c.colLayer0Base), l1 = solid(c.colLayer1Base, l0), l2 = solid(c.colLayer2Base, l1)
            const l3 = solid(c.colLayer3Base, l2), l4 = solid(c.colLayer4Base, l3)
            const ink = solid(c.colOnLayer1, l1), tone = solid(c.colPrimary, l1), box = solid(c.colPrimaryContainer, l2)
            const chosen = ColorUtils.mix(l3, tone, 0.82)
            accent(tone, solid(c.colOnPrimary, tone))
            put({
                background: l0, on_background: solid(c.colOnLayer0, l0), surface: l0, on_surface: ink,
                on_surface_variant: ColorUtils.ensureReadable(ColorUtils.mix(ink, l1, 0.75), l1, 4.5), surface_variant: l2,
                surface_dim: l0, surface_bright: l3, surface_container_lowest: l0, surface_container_low: l1,
                surface_container: l2, surface_container_high: l3, surface_container_highest: l4,
                outline: solid(c.colOutline, l1), outline_variant: solid(c.colOutlineVariant, l1),
                primary_container: box, on_primary_container: solid(c.colOnPrimaryContainer, box),
                secondary_container: chosen, on_secondary_container: ColorUtils.ensureReadable(solid(c.colOnLayer3, l3), chosen, 4.5)
            })
        }
        if (root.iris?.seed) put(root.iris.roles ?? {})
        else if (root.iris?.accent) accent(Qt.color(root.iris.accent), ColorUtils.contrastColor(Qt.color(root.iris.accent)))
        const terminal = FamilyStyle.terminalPalette ?? {}
        for (let i = 0; i < 16; i++) if (terminal["term" + i]) out["color" + i] = hex(Qt.color(terminal["term" + i]))
        return out
    }
    readonly property string wanted: JSON.stringify({ subshell: "iris", colors: root.colors })
    onWantedChanged: settle.restart()

    // Each write repaints every app: a family that is still coming on, or a slider under a finger, is waited for.
    Timer {
        id: settle
        interval: 1200
        running: true
        onTriggered: if (file.loaded ? file.text() !== root.wanted : Object.keys(root.colors).length > 0) file.setText(root.wanted)
    }
    FileView {
        id: file
        path: `${Directories.genericCachePath}/ryoku/apps-palette.json`
        atomicWrites: true
        printErrors: false
    }
    FileView {
        id: irisFile
        path: `${Directories.stateUserPath}/generated/iris-surface.json`
        watchChanges: true
        printErrors: false
        onFileChanged: this.reload()
    }
}
