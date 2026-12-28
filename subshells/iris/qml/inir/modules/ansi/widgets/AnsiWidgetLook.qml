import QtQuick
import inir.modules.common
import inir.modules.common.functions
import inir.modules.shared.background.widgets
import inir.modules.ansi.style

// The shared controls, guides and the drawings with no face of ANSi's own, in the terminal's letters and colours.
WidgetLook {
    id: look
    // A small widget is twenty-two cells wide whatever the letters measure.
    density: Math.max(Tui.cw / 8, Tui.ch / 19)
    tintedKeys: true
    unreadIsLight: false
    unreadInk: Tui.fg
    restBackdrop: Tui.bg
    inkLight: Tui.dark ? Tui.fg : Tui.bg
    inkDark: Tui.dark ? Tui.bg : Tui.fg
    shadowsBare: true
    labelSize: Tui.fontSize
    metaSize: Tui.fontSize
    valueSize: Tui.fontSize
    sheetTitleSize: Tui.fontSize
    metaCapitalization: Font.MixedCase
    metaSpacing: 0
    controlInk: Tui.fg
    valueInk: Tui.soft
    quietInk: Tui.dim
    feedbackDuration: Tui.ms(120)
    rowRadius: 0
    tagFill: Tui.accent
    tagInk: Tui.inkOnAccent
    tagSize: Tui.fontSize
    guideRadius: 0
    guideFill: Qt.alpha(Tui.accent, 0.12)
    softDepth: false
    tileDepth: false
    flatFaces: true
    ornaments: false
    cardInset: Tui.cw * 2
    tagHover: Tui.hover
    onAccentContainer: Tui.inkOnAccent

    function bodyFamily(widget: var): string { return Tui.fontFamily }
    function numbersFamily(widget: var): string { return Tui.fontFamily }
    function titleFamily(widget: var): string { return Tui.fontFamily }
    function capitalization(widget: var): int { return Font.MixedCase }
    function caseOf(widget: var, text: string): string { return Tui.say(text) }
    function labelTracking(pixelSize: real): real { return 0 }
    function rowFill(hovered: bool): color { return hovered ? Tui.hover : "transparent" }
    function markRadius(size: real): real { return 0 }
    function chipRadius(height: real): real { return 0 }
    function chipInk(selected: bool): color { return selected ? Tui.inkOnAccent : Tui.fg }
    function chipFill(selected: bool, hovered: bool): color { return selected ? Tui.accent : hovered ? Tui.hover : "transparent" }
    function controlRadius(widget: var): real { return 0 }
    function cardRadius(widget: var): real { return Tui.frameRadius(Tui.frame) }
    function plateColor(widget: var): color { return Tui.bg }
    // A pane stands on its ground until the person takes it away.
    function plateByDefault(widget: var): bool { return !widget.bare || Boolean(widget.familyFaced) }
    function readsRegion(widget: var): bool { return !widget.familyFaced && widget.showBackground === false }
    function semanticSet(widget: var, role: string): var {
        if (role === "surface") return { color: Tui.fg, onColor: Tui.bg, container: Tui.bg, onContainer: Tui.fg }
        const color = role === "signal" ? Tui.red : role === "warning" ? Tui.yellow : role === "secondary" ? Tui.cyan : role === "tertiary" ? Tui.magenta : Tui.accent
        return { color: color, onColor: Tui.inkOn(color), container: ColorUtils.mix(Tui.bg, color, 0.82), onContainer: Tui.fg }
    }
    // What the shared "every widget" keys do: the ground under them.
    function materialAction(action: string): string {
        const shown = DesktopWidgetOptions.everyState("showBackground") !== "false"
        if (action === "status") return shown ? "ground" : "clear"
        if (action === "toggle") { DesktopWidgetOptions.setEvery("showBackground", !shown); return shown ? "clear" : "ground" }
        if (action === "clear" || action === "ground") { DesktopWidgetOptions.setEvery("showBackground", action === "ground"); return action }
        return "Use status, toggle, clear or ground"
    }
}
