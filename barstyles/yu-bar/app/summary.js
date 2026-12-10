.pragma library

// The words that describe a style's real options. `t` translates one English
// string (the window's Look.t), so the text follows the language.

function launcher(v, t) {
    const icons = { tiny: t("very small icons"), small: t("small icons"), medium: t("medium icons") };
    return [v.mode === "fullscreen" ? t("Fullscreen") : t("Centred"), icons[v.iconSize],
        v.image !== "none" ? t("with image") : t("no image")].join(" · ");
}

// The launcher button is named only when it is there.
function dock(v, t) {
    return [v.floating ? t("Floating") : t("On the edge"), v.media ? t("with music") : t("no music"),
        v.decor ? t("with decorations") : t("no decorations")]
        .concat(v.launcherButton ? [t("with launcher button")] : []).join(" · ");
}

// `model` is the name of the workspace model in this style, already translated.
function bar(v, model, t) {
    const shown = v.layout.left.length + v.layout.middle.length + v.layout.right.length;
    const all = shown + v.layout.hidden.length;
    return [v.format === "islands" ? t("Islands") : t("Full bar"), model,
        shown === all ? t("all items") : t("%1 of %2 items", [shown, all])].join(" · ");
}

// The last part of a path or file:// URL, readable.
function fileName(path) {
    const text = String(path || "");
    const name = text.slice(text.lastIndexOf("/") + 1);
    if (text.indexOf("file://") !== 0)
        return name;
    try {
        return decodeURIComponent(name);
    } catch (e) {
        return name;
    }
}
