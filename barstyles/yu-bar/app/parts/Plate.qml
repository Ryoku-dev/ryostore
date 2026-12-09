// A plate in the active style's shape: rounded, or cut on two corners (Galdr).
Surface {
    property var look
    property real corner: look.cardRadius
    property real facet: look.cardCut

    radius: look.galdr ? 0 : Math.min(corner, height / 2)
    chamfer: look.galdr ? facet : 0
}
