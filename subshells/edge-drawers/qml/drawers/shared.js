.pragma library
// The settings every drawer shares, as rows (see SettingsView.qml). The gears and
// the tile's settings pane both show these, so they can't differ. A row's `group`
// is its heading in the pane.
function rows(cfg) {
    const strip = { group: "Strips", shared: true }, open = { group: "Opening", shared: true }, off = { hidden: !cfg.strip };
    return [
        Object.assign({ type: "toggle", key: "strip", label: "Show strips" }, strip),
        Object.assign({ type: "toggle", key: "stripLabel", label: "Names on the strips" }, strip, off),
        Object.assign({ type: "toggle", key: "stripFill", label: "Fill the strips" }, strip, off),
        // accent: Ryoku's accent, from the wallpaper; ground: the drawers' own background
        Object.assign({ type: "choice", key: "stripColor", label: "Fill", options: [["accent", "Accent"], ["ground", "Background"]] }, strip, { hidden: !cfg.strip || !cfg.stripFill }),
        Object.assign({ type: "step", key: "stripThickness", label: "Strip thickness", from: 2, to: 32, step: 2, suffix: " px" }, strip, off),
        Object.assign({ type: "step", key: "stripOpacity", label: "Strip opacity", from: 10, to: 100, step: 10, suffix: "%" }, strip, off),
        Object.assign({ type: "toggle", key: "stripClick", label: "Open on click, not hover" }, open, off),
        Object.assign({ type: "step", key: "openDelay", label: "Open delay", from: 0, to: 1000, step: 20, suffix: " ms" }, open),
        Object.assign({ type: "toggle", key: "closeOnLeave", label: "Close when the pointer leaves" }, open),
        Object.assign({ type: "step", key: "closeDelay", label: "Close delay", from: 0, to: 3000, step: 100, suffix: " ms", hidden: !cfg.closeOnLeave }, open),
        Object.assign({ type: "toggle", key: "pinOnClick", label: "Stay open after a click inside" }, open)
    ];
}
