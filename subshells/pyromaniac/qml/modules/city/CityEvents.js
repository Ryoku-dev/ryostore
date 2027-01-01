// SPDX-License-Identifier: GPL-3.0-only
// 41 distinct bold deadpan pixel-art vignettes (36 events + 5 shell reactions)
// for PixelCity. Round 2: high-contrast, corner-of-an-eye readable effects!
.pragma library
.import "Sprites.js" as Sp

var EVENTS = {
    // ── Workspace start / energy-up (8) ──
    rooftop_party:       { caption: "Music from the sixth floor roof",       dur: 112, pool: "start" },
    neon_spell:          { caption: "The roof sign is trying again",         dur: 96,  pool: "start" },
    fire_escape_cookout: { caption: "Grill going on the 3A escape",          dur: 115, pool: "start" },
    pizza_scooter:       { caption: "Late delivery on Mercer",               dur: 84,  pool: "start" },
    marching_band:       { caption: "Three trombones, no permit",            dur: 115, pool: "start" },
    fireworks_roof:      { caption: "Unauthorized burst over Fourth",        dur: 108, pool: "start" },
    laundromat_rush:     { caption: "Dryer four is wobbling hard",           dur: 100, pool: "start" },
    bodega_open_flash:   { caption: "Sign buzzing bright at the deli",       dur: 88,  pool: "start" },

    // ── Workspace wind-down (8) ──
    power_cut:           { caption: "Power cut on Ninth Street",             dur: 118, pool: "winddown" },
    rain_shower:         { caption: "Cold rain moving east",                 dur: 144, pool: "winddown" },
    street_sweeper:      { caption: "Sweeper clearing the gutter",           dur: 110, pool: "winddown" },
    cat_flowerpot:       { caption: "Pot down outside 2B",                   dur: 84,  pool: "winddown" },
    bus_departure:       { caption: "Last bus took everyone",                dur: 104, pool: "winddown" },
    watering_plants:     { caption: "Watering the ledge at 2 a.m.",          dur: 92,  pool: "winddown" },
    window_argument:     { caption: "Shouting match on floor four",          dur: 96,  pool: "winddown" },
    blackout_vigil:      { caption: "Candles in the north windows",          dur: 120, pool: "winddown" },

    // ── Big workspace jumps (|delta| > 1) (6) ──
    chimney_fire:        { caption: "Chimney fire, crew on site",            dur: 132, pool: "big" },
    couch_moveout:       { caption: "The couch is leaving 4B",               dur: 124, pool: "big" },
    ambulance_pass:      { caption: "Rig rolling east, lights on",           dur: 88,  pool: "big" },
    garbage_truck:       { caption: "Collection running early",              dur: 120, pool: "big" },
    parking_fight:       { caption: "Argument over the corner spot",         dur: 112, pool: "big" },
    kite_tower:          { caption: "Kite snagged on the water tower",       dur: 112, pool: "big" },

    // ── Window count events (5) ──
    bodega_queue:        { caption: "Line forming outside the deli",         dur: 108, pool: "crowd" },
    traffic_jam:         { caption: "Gridlock by the crosswalk",             dur: 118, pool: "crowd" },
    sidewalk_sweep:      { caption: "Night sweep on the empty block",        dur: 112, pool: "quiet" },
    curb_sitter:         { caption: "Someone resting on the curb",           dur: 116, pool: "quiet" },
    lamp_buzz:           { caption: "Corner lamp acting up",                 dur: 96,  pool: "quiet" },

    // ── Focused app beats (5) ──
    hacker_typing:       { caption: "Fast typing in 3B",                     dur: 108, pool: "app" },
    busstop_paper:       { caption: "Front page under the shelter",          dur: 100, pool: "app" },
    code_wall:           { caption: "Staring at a wall of text",             dur: 108, pool: "app" },
    busker_music:        { caption: "Guitarist by the laundromat",           dur: 116, pool: "app" },
    arcade_glow:         { caption: "Cabinet lit in the laundry",            dur: 108, pool: "app" },

    // ── Ambient / time / click specials (4) ──
    dog_chases_pigeon:   { caption: "Stray dog after the pigeons",           dur: 92,  pool: "ambient" },
    bakery_morning:      { caption: "First shutter up at dawn",              dur: 120, pool: "time" },
    sky_shoot:           { caption: "Something crossed the sky",             dur: 60,  pool: "special" },
    dumpster_fire:       { caption: "Dumpster fire in the alley",            dur: 112, pool: "special" },

    // ── Catastrophes, explosions & high-impact chaos (10) ──
    building_blast:      { caption: "Third floor blew out on Mercer",        dur: 156, pool: "big" },
    car_explosion:       { caption: "Sedan went up at the crosswalk",        dur: 146, pool: "big" },
    earthquake:          { caption: "4.8 tremor rattling Ninth Street",      dur: 132, pool: "big" },
    gas_main_rupture:    { caption: "Gas main blowing through the asphalt",  dur: 136, pool: "big" },
    roof_collapse_fire:  { caption: "Top floor fully involved on Fourth",    dur: 148, pool: "big" },
    transformer_blowout: { caption: "Pole transformer blew — live arcs",     dur: 120, pool: "winddown" },
    police_chase:        { caption: "High-speed chase tearing eastbound",    dur: 102, pool: "start" },
    meteor_impact:       { caption: "Fireball just took out the water tower",dur: 140, pool: "big" },
    riot_bonfire:        { caption: "Bonfire burning in the intersection",   dur: 132, pool: "crowd" },
    helicopter_sweep:    { caption: "Chopper circling low over Mercer",      dur: 128, pool: "winddown" },

    // ── Shell reactions (5) ──
    react_launcher:      { caption: "Lighter out on the block",              dur: 76,  pool: "react" },
    react_overview:      { caption: "Searchlight sweeping the roofs",        dur: 120, pool: "react" },
    react_settings:      { caption: "Bodega shutter rolling down",           dur: 96,  pool: "react" },
    react_lock:          { caption: "Block locked down",                     dur: 140, pool: "react" },
    react_unlock:        { caption: "Lights coming back up",                 dur: 84,  pool: "react" }
};

var POOLS = {
    // Cozy, deadpan 2 a.m. street life for normal idle and workspace switches (no unprompted disasters!)
    start:       ["rooftop_party", "neon_spell", "fire_escape_cookout", "pizza_scooter", "marching_band", "fireworks_roof", "laundromat_rush", "bodega_open_flash"],
    winddown:    ["rain_shower", "street_sweeper", "cat_flowerpot", "bus_departure", "watering_plants", "window_argument", "blackout_vigil", "power_cut"],
    big:         ["couch_moveout", "fireworks_roof", "marching_band", "garbage_truck", "parking_fight", "kite_tower", "pizza_scooter", "rooftop_party"],
    catastrophe: ["building_blast", "car_explosion", "earthquake", "meteor_impact", "roof_collapse_fire", "gas_main_rupture", "transformer_blowout", "police_chase", "riot_bonfire", "helicopter_sweep"],
    crowd:       ["bodega_queue", "traffic_jam", "marching_band", "rooftop_party"],
    quiet:       ["sidewalk_sweep", "curb_sitter", "lamp_buzz", "watering_plants", "sky_shoot"],
    ambient:     ["dog_chases_pigeon", "pizza_scooter", "fire_escape_cookout", "watering_plants", "busker_music", "curb_sitter", "sidewalk_sweep", "cat_flowerpot", "neon_spell", "bodega_open_flash", "sky_shoot", "rain_shower"]
};

var SPELL_WORDS = ["OPEN", "LIQUOR", "24H", "NO", "HOT"];

function createEventState() {
    return { active: null, lastId: "", history: [] };
}

function pickFromPool(state, poolName, seedHint, rng) {
    var list = POOLS[poolName];
    if (!list || list.length === 0) return "";
    var hr = (new Date()).getHours();
    if (poolName === "start" && hr >= 5 && hr <= 8 && state.lastId !== "bakery_morning") {
        return "bakery_morning";
    }
    var pref = Math.abs(seedHint) % list.length;
    if (list[pref] !== state.lastId && state.history.indexOf(list[pref]) < 0) return list[pref];
    var candidates = [];
    for (var i = 0; i < list.length; i++) if (list[i] !== state.lastId) candidates.push(list[i]);
    if (!candidates.length) return list[0];
    var fresh = [];
    for (var j = 0; j < candidates.length; j++) if (state.history.indexOf(candidates[j]) < 0) fresh.push(candidates[j]);
    var pool = fresh.length ? fresh : candidates;
    return pool[Math.floor(rng() * pool.length)];
}

function pickForApp(appId) {
    var s = (appId || "").toLowerCase();
    if (!s) return "";
    if (s.indexOf("term") >= 0 || s.indexOf("kitty") >= 0 || s.indexOf("foot") >= 0 || s.indexOf("alacritty") >= 0) return "hacker_typing";
    if (s.indexOf("firefox") >= 0 || s.indexOf("chrom") >= 0 || s.indexOf("browser") >= 0) return "busstop_paper";
    if (s.indexOf("code") >= 0 || s.indexOf("zed") >= 0 || s.indexOf("nvim") >= 0) return "code_wall";
    if (s.indexOf("spotify") >= 0 || s.indexOf("music") >= 0 || s.indexOf("player") >= 0) return "busker_music";
    if (s.indexOf("steam") >= 0 || s.indexOf("game") >= 0) return "arcade_glow";
    return "";
}

function _clearWindowOverrides(city) {
    for (var i = 0; i < city.windows.length; i++) city.windows[i].overrideMode = "";
}

function _findWindow(city, bld, row, col) {
    for (var i = 0; i < city.windows.length; i++) {
        var w = city.windows[i];
        if (w.bld === bld && w.row === row && w.col === col) return w;
    }
    return city.windows[0];
}

