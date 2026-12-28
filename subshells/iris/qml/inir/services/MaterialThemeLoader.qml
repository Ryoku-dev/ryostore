pragma Singleton
pragma ComponentBehavior: Bound

import inir.modules.common
import inir.services
import QtQuick
import Quickshell
import Quickshell.Io
import shell.services as Ryoku

/**
 * The palette on Appearance, from Ryoku. Ryoku's theme daemon is the one author of colour: it writes the roles for the
 * wallpaper or the chosen scheme, previews included, and themes the apps itself. This copies them onto upstream's
 * Appearance.m3colors and hands light, dark and the scheme variant back to the daemon.
 */
Singleton {
    id: root
    property bool ready: false
    signal recoloured()

    // Ryoku keeps the login screen and themes apps on its own, so upstream's login editor and accent trade are off.
    readonly property var loginEditor: null
    readonly property bool loginScreenInstalled: false
    readonly property bool swapAccents: false
    function swappedAccents(colors: var): var { return Object.assign({}, colors) }

    function colorToHex(c: color): string {
        return "#" + ((1 << 24) | (Math.round(c.r * 255) << 16) | Math.round(c.g * 255) << 8 | Math.round(c.b * 255)).toString(16).slice(1)
    }

    readonly property var roles: Ryoku.Scheme.roles
    onRolesChanged: root.applyColors(root.roles)
    Component.onCompleted: root.applyColors(root.roles)

    function applyColors(roles: var): void {
        if (!roles || !roles.background)
            return
        const colours = Appearance.m3colors
        let changed = false
        const wear = (key, value) => {
            if (colours[key] === undefined || Qt.colorEqual(colours[key], value)) return
            colours[key] = value
            changed = true
        }
        const dark = Qt.color(roles.background).hslLightness < 0.5
        // What Ryoku's palette leaves out: unset, these keep a dark desktop's values, and ANSi's ink is onBackground.
        const top = roles.surfaceContainerHighest
        const all = Object.assign({
            onBackground: roles.onSurface, surfaceDim: dark ? roles.surface : top, surfaceBright: dark ? top : roles.surface,
            success: dark ? "#b5ccba" : "#4f6354", onSuccess: dark ? "#213528" : "#ffffff",
            successContainer: dark ? "#374b3e" : "#d1e8d5", onSuccessContainer: dark ? "#d1e9d6" : "#0c1f13"
        }, roles)
        for (const key in all) {
            if (all[key] === undefined) continue
            const terminal = /^color(\d+)$/.exec(key)
            wear(terminal ? "term" + terminal[1] : "m3" + key, all[key])
        }
        if (colours.darkmode !== dark) {
            colours.darkmode = dark
            changed = true
        }
        root.ready = true
        if (changed) root.recoloured()
    }

    function reapplyTheme(): void {
        Ryoku.Scheme.reload()
        root.applyColors(root.roles)
    }
    // The daemon themes the apps on every palette change; there is nothing to ask for.
    function requestExternalApply(): void {}

    function setDarkMode(dark: bool): void {
        if ((Config.options?.appearance?.customTheme?.darkmode ?? true) !== dark)
            Config.setNestedValue("appearance.customTheme.darkmode", dark)
        // As upstream: the family's own scheme goes along, or the shell would stay in the other mode than the apps.
        const schemeKey = Plugins.settingKey(Plugins.active, "scheme")
        const scheme = String(Plugins.setting(Plugins.active, "scheme", "auto"))
        if (schemeKey.length > 0 && (scheme !== "auto" || ThemeService.familyMode.length > 0))
            Config.setNestedValue(schemeKey, ThemeService.followedScheme = dark ? "dark" : scheme === "dark" ? "light" : scheme)
        root.askMode(dark)
    }
    function askMode(dark: bool): void {
        Quickshell.execDetached(["ryoku-hub", "matugen", "set", JSON.stringify({ mode: dark ? "dark" : "light" })])
    }

    // The daemon picks the source colour from the wallpaper (Ryoku Settings holds which one), so a seed is not taken.
    function applySchemeVariant(seedColor: string, variant: string, mode: string): void {
        const fields = { schemeType: variant.startsWith("scheme-") ? variant : "scheme-tonal-spot" }
        if (mode === "dark" || mode === "light") fields.mode = mode
        Quickshell.execDetached(["ryoku-hub", "matugen", "set", JSON.stringify(fields)])
    }

    function editLogin(): void {
        Quickshell.execDetached(["ryoku-shell", "hub", "open", "lock"])
    }
    IpcHandler {
        target: "loginScreen"
        /// Ryoku keeps the login screen: this opens its page.
        function edit(): void { root.editLogin() }
    }
}
