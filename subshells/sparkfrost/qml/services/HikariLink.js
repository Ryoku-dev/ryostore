.pragma library

// Hikari's words (github.com/Ryoku-dev/hikari, its JSON-RPC socket) turned
// into the launcher's: pure functions, so they can be tested on their own.

const RUNNERS = {
    epic: "legendary",
    gog: "gog",
    amazon: "nile",
    heroic: "sideload"
};
const STORES = {
    epic: "Epic",
    gog: "GOG",
    amazon: "Amazon",
    steam: "Steam",
    heroic: "Heroic"
};

// The same game has the same key whoever starts it, so favourites and hours
// played stay with it when Hikari comes or goes.
function keyOf(store, id) {
    if (store === "steam")
        return String(id);
    return RUNNERS[store] ? "heroic:" + RUNNERS[store] + ":" + id : "hikari:" + store + ":" + id;
}
function storeName(store) {
    return STORES[store] ?? "Hikari";
}

// What library.list answered → the launcher's games.
function readGames(result) {
    const out = [], seen = {};
    for (const g of Array.isArray(result?.games) ? result.games : []) {
        const store = String(g?.store ?? ""), id = String(g?.id ?? ""), name = String(g?.title ?? "").trim();
        if (!g?.installed || g.is_dlc || store === "" || id === "" || name === "")
            continue;
        const key = keyOf(store, id);
        if (seen[key])
            continue;
        seen[key] = true;
        // Only the pictures already on this computer.
        const own = k => {
            const p = String(g.artwork_local?.[k] ?? "");
            return p.startsWith("/") ? p : "";
        };
        out.push({
            key: key,
            launcher: "hikari",
            hikari: {
                store: store,
                id: id
            },
            store: storeName(store),
            id: id,
            name: name,
            last: Math.max(0, Math.floor((Date.parse(g.last_played ?? "") || 0) / 1000)),
            capsule: own("square") || own("cover"),
            header: own("cover"),
            hero: "",
            logo: own("logo"),
            fav: g.favorite === true,
            newer: g.update_available === true
        });
    }
    return out;
}

// Hikari's games and the ones found on disk, each once. Hikari starts the
// ones it knows; what was found on disk lends the pictures it lacks, and
// stays as the other way to start it (`was`).
function join(found, own) {
    const mine = {};
    for (const g of own)
        mine[g.key] = g;
    const out = [];
    for (const f of found) {
        const g = mine[f.key];
        if (!g) {
            out.push(f);
            continue;
        }
        delete mine[f.key];
        out.push(Object.assign({}, g, {
            was: f,
            name: f.name || g.name,
            last: Math.max(f.last ?? 0, g.last),
            capsule: f.capsule || g.capsule,
            header: f.header || g.header,
            hero: f.hero || g.hero,
            logo: f.logo || g.logo
        }));
    }
    return out.concat(own.filter(g => mine[g.key]));
}

// key → { state, pid }, from game.running and from one game.state event.
function readRunning(result) {
    const out = {};
    for (const g of Array.isArray(result?.games) ? result.games : [])
        if (g?.store && g.id)
            out[keyOf(g.store, g.id)] = {
                state: g.state || "playing",
                pid: Number(g.pid) || 0
            };
    return out;
}
function step(running, p) {
    const out = Object.assign({}, running);
    if (!p?.store || !p.id)
        return out;
    const key = keyOf(p.store, p.id);
    if (p.state === "launching" || p.state === "playing")
        out[key] = {
            state: p.state,
            pid: Number(p.pid) || out[key]?.pid || 0
        };
    else
        delete out[key];
    return out;
}