function triggerEvent(state, id, city, tick, sim, opts) {
    var def = EVENTS[id];
    if (!def) return null;
    if (state.active) _clearWindowOverrides(city);

    var r = sim.rng;
    var data = {};

    if (id === "neon_spell") {
        data.word = SPELL_WORDS[(opts && opts.ws ? opts.ws : Math.floor(r() * SPELL_WORDS.length)) % SPELL_WORDS.length];
    } else if (id === "power_cut") {
        data.cutRows = {};
        data.candleIds = {};
        data.sweepY = city.roof1;
        // Pick 3 random residential windows that light candles during the blackout
        for (var ci = 0; ci < 3 && city.windows.length > 0; ci++) {
            var cw = city.windows[Math.floor(r() * city.windows.length)];
            if (!cw.isGlassBlock) data.candleIds[cw.id] = true;
        }
    } else if (id === "react_lock") {
        data.cutRows = {};
        sim.locked = true;
    } else if (id === "react_unlock") {
        data.cutRows = {};
        for (var lr = 0; lr <= city.maxRows + 2; lr++) data.cutRows[lr] = true;
        sim.locked = false;
    } else if (id === "react_launcher") {
        sim.lighterFlash = def.dur;
        for (var pi = 0; pi < sim.peds.length; pi++) {
            sim.peds[pi].state = "react_smoke";
            sim.peds[pi].stateTimer = def.dur - 6;
        }
    } else if (id === "react_settings") {
        data.shutterT = 0;
    } else if (id === "fireworks_roof") {
        var rTop = Math.max(14, Math.min(city.signs.roof.y - 18, Math.round(city.roof1 * 0.34)));
        data.rockets = [
            { x: Math.round(city.w * 0.24), targetY: rTop + 3, y: city.roof0, launchAt: 1,  burstAt: -1, radMax: 15, col: Sp.P.EMBER },
            { x: Math.round(city.w * 0.76), targetY: rTop,     y: city.roof2, launchAt: 12, burstAt: -1, radMax: 16, col: Sp.P.FLAME },
            { x: Math.round(city.w * 0.50), targetY: Math.max(12, rTop - 2), y: city.roof1, launchAt: 26, burstAt: -1, radMax: 16, col: Sp.P.CORE }
        ];
    } else if (id === "window_argument") {
        var argWin = _findWindow(city, 1, Math.min(2, city.maxRows - 1), 0);
        if (argWin) { argWin.overrideMode = "argue"; data.win = argWin; }
    } else if (id === "hacker_typing") {
        var hkWin = _findWindow(city, 1, Math.min(2, city.maxRows - 1), 0);
        if (hkWin) { hkWin.overrideMode = "hacker"; data.win = hkWin; }
    } else if (id === "code_wall") {
        var cdWin = _findWindow(city, 2, 0, 0);
        if (cdWin) { cdWin.overrideMode = "code"; data.win = cdWin; }
    } else if (id === "cat_flowerpot") {
        var pWin = _findWindow(city, 0, 1, 0);
        data.x = pWin.x + 2; data.startY = pWin.y + pWin.h - 1; data.y = data.startY;
        data.landed = false; data.vy = 0;
    } else if (id === "watering_plants") {
        var wWin = _findWindow(city, 0, 1, 0);
        data.win = wWin; data.drops = [];
    } else if (id === "rain_shower") {
        // Dense diagonal downpour across ENTIRE strip!
        data.drops = [];
        for (var ri = 0; ri < 210; ri++) {
            data.drops.push({ x: r() * (city.w + 30) - 15, y: r() * city.h, len: 5 + Math.floor(r() * 4), spd: 5.0 + r() * 3.0 });
        }
    } else if (id === "sky_shoot") {
        data.x = Math.round(city.w * 0.90);
        data.y = 5;
        data.vx = -3.0;
        data.vy = 0.85;
        data.trail = [];
        for (var ti = 1; ti <= 8; ti++) data.trail.push({ x: data.x + ti * 2.5, y: data.y - ti * 0.7 });
    } else if (id === "dumpster_fire") {
        sim.dumpsterFire = def.dur;
    } else if (id === "dog_chases_pigeon") {
        data.dogX = -10;
        for (var pgi = 0; pgi < sim.pigeons.length; pgi++) {
            var pg = sim.pigeons[pgi];
            if (pg.baseY > city.roof2) { pg.fly = true; pg.vx = 0.9 + pgi * 0.25; pg.vy = -1.2 - pgi * 0.15; }
        }
    } else if (id === "bodega_queue") {
        data.count = Math.min(6, Math.max(4, Math.floor(city.bodega.w / 6)));
    } else if (id === "lamp_buzz") {
        sim.lampBuzz = def.dur;
    } else if (id === "couch_moveout") {
        data.x = city.buildings[1].x + Math.floor((city.buildings[1].w - 18) / 2);
        data.startY = city.roof1 + 24;
        data.endY = city.sidewalkY - 8;
        data.y = data.startY;
    } else if (id === "fire_escape_cookout") {
        var ld = city.feOverlay.left.landings[Math.min(1, city.feOverlay.left.landings.length - 1)] || { x: 8, y: city.roof0 + 38 };
        data.x = ld.x + 8; data.y = ld.y;
    } else if (id === "bus_departure") {
        data.busX = -46; data.stopped = false; data.wait = 0;
    } else if (id === "pizza_scooter") {
        data.x = -14; data.wait = 0;
    } else if (id === "ambulance_pass") {
        data.x = -34;
    } else if (id === "street_sweeper") {
        data.x = city.w + 4;
    } else if (id === "garbage_truck") {
        data.x = -34; data.wait = 0;
    } else if (id === "marching_band") {
        data.x = -30;
    } else if (id === "parking_fight") {
        data.carAX = Math.round(city.w * 0.10);
        data.carBX = Math.round(city.w * 0.56);
    } else if (id === "bakery_morning") {
        data.shutterOpen = 0;
    } else if (id === "building_blast") {
        var bIdx = r() < 0.55 ? 1 : 2;
        var bld = city.buildings[bIdx];
        var blastY = Math.round(bld.y + bld.h * (0.34 + r() * 0.24));
        data.bldIdx = bIdx;
        data.bx = bld.x + Math.floor(bld.w * 0.5);
        data.by = blastY;
        data.bw = Math.min(bld.w - 4, 24);
        data.bh = 24;
        data.debris = [];
        for (var dbi = 0; dbi < 28; dbi++) {
            var da = -Math.PI * 0.9 + r() * Math.PI * 0.8;
            var dv = 1.1 + r() * 2.6;
            data.debris.push({
                x: data.bx + (r() - 0.5) * 12,
                y: data.by + (r() - 0.5) * 8,
                vx: Math.cos(da) * dv,
                vy: Math.sin(da) * dv - 1.0,
                hot: dbi < 14,
                sz: r() < 0.45 ? 2 : 1
            });
        }
        sim.shake = 5.5;
        _panicPeds(sim, city, 6, data.bx);
        _scatterPigeons(sim);
    } else if (id === "car_explosion") {
        data.carX = -10;
        data.stopX = Math.round(city.w * (0.34 + r() * 0.22));
        data.boomAt = -1;
        data.isTaxi = r() < 0.5;
        data.debris = [];
    } else if (id === "earthquake") {
        data.rubble = [];
        data.cracks = [];
        for (var cki = 0; cki < 4; cki++) {
            var cb = city.buildings[cki % city.buildings.length];
            data.cracks.push({
                x: cb.x + 4 + Math.floor(r() * Math.max(4, cb.w - 8)),
                y: cb.y + 14 + Math.floor(r() * Math.max(12, cb.h - 44)),
                len: 20 + Math.floor(r() * 24),
                dir: (cki & 1) ? 1 : -1
            });
        }
        for (var rbi = 0; rbi < 30; rbi++) {
            data.rubble.push({
                x: 4 + r() * (city.w - 8),
                y: city.roof1 + r() * (city.shopTopY - city.roof1),
                vx: (r() - 0.5) * 0.9,
                vy: 0.6 + r() * 1.4,
                sz: r() < 0.4 ? 2 : 1
            });
        }
        sim.shake = 5.0;
        _panicPeds(sim, city, 6, city.w * 0.5);
        _scatterPigeons(sim);
    } else if (id === "gas_main_rupture") {
        data.gx = Math.round(city.w * (0.58 + r() * 0.20));
        data.gy = city.roadY + 7;
        data.sparks = [];
        for (var gsi = 0; gsi < 22; gsi++) {
            data.sparks.push({ x: data.gx, y: data.gy, vx: (r() - 0.5) * 2.2, vy: -(2.0 + r() * 3.2), life: 8 + Math.floor(r() * 16), age: Math.floor(r() * 10) });
        }
        sim.shake = 4.5;
        _panicPeds(sim, city, 5, data.gx);
    } else if (id === "roof_collapse_fire") {
        var rBld = r() < 0.5 ? city.buildings[0] : city.buildings[2];
        data.bld = rBld;
        data.embers = [];
        for (var emi = 0; emi < 24; emi++) {
            data.embers.push({ x: rBld.x + r() * rBld.w, y: rBld.y - r() * 16, vx: (r() - 0.4) * 0.6, vy: 0.3 + r() * 0.7 });
        }
        sim.shake = 4.0;
        _panicPeds(sim, city, 5, rBld.x + rBld.w * 0.5);
        _scatterPigeons(sim);
    } else if (id === "transformer_blowout") {
        var lp = city.lamps[r() < 0.5 ? 0 : city.lamps.length - 1];
        data.tx = lp.lampX;
        data.ty = lp.lampY + 2;
        data.cutRows = {};
        data.sparks = [];
        for (var tsi = 0; tsi < 34; tsi++) {
            var ta = -Math.PI + r() * Math.PI * 2;
            var tv = 0.8 + r() * 2.4;
            data.sparks.push({ x: data.tx, y: data.ty, vx: Math.cos(ta) * tv, vy: Math.sin(ta) * tv - 0.6 });
        }
        sim.shake = 4.0;
        _panicPeds(sim, city, 4, data.tx);
    } else if (id === "police_chase") {
        data.banditX = -26;
        data.cop1X = -58;
        data.cop2X = -86;
        _panicPeds(sim, city, 4, city.w * 0.25);
    } else if (id === "meteor_impact") {
        var wt = city.waterTowerTop;
        data.targetX = wt.x - 4;
        data.targetY = wt.y + 4;
        data.x = city.w + 10;
        data.y = -12;
        data.hitAt = -1;
        data.trail = [];
        data.debris = [];
    } else if (id === "riot_bonfire") {
        data.bx = Math.round(city.w * 0.22);
        data.by = city.sidewalkY + 3;
        data.embers = [];
        for (var rmi = 0; rmi < 20; rmi++) {
            data.embers.push({ x: data.bx + (r() - 0.5) * 14, y: data.by - r() * 26, vx: (r() - 0.5) * 0.5, vy: -(0.6 + r() * 0.9) });
        }
        _panicPeds(sim, city, 5, data.bx);
    } else if (id === "helicopter_sweep") {
        data.hx = -34;
        data.hy = Math.max(12, Math.round(city.roof1 * 0.36));
        _scatterPigeons(sim);
    }

    var ev = {
        id: id,
        caption: def.caption,
        startTick: tick,
        dur: def.dur,
        age: 0,
        priority: (opts && opts.priority) ? opts.priority : 1,
        data: data
    };
    state.active = ev;
    state.lastId = id;
    state.history.push(id);
    if (state.history.length > 6) state.history.shift();
    return ev;
}

