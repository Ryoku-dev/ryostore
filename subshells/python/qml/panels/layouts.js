.pragma library

// Ryoku's copy of Serpantinum's WindowRegistry.js: every surface the panels
// host (panels/Host.qml, "master") or a controller of its own ("standalone")
// shows, with ids, aliases and exclusive groups for ShellRouter. Ryoku
// differences: launcher and clipboard are Ryoku hand-offs (Super+Space,
// Super+V), settings open the style's settings window (Runtime), the
// wallpaper picker and the desktop menu are not ported, and the agents panel
// is Ryoku's.

var SURFACES = {
    "network": {
        id: "network",
        aliases: ["wifi", "bt", "bluetooth", "ethernet"],
        host: "master",
        comp: "network/NetworkPopup.qml",
        barRelative: true,
        draggable: false,
        preservePosition: false,
        exclusiveGroup: "popover",
        w: 720,
        h: 600,
        pos: {
            "top": { anchor: "top-right", mt: 52, mr: 4 },
            "bottom": { anchor: "bottom-right", mb: 52, mr: 4 },
            "left": { anchor: "bottom-left", ml: 52, mb: 4 },
            "right": { anchor: "bottom-right", mr: 52, mb: 4 }
        }
    },
    "volume": {
        id: "volume",
        aliases: ["audio"],
        host: "master",
        comp: "volume/VolumePopup.qml",
        barRelative: true,
        draggable: false,
        preservePosition: false,
        exclusiveGroup: "popover",
        w: 410,
        h: 580,
        pos: {
            "top": { anchor: "top-right", mt: 52, mr: 5 },
            "bottom": { anchor: "bottom-right", mb: 52, mr: 5 },
            "left": { anchor: "bottom-left", ml: 52, mb: 5 },
            "right": { anchor: "bottom-right", mr: 52, mb: 5 }
        }
    },
    "agents": {
        id: "agents",
        aliases: [],
        host: "master",
        comp: "agents/AgentsPopup.qml",
        barRelative: true,
        draggable: false,
        preservePosition: false,
        exclusiveGroup: "popover",
        w: 440,
        h: 720,
        pos: {
            "top": { anchor: "top-right", mt: 52, mr: 4 },
            "bottom": { anchor: "bottom-right", mb: 52, mr: 4 },
            "left": { anchor: "top-left", mt: 5, ml: 52 },
            "right": { anchor: "top-right", mt: 5, mr: 52 }
        }
    },
    "guide": {
        id: "guide",
        aliases: ["settings"],
        host: "window",
        comp: "",
        barRelative: false,
        draggable: false,
        preservePosition: false,
        exclusiveGroup: "none"
    },
    "music": {
        id: "music",
        aliases: ["media"],
        host: "master",
        comp: "media/MusicPopup.qml",
        barRelative: true,
        draggable: false,
        preservePosition: false,
        exclusiveGroup: "popover",
        w: 625,
        h: 565,
        pos: {
            "top": { anchor: "top-left", mt: 52, ml: 5 },
            "bottom": { anchor: "bottom-left", mb: 52, ml: 5 },
            "left": { anchor: "top-left", mt: 5, ml: 52 },
            "right": { anchor: "top-right", mt: 5, mr: 52 }
        }
    },
    "notifications": {
        id: "notifications",
        aliases: [],
        host: "master",
        comp: "notifications/NotificationCenter.qml",
        barRelative: false,
        draggable: false,
        preservePosition: false,
        exclusiveGroup: "popover",
        w: 500,
        h: "fill",
        pos: {
            "top": { anchor: "left" },
            "bottom": { anchor: "left" },
            "left": { anchor: "left" },
            "right": { anchor: "left" }
        }
    },
    "system": {
        id: "system",
        aliases: ["syspanel"],
        host: "master",
        comp: "syspanel/SystemPanel.qml",
        barRelative: false,
        draggable: false,
        preservePosition: false,
        exclusiveGroup: "popover",
        w: 500,
        h: "fill",
        pos: {
            "top": { anchor: "right" },
            "bottom": { anchor: "right" },
            "left": { anchor: "right" },
            "right": { anchor: "left" }
        }
    },
    "hidden": {
        id: "hidden",
        aliases: [],
        host: "master",
        comp: "",
        barRelative: false,
        draggable: false,
        preservePosition: false,
        exclusiveGroup: "none",
        w: 1,
        h: 1,
        pos: {
            "top": { anchor: "hidden" },
            "bottom": { anchor: "hidden" },
            "left": { anchor: "hidden" },
            "right": { anchor: "hidden" }
        }
    },
    "launcher": {
        id: "launcher",
        aliases: ["applauncher"],
        host: "ryoku",
        comp: "",
        barRelative: true,
        draggable: false,
        preservePosition: false,
        exclusiveGroup: "none"
    },
    "clipboard": {
        id: "clipboard",
        aliases: ["clip"],
        host: "ryoku",
        comp: "",
        barRelative: true,
        draggable: false,
        preservePosition: false,
        exclusiveGroup: "none"
    },
    "calendar": {
        id: "calendar",
        aliases: ["dashboard"],
        host: "standalone",
        comp: "calendar/Dashboard.qml",
        barRelative: true,
        draggable: false,
        preservePosition: false,
        exclusiveGroup: "popover"
    },
    "dockappmenu": {
        id: "dockappmenu",
        aliases: [],
        host: "standalone",
        comp: "dock/AppMenu.qml",
        barRelative: false,
        draggable: false,
        preservePosition: false,
        exclusiveGroup: "popover"
    },
    "traymenu": {
        id: "traymenu",
        aliases: [],
        host: "standalone",
        comp: "popouts/TrayBase.qml",
        barRelative: true,
        draggable: false,
        preservePosition: false,
        exclusiveGroup: "popover"
    },
    "sidemusic": {
        id: "sidemusic",
        aliases: [],
        host: "standalone",
        comp: "popouts/SideMusicPopout.qml",
        barRelative: true,
        draggable: false,
        preservePosition: false,
        exclusiveGroup: "popover"
    },
    "floating": {
        id: "floating",
        aliases: ["quickactions"],
        host: "standalone",
        comp: "quickactions/Floating.qml",
        barRelative: false,
        draggable: false,
        preservePosition: false,
        exclusiveGroup: "none"
    },
    // Ryoku: upstream's screenshot overlay and its colour picker, opened by
    // ScreenshotController (Runtime loads the overlay on demand).
    "screenshot": {
        id: "screenshot",
        aliases: ["screenshotoverlay"],
        host: "standalone",
        comp: "screenshot/ScreenshotOverlay.qml",
        barRelative: false,
        draggable: false,
        preservePosition: false,
        exclusiveGroup: "none"
    },
    "colorpicker": {
        id: "colorpicker",
        aliases: ["color-picker"],
        host: "standalone",
        comp: "screenshot/ScreenshotOverlay.qml",
        barRelative: false,
        draggable: false,
        preservePosition: false,
        exclusiveGroup: "none"
    }
};

