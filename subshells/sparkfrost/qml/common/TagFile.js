.pragma library

// Tags in a file (TagFiles.qml): what may be in one, and nothing else. A file
// can come from anyone, so every value is checked: known names, numbers in
// their range, colours, and pictures only from this computer.

function hex(c) {
    return /^#[0-9a-fA-F]{6}$/.test(String(c ?? "")) ? String(c) : "";
}
function num(v, from, to, own) {
    return typeof v === "number" && isFinite(v) ? Math.max(from, Math.min(to, Math.round(v))) : own;
}
function words(v, most) {
    return typeof v === "string" ? v.replace(/[\u0000-\u001f]/g, " ").slice(0, most) : "";
}
function one(v, of, own) {
    return of.includes(v) ? v : own;
}
// The home folder's name stays out of the file.
function away(path, home) {
    return home && path.startsWith(home + "/") ? "~" + path.slice(home.length) : path;
}
function back(path, home) {
    const p = words(path, 1000).replace(/^~(?=\/)/, home);
    return p.startsWith("/") && !p.startsWith("//") && !p.split("/").includes("..") ? p : "";
}

// `known`: { shapes, scenes, frames, tones, effects }
function tag(t, known, home) {
    const o = t && typeof t === "object" && !Array.isArray(t) ? t : {};
    const fx = {};
    for (const e of known.effects) {
        const f = o.fx?.[e];
        if (f && typeof f === "object")
            fx[e] = {
                on: f.on === true,
                speed: num(f.speed, 25, 300, 100),
                amount: num(f.amount, 0, 100, 70),
                color: hex(f.color)
            };
    }
    const out = {
        text: words(o.text, 80),
        icon: one(o.icon, ["star", "emoji", "image", "none"], "star"),
        emoji: words(o.emoji, 16),
        image: back(o.image, home),
        shape: one(o.shape, known.shapes, "capsule"),
        tone: one(o.tone, known.tones, "ice"),
        outline: num(o.outline, 0, 100, 45),
        glow: num(o.glow, 0, 100, 0),
        size: num(o.size, 70, 160, 100),
        scene: one(o.scene, known.scenes, "none"),
        third: hex(o.third),
        frame: one(o.frame, known.frames, "none"),
        frameColor: hex(o.frameColor),
        trim: num(o.trim, 0, 100, 60),
        caps: o.caps === true,
        ink: hex(o.ink),
        font: words(o.font, 80),
        weight: one(o.weight, ["", "light", "bold"], ""),
        italic: o.italic === true,
        spread: num(o.spread, 0, 100, 0),
        fx: fx
    };
    if (hex(o.deep))
        out.deep = o.deep;
    if (hex(o.light))
        out.light = o.light;
    return out;
}

// `now`: { tags, current, extra, ribbon, centre, lock, title, ribbonWords }
function write(now, home) {
    const at = id => now.tags.findIndex(t => t.id === id);
    return JSON.stringify({
        sparkfrostTags: 1,
        tags: now.tags.map(t => {
            const o = Object.assign({}, t);
            delete o.id;
            o.image = away(String(o.image ?? ""), home);
            return o;
        }),
        // Which of them, by its place in the list; -1 is the edition's own.
        current: now.current === "plain" ? "plain" : at(now.current),
        extra: now.extra.map(at).filter(i => i >= 0),
        ribbon: at(now.ribbon),
        centre: now.centre,
        lock: now.lock,
        title: now.title,
        ribbonWords: now.ribbonWords
    }, null, 2);
}

// null when it is not such a file.
function read(text, known, home) {
    let o = null;
    try {
        o = JSON.parse(text);
    } catch (e) {
        return null;
    }
    if (!o || typeof o !== "object" || o.sparkfrostTags !== 1 || !Array.isArray(o.tags))
        return null;
    const tags = o.tags.slice(0, 40).map(t => tag(t, known, home));
    const place = v => Number.isInteger(v) && v >= 0 && v < tags.length ? v : -1;
    return {
        tags: tags,
        current: o.current === "plain" ? "plain" : place(o.current),
        extra: (Array.isArray(o.extra) ? o.extra : []).map(place).filter((v, i, l) => v >= 0 && l.indexOf(v) === i).slice(0, 4),
        ribbon: place(o.ribbon),
        centre: o.centre === true,
        lock: o.lock === true,
        title: words(o.title, 80),
        ribbonWords: words(o.ribbonWords, 80)
    };
}