function updateEvent(state, city, tick, sim) {
    var ev = state.active;
    if (!ev) return;
    ev.age++;
    var d = ev.data;
    var r = sim.rng;

    if (ev.id === "power_cut") {
        var totalRows = city.maxRows + 1;
        if (ev.age <= 32) {
            var cutIdx = Math.floor((ev.age / 32) * totalRows);
            for (var c0 = 0; c0 <= cutIdx; c0++) d.cutRows[c0] = true;
            d.sweepY = city.roof1 + Math.round((ev.age / 32) * (city.shopTopY - city.roof1));
        } else if (ev.age >= 86) {
            var resIdx = totalRows - Math.floor(((ev.age - 86) / 30) * totalRows);
            for (var c1 = totalRows; c1 >= resIdx; c1--) delete d.cutRows[c1];
            d.sweepY = -1;
        } else {
            d.sweepY = -1;
        }
    } else if (ev.id === "react_lock") {
        var lRows = city.maxRows + 1;
        var lCut = Math.floor((Math.min(ev.age, 36) / 36) * lRows);
        for (var l0 = 0; l0 <= lCut; l0++) d.cutRows[l0] = true;
        // Rush pedestrians offscreen
        for (var lpi = 0; lpi < sim.peds.length; lpi++) {
            sim.peds[lpi].speed = 1.6;
        }
    } else if (ev.id === "react_unlock") {
        var uRows = city.maxRows + 1;
        var uOn = uRows - Math.floor((Math.min(ev.age, 40) / 40) * uRows);
        for (var u0 = uRows; u0 >= uOn; u0--) delete d.cutRows[u0];
    } else if (ev.id === "react_settings") {
        // Shutter rattles down over first 28 ticks, holds, then rattles back up!
        if (ev.age < 28) d.shutterT = ev.age / 28;
        else if (ev.age < 66) d.shutterT = 1.0;
        else d.shutterT = Math.max(0, 1 - (ev.age - 66) / 28);
    } else if (ev.id === "rain_shower") {
        for (var i = 0; i < d.drops.length; i++) {
            var dr = d.drops[i];
            dr.x += 1.6;
            dr.y += dr.spd;
            if (dr.y > city.h || dr.x > city.w + 16) {
                dr.x = r() * (city.w + 30) - 24;
                dr.y = -6 - r() * 16;
            }
        }
    } else if (ev.id === "fireworks_roof") {
        for (var fi = 0; fi < d.rockets.length; fi++) {
            var rk = d.rockets[fi];
            if (ev.age >= rk.launchAt && rk.burstAt < 0) {
                rk.y -= 2.8;
                if (rk.y <= rk.targetY) rk.burstAt = ev.age;
            }
        }
    } else if (ev.id === "chimney_fire") {
        if (ev.age % 2 === 0) {
            sim.steam.push({
                x: city.roofChimney.x + 2 + Math.floor(r() * 5),
                y: city.roofChimney.y - 14,
                vx: 0.35 + (r() - 0.3) * 0.25,
                vy: -1.1 - r() * 0.5,
                age: 0, life: 32
            });
        }
    } else if (ev.id === "fire_escape_cookout") {
        if (ev.age % 2 === 0) {
            sim.steam.push({
                x: d.x + 1 + Math.floor(r() * 3), y: d.y - 5,
                vx: 0.14 + (r() - 0.5) * 0.14, vy: -0.65 - r() * 0.25, age: 0, life: 24
            });
        }
    } else if (ev.id === "couch_moveout") {
        d.y = ev.age < 90 ? d.startY + (d.endY - d.startY) * (ev.age / 90) : d.endY;
    } else if (ev.id === "cat_flowerpot") {
        if (ev.age > 16 && !d.landed) {
            d.vy += 0.42; d.y += d.vy;
            if (d.y >= city.sidewalkY + 3) { d.y = city.sidewalkY + 3; d.landed = true; }
        }
    } else if (ev.id === "watering_plants") {
        if (ev.age % 3 === 0 && ev.age < 78) d.drops.push({ x: d.win.x + 3 + r() * 3, y: d.win.y + d.win.h, vy: 1.8 });
        for (var wi = d.drops.length - 1; wi >= 0; wi--) {
            d.drops[wi].y += d.drops[wi].vy;
            if (d.drops[wi].y > city.sidewalkY) d.drops.splice(wi, 1);
        }
    } else if (ev.id === "pizza_scooter") {
        if (d.x < city.buildings[1].x + 10) d.x += 1.75;
        else if (d.wait < 24) d.wait++;
        else d.x += 1.95;
    } else if (ev.id === "ambulance_pass") {
        d.x += 2.2;
    } else if (ev.id === "street_sweeper") {
        d.x -= 1.0;
    } else if (ev.id === "garbage_truck") {
        var stopX = city.dumpster.x - 24;
        if (d.x < stopX) d.x += 0.9;
        else if (d.wait < 36) {
            d.wait++;
            if (d.wait % 5 === 0) sim.steam.push({ x: city.dumpster.x + 5, y: city.dumpster.y - 2, vx: -0.2, vy: -0.5, age: 0, life: 16 });
        } else d.x += 0.95;
    } else if (ev.id === "bus_departure") {
        var bsStopX = city.busStop.x - 26;
        if (d.busX < bsStopX && !d.stopped) d.busX += 1.35;
        else if (d.wait < 30) { d.stopped = true; d.wait++; }
        else d.busX += 1.5;
    } else if (ev.id === "marching_band") {
        d.x += 0.78;
    } else if (ev.id === "dog_chases_pigeon") {
        dataDogMove(d);
    } else if (ev.id === "sky_shoot") {
        d.trail.push({ x: d.x, y: d.y });
        if (d.trail.length > 14) d.trail.shift();
        d.x += d.vx; d.y += d.vy;
    } else if (ev.id === "bakery_morning") {
        d.shutterOpen = Math.min(1, ev.age / 55);
    } else if (ev.id === "building_blast") {
        if (ev.age === 2 || ev.age === 42) sim.shake = Math.max(sim.shake, ev.age === 2 ? 6.0 : 3.0);
        for (var dbi = 0; dbi < d.debris.length; dbi++) {
            var db = d.debris[dbi];
            if (db.y < city.sidewalkY + 4) {
                db.x += db.vx;
                db.vy += 0.22;
                db.y += db.vy;
                if (db.y >= city.sidewalkY + 4) { db.y = city.sidewalkY + 4; db.vx *= 0.2; }
            }
        }
        if (ev.age % 2 === 0) {
            sim.steam.push({ x: d.bx + (r() - 0.5) * d.bw, y: d.by - 12, vx: 0.25 + (r() - 0.5) * 0.3, vy: -1.1 - r() * 0.6, age: 0, life: 34 });
        }
    } else if (ev.id === "car_explosion") {
        if (d.boomAt < 0) {
            d.carX += 2.6;
            if (ev.age % 2 === 0) sim.steam.push({ x: d.carX + 14, y: city.roadY + 2, vx: -0.2, vy: -0.6, age: 0, life: 14 });
            if (d.carX >= d.stopX) {
                d.boomAt = ev.age;
                sim.shake = 6.5;
                _panicPeds(sim, city, 6, d.carX + 10);
                _scatterPigeons(sim);
                for (var cdi = 0; cdi < 32; cdi++) {
                    var ca = -Math.PI + r() * Math.PI;
                    var cv = 1.2 + r() * 3.0;
                    d.debris.push({ x: d.carX + 10, y: city.roadY + 3, vx: Math.cos(ca) * cv, vy: Math.sin(ca) * cv - 1.2, hot: cdi < 18, sz: r() < 0.45 ? 2 : 1 });
                }
            }
        } else {
            var bt = ev.age - d.boomAt;
            if (bt === 14) sim.shake = Math.max(sim.shake, 3.5);
            for (var cj = 0; cj < d.debris.length; cj++) {
                var cd = d.debris[cj];
                if (cd.y < city.h - 3) {
                    cd.x += cd.vx;
                    cd.vy += 0.24;
                    cd.y += cd.vy;
                    if (cd.y >= city.h - 3) { cd.y = city.h - 3; cd.vx *= 0.25; }
                }
            }
            if (bt % 2 === 0) {
                sim.steam.push({ x: d.carX + 5 + r() * 12, y: city.roadY - 10, vx: (r() - 0.4) * 0.3, vy: -1.1 - r() * 0.5, age: 0, life: 30 });
            }
        }
    } else if (ev.id === "earthquake") {
        // Two violent seismic waves + aftershock!
        if (ev.age < 58) sim.shake = 3.2 + Math.sin(ev.age * 0.65) * 2.2;
        else if (ev.age > 74 && ev.age < 106) sim.shake = 2.6 + Math.sin(ev.age * 0.75) * 1.8;
        for (var rbi = 0; rbi < d.rubble.length; rbi++) {
            var rb = d.rubble[rbi];
            rb.x += rb.vx;
            rb.vy += 0.2;
            rb.y += rb.vy;
            if (rb.y > city.roadY + 12) {
                if (ev.age < 104) {
                    rb.x = 4 + r() * (city.w - 8);
                    rb.y = city.roof1 + r() * 26;
                    rb.vy = 0.5 + r() * 1.0;
                } else {
                    rb.y = city.roadY + 12;
                }
            }
        }
    } else if (ev.id === "gas_main_rupture") {
        if (ev.age < 14 || ev.age % 19 === 0) sim.shake = Math.max(sim.shake, 2.5);
        for (var gsi = 0; gsi < d.sparks.length; gsi++) {
            var gs = d.sparks[gsi];
            gs.age++;
            gs.x += gs.vx;
            gs.y += gs.vy;
            gs.vy += 0.14;
            if (gs.age >= gs.life || gs.y > city.h) {
                gs.x = d.gx + (r() - 0.5) * 6;
                gs.y = d.gy - 2;
                gs.vx = (r() - 0.5) * 2.2;
                gs.vy = -(2.4 + r() * 3.4);
                gs.age = 0;
            }
        }
        if (ev.age % 2 === 0) sim.steam.push({ x: d.gx + (r() - 0.5) * 8, y: d.gy - 28, vx: (r() - 0.4) * 0.3, vy: -1.3, age: 0, life: 26 });
    } else if (ev.id === "roof_collapse_fire") {
        if (ev.age === 18 || ev.age === 54) sim.shake = Math.max(sim.shake, 3.5);
        for (var emi = 0; emi < d.embers.length; emi++) {
            var em = d.embers[emi];
            em.x += em.vx;
            em.y += em.vy;
            if (em.y > city.sidewalkY) {
                em.x = d.bld.x + r() * d.bld.w;
                em.y = d.bld.y - 4 - r() * 14;
            }
        }
        if (ev.age % 2 === 0) sim.steam.push({ x: d.bld.x + r() * d.bld.w, y: d.bld.y - 16, vx: 0.3, vy: -1.2, age: 0, life: 32 });
    } else if (ev.id === "transformer_blowout") {
        var trRows = city.maxRows + 1;
        if (ev.age < 78) {
            for (var tr0 = 0; tr0 <= trRows; tr0++) d.cutRows[tr0] = true;
        } else {
            var trOn = trRows - Math.floor(((ev.age - 78) / 38) * trRows);
            for (var tr1 = trRows; tr1 >= trOn; tr1--) delete d.cutRows[tr1];
        }
        for (var tsi = 0; tsi < d.sparks.length; tsi++) {
            var ts = d.sparks[tsi];
            ts.x += ts.vx;
            ts.vy += 0.22;
            ts.y += ts.vy;
            if (ts.y > city.sidewalkY + 6 && ev.age < 68 && (ev.age % 14 === 0)) {
                ts.x = d.tx; ts.y = d.ty;
                ts.vx = (r() - 0.5) * 3.0; ts.vy = -(0.5 + r() * 2.0);
            }
        }
        if (ev.age % 16 === 0 && ev.age < 64) sim.shake = Math.max(sim.shake, 2.2);
    } else if (ev.id === "police_chase") {
        d.banditX += 3.3;
        d.cop1X += 3.2;
        d.cop2X += 3.1;
        if (ev.age % 2 === 0 && d.banditX > 0 && d.banditX < city.w) {
            sim.steam.push({ x: d.banditX - 2, y: city.roadY + 7, vx: -0.7, vy: -0.35, age: 0, life: 12 });
        }
    } else if (ev.id === "meteor_impact") {
        if (d.hitAt < 0) {
            d.trail.push({ x: d.x, y: d.y });
            if (d.trail.length > 14) d.trail.shift();
            d.x += (d.targetX - d.x) * 0.22 - 1.6;
            d.y += (d.targetY - d.y) * 0.22 + 0.8;
            if (Math.abs(d.x - d.targetX) < 5 && Math.abs(d.y - d.targetY) < 5) {
                d.hitAt = ev.age;
                sim.shake = 6.5;
                _panicPeds(sim, city, 6, d.targetX);
                _scatterPigeons(sim);
                for (var mdi = 0; mdi < 26; mdi++) {
                    var ma = -Math.PI + r() * Math.PI * 1.4;
                    var mv = 1.0 + r() * 2.8;
                    d.debris.push({ x: d.targetX, y: d.targetY, vx: Math.cos(ma) * mv, vy: Math.sin(ma) * mv - 1.0, hot: mdi < 16 });
                }
            }
        } else {
            for (var mdj = 0; mdj < d.debris.length; mdj++) {
                var md = d.debris[mdj];
                if (md.y < city.sidewalkY + 3) { md.x += md.vx; md.vy += 0.2; md.y += md.vy; }
            }
            if (ev.age % 2 === 0) sim.steam.push({ x: d.targetX + (r() - 0.5) * 10, y: d.targetY - 12, vx: 0.35, vy: -1.1, age: 0, life: 28 });
        }
    } else if (ev.id === "riot_bonfire") {
        for (var rmi = 0; rmi < d.embers.length; rmi++) {
            var rm = d.embers[rmi];
            rm.x += rm.vx + Math.sin(ev.age * 0.2 + rmi) * 0.2;
            rm.y += rm.vy;
            if (rm.y < city.shopTopY - 30) {
                rm.x = d.bx + (r() - 0.5) * 14;
                rm.y = d.by - 4;
            }
        }
        if (ev.age % 2 === 0) sim.steam.push({ x: d.bx + (r() - 0.5) * 10, y: d.by - 18, vx: (r() - 0.4) * 0.3, vy: -1.0, age: 0, life: 28 });
    } else if (ev.id === "helicopter_sweep") {
        d.hx += 1.05;
        d.hy = Math.max(10, Math.round(city.roof1 * 0.34 + Math.sin(ev.age * 0.14) * 3));
    }

    // Hold locked state visually until react("unlock") fires!
    if (ev.id !== "react_lock" && ev.age >= ev.dur) {
        _clearWindowOverrides(city);
        state.active = null;
    }
}