// Plugin popups ("p:<plugin>/<popup>") join the same registry while their plugin is on.
function registerSurface(key, def) {
    var centered = def.anchor === "center";
    var center = { anchor: "center" };
    SURFACES[key] = {
        id: key,
        aliases: [],
        host: "master",
        comp: def.comp,
        barRelative: def.barRelative !== undefined ? def.barRelative : !centered,
        draggable: false,
        preservePosition: false,
        exclusiveGroup: "popover",
        w: def.w,
        h: def.h,
        pos: def.pos || (centered ? { "top": center, "bottom": center, "left": center, "right": center } : {
            "top": { anchor: "top-right", mt: 52, mr: 4 },
            "bottom": { anchor: "bottom-right", mb: 52, mr: 4 },
            "left": { anchor: "bottom-left", ml: 52, mb: 4 },
            "right": { anchor: "bottom-right", mr: 52, mb: 4 }
        })
    };
}

function unregisterSurface(key) {
    if (String(key).indexOf("p:") === 0) delete SURFACES[key];
}

function resolveId(rawId) {
    if (rawId === undefined || rawId === null) return "";
    let key = String(rawId).trim().toLowerCase();
    if (key === "") return "";
    if (SURFACES[key]) return key;
    for (let id in SURFACES) {
        let aliases = SURFACES[id].aliases;
        if (aliases && aliases.indexOf(key) !== -1) return id;
    }
    return "";
}

