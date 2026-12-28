pragma ComponentBehavior: Bound

import QtQuick
import inir.modules.common
import inir.modules.common.functions
import inir.services
import inir.modules.shared.background.widgets
import inir.modules.nihil.style

// Shared controls, guides and unfaced artwork follow NiHiL, not the active Material preset.
WidgetLook {
    id: look
    density: NihilStyle.scale
    tintedKeys: true
    readonly property color accent: NihilStyle.accent
    unreadIsLight: false
    unreadInk: NihilStyle.pictureInk
    restBackdrop: NihilStyle.background
    inkLight: NihilStyle.pictureInk
    inkDark: NihilStyle.pictureShade
    shadowsBare: true
    labelSize: NihilStyle.textBody
    metaSize: NihilStyle.textCaption
    valueSize: NihilStyle.textSmall
    sheetTitleSize: NihilStyle.textLarge
    metaCapitalization: Font.MixedCase
    metaSpacing: 0
    controlInk: NihilStyle.text
    valueInk: NihilStyle.textSecondary
    quietInk: NihilStyle.textSecondary
    feedbackDuration: NihilStyle.durationShort
    rowRadius: NihilStyle.radiusSmall
    tagFill: NihilStyle.fillPressed
    tagInk: NihilStyle.text
    tagSize: NihilStyle.textCaption
    guideRadius: look.cornerRadius
    guideFill: Qt.alpha(NihilStyle.accent, 0.12)
    softDepth: false
    tileDepth: false
    cardInset: NihilStyle.s(16)
    tagHover: NihilStyle.fillHover
    onAccentContainer: NihilStyle.accentText
    pillRing: NihilStyle.border
    pillRingWidth: 1

    function bodyFamily(widget: var): string { return NihilStyle.fontFamily }
    function numbersFamily(widget: var): string { return NihilStyle.fontFamily }
    function titleFamily(widget: var): string { return NihilStyle.titleFontFamily }
    function capitalization(widget: var): int { return Font.MixedCase }
    function caseOf(widget: var, text: string): string { return text }
    function labelTracking(pixelSize: real): real { return 0 }
    function rowFill(hovered: bool): color { return hovered ? NihilStyle.fillHover : NihilStyle.fill }
    function markRadius(size: real): real { return Math.min(NihilStyle.radiusSmall, Math.round(size / 3)) }
    function chipRadius(height: real): real { return Math.min(height / 2, NihilStyle.radiusSmall) }
    function chipInk(selected: bool): color { return selected ? NihilStyle.accentText : NihilStyle.text }
    function chipFill(selected: bool, hovered: bool): color {
        return selected ? NihilStyle.accent : hovered ? NihilStyle.fillHover : NihilStyle.fill
    }

    // What NiHiL's faces stand on (`nihil.widgets`): the material, its tone and texture, how dense and how frosted the
    // glass is, and the corners. A widget may keep a material of its own (`nihil.material`).
    readonly property var options: Config.options?.nihil?.widgets ?? ({})
    readonly property var materials: ["glass", "tinted", "solid"]
    readonly property string sharedMaterial: {
        const value = String(look.options.material ?? "glass")
        return look.materials.includes(value) || value === "clear" ? value : "glass"
    }
    readonly property string tone: ["default", "light", "dark"].includes(String(look.options.tone)) ? String(look.options.tone) : "default"
    readonly property int texture: String(look.options.texture ?? "shell") === "shell" ? NihilStyle.materialIndex : NihilStyle.indexFor(String(look.options.texture))
    readonly property real glassOpacity: NihilStyle.clamp(Number(look.options.opacity ?? 0.62) || 0, 0, 1)
    readonly property real blur: NihilStyle.clamp(Number(look.options.blur ?? 1), 0, 1)
    readonly property real cornerRadius: NihilStyle.r(NihilStyle.clamp(Number(look.options.radius ?? 18), 0, 40))

    function plateByDefault(widget: var): bool { return (!widget.bare || Boolean(widget.familyFaced)) && look.sharedMaterial !== "clear" }
    function material(widget: var): string {
        if (widget?.showBackground === false) return "clear"
        const own = String(typeof widget?._readConfigKey === "function" ? widget._readConfigKey("nihil.material") ?? "auto" : "auto")
        return look.materials.includes(own) ? own : look.materials.includes(look.sharedMaterial) ? look.sharedMaterial : "glass"
    }
    function plated(widget: var): bool {
        return widget.familyFaced ? look.material(widget) !== "clear"
            : widget.widgetHasSurface && (widget.backgroundOpacity > 0 || widget.effectiveBlur)
    }
    function resetValues(widget: var): var {
        return widget.hasFamilyFace ? { "nihil.material": "auto", "nihil.design": "auto" } : ({})
    }
    // Widgets that keep a material of their own, and the verbs over the shared one.
    readonly property var ownSurfaces: DesktopWidgetDesign.scan(["nihil.material"], (key, value) => look.materials.includes(String(value)))
    readonly property int ownSurfaceCount: new Set(look.ownSurfaces.map(entry => entry.output + "::" + entry.widget)).size
    function matchSurfaces(): string {
        const count = look.ownSurfaceCount
        if (count === 0) return "Every widget already follows the shared material"
        Config.setNestedValues(DesktopWidgetDesign.cleared(look.ownSurfaces, () => "auto"))
        return "matched " + count
    }
    // The material picked for every widget is what each wears from then on: Clear takes every plate away, any other
    // brings them back and drops each widget's own material.
    function wearMaterial(next: string): void {
        Config.setNestedValue("nihil.widgets.material", next)
        DesktopWidgetOptions.setEvery("showBackground", next !== "clear")
        if (next !== "clear" && look.ownSurfaces.length > 0)
            Config.setNestedValues(DesktopWidgetDesign.cleared(look.ownSurfaces, () => "auto"))
    }
    function materialAction(action: string): string {
        if (action === "match") return look.matchSurfaces()
        if (action === "status") return look.sharedMaterial + " · " + look.ownSurfaceCount + " widgets with their own material"
        if (action === "toggle") {
            const show = DesktopWidgetOptions.everyState("showBackground") === "false"
            const worn = look.sharedMaterial === "clear" ? "glass" : look.sharedMaterial
            if (show && look.sharedMaterial === "clear") Config.setNestedValue("nihil.widgets.material", worn)
            DesktopWidgetOptions.setEvery("showBackground", show)
            return show ? worn : "clear"
        }
        if (action === "clear" || look.materials.includes(action)) {
            look.wearMaterial(action)
            return action
        }
        return "Use status, match, toggle, clear, glass, tinted or solid"
    }
    function controlRadius(widget: var): real { return NihilStyle.radiusSmall }
    function cardRadius(widget: var): real { return look.cornerRadius }
    function plateColor(widget: var): color { return NihilStyle.surface }
    function readsRegion(widget: var): bool { return look.material(widget) === "clear" }
    function blurAvailable(widget: var): bool { return !widget.familyFaced && Appearance.blurBackendFor("widgets", Appearance.blurTopology.unsupported) === "wallpaper" }
    function semanticSet(widget: var, role: string): var {
        if (role === "surface") return { color: NihilStyle.text, onColor: NihilStyle.background, container: NihilStyle.surface, onContainer: NihilStyle.text }
        const color = role === "signal" || role === "warning" ? NihilStyle.danger
            : role === "secondary" ? NihilStyle.highlightTint : NihilStyle.accent
        return { color: color, onColor: NihilStyle.accentText,
            container: ColorUtils.mix(NihilStyle.surface, color, 0.82), onContainer: NihilStyle.text }
    }
}