function dataDogMove(d) { d.dogX += 1.95; }

function _panicPeds(sim, city, count, dangerX) {
    if (!sim || !sim.peds) return;
    var r = sim.rng;
    // Ensure plenty of frantic runners on the sidewalk!
    while (sim.peds.length < count) {
        var dir = r() < 0.5 ? 1 : -1;
        sim.peds.push({
            x: 8 + r() * Math.max(12, city.w - 16),
            y: city.sidewalkY + 4 + Math.floor(r() * 3),
            dir: dir,
            speed: 1.45 + r() * 0.75,
            type: Math.floor(r() * Sp.PED_TYPES.length),
            walkTick: Math.floor(r() * 20),
            state: "panic",
            stateTimer: 95 + Math.floor(r() * 45),
            hasDog: false,
            droppedBag: false,
            bagX: 0
        });
    }
    for (var i = 0; i < sim.peds.length; i++) {
        var p = sim.peds[i];
        p.state = "panic";
        p.stateTimer = 95 + Math.floor(r() * 45);
        p.dir = p.x < dangerX ? -1 : 1;
        if (Math.abs(p.x - dangerX) < 10) p.dir = (i & 1) ? 1 : -1;
        p.speed = 1.45 + r() * 0.75;
    }
}

function _scatterPigeons(sim) {
    if (!sim || !sim.pigeons) return;
    for (var i = 0; i < sim.pigeons.length; i++) {
        var pg = sim.pigeons[i];
        pg.fly = true;
        pg.vx = (i & 1 ? 1.1 : -1.1) + i * 0.2;
        pg.vy = -1.4 - i * 0.25;
    }
}

// Organic circular Bayer-dithered glow (zero rectangular bounding-box clips!)
function _radialGlow(surf, cx, cy, rad, col, maxAlpha) {
    var r2 = rad * rad;
    var x0 = Math.max(0, Math.floor(cx - rad));
    var x1 = Math.min(surf.w - 1, Math.ceil(cx + rad));
    var y0 = Math.max(0, Math.floor(cy - rad));
    var y1 = Math.min(surf.h - 1, Math.ceil(cy + rad));
    for (var py = y0; py <= y1; py++) {
        var dy = py - cy;
        for (var px = x0; px <= x1; px++) {
            var dx = px - cx;
            var d2 = dx * dx + dy * dy;
            if (d2 > r2) continue;
            var str = (1 - Math.sqrt(d2) / rad) * maxAlpha;
            if (Sp.BAYER4[((py & 3) << 2) | (px & 3)] < str * 16) {
                surf.px(px, py, col);
            }
        }
    }
}

function getWindowOverride(state) {
    if (!state.active) return null;
    var id = state.active.id;
    if (id === "power_cut") {
        return { mode: "power_cut", cutRows: state.active.data.cutRows, candleIds: state.active.data.candleIds };
    }
    if (id === "transformer_blowout") {
        return { mode: "lock", cutRows: state.active.data.cutRows };
    }
    if (id === "react_lock") {
        return { mode: "lock", cutRows: state.active.data.cutRows };
    }
    if (id === "react_unlock") {
        return { mode: "lock", cutRows: state.active.data.cutRows };
    }
    if (id === "blackout_vigil") {
        return { mode: "candle" };
    }
    return null;
}

function areSignsDead(state, tick) {
    if (!state.active) return false;
    var id = state.active.id;
    if (id === "power_cut" && state.active.age > 8 && state.active.age < 96) return true;
    if (id === "transformer_blowout" && state.active.age < 84) return (tick % 7) !== 0;
    if (id === "earthquake" && state.active.age < 108) return (tick % 3) === 0;
    if (id === "react_lock" && state.active.age > 10) return true;
    if (id === "blackout_vigil") return true;
    if (id === "react_unlock" && state.active.age < 24) return (tick & 2) === 0;
    return false;
}