function getSurface(rawId) {
    let id = resolveId(rawId);
    return id !== "" ? SURFACES[id] : null;
}

function surfacesInGroup(group) {
    let out = [];
    if (!group || group === "none") return out;
    for (let id in SURFACES) {
        if (SURFACES[id].exclusiveGroup === group) out.push(SURFACES[id]);
    }
    return out;
}

function getScale(mw, mh, userScale) {
    return (userScale !== undefined && userScale !== null) ? userScale : 1.0;
}

function s(val, scale) {
    return Math.round(val * scale);
}

function getLayout(name, mx, my, mw, mh, userScale, barPosition) {
    let scale = (userScale !== undefined && userScale !== null) ? userScale : 1.0;
    if (!barPosition) barPosition = "top";

    let t = getSurface(name);
    if (!t || t.host !== "master" || !t.pos) return null;

    let p = t.pos[barPosition] || t.pos["top"];
    let finalW = t.w === "fill" ? mw : s(t.w, scale);
    let finalH = t.h === "fill" ? mh : s(t.h, scale);

    let rx = 0;
    let ry = 0;

    switch (p.anchor) {
        case "center":
            rx = Math.floor((mw / 2) - (finalW / 2));
            ry = Math.floor((mh / 2) - (finalH / 2));
            break;
        case "top-right":
            rx = mw - finalW - s(p.mr || 0, scale);
            ry = s(p.mt || 0, scale);
            break;
        case "bottom-right":
            rx = mw - finalW - s(p.mr || 0, scale);
            ry = mh - finalH - s(p.mb || 0, scale);
            break;
        case "top-left":
            rx = s(p.ml || 0, scale);
            ry = s(p.mt || 0, scale);
            break;
        case "bottom-left":
            rx = s(p.ml || 0, scale);
            ry = mh - finalH - s(p.mb || 0, scale);
            break;
        case "top-center":
            rx = Math.floor((mw / 2) - (finalW / 2));
            ry = s(p.mt || 0, scale);
            break;
        case "bottom-center":
            rx = Math.floor((mw / 2) - (finalW / 2));
            ry = mh - finalH - s(p.mb || 0, scale);
            break;
        case "left":
            rx = s(p.ml || 0, scale);
            ry = Math.floor((mh / 2) - (finalH / 2));
            break;
        case "right":
            rx = mw - finalW - s(p.mr || 0, scale);
            ry = Math.floor((mh / 2) - (finalH / 2));
            break;
        case "center-left":
            rx = s(p.ml || 0, scale);
            ry = Math.floor((mh / 2) - (finalH / 2));
            break;
        case "center-right":
            rx = mw - finalW - s(p.mr || 0, scale);
            ry = Math.floor((mh / 2) - (finalH / 2));
            break;
        case "fill":
            rx = 0;
            ry = 0;
            break;
        case "hidden":
            rx = -5000;
            ry = -5000;
            break;
    }

    return {
        id: t.id,
        host: t.host,
        w: finalW,
        h: finalH,
        rx: mx + rx,
        ry: my + ry,
        comp: t.comp,
        draggable: Boolean(t.draggable),
        barRelative: Boolean(t.barRelative),
        preservePosition: Boolean(t.preservePosition),
        exclusiveGroup: t.exclusiveGroup || "none"
    };
}

function getPopupLayout(mw, mh, userScale) {
    let scale = (userScale !== undefined && userScale !== null) ? userScale : 1.0;
    return {
        w: s(350, scale),
        marginTop: s(52, scale),
        marginRight: s(20, scale),
        spacing: s(12, scale),
        radius: s(14, scale),
        padding: s(12, scale)
    };
}
