import QtQuick
import inir.modules.shared.background.widgets
import inir.modules.waffle.looks

WidgetLook {
    density: Lattice.scale
    labelSize: Lattice.body
    metaSize: Lattice.caption
    valueSize: Lattice.body
    sheetTitleSize: Lattice.subtitle
    tagFill: Lattice.sheet
    tagInk: Lattice.text
    tagHover: Lattice.fillHover
    onAccentContainer: Lattice.accentInk
    function rowFill(hovered: bool): color { return hovered ? Lattice.fillHover : Lattice.fill }
    function chipRadius(height: real): real { return Math.min(height / 2, Lattice.radiusControl) }
    function chipInk(selected: bool): color { return selected ? Lattice.accentInk : Lattice.text }
    function chipFill(selected: bool, hovered: bool): color { return selected ? Lattice.accent : hovered ? Lattice.fillHover : Lattice.fill }
    function cardRadius(widget: var): real { return Lattice.radiusPanel }
    function controlRadius(widget: var): real { return Lattice.radiusControl }
    function plateColor(widget: var): color { return Lattice.sheet }
    cardInset: Lattice.space4
    rowRadius: Lattice.radiusControl
    controlInk: Lattice.text
    quietInk: Lattice.textSecondary
    valueInk: Lattice.text
    restBackdrop: Lattice.sheet
    inkLight: "#fafaff"
    inkDark: "#151820"
    feedbackDuration: Lattice.ms(120)
    softDepth: false
    tileDepth: false
    function bodyFamily(widget: var): string { return Lattice.font }
    function numbersFamily(widget: var): string { return Lattice.font }
    function titleFamily(widget: var): string { return Lattice.font }
    function plateByDefault(widget: var): bool { return !widget.bare || Boolean(widget.familyFaced) }
    function plated(widget: var): bool { return widget.showBackground }
    function blurAvailable(widget: var): bool { return false }
}