function drawEventBack(surf, city, state, tick) {
    var ev = state.active;
    if (!ev) return;
    var d = ev.data;
    var age = ev.age;

    if (ev.id === "react_overview") {
        // Giant stepped Bayer searchlight sweeping back and forth across the sky!
        var ang = Math.sin(age * 0.085) * 0.62;
        surf.searchlight(Math.round(city.w * 0.5), city.roof1 + 2, ang, Math.round(city.roof1 + 36), 0.22, Sp.P.FLAME, 0.78);
        surf.searchlight(Math.round(city.w * 0.22), city.roof0 + 2, -ang * 0.8 + 0.18, Math.round(city.roof0 + 24), 0.15, Sp.P.EMBER, 0.55);
    } else if (ev.id === "react_launcher") {
        // Subtle warm ground glow while everyone strikes a light
    } else if (ev.id === "react_settings") {
        // Corrugated steel bodega shutter rattling down BEHIND sidewalk pedestrians
        var bkS = city.bodega;
        var maxHS = city.sidewalkY - (city.bodegaAwY + 6);
        var curHS = Math.round(maxHS * d.shutterT);
        if (curHS > 0) {
            var jitterS = (d.shutterT > 0.05 && d.shutterT < 0.98) ? (tick & 1) : 0;
            surf.rect(bkS.x, city.bodegaAwY + 6, bkS.w, curHS, Sp.P.CHAR3);
            for (var syS = city.bodegaAwY + 7 + jitterS; syS < city.bodegaAwY + 6 + curHS; syS += 3) {
                surf.rect(bkS.x, syS, bkS.w, 1, Sp.P.INK);
                surf.rect(bkS.x + 1, syS - 1, bkS.w - 2, 1, Sp.P.SMOKE);
            }
            surf.rect(bkS.x, city.bodegaAwY + 6 + curHS - 2, bkS.w, 2, Sp.P.ASH);
            surf.rect(bkS.x, city.bodegaAwY + 6 + curHS, bkS.w, 1, Sp.P.INK);
        }
    } else if (ev.id === "neon_spell") {
        var shownLen = Math.min(d.word.length, Math.max(1, Math.floor(age / 12) + 1));
        var partial = d.word.slice(0, shownLen);
        var s = city.signs.roof;
        // Big glowing Bayer halo behind rooftop billboard!
        surf.lightCone(s.x + Math.floor(s.w / 2), s.y - 12, s.w + 4, s.w + 28, 34, (age & 2) ? Sp.P.EMBER : Sp.P.BLOOD, 0.42, true);
        surf.rect(s.x, s.y, s.w, s.h, Sp.P.CHAR0);
        var tw = partial.length * 4 - 1;
        surf.text(partial, s.x + Math.floor((s.w - tw) / 2), s.y + Math.floor((s.h - 5) / 2), (age % 4 < 2) ? Sp.P.HOT : Sp.P.FLAME, 1, -1, 1);
    } else if (ev.id === "power_cut" && d.sweepY > 0) {
        // Dramatic sweeping ink blackout band + electric ember breaker spark line!
        surf.ditherMask(0, city.roof1, city.w, Math.max(0, d.sweepY - city.roof1), Sp.P.INK, 0.35);
        surf.rect(0, d.sweepY, city.w, 2, Sp.P.EMBER);
        surf.ditherMask(0, d.sweepY, city.w, 2, Sp.P.HOT, 0.5);
    } else if (ev.id === "blackout_vigil") {
        surf.ditherMask(0, 0, city.w, city.shopTopY, Sp.P.INK, 0.32);
    } else if (ev.id === "bodega_open_flash") {
        var b = city.bodega;
        if ((tick & 3) < 2) {
            surf.lightCone(b.x + Math.floor(b.w / 2), city.shopTopY, b.w, b.w + 30, 52, Sp.P.FLAME, 0.45, true);
            surf.rect(b.x + 1, b.y + 2, b.w - 2, 6, Sp.P.FLAME);
            surf.text("DELI", b.x + Math.floor((b.w - 15) / 2), b.y + 2, Sp.P.HOT, 1, -1, 1);
        }
    } else if (ev.id === "laundromat_rush") {
        surf.lightCone(city.laundry.x + 18, city.shopTopY + 6, 16, 44, 42, Sp.P.EMBER, 0.38, true);
        for (var di = 0; di < city.drums.length; di++) {
            var dr = city.drums[di];
            var shake = ((tick + di) & 1) ? 1 : 0;
            surf.rect(dr.cx - 2 + shake, dr.cy - 2, 5, 4, Sp.P.EMBER);
            surf.px(dr.cx + shake, dr.cy, ((tick + di) & 2) ? Sp.P.HOT : Sp.P.CORE);
        }
    } else if (ev.id === "arcade_glow") {
        var a = city.arcadeSpot;
        var sc = (tick % 6 < 2) ? Sp.P.HOT : ((tick % 6 < 4) ? Sp.P.CORE : Sp.P.FLAME);
        surf.rect(a.x, a.y, a.w, a.h, Sp.P.CHAR0);
        surf.rect(a.x, a.y, a.w, 2, Sp.P.EMBER);
        surf.rect(a.x + 1, a.y + 3, a.w - 2, 4, sc);
        surf.lightCone(a.x, a.y + 2, 4, 28, 30, Sp.P.FLAME, 0.45, true);
    } else if (ev.id === "rooftop_party") {
        var b0 = city.buildings[0];
        var b1 = city.buildings[1];
        var b2 = city.buildings[2];
        // Warm dance glow wash over left terrace garden & right roof!
        surf.lightCone(b0.x + Math.floor(b0.w / 2), city.roof0 - 20, 10, b0.w + 8, 28, (tick & 2) ? Sp.P.EMBER : Sp.P.BLOOD, 0.55, true);
        surf.lightCone(b2.x + Math.floor(b2.w / 2), city.roof2 - 18, 10, b2.w + 8, 24, (tick & 2) ? Sp.P.BLOOD : Sp.P.EMBER, 0.48, true);
        // String lights draped across BOTH outer rooftops (billboard stays crisp!)
        surf.line(b0.x + 1, city.roof0 - 9, b1.x, city.roof1 - 6, Sp.P.INK);
        for (var lx = b0.x + 3; lx < b1.x - 1; lx += 4) {
            var uL = (lx - b0.x) / Math.max(1, b1.x - b0.x);
            var ly = Math.round(city.roof0 - 9 + (city.roof1 - 6 - (city.roof0 - 9)) * uL);
            surf.rect(lx, ly + 1, 2, 2, ((lx + (tick >> 1)) % 3 === 0) ? Sp.P.HOT : Sp.P.FLAME);
        }
        surf.line(b1.x + b1.w, city.roof1 - 5, b2.x + b2.w - 1, city.roof2 - 9, Sp.P.INK);
        for (var rx = b2.x + 2; rx < b2.x + b2.w - 2; rx += 4) {
            var uR = (rx - b2.x) / Math.max(1, b2.w);
            var rly = Math.round(city.roof1 - 5 + (city.roof2 - 9 - (city.roof1 - 5)) * uR);
            surf.rect(rx, rly + 1, 2, 2, ((rx + (tick >> 1)) % 3 === 0) ? Sp.P.CORE : Sp.P.EMBER);
        }
        // Bobbing party silhouettes on left setback & right roof
        for (var pi = 0; pi < 3; pi++) {
            var p0x = b0.x + 6 + pi * 8;
            var bob = ((tick >> 1) + pi) & 1;
            surf.rect(p0x, city.roof0 - 8 - bob, 3, 2, Sp.P.INK);
            surf.rect(p0x - 1, city.roof0 - 6 - bob, 5, 6, Sp.P.INK);
            var p2x = b2.x + 5 + pi * 8;
            surf.rect(p2x, city.roof2 - 8 - (1 - bob), 3, 2, Sp.P.INK);
            surf.rect(p2x - 1, city.roof2 - 6 - (1 - bob), 5, 6, Sp.P.INK);
        }
        surf.sprite(Sp.FIRE_NOTE, b0.x + 12 + ((age >> 2) % 6), city.roof0 - 15 - (age % 22), false);
        surf.sprite(Sp.FIRE_NOTE, b2.x + 10 + ((age >> 1) % 6), city.roof2 - 14 - ((age + 9) % 22), false);
    } else if (ev.id === "fireworks_roof") {
        // HUGE chunky 14-20 art px radius fire-band bursts + falling dither sparks!
        for (var fi = 0; fi < d.rockets.length; fi++) {
            var rk = d.rockets[fi];
            if (age < rk.launchAt) continue;
            if (rk.burstAt < 0) {
                surf.rect(rk.x, Math.round(rk.y), 2, 4, Sp.P.HOT);
                surf.rect(rk.x, Math.round(rk.y) + 4, 2, 4, Sp.P.FLAME);
                surf.px(rk.x, Math.round(rk.y) + 9, Sp.P.EMBER);
            } else {
                var bt = age - rk.burstAt;
                if (bt < 36) {
                    var prog = bt / 36;
                    var rad = Math.min(rk.radMax, bt * 1.15);
                    // Peak burst sky flash illumination!
                    if (bt < 12) {
                        surf.lightCone(rk.x, Math.max(0, rk.targetY - 12), 14, 54, 48, bt < 5 ? Sp.P.EMBER : Sp.P.BLOOD, 0.36, true);
                    }
                    var colOuter = bt < 6 ? Sp.P.HOT : (bt < 14 ? Sp.P.CORE : (bt < 22 ? Sp.P.FLAME : (bt < 30 ? rk.col : Sp.P.BLOOD)));
                    var rays = 16;
                    for (var ang = 0; ang < rays; ang++) {
                        var th = (ang / rays) * Math.PI * 2 + (fi * 0.25);
                        var px = Math.round(rk.x + Math.cos(th) * rad);
                        var py = Math.round(rk.targetY + Math.sin(th) * rad + bt * bt * 0.018);
                        // Chunky 2x2 head sparks!
                        surf.rect(px, py, bt < 18 ? 2 : 1, bt < 18 ? 2 : 1, colOuter);
                        // Secondary trailing ring
                        var px2 = Math.round(rk.x + Math.cos(th) * rad * 0.62);
                        var py2 = Math.round(rk.targetY + Math.sin(th) * rad * 0.62 + bt * bt * 0.012);
                        surf.px(px2, py2, bt < 16 ? Sp.P.HOT : Sp.P.CORE);
                        if (bt > 8 && prog < 0.92 && (ang & 1) === 0) {
                            // Falling Bayer trail spark
                            var px3 = Math.round(rk.x + Math.cos(th) * rad * 0.35);
                            var py3 = Math.round(rk.targetY + Math.sin(th) * rad * 0.35 + bt * 0.45);
                            surf.px(px3, py3, Sp.P.EMBER);
                        }
                    }
                }
            }
        }
    } else if (ev.id === "kite_tower") {
        var wt = city.waterTowerTop;
        var sw = Math.round(Math.sin(age * 0.45) * 2.0);
        surf.sprite(Sp.KITE_PROP, wt.x + 2 + sw, wt.y - 10, false);
        for (var ti = 0; ti < 10; ti++) {
            surf.px(wt.x + 6 + sw + ((ti + (age >> 1)) & 1), wt.y - 1 + ti, ti % 2 === 0 ? Sp.P.BONE2 : Sp.P.EMBER);
        }
    } else if (ev.id === "sky_shoot") {
        for (var si = 0; si < d.trail.length; si++) {
            var pt = d.trail[si];
            var col = si > d.trail.length - 4 ? Sp.P.HOT : (si > d.trail.length - 8 ? Sp.P.CORE : Sp.P.FLAME);
            surf.rect(Math.round(pt.x), Math.round(pt.y), si > d.trail.length - 5 ? 2 : 1, 2, col);
        }
        surf.rect(Math.round(d.x), Math.round(d.y), 3, 2, Sp.P.HOT);
    } else if (ev.id === "chimney_fire") {
        var ch = city.roofChimney;
        // Pulsing firelight sky glow across right skyline!
        surf.lightCone(ch.x + 4, Math.max(0, ch.y - 26), 16, 62, 58, (tick & 2) ? Sp.P.EMBER : Sp.P.BLOOD, 0.42, true);
        surf.drawFire(ch.x + 4, ch.y + 1, 16, 30, tick, 1.0);
    } else if (ev.id === "bakery_morning") {
        var bk = city.bodega;
        var openH = Math.round(d.shutterOpen * 18);
        surf.rect(bk.x + 2, bk.y + 16, bk.w - 4, openH, Sp.P.CORE);
        surf.rect(bk.x + 2, bk.y + 16 + openH, bk.w - 4, Math.max(0, 18 - openH), Sp.P.CHAR3);
        surf.lightCone(bk.x + Math.floor(bk.w / 2), city.sidewalkY - 12, 14, 42, 26, Sp.P.FLAME, 0.42, true);
    } else if ((ev.id === "hacker_typing" || ev.id === "code_wall") && d.win) {
        // Bold light spill onto surrounding facade brick!
        var hw = d.win;
        surf.lightCone(hw.x + Math.floor(hw.w / 2), hw.y + hw.h, hw.w + 4, hw.w + 26, 26, ev.id === "hacker_typing" ? Sp.P.EMBER : Sp.P.FLAME, 0.42, true);
    } else if (ev.id === "window_argument" && d.win) {
        var aw = d.win;
        surf.lightCone(aw.x + Math.floor(aw.w / 2), aw.y + aw.h, aw.w + 4, aw.w + 24, 24, Sp.P.BLOOD, 0.46, true);
    } else if (ev.id === "building_blast") {
        // Organic radial firelight glow (zero rectangular clip!) + jagged blown-out brick breach
        var bx = d.bx, by = d.by, bw = d.bw, bh = d.bh;
        _radialGlow(surf, bx, by - 4, 38, (tick & 2) ? Sp.P.EMBER : Sp.P.BLOOD, 0.56);
        // Jagged stair-stepped blast crater + broken masonry teeth
        var hw = Math.floor(bw / 2), hh = Math.floor(bh / 2);
        surf.rect(bx - hw + 2, by - hh, bw - 4, bh, Sp.P.INK);
        surf.rect(bx - hw, by - hh + 4, bw, bh - 8, Sp.P.INK);
        surf.rect(bx - hw + 4, by - hh - 3, bw - 8, bh + 5, Sp.P.CHAR0);
        // Exposed broken brick edges (ash/char3/coal scorch rim)
        for (var jx = -hw; jx <= hw; jx += 3) {
            var jit = ((jx * 7) & 3) - 1;
            surf.px(bx + jx, by - hh + jit, Sp.P.ASH);
            surf.px(bx + jx, by + hh - jit, Sp.P.CHAR3);
            surf.px(bx + jx + 1, by - hh + jit - 1, Sp.P.COAL);
        }
        // Multi-tongue roaring inferno erupting out of the blown floor!
        surf.drawFire(bx, by + hh, bw + 4, 34, tick, 1.0);
        surf.drawFire(bx - 7, by + 4, 10, 24, tick + 5, 0.95);
        surf.drawFire(bx + 7, by + 4, 10, 24, tick + 11, 0.95);
        // Initial blinding white-hot detonation flash + expanding shockwave ring!
        if (age < 14) {
            var rad = 6 + age * 2.4;
            var rCol = age < 4 ? Sp.P.HOT : (age < 8 ? Sp.P.CORE : (age < 11 ? Sp.P.FLAME : Sp.P.EMBER));
            if (age < 6) {
                _radialGlow(surf, bx, by, 18, age < 3 ? Sp.P.HOT : Sp.P.CORE, 0.95);
            }
            for (var sra = 0; sra < 24; sra++) {
                var sth = (sra / 24) * Math.PI * 2;
                var rx = Math.round(bx + Math.cos(sth) * rad);
                var ry = Math.round(by + Math.sin(sth) * rad);
                surf.rect(rx, ry, 2, 2, rCol);
            }
        }
    } else if (ev.id === "earthquake") {
        // High-contrast jagged seismic cracks with exposed ash/bone2 mortar highlights!
        for (var cki = 0; cki < d.cracks.length; cki++) {
            var ck = d.cracks[cki];
            var cx = ck.x, cy = ck.y;
            for (var cs = 0; cs < ck.len; cs++) {
                surf.rect(cx, cy, 2, 1, Sp.P.INK);
                surf.px(cx + 2, cy, Sp.P.ASH);
                if (cs % 3 === 0) surf.px(cx - 1, cy, Sp.P.BONE2);
                if (cs % 4 === 0) cx += ck.dir;
                else if (cs % 7 === 0) cx -= ck.dir;
                cy += 1;
            }
        }
        // Billowing circular dust puffs along the sidewalk (no flat rectangular band!)
        for (var dci = 0; dci < 4; dci++) {
            var dcx = Math.round(city.w * (0.14 + dci * 0.24) + Math.sin(age * 0.2 + dci) * 3);
            _radialGlow(surf, dcx, city.sidewalkY - 4 - (dci & 1) * 4, 15 + (dci & 1) * 4, Sp.P.SMOKE, 0.42);
        }
    } else if (ev.id === "roof_collapse_fire") {
        var rb = d.bld;
        var rcx = rb.x + Math.floor(rb.w / 2);
        // Organic circular inferno glow in sky + jagged collapsed roofline (zero flat boxes!)
        _radialGlow(surf, rcx, rb.y - 6, Math.round(rb.w * 0.95), (tick & 2) ? Sp.P.FLAME : Sp.P.EMBER, 0.56);
        _radialGlow(surf, rcx, rb.y - 14, Math.round(rb.w * 1.25), Sp.P.BLOOD, 0.36);
        // Jagged collapsed parapet breach
        for (var rx0 = rb.x + 1; rx0 < rb.x + rb.w - 1; rx0 += 3) {
            var depth = 5 + ((rx0 * 5) % 9);
            surf.rect(rx0, rb.y, 3, depth, Sp.P.INK);
            surf.px(rx0, rb.y + depth, Sp.P.CHAR3);
            surf.px(rx0 + 1, rb.y + depth - 1, Sp.P.COAL);
        }
        surf.drawFire(rb.x + 8, rb.y + 6, 16, 32, tick, 1.0);
        surf.drawFire(rb.x + rb.w - 8, rb.y + 6, 16, 30, tick + 7, 1.0);
        surf.drawFire(rcx, rb.y + 4, 20, 38, tick + 13, 1.0);
    } else if (ev.id === "transformer_blowout") {
        // Blinding radial arc-flash bursts + jagged electrical lightning bolts!
        if (age < 14 || (age < 72 && (age % 14) < 6)) {
            _radialGlow(surf, d.tx, d.ty, 30, (tick & 1) ? Sp.P.HOT : Sp.P.CORE, 0.65);
            surf.rect(d.tx - 2, d.ty - 2, 5, 5, Sp.P.HOT);
            // Twin jagged 1px electric arc bolts crackling off the transformer head
            for (var bolt = 0; bolt < 2; bolt++) {
                var bx0 = d.tx, by0 = d.ty;
                var bdir = bolt === 0 ? -1 : 1;
                for (var bs = 0; bs < 10; bs++) {
                    var nx = bx0 + bdir * (1 + ((bs + tick) & 1));
                    var ny = by0 + ((bs % 2 === 0) ? 1 : -1) + (bolt === 0 ? -1 : 1);
                    surf.line(bx0, by0, nx, ny, bs < 5 ? Sp.P.HOT : Sp.P.CORE);
                    bx0 = nx; by0 = ny;
                }
            }
        }
        surf.drawFire(d.tx + 1, d.ty + 2, 8, 12, tick, 0.85);
    } else if (ev.id === "meteor_impact") {
        if (d.hitAt < 0) {
            for (var mti = 0; mti < d.trail.length; mti++) {
                var mp = d.trail[mti];
                var mCol = mti > d.trail.length - 4 ? Sp.P.HOT : (mti > d.trail.length - 8 ? Sp.P.CORE : Sp.P.EMBER);
                surf.rect(Math.round(mp.x), Math.round(mp.y), mti > d.trail.length - 5 ? 3 : 2, 2, mCol);
            }
            surf.rect(Math.round(d.x) - 2, Math.round(d.y) - 2, 5, 5, Sp.P.HOT);
            _radialGlow(surf, Math.round(d.x), Math.round(d.y), 18, Sp.P.FLAME, 0.50);
        } else {
            var mbt = age - d.hitAt;
            var tx = d.targetX, ty = d.targetY;
            if (mbt < 12) {
                _radialGlow(surf, tx, ty, 34, mbt < 5 ? Sp.P.HOT : Sp.P.FLAME, 0.68);
                var mrad = 6 + mbt * 2.5;
                for (var ma = 0; ma < 20; ma++) {
                    var mth = (ma / 20) * Math.PI * 2;
                    surf.rect(Math.round(tx + Math.cos(mth) * mrad), Math.round(ty + Math.sin(mth) * mrad), 2, 2, mbt < 6 ? Sp.P.HOT : Sp.P.CORE);
                }
            }
            // Broken burning water tower + splashing waterfall breaking over fire escapes & awning!
            _radialGlow(surf, tx, ty, 24, Sp.P.EMBER, 0.45);
            surf.drawFire(tx, ty + 4, 18, 28, tick, 1.0);
            for (var wy = ty + 8; wy < city.sidewalkY; wy += 4) {
                var spread = ((wy + tick * 2) % 3) - 1;
                surf.rect(tx - 1 + spread, wy, 2, 3, ((wy + tick) % 2 === 0) ? Sp.P.BONE : Sp.P.ASH);
                // Splash spray bursts at fire escape landings & bodega awning
                if (Math.abs(wy - city.bodegaAwY) < 6 || (wy % 28 < 4)) {
                    surf.px(tx - 4 - (tick & 1), wy, Sp.P.BONE);
                    surf.px(tx + 3 + (tick & 1), wy - 1, Sp.P.ASH);
                    surf.px(tx - 2, wy - 2, Sp.P.BONE2);
                }
            }
            // Splashing puddle on sidewalk
            surf.rect(tx - 7, city.sidewalkY - 1, 14, 2, Sp.P.ASH);
            surf.rect(tx - 5, city.sidewalkY - 2, 10, 1, (tick & 1) ? Sp.P.BONE : Sp.P.BONE2);
            surf.px(tx - 6, city.sidewalkY - 3 - (tick & 1), Sp.P.BONE);
            surf.px(tx + 5, city.sidewalkY - 3 - ((tick + 1) & 1), Sp.P.BONE);
        }
    } else if (ev.id === "helicopter_sweep") {
        // Tapered angled searchlight beam + bright ground hotspot!
        var hx = Math.round(d.hx), hy = Math.round(d.hy);
        var sweepAng = Math.sin(age * 0.11) * 0.36;
        surf.searchlight(hx + 10, hy + 7, sweepAng + Math.PI, Math.min(185, city.h - hy), 0.22, Sp.P.CORE, 0.44);
        var spotX = Math.round(hx + 10 + Math.sin(sweepAng) * 140);
        var spotY = Math.min(city.roadY + 4, hy + 150);
        _radialGlow(surf, spotX, spotY, 18, Sp.P.HOT, 0.50);
    }
}

function drawEventFront(surf, city, state, tick) {
    var ev = state.active;
    if (!ev) return;
    var d = ev.data;
    var age = ev.age;

    if (ev.id === "react_settings" || ev.id === "react_launcher") {
        // Drawn in drawEventBack so shutter sits behind sidewalk pedestrians
    } else if (ev.id === "fire_escape_cookout") {
        surf.rect(d.x, d.y - 4, 6, 4, Sp.P.CHAR0);
        surf.drawFire(d.x + 3, d.y - 4, 8, 12, tick, 1.0);
        surf.lightCone(d.x + 3, d.y - 20, 8, 30, 26, Sp.P.EMBER, 0.42, true);
        surf.sprite(Sp.PED_TYPES[3].idle, d.x - 8, d.y - 12, false);
        surf.sprite(Sp.PED_TYPES[2].idle, d.x + 8, d.y - 12, true);
    } else if (ev.id === "chimney_fire") {
        var crewX = Math.max(8, city.buildings[1].x + Math.floor(city.buildings[1].w * 0.55));
        surf.sprite(Sp.PED_TYPES[3].idle, crewX, city.sidewalkY - 11, false);
        surf.sprite(Sp.PED_TYPES[3].idle, crewX + 10, city.sidewalkY - 11, false);
        var ch = city.roofChimney;
        // Double arching diagonal water-hose streams from street crew to chimney
        for (var stream = 0; stream < 2; stream++) {
            var steps = 36;
            var sx0 = crewX + 6 + stream * 9;
            var sy0 = city.sidewalkY - 7;
            var tx0 = ch.x + 4 + stream;
            var ty0 = ch.y - 4;
            for (var hi = 0; hi <= steps; hi++) {
                var u = hi / steps;
                var arc = Math.sin(u * Math.PI) * (18 + stream * 6);
                var hx = Math.round(sx0 + (tx0 - sx0) * u - arc * 0.35);
                var hy = Math.round(sy0 + (ty0 - sy0) * u - arc);
                surf.rect(hx, hy, ((hi + tick) % 2 === 0) ? 2 : 1, 1, ((hi + tick) % 2 === 0) ? Sp.P.BONE : Sp.P.ASH);
            }
        }
        // Big pulsing rig strobe wash across street!
        if ((tick & 3) < 2) {
            surf.lightCone(crewX + 8, city.sidewalkY - 8, 12, 56, 28, Sp.P.EMBER, 0.45, true);
        }
    } else if (ev.id === "couch_moveout") {
        var cx = d.x;
        var cy = Math.round(d.y);
        surf.line(cx + 2, city.roof1 + 2, cx + 2, cy, Sp.P.BONE);
        surf.line(cx + 15, city.roof1 + 2, cx + 15, cy, Sp.P.BONE);
        surf.lightCone(cx + 9, city.roof1 + 2, 16, 40, Math.max(12, cy - city.roof1), Sp.P.COAL, 0.25, true);
        surf.sprite(Sp.COUCH_PROP, cx, cy, false);
        surf.rect(cx + 1, city.roof1 - 7, 4, 7, Sp.P.INK);
        surf.rect(cx + 13, city.roof1 - 7, 4, 7, Sp.P.INK);
        surf.sprite(Sp.PED_TYPES[4].idle, cx + 5, city.sidewalkY - 10, false);
    } else if (ev.id === "pizza_scooter") {
        var sx = Math.round(d.x);
        var sy = city.roadY + 2;
        surf.lightCone(sx + 13, sy + 4, 4, 24, 12, Sp.P.CORE, 0.48, true);
        surf.sprite(Sp.PIZZA_SCOOTER, sx, sy, false);
        if (d.wait > 0 && d.wait < 20 && (tick & 3) < 2) surf.rect(sx + 8, sy - 4, 3, 2, Sp.P.CORE);
    } else if (ev.id === "ambulance_pass") {
        var ax = Math.round(d.x);
        var ay = city.roadY;
        var flash = ((tick >> 1) & 1) === 0;
        surf.lightCone(ax + 12, ay - 24, 16, 84, 46, flash ? Sp.P.EMBER : Sp.P.HOT, 0.46, true);
        surf.sprite(Sp.AMBULANCE, ax, ay, false);
        surf.rect(ax + 8, ay - 1, 3, 2, flash ? Sp.P.HOT : Sp.P.EMBER);
        surf.rect(ax + 11, ay - 1, 3, 2, flash ? Sp.P.EMBER : Sp.P.HOT);
    } else if (ev.id === "street_sweeper") {
        var wx = Math.round(d.x);
        var wy = city.roadY + 1;
        surf.lightCone(wx + 8, wy - 6, 6, 30, 18, Sp.P.FLAME, 0.36, true);
        surf.sprite(Sp.STREET_SWEEPER, wx, wy, true);
        if (tick & 1) { surf.px(wx + 12, wy + 8, Sp.P.BONE); surf.px(wx + 14, wy + 7, Sp.P.ASH); }
    } else if (ev.id === "garbage_truck") {
        var gx = Math.round(d.x);
        var gy = city.roadY + 1;
        surf.lightCone(gx + 20, gy - 8, 8, 38, 22, Sp.P.FLAME, 0.36, true);
        surf.sprite(Sp.GARBAGE_TRUCK, gx, gy, false);
        if (d.wait > 0 && ((tick >> 1) & 1)) surf.rect(gx + 20, gy - 2, 3, 2, Sp.P.HOT);
    } else if (ev.id === "bus_departure") {
        var bx = Math.round(d.busX);
        surf.lightCone(bx + 36, city.roadY - 6, 8, 34, 20, Sp.P.CORE, 0.38, true);
        surf.sprite(Sp.CITY_BUS, bx, city.roadY + 1, false);
    } else if (ev.id === "marching_band") {
        for (var mi = 0; mi < 3; mi++) {
            var mx = Math.round(d.x) + mi * 11;
            var pdef = Sp.PED_TYPES[(mi + 2) % Sp.PED_TYPES.length];
            surf.sprite(pdef.walk[(tick >> 1) & 3], mx, city.sidewalkY - pdef.h + 4, false);
            surf.rect(mx + 6, city.sidewalkY - 8, 4, 2, Sp.P.CORE);
            if ((tick + mi * 4) % 8 < 4) surf.sprite(Sp.FIRE_NOTE, mx + 4, city.sidewalkY - 18 - ((tick + mi * 3) % 7), false);
        }
    } else if (ev.id === "bodega_queue") {
        for (var qi = 0; qi < d.count; qi++) {
            var qx = city.bodega.x + 1 + qi * 7;
            var qdef = Sp.PED_TYPES[(qi + 1) % Sp.PED_TYPES.length];
            var qy = city.sidewalkY + 4 - qdef.h + 1;
            var shift = ((tick + qi * 7) % 24 < 3) ? 1 : 0;
            surf.sprite(qdef.idle, qx + shift, qy, true);
        }
    } else if (ev.id === "traffic_jam") {
        var cars = [
            { x: 2, spr: Sp.CAR_SEDAN, flip: false },
            { x: Math.round(city.w * 0.30), spr: Sp.CAR_TAXI, flip: false },
            { x: Math.round(city.w * 0.60), spr: Sp.CAR_SEDAN, flip: false }
        ];
        for (var ci = 0; ci < cars.length; ci++) {
            var c = cars[ci];
            surf.rect(c.x + 1, city.roadY + 12, 18, 1, Sp.P.INK);
            surf.sprite(c.spr, c.x, city.roadY + 3, c.flip);
            if ((tick + ci * 4) % 8 < 3) {
                surf.rect(c.x + 9, city.roadY, 3, 2, Sp.P.HOT);
                surf.px(c.x + 12, city.roadY - 1, Sp.P.FLAME);
            }
        }
    } else if (ev.id === "parking_fight") {
        surf.sprite(Sp.CAR_SEDAN, d.carAX, city.roadY + 4, false);
        surf.sprite(Sp.CAR_TAXI, d.carBX, city.roadY + 3, true);
        var wave = (tick >> 1) & 1;
        surf.sprite(Sp.PED_TYPES[4].idle, d.carAX + 22, city.roadY, false);
        surf.sprite(Sp.PED_TYPES[1].idle, d.carBX - 9, city.roadY, true);
        surf.rect(d.carAX + 27, city.roadY + (wave ? -2 : 0), 2, 2, Sp.P.HOT);
        surf.rect(d.carBX - 11, city.roadY + (wave ? 0 : -2), 2, 2, Sp.P.FLAME);
    } else if (ev.id === "sidewalk_sweep") {
        var swX = Math.round(city.w * 0.42 + Math.sin(age * 0.08) * 16);
        surf.sprite(Sp.PED_TYPES[3].idle, swX, city.sidewalkY - 8, Math.cos(age * 0.08) < 0);
        surf.line(swX + 5, city.sidewalkY - 4, swX + 9, city.sidewalkY + 3, Sp.P.BONE2);
        if ((tick & 3) < 2) { surf.rect(swX + 9, city.sidewalkY + 1, 3, 2, Sp.P.ASH); }
    } else if (ev.id === "curb_sitter") {
        var csX = Math.round(city.w * 0.36);
        surf.rect(csX, city.sidewalkY, 4, 4, Sp.P.BONE2);
        surf.rect(csX - 1, city.sidewalkY + 4, 6, 5, Sp.P.CHAR3);
        surf.rect(csX, city.sidewalkY + 9, 5, 2, Sp.P.INK);
        surf.rect(csX + 4, city.sidewalkY + 3, 2, 1, (tick & 4) ? Sp.P.HOT : Sp.P.EMBER);
    } else if (ev.id === "lamp_buzz") {
        var on = (tick % 5 !== 0 && tick % 7 !== 0);
        for (var lbi = 0; lbi < city.lamps.length; lbi++) {
            var lp = city.lamps[lbi];
            if (on) {
                surf.lightCone(lp.lampX + 1, lp.lampY + 4, 6, 38, 48, Sp.P.FLAME, 0.48, true);
                surf.rect(lp.lampX, lp.lampY + 2, 2, 2, Sp.P.HOT);
            } else {
                surf.rect(lp.lampX, lp.lampY + 2, 2, 2, Sp.P.COAL);
            }
        }
    } else if (ev.id === "busstop_paper") {
        var bx0 = city.busStop.x + 1;
        var by0 = city.sidewalkY - 11;
        surf.rect(bx0, by0 + 1, 8, 6, Sp.P.BONE);
        surf.rect(bx0 + 3, by0 + 1, 1, 6, Sp.P.ASH);
        surf.rect(bx0 + 1, by0 + 2, 1, 3, Sp.P.CHAR3);
        surf.rect(bx0 + 5, by0 + 2, 2, 3, Sp.P.CHAR3);
        surf.rect(bx0, by0 + 7, 8, 1, Sp.P.INK);
    } else if (ev.id === "busker_music") {
        var mx0 = city.laundry.x + 16;
        var my0 = city.sidewalkY - 9;
        surf.lightCone(mx0 + 3, my0 - 8, 8, 30, 26, Sp.P.EMBER, 0.34, true);
        surf.sprite(Sp.PED_TYPES[1].idle, mx0, my0, false);
        surf.rect(mx0 + 2, my0 + 6, 5, 2, Sp.P.FLAME);
        surf.px(mx0 + 7, my0 + 5, Sp.P.BONE);
        for (var ni = 0; ni < 3; ni++) {
            var nt = (age + ni * 10) % 28;
            surf.sprite(Sp.FIRE_NOTE, mx0 + 3 + (ni * 5) + ((nt >> 2) & 1), my0 - 4 - nt, false);
        }
    } else if (ev.id === "cat_flowerpot") {
        if (!d.landed) surf.sprite(Sp.FLOWER_POT, Math.round(d.x), Math.round(d.y), false);
        else {
            var fx = Math.round(d.x), fy = city.sidewalkY + 4;
            surf.rect(fx - 2, fy - 1, 2, 2, Sp.P.EMBER);
            surf.rect(fx + 1, fy, 3, 1, Sp.P.BLOOD);
            surf.px(fx + 4, fy - 1, Sp.P.EMBER);
            surf.px(fx, fy, Sp.P.SMOKE);
        }
    } else if (ev.id === "watering_plants") {
        var w = d.win;
        surf.rect(w.x + 3, w.y + w.h - 2, 2, 1, Sp.P.ASH);
        for (var di = 0; di < d.drops.length; di++) surf.rect(Math.round(d.drops[di].x), Math.round(d.drops[di].y), 1, 2, Sp.P.BONE2);
    } else if (ev.id === "dog_chases_pigeon") {
        surf.sprite(Sp.DOG_FRAMES[tick & 1], Math.round(d.dogX), city.sidewalkY - 2, false);
    } else if (ev.id === "rain_shower") {
        // Darken sky slightly with ordered Bayer mask so bright rain pops hard!
        surf.ditherMask(0, 0, city.w, city.shopTopY, Sp.P.INK, 0.25);
        // Dense diagonal 4-6 px rain streaks across ENTIRE strip!
        for (var ri = 0; ri < d.drops.length; ri++) {
            var dr = d.drops[ri];
            var rx = Math.round(dr.x);
            var ry = Math.round(dr.y);
            var rc = (ri % 4 === 0) ? Sp.P.BONE2 : ((ri % 2 === 0) ? Sp.P.ASH : Sp.P.SMOKE);
            for (var s0 = 0; s0 < dr.len; s0++) {
                surf.px(rx + Math.floor(s0 * 0.4), ry + s0, rc);
            }
        }
        // Splash ticks on bodega awning, bus roof, and sidewalk!
        for (var sp = 0; sp < 14; sp++) {
            var sx0 = ((sp * 17 + tick * 13) % (city.w - 4)) + 2;
            var sy0 = sp < 5 ? (city.bodegaAwY - 1) : (sp < 7 ? (city.busStop.y - 1) : (city.sidewalkY + 1 + (sp % 7)));
            if (sp < 5) sx0 = (sx0 % Math.max(4, city.bodega.w - 2)) + 1;
            else if (sp < 7) sx0 = city.busStop.x + (sx0 % Math.max(4, city.busStop.w - 2));
            surf.px(sx0, sy0, Sp.P.BONE2);
            surf.px(sx0 - 1, sy0 - 1, Sp.P.ASH);
            surf.px(sx0 + 1, sy0 - 1, Sp.P.ASH);
        }
        // Bold glowing horizontal puddle reflections on asphalt & curb!
        for (var pi = 0; pi < city.puddles.length; pi++) {
            var pd = city.puddles[pi];
            surf.rect(pd.x, pd.y, pd.w, pd.h, Sp.P.INK);
            for (var py = pd.y; py < pd.y + pd.h; py++) {
                var off = ((py + tick) & 1);
                surf.rect(pd.x + 1 + off, py, pd.w - 2 - off, 1, off ? pd.col : Sp.P.CHAR3);
            }
        }
        // Umbrella walker!
        var ux = (age * 0.72) % (city.w + 18) - 9;
        surf.sprite(Sp.PED_TYPES[0].walk[(tick >> 1) & 3], Math.round(ux), city.sidewalkY - 9, false);
        surf.sprite(Sp.UMBRELLA, Math.round(ux) - 3, city.sidewalkY - 14, false);
    } else if (ev.id === "building_blast") {
        // Flying burning brick & glass chunks + fire crew on the sidewalk!
        for (var dbi = 0; dbi < d.debris.length; dbi++) {
            var db = d.debris[dbi];
            var col = db.hot ? ((tick + dbi) & 1 ? Sp.P.HOT : Sp.P.EMBER) : Sp.P.CHAR3;
            surf.rect(Math.round(db.x), Math.round(db.y), db.sz, db.sz, col);
        }
        if (age > 28) {
            var fx = Math.max(6, Math.min(city.w - 20, d.bx - 10));
            surf.sprite(Sp.PED_TYPES[3].idle, fx, city.sidewalkY - 11, false);
            surf.sprite(Sp.PED_TYPES[3].idle, fx + 10, city.sidewalkY - 11, true);
            if ((tick & 3) < 2) surf.lightCone(fx + 6, city.sidewalkY - 6, 10, 48, 22, Sp.P.EMBER, 0.40, true);
        }
    } else if (ev.id === "car_explosion") {
        var cx = Math.round(d.carX);
        var cy = city.roadY + 3;
        if (d.boomAt < 0) {
            // Sputtering car before detonation (flashing hot engine hood)
            surf.sprite(d.isTaxi ? Sp.CAR_TAXI : Sp.CAR_SEDAN, cx, cy, false);
            if ((tick & 1) === 0) surf.rect(cx + 13, cy + 1, 4, 3, Sp.P.HOT);
        } else {
            var bt = age - d.boomAt;
            // Big organic radial firelight wash across lower street & storefronts!
            _radialGlow(surf, cx + 10, cy - 6, 40, (tick & 2) ? Sp.P.FLAME : Sp.P.EMBER, 0.58);
            // Glowing burning oil/ember puddle under the wreck
            surf.rect(cx - 4, cy + 9, 28, 3, Sp.P.COAL);
            surf.rect(cx - 1, cy + 10, 22, 1, (tick & 1) ? Sp.P.EMBER : Sp.P.BLOOD);
            // Scorched twisted car hulk on asphalt
            surf.rect(cx, cy + 3, 20, 6, Sp.P.INK);
            surf.rect(cx + 2, cy + 2, 16, 5, Sp.P.CHAR0);
            surf.rect(cx + 4, cy, 9, 3, Sp.P.CHAR2);
            surf.rect(cx + 2, cy + 8, 4, 3, Sp.P.CHAR0);
            surf.rect(cx + 14, cy + 8, 4, 3, Sp.P.CHAR0);
            // Towering fireball / continuous roaring car blaze from hood + cabin!
            surf.drawFire(cx + 10, cy + 4, 24, bt < 18 ? 42 : 32, tick, 1.0);
            surf.drawFire(cx + 4, cy + 4, 12, 22, tick + 7, 0.9);
            if (bt < 12) {
                _radialGlow(surf, cx + 10, cy - 8, 12 + bt * 2.0, bt < 5 ? Sp.P.HOT : Sp.P.CORE, 0.85);
            }
            // Flying sparks & charred wreckage chunks
            for (var cdi = 0; cdi < d.debris.length; cdi++) {
                var cd = d.debris[cdi];
                var ccol = cd.hot ? ((tick + cdi) & 1 ? Sp.P.HOT : Sp.P.FLAME) : Sp.P.CHAR2;
                surf.rect(Math.round(cd.x), Math.round(cd.y), cd.sz, cd.sz, ccol);
            }
        }
    } else if (ev.id === "earthquake") {
        // Raining rubble chunks & dust puffs hitting awning and street!
        for (var rbi = 0; rbi < d.rubble.length; rbi++) {
            var rb = d.rubble[rbi];
            surf.rect(Math.round(rb.x), Math.round(rb.y), rb.sz, rb.sz, (rbi % 3 === 0) ? Sp.P.BONE2 : ((rbi % 2 === 0) ? Sp.P.ASH : Sp.P.CHAR3));
        }
        // Cracked asphalt fissure along the road
        surf.line(6, city.roadY + 6, Math.round(city.w * 0.45), city.roadY + 10, Sp.P.INK);
        surf.line(Math.round(city.w * 0.45), city.roadY + 10, city.w - 8, city.roadY + 5, Sp.P.INK);
    } else if (ev.id === "gas_main_rupture") {
        // Massive 44-art-px vertical gas jet erupting through a cracked asphalt vent!
        _radialGlow(surf, d.gx, d.gy - 16, 36, (tick & 2) ? Sp.P.FLAME : Sp.P.EMBER, 0.56);
        surf.rect(d.gx - 7, d.gy, 14, 3, Sp.P.INK);
        surf.line(d.gx - 10, d.gy + 2, d.gx - 5, d.gy + 1, Sp.P.CHAR3);
        surf.line(d.gx + 5, d.gy + 1, d.gx + 11, d.gy + 3, Sp.P.CHAR3);
        surf.rect(d.gx - 3, d.gy, 6, 2, Sp.P.HOT);
        surf.drawFire(d.gx, d.gy, 16, 44, tick, 1.0);
        surf.rect(d.gx - 1, d.gy - 24, 3, 24, (tick & 1) ? Sp.P.HOT : Sp.P.CORE);
        for (var gsi = 0; gsi < d.sparks.length; gsi++) {
            var gs = d.sparks[gsi];
            surf.rect(Math.round(gs.x), Math.round(gs.y), 2, 1, (gsi & 1) ? Sp.P.HOT : Sp.P.FLAME);
        }
    } else if (ev.id === "roof_collapse_fire") {
        // Raining glowing embers + fire crew spraying hoses up to the burning roof
        for (var emi = 0; emi < d.embers.length; emi++) {
            var em = d.embers[emi];
            surf.px(Math.round(em.x), Math.round(em.y), ((tick + emi) & 1) ? Sp.P.CORE : Sp.P.EMBER);
        }
        var fcx = d.bld.id === 0 ? (city.buildings[1].x + 6) : (city.buildings[1].x + 10);
        surf.sprite(Sp.PED_TYPES[3].idle, fcx, city.sidewalkY - 11, d.bld.id === 0);
        var tgtX = d.bld.x + Math.floor(d.bld.w / 2);
        var tgtY = d.bld.y;
        for (var hi = 0; hi <= 32; hi++) {
            var hu = hi / 32;
            var hx = Math.round(fcx + (tgtX - fcx) * hu);
            var hy = Math.round((city.sidewalkY - 7) + (tgtY - (city.sidewalkY - 7)) * hu - Math.sin(hu * Math.PI) * 14);
            surf.rect(hx, hy, ((hi + tick) & 1) ? 2 : 1, 1, ((hi + tick) & 1) ? Sp.P.BONE : Sp.P.ASH);
        }
    } else if (ev.id === "transformer_blowout") {
        // Cascading bouncing electrical sparks!
        for (var tsi = 0; tsi < d.sparks.length; tsi++) {
            var ts = d.sparks[tsi];
            if (ts.y < city.h) {
                surf.rect(Math.round(ts.x), Math.round(ts.y), (tsi % 3 === 0) ? 2 : 1, 1, (tsi & 1) ? Sp.P.HOT : Sp.P.CORE);
            }
        }
    } else if (ev.id === "police_chase") {
        var bx = Math.round(d.banditX);
        var c1x = Math.round(d.cop1X);
        var c2x = Math.round(d.cop2X);
        var ry = city.roadY + 3;
        var fl1 = (tick & 2) === 0;
        // High-visibility alternating ember & hot strobe flashes bouncing up onto storefronts & lower floors!
        _radialGlow(surf, Math.max(8, Math.min(city.w - 8, c1x + 10)), city.shopTopY + 10, 42, fl1 ? Sp.P.EMBER : Sp.P.HOT, 0.44);
        _radialGlow(surf, Math.max(8, Math.min(city.w - 8, c2x + 10)), city.shopTopY + 14, 34, !fl1 ? Sp.P.EMBER : Sp.P.CORE, 0.36);
        // Getaway car + headlight cone + exhaust backfire pops!
        surf.lightCone(bx + 20, ry + 3, 4, 24, 12, Sp.P.CORE, 0.50, true);
        surf.sprite(Sp.CAR_SEDAN, bx, ry, false);
        if ((tick % 3) === 0) surf.rect(bx - 5, ry + 5, 5, 3, Sp.P.FLAME);
        // Two pursuing cruisers with blazing roof lightbars!
        surf.sprite(Sp.CAR_TAXI, c1x, ry, false);
        surf.rect(c1x + 6, ry - 2, 4, 2, fl1 ? Sp.P.HOT : Sp.P.EMBER);
        surf.rect(c1x + 10, ry - 2, 4, 2, fl1 ? Sp.P.EMBER : Sp.P.HOT);

        surf.sprite(Sp.CAR_SEDAN, c2x, ry + 2, false);
        surf.rect(c2x + 6, ry, 4, 2, !fl1 ? Sp.P.HOT : Sp.P.EMBER);
        surf.rect(c2x + 10, ry, 4, 2, !fl1 ? Sp.P.EMBER : Sp.P.HOT);
    } else if (ev.id === "meteor_impact") {
        for (var mdi = 0; mdi < d.debris.length; mdi++) {
            var md = d.debris[mdi];
            surf.rect(Math.round(md.x), Math.round(md.y), 2, 2, md.hot ? Sp.P.CORE : Sp.P.ASH);
        }
    } else if (ev.id === "riot_bonfire") {
        // Distinct sidewalk pallet-and-barrel bonfire in front of the DELI with organic radial glow!
        _radialGlow(surf, d.bx, d.by - 12, 34, (tick & 2) ? Sp.P.FLAME : Sp.P.EMBER, 0.54);
        // Burning oil drum + stacked wood pallet pyre base
        surf.rect(d.bx - 10, d.by - 2, 20, 4, Sp.P.CHAR3);
        surf.rect(d.bx - 9, d.by - 1, 18, 2, Sp.P.COAL);
        surf.rect(d.bx - 4, d.by - 7, 8, 7, Sp.P.CHAR0);
        surf.rect(d.bx - 3, d.by - 6, 6, 1, Sp.P.SMOKE);
        surf.rect(d.bx - 3, d.by - 3, 6, 1, Sp.P.SMOKE);
        surf.drawFire(d.bx, d.by - 5, 22, 24, tick, 1.0);
        for (var rmi = 0; rmi < d.embers.length; rmi++) {
            var rm = d.embers[rmi];
            surf.px(Math.round(rm.x), Math.round(rm.y), ((tick + rmi) & 1) ? Sp.P.HOT : Sp.P.FLAME);
        }
        // 4 silhouetted crowd figures cheering around the barrel pyre
        var offs = [-16, -10, 11, 17];
        for (var rpi = 0; rpi < offs.length; rpi++) {
            var rx = Math.max(2, Math.min(city.w - 8, d.bx + offs[rpi]));
            var hop = ((tick + rpi * 3) >> 1) & 1;
            var rdef = Sp.PED_TYPES[(rpi + 1) % Sp.PED_TYPES.length];
            surf.sprite(rdef.idle, rx - 3, d.by - rdef.h + 2 - hop, offs[rpi] > 0);
        }
    } else if (ev.id === "helicopter_sweep") {
        var hx = Math.round(d.hx), hy = Math.round(d.hy);
        // Spinning rotor blur bar
        var rotW = (tick & 1) ? 24 : 16;
        surf.rect(hx + 10 - Math.floor(rotW / 2), hy, rotW, 1, Sp.P.BONE2);
        surf.rect(hx + 10, hy + 1, 2, 2, Sp.P.ASH);
        // Helicopter fuselage + tail boom + blinking ember beacon
        surf.rect(hx + 4, hy + 3, 13, 6, Sp.P.CHAR2);
        surf.rect(hx + 5, hy + 4, 11, 4, Sp.P.CHAR3);
        surf.rect(hx + 12, hy + 4, 4, 3, Sp.P.CORE); // lit cockpit glass
        surf.rect(hx - 6, hy + 4, 10, 2, Sp.P.SMOKE); // tail boom
        surf.rect(hx - 7, hy + 2, 2, 4, Sp.P.ASH);    // tail rotor
        surf.px(hx - 6, hy + 1, (tick % 4 < 2) ? Sp.P.HOT : Sp.P.EMBER);
        // Landing skids
        surf.rect(hx + 5, hy + 10, 11, 1, Sp.P.ASH);
        surf.px(hx + 7, hy + 9, Sp.P.SMOKE);
        surf.px(hx + 13, hy + 9, Sp.P.SMOKE);
    }
}
