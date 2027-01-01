// SPDX-License-Identifier: GPL-3.0-only
// Interactive persistent sandbox destruction engine for PixelCity.
// Supports click/drag arson fire, C4 blast craters, lightning strikes,
// targeted meteors, runaway car bombs, stackable seismic tremors, and rebuild.
// Strict 15-colour Pyro palette, stepped 12 fps, bounded budgets (< 1.5 ms/tick).
.pragma library
.import "Sprites.js" as Sp

var TOOLS = [
    { id: "poke",   label: "POKE",   hint: "NORMAL CITY",     mode: "tool" },
    { id: "fire",   label: "FIRE",   hint: "HOLD TO BURN",    mode: "tool" },
    { id: "bomb",   label: "BOMB",   hint: "CLICK TO BLAST",  mode: "tool" },
    { id: "bolt",   label: "BOLT",   hint: "CLICK TO STRIKE", mode: "tool" },
    { id: "meteor", label: "METEOR", hint: "AIM FIREBALL",    mode: "tool" },
    { id: "wreck",  label: "WRECK",  hint: "CAR BOMB LANE",   mode: "tool" },
    { id: "quake",  label: "QUAKE",  hint: "SEISMIC SLAM",    mode: "action" },
    { id: "reset",  label: "RESET",  hint: "REBUILD BLOCK",   mode: "action" }
];

var MAX_CRATERS   = 24;
var MAX_FIRES     = 32;
var MAX_CRACKS    = 16;
var MAX_WRECKS    = 6;
var MAX_RUNAWAYS  = 5;
var MAX_METEORS   = 6;
var MAX_BOLTS     = 4;
var MAX_BLASTS    = 8;
var MAX_PARTICLES = 110;
var MAX_SCORCH    = 40;

function createSandboxState() {
    return {
        craters: [],
        fires: [],
        cracks: [],
        wrecks: [],
        runaways: [],
        meteors: [],
        bolts: [],
        blasts: [],
        particles: [],
        scorch: [],
        spillQueue: [],
        rebuildWave: 0,
        blackoutTimer: 0,
        damagePct: 0,
        fireCount: 0,
        craterCount: 0
    };
}

function _roofAt(city, ax) {
    if (!city || !city.buildings || city.buildings.length < 3) return 40;
    if (ax < city.buildings[1].x) return city.roof0;
    if (ax < city.buildings[2].x) return city.roof1;
    return city.roof2;
}

function _hash2(x, y, s) {
    var n = ((x | 0) * 374761393 + (y | 0) * 668265263 + (s | 0) * 1442695041) | 0;
    n = ((n ^ (n >>> 13)) * 1274126177) | 0;
    return ((n ^ (n >>> 16)) >>> 0) / 4294967296;
}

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

function _panicPeds(sim, city, dangerX, radius, minCount) {
    if (!sim || !sim.peds) return;
    var r = sim.rng;
    while (sim.peds.length < minCount) {
        var dir = r() < 0.5 ? 1 : -1;
        sim.peds.push({
            x: 6 + r() * Math.max(12, city.w - 14),
            y: city.sidewalkY + 4 + Math.floor(r() * 3),
            dir: dir,
            speed: 1.45 + r() * 0.75,
            type: Math.floor(r() * Sp.PED_TYPES.length),
            walkTick: Math.floor(r() * 20),
            state: "panic",
            stateTimer: 85 + Math.floor(r() * 45),
            hasDog: false,
            droppedBag: false,
            bagX: 0
        });
    }
    for (var i = 0; i < sim.peds.length; i++) {
        var p = sim.peds[i];
        if (radius > 0 && Math.abs(p.x - dangerX) > radius) continue;
        p.state = "panic";
        p.stateTimer = 85 + Math.floor(r() * 45);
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
        pg.vx = (i & 1 ? 1.2 : -1.2) + i * 0.18;
        pg.vy = -1.4 - i * 0.25;
    }
}

function _pushParticle(sb, p) {
    if (sb.particles.length >= MAX_PARTICLES) sb.particles.shift();
    sb.particles.push(p);
}

function _addScorch(sb, x, y, r) {
    for (var i = 0; i < sb.scorch.length; i++) {
        var sc = sb.scorch[i];
        var dx = sc.x - x, dy = sc.y - y;
        if (dx * dx + dy * dy < 16) {
            sc.r = Math.min(18, Math.max(sc.r, r));
            return;
        }
    }
    if (sb.scorch.length >= MAX_SCORCH) sb.scorch.shift();
    sb.scorch.push({ x: Math.round(x), y: Math.round(y), r: Math.round(r) });
}

function _addFire(sb, x, y, w, h, maxAge, fuel) {
    var fx = Math.round(x);
    var fy = Math.round(y);
    for (var i = 0; i < sb.fires.length; i++) {
        var f = sb.fires[i];
        var dx = f.x - fx, dy = f.y - fy;
        if (dx * dx + dy * dy <= 25) {
            f.w = Math.min(13, Math.max(f.w, w) + 1);
            f.h = Math.min(22, Math.max(f.h, h) + 1);
            f.age = 0;
            f.maxAge = Math.max(f.maxAge, maxAge);
            f.fuel = Math.min(4, Math.max(f.fuel, fuel));
            return f;
        }
    }
    if (sb.fires.length >= MAX_FIRES) sb.fires.shift();
    var nf = {
        x: fx,
        y: fy,
        w: w || 7,
        h: h || 12,
        age: 0,
        maxAge: maxAge || 280,
        spreadCd: 24 + Math.floor(Math.random() * 18),
        fuel: fuel !== undefined ? fuel : 3
    };
    sb.fires.push(nf);
    return nf;
}

function _addWreck(sb, city, x, y, dir) {
    var wx = Math.max(4, Math.min(city.w - 22, Math.round(x)));
    var wy = Math.max(city.roadY, Math.min(city.h - 10, Math.round(y)));
    for (var i = 0; i < sb.wrecks.length; i++) {
        if (Math.abs(sb.wrecks[i].x - wx) < 10 && Math.abs(sb.wrecks[i].y - wy) < 6) {
            sb.wrecks[i].fireLife = 260;
            return sb.wrecks[i];
        }
    }
    if (sb.wrecks.length >= MAX_WRECKS) sb.wrecks.shift();
    var wr = { x: wx, y: wy, dir: dir || 1, fireLife: 260, age: 0 };
    sb.wrecks.push(wr);
    return wr;
}

function _smashWindowsInRadius(city, cx, cy, rad) {
    var r2 = (rad + 4) * (rad + 4);
    var hits = 0;
    for (var i = 0; i < city.windows.length; i++) {
        var w = city.windows[i];
        var wx = w.x + w.w * 0.5;
        var wy = w.y + w.h * 0.5;
        var dx = wx - cx, dy = wy - cy;
        if (dx * dx + dy * dy <= r2) {
            if (!w.smashed) {
                w.smashed = true;
                w.lit = false;
                hits++;
            }
        }
    }
    return hits;
}

function _detonateVehiclesInRadius(sb, city, sim, cx, cy, rad) {
    if (!sim || !sim.vehicles) return 0;
    var blown = 0;
    for (var i = sim.vehicles.length - 1; i >= 0; i--) {
        var v = sim.vehicles[i];
        var vx = v.x + v.w * 0.5;
        var vy = v.y + v.h * 0.5;
        var dx = vx - cx, dy = vy - cy;
        if (dx * dx + dy * dy <= (rad + 14) * (rad + 14)) {
            sim.vehicles.splice(i, 1);
            _addWreck(sb, city, v.x, v.y, v.dir);
            _addFire(sb, vx, vy + 1, 9, 14, 240, 2);
            _addScorch(sb, vx, vy + 3, 12);
            blown++;
        }
    }
    return blown;
}

function detonate(sb, city, sim, ax, ay, radius) {
    var r = sim.rng;
    var rad = radius || 10;
    var cx = Math.max(4, Math.min(city.w - 4, Math.round(ax)));
    var cy = Math.max(4, Math.min(city.h - 4, Math.round(ay)));
    var roofY = _roofAt(city, cx);

    if (sb.blasts.length >= MAX_BLASTS) sb.blasts.shift();
    sb.blasts.push({ x: cx, y: cy, r: rad, age: 0, maxAge: 18 });

    // Carve persistent jagged crater whenever hitting structure, roof, or street
    if (cy >= roofY - 5) {
        if (sb.craters.length >= MAX_CRATERS) sb.craters.shift();
        sb.craters.push({
            x: cx,
            y: cy,
            r: rad,
            seed: ((cx * 31 + cy * 17 + sim.tick * 7) & 0xffff),
            age: 0,
            fireLife: 240,
            onRoad: cy >= city.sidewalkY
        });
        _addScorch(sb, cx, cy, Math.round(rad * 1.45));
        _smashWindowsInRadius(city, cx, cy, rad);
        _addFire(sb, cx - Math.round(rad * 0.3), Math.min(city.h - 2, cy + Math.round(rad * 0.45)), 8, 14, 260, 2);
        if (rad >= 10) {
            _addFire(sb, cx + Math.round(rad * 0.35), Math.min(city.h - 2, cy + Math.round(rad * 0.3)), 7, 12, 230, 1);
        }
    }

    var carsHit = _detonateVehiclesInRadius(sb, city, sim, cx, cy, rad);

    // Burst of flying bricks, sparks & burning chunks
    var pCount = rad >= 11 ? 26 : 18;
    for (var i = 0; i < pCount; i++) {
        var ang = r() * Math.PI * 2;
        var spd = 0.8 + r() * (rad >= 11 ? 2.9 : 2.3);
        var roll = r();
        var col = roll < 0.22 ? Sp.P.HOT : (roll < 0.48 ? Sp.P.FLAME : (roll < 0.72 ? Sp.P.EMBER : (roll < 0.86 ? Sp.P.ASH : Sp.P.CHAR3)));
        _pushParticle(sb, {
            x: cx + (r() - 0.5) * 4,
            y: cy + (r() - 0.5) * 4,
            vx: Math.cos(ang) * spd,
            vy: Math.sin(ang) * spd - 1.1,
            col: col,
            age: 0,
            life: 16 + Math.floor(r() * 18),
            grav: 0.16,
            ignites: false
        });
    }

    sim.shake = Math.max(sim.shake, rad >= 11 ? 5.2 : 3.8);
    _panicPeds(sim, city, cx, 0, 5);
    _scatterPigeons(sim);
    _recomputeDamage(sb, city);

    sb.spillQueue.push({
        kind: rad >= 11 ? "meteor" : "bomb",
        artX: cx,
        artY: cy,
        intensity: Math.max(0.55, 0.55 + (cx / Math.max(1, city.w)) * 0.65)
    });

    if (carsHit > 0) return "Blast took out traffic on Mercer";
    if (cy >= city.sidewalkY) return "Crater ripped into the asphalt";
    if (cy < roofY - 5) return "Airburst flashing over Ninth Street";
    return "Charge blew out the masonry";
}

function triggerQuake(sb, city, sim) {
    var r = sim.rng;
    // Carve 3-4 persistent jagged seismic fissures across facades and street
    for (var c = 0; c < 4; c++) {
        var onRoad = (c === 3);
        var sx, sy, segs, stepX, stepY;
        if (onRoad) {
            sx = 8 + Math.floor(r() * Math.max(12, city.w - 28));
            sy = city.roadY + 2 + Math.floor(r() * 8);
            segs = 6;
            stepX = 4;
            stepY = 1;
        } else {
            var b = city.buildings[c % city.buildings.length];
            sx = b.x + 3 + Math.floor(r() * Math.max(6, b.w - 8));
            var roofY = c % 3 === 0 ? city.roof0 : (c % 3 === 1 ? city.roof1 : city.roof2);
            sy = roofY + 8 + Math.floor(r() * Math.max(20, city.shopTopY - roofY - 34));
            segs = 5 + Math.floor(r() * 4);
            stepX = 3;
            stepY = 5;
        }
        var pts = [{ x: sx, y: sy }];
        var cx = sx, cy = sy;
        for (var s = 0; s < segs; s++) {
            if (onRoad) {
                cx += 2 + Math.floor(r() * stepX);
                cy += (r() < 0.5 ? -1 : 1) * (1 + Math.floor(r() * 2));
                cy = Math.max(city.sidewalkY + 2, Math.min(city.h - 2, cy));
            } else {
                cx += (r() < 0.5 ? -1 : 1) * (1 + Math.floor(r() * stepX));
                cy += 3 + Math.floor(r() * stepY);
                cy = Math.min(city.sidewalkY - 2, cy);
            }
            cx = Math.max(2, Math.min(city.w - 3, cx));
            pts.push({ x: cx, y: cy });
        }
        if (sb.cracks.length >= MAX_CRACKS) sb.cracks.shift();
        sb.cracks.push({ pts: pts, age: 0 });
    }

    // Smash 2 random windows from structural shock
    for (var sw = 0; sw < 2; sw++) {
        if (city.windows.length > 0) {
            var win = city.windows[Math.floor(r() * city.windows.length)];
            win.smashed = true;
            win.lit = false;
        }
    }

    // Shake loose masonry rubble & dust from upper facades
    for (var i = 0; i < 22; i++) {
        var rx = 4 + r() * (city.w - 8);
        var ry = _roofAt(city, rx) + r() * Math.max(20, city.shopTopY - _roofAt(city, rx));
        _pushParticle(sb, {
            x: rx,
            y: ry,
            vx: (r() - 0.5) * 0.9,
            vy: -0.3 + r() * 0.6,
            col: (i % 3 === 0) ? Sp.P.BONE2 : ((i % 2 === 0) ? Sp.P.ASH : Sp.P.CHAR3),
            age: 0,
            life: 24 + Math.floor(r() * 18),
            grav: 0.14,
            ignites: false
        });
    }

    // If city already heavily cracked, spark a ruptured line fire!
    if (sb.cracks.length >= 6 && sb.fires.length < MAX_FIRES) {
        var fx = 14 + Math.floor(r() * Math.max(12, city.w - 28));
        _addFire(sb, fx, city.roadY + 5, 8, 15, 220, 2);
    }

    sim.shake = Math.max(sim.shake, 5.4);
    sb.blackoutTimer = Math.max(sb.blackoutTimer, 20);
    _panicPeds(sim, city, city.w * 0.5, 0, 6);
    _scatterPigeons(sim);
    _recomputeDamage(sb, city);
    sb.spillQueue.push({
        kind: "quake",
        artX: city.w - 3,
        artY: Math.round(city.roof1 + (city.shopTopY - city.roof1) * 0.45),
        intensity: 0.75
    });
    return sb.cracks.length > 4 ? "Aftershock widening facade cracks" : "Tremor cracking Ninth Street";
}

function resetSandbox(sb, city, sim) {
    sb.craters = [];
    sb.fires = [];
    sb.cracks = [];
    sb.wrecks = [];
    sb.runaways = [];
    sb.meteors = [];
    sb.bolts = [];
    sb.blasts = [];
    sb.particles = [];
    sb.scorch = [];
    sb.spillQueue = [{ kind: "clear" }];
    sb.blackoutTimer = 0;
    sb.rebuildWave = 14;
    sb.damagePct = 0;
    sb.fireCount = 0;
    sb.craterCount = 0;

    if (city && city.windows) {
        for (var i = 0; i < city.windows.length; i++) {
            var w = city.windows[i];
            if (w.smashed) {
                w.smashed = false;
                w.lit = w._origLit !== undefined ? w._origLit : ((i % 3) !== 0);
            }
            w._heat = 0;
        }
    }
    if (sim) {
        sim.dumpsterFire = 0;
        sim.shake = 0;
        if (sim.peds) {
            for (var pi = 0; pi < sim.peds.length; pi++) {
                if (sim.peds[pi].state === "panic") {
                    sim.peds[pi].state = "walk";
                    sim.peds[pi].speed = 0.28 + sim.rng() * 0.26;
                }
            }
        }
    }
    return "Block rebuilt — 2 a.m. quiet restored";
}

function applyTool(sb, city, sim, tool, ax, ay, isDrag) {
    if (!sb || !city || !sim) return "";
    var r = sim.rng;
    var cx = Math.max(2, Math.min(city.w - 3, Math.round(ax)));
    var cy = Math.max(2, Math.min(city.h - 3, Math.round(ay)));
    var roofY = _roofAt(city, cx);

    if (tool === "fire") {
        if (cy < roofY - 4) {
            // Paint flaming embers dropping down from the sky!
            for (var fi = 0; fi < (isDrag ? 2 : 4); fi++) {
                _pushParticle(sb, {
                    x: cx + (r() - 0.5) * 4,
                    y: cy + (r() - 0.5) * 3,
                    vx: (r() - 0.5) * 1.1,
                    vy: -0.4 + r() * 0.6,
                    col: (fi & 1) ? Sp.P.HOT : Sp.P.FLAME,
                    age: 0,
                    life: 44,
                    grav: 0.14,
                    ignites: true
                });
            }
            return isDrag ? "" : "Embers raining onto the roofs";
        }
        _addFire(sb, cx, cy, 8, 13, 280, 3);
        _addScorch(sb, cx, cy - 2, 6);
        for (var sp = 0; sp < 3; sp++) {
            _pushParticle(sb, {
                x: cx + (r() - 0.5) * 5,
                y: cy - 3,
                vx: (r() - 0.5) * 0.7,
                vy: -0.9 - r() * 1.1,
                col: sp === 0 ? Sp.P.HOT : Sp.P.FLAME,
                age: 0,
                life: 12 + Math.floor(r() * 10),
                grav: -0.02,
                ignites: false
            });
        }
        // Scorch nearby windows & torch cars
        for (var wi = 0; wi < city.windows.length; wi++) {
            var w = city.windows[wi];
            if (cx >= w.x - 3 && cx <= w.x + w.w + 3 && cy >= w.y - 3 && cy <= w.y + w.h + 4) {
                w._heat = (w._heat || 0) + 1;
                if (w._heat >= 2) { w.smashed = true; w.lit = false; }
            }
        }
        if (cy >= city.roadY - 4) {
            for (var vi = sim.vehicles.length - 1; vi >= 0; vi--) {
                var v = sim.vehicles[vi];
                if (cx >= v.x - 4 && cx <= v.x + v.w + 4) {
                    v._burn = (v._burn || 0) + 1;
                    if (v._burn >= 2) {
                        detonate(sb, city, sim, v.x + v.w * 0.5, v.y + v.h * 0.5, 9);
                        return "Torched car blew up on Mercer";
                    }
                }
            }
        }
        if (!isDrag) {
            sim.shake = Math.max(sim.shake, 0.9);
            _panicPeds(sim, city, cx, 36, 4);
        }
        if (cx >= city.w * 0.72 && (!isDrag || (sim.tick % 3) === 0)) {
            sb.spillQueue.push({ kind: "ember", artX: cx, artY: cy, intensity: 0.6 });
        }
        _recomputeDamage(sb, city);
        return isDrag ? "" : "Arson fire catching on the block";
    }

    if (tool === "bomb") {
        if (isDrag) return "";
        return detonate(sb, city, sim, cx, cy, 10);
    }

    if (tool === "bolt") {
        if (isDrag) return "";
        // Build jagged sky-to-target lightning bolt + 2 forks
        var pts = [{ x: Math.max(3, Math.min(city.w - 4, cx + Math.round((r() - 0.5) * 16))), y: 0 }];
        var steps = Math.max(6, Math.round(cy / 16));
        for (var bi = 1; bi < steps; bi++) {
            var u = bi / steps;
            var bx = pts[0].x + (cx - pts[0].x) * u + Math.round((r() - 0.5) * 14);
            var by = Math.round(cy * u);
            pts.push({ x: Math.max(2, Math.min(city.w - 3, bx)), y: by });
        }
        pts.push({ x: cx, y: cy });

        var forks = [];
        for (var fk = 0; fk < 2; fk++) {
            var anchor = pts[Math.max(1, Math.min(pts.length - 2, Math.floor(pts.length * (0.38 + fk * 0.25))))];
            var fDir = fk === 0 ? -1 : 1;
            var f1 = { x: Math.max(2, Math.min(city.w - 3, anchor.x + fDir * (6 + Math.floor(r() * 8)))), y: Math.min(city.h - 2, anchor.y + 8 + Math.floor(r() * 8)) };
            var f2 = { x: Math.max(2, Math.min(city.w - 3, f1.x + fDir * (4 + Math.floor(r() * 7)))), y: Math.min(city.h - 2, f1.y + 7 + Math.floor(r() * 7)) };
            forks.push([anchor, f1, f2]);
        }

        if (sb.bolts.length >= MAX_BOLTS) sb.bolts.shift();
        sb.bolts.push({ tx: cx, ty: cy, age: 0, maxAge: 12, pts: pts, forks: forks });

        if (cy >= roofY - 4) {
            _addScorch(sb, cx, cy, 8);
            _addFire(sb, cx, cy, 7, 12, 200, 2);
            _smashWindowsInRadius(city, cx, cy, 6);
        }
        _detonateVehiclesInRadius(sb, city, sim, cx, cy, 10);

        for (var ei = 0; ei < 18; ei++) {
            var ea = r() * Math.PI * 2;
            var es = 1.0 + r() * 2.4;
            _pushParticle(sb, {
                x: cx,
                y: cy,
                vx: Math.cos(ea) * es,
                vy: Math.sin(ea) * es - 0.8,
                col: (ei % 3 === 0) ? Sp.P.HOT : ((ei % 2 === 0) ? Sp.P.CORE : Sp.P.FLAME),
                age: 0,
                life: 10 + Math.floor(r() * 12),
                grav: 0.12,
                ignites: false
            });
        }
        sim.shake = Math.max(sim.shake, 3.2);
        sb.blackoutTimer = Math.max(sb.blackoutTimer, 28);
        _panicPeds(sim, city, cx, 0, 5);
        _scatterPigeons(sim);
        _recomputeDamage(sb, city);
        sb.spillQueue.push({
            kind: "bolt",
            artX: cx,
            artY: cy,
            intensity: Math.max(0.65, 0.6 + (cx / Math.max(1, city.w)) * 0.55)
        });
        return "Lightning bolt struck the block";
    }

    if (tool === "meteor") {
        if (isDrag) return "";
        var fromRight = cx < city.w * 0.62;
        var sx = fromRight ? Math.min(city.w - 2, cx + Math.max(24, Math.round(cy * 0.42))) : Math.max(2, cx - Math.max(24, Math.round(cy * 0.42)));
        var sy = -6;
        var dx = cx - sx;
        var dy = cy - sy;
        var dist = Math.max(12, Math.sqrt(dx * dx + dy * dy));
        var frames = Math.max(8, Math.min(16, Math.round(dist / 10)));
        if (sb.meteors.length >= MAX_METEORS) sb.meteors.shift();
        sb.meteors.push({
            x: sx,
            y: sy,
            tx: cx,
            ty: cy,
            vx: dx / frames,
            vy: dy / frames,
            age: 0,
            eta: frames,
            trail: []
        });
        return "Incoming fireball locked on target";
    }

    if (tool === "wreck") {
        if (isDrag) return "";
        // If clicking directly on an existing street car, blow it up immediately!
        for (var vi2 = sim.vehicles.length - 1; vi2 >= 0; vi2--) {
            var v2 = sim.vehicles[vi2];
            if (cx >= v2.x - 4 && cx <= v2.x + v2.w + 4 && cy >= v2.y - 6 && cy <= v2.y + v2.h + 6) {
                return detonate(sb, city, sim, v2.x + v2.w * 0.5, v2.y + v2.h * 0.5, 10);
            }
        }
        // Otherwise spawn a speeding flaming runaway car aimed at targetX on the road!
        var tx = Math.max(14, Math.min(city.w - 14, cx));
        var dir = tx >= city.w * 0.5 ? 1 : -1;
        var kind = r() < 0.5 ? "taxi" : "sedan";
        var spr = kind === "taxi" ? Sp.CAR_TAXI : Sp.CAR_SEDAN;
        var w = spr[0].length;
        var laneY = dir > 0 ? (city.roadY + 1) : (city.roadY + 9);
        if (sb.runaways.length >= MAX_RUNAWAYS) sb.runaways.shift();
        sb.runaways.push({
            x: dir > 0 ? (-w - 2) : (city.w + 2),
            y: laneY,
            w: w,
            h: spr.length,
            targetX: tx,
            dir: dir,
            speed: 3.1,
            kind: kind,
            age: 0
        });
        _panicPeds(sim, city, tx, 45, 5);
        return "Runaway car bomb tearing down Mercer";
    }

    return "";
}

function _recomputeDamage(sb, city) {
    var smashed = 0;
    if (city && city.windows) {
        for (var i = 0; i < city.windows.length; i++) {
            if (city.windows[i].smashed) smashed++;
        }
    }
    var score = sb.craters.length * 7
        + sb.fires.length * 2.5
        + sb.cracks.length * 3.5
        + sb.wrecks.length * 9
        + smashed * 1.5;
    sb.damagePct = Math.max(0, Math.min(100, Math.round(score)));
    sb.fireCount = sb.fires.length;
    sb.craterCount = sb.craters.length;
}

function updateSandbox(sb, city, sim, tick) {
    if (!sb || !city || !sim) return "";
    var r = sim.rng;
    var caption = "";

    if (sb.rebuildWave > 0) sb.rebuildWave--;
    if (sb.blackoutTimer > 0) sb.blackoutTimer--;

    // 1. Living spreading fires
    for (var fi = sb.fires.length - 1; fi >= 0; fi--) {
        var f = sb.fires[fi];
        f.age++;
        // Throw rising embers & smoke
        if (((tick + fi * 3) % 4) === 0 && sb.particles.length < MAX_PARTICLES - 10) {
            _pushParticle(sb, {
                x: f.x + (r() - 0.5) * f.w * 0.7,
                y: f.y - f.h * 0.65,
                vx: (r() - 0.5) * 0.45,
                vy: -0.6 - r() * 0.7,
                col: (r() < 0.5) ? Sp.P.FLAME : ((r() < 0.75) ? Sp.P.CORE : Sp.P.SMOKE),
                age: 0,
                life: 14 + Math.floor(r() * 12),
                grav: -0.02,
                ignites: false
            });
        }
        // Slow organic fire spread across adjacent structure/street!
        if (f.fuel > 0 && sb.fires.length < MAX_FIRES - 4) {
            f.spreadCd--;
            if (f.spreadCd <= 0) {
                f.spreadCd = 42 + Math.floor(r() * 30);
                var nx = f.x + Math.round((r() - 0.5) * 16);
                var ny = f.y + Math.round((r() - 0.62) * 12);
                nx = Math.max(4, Math.min(city.w - 4, nx));
                ny = Math.max(_roofAt(city, nx), Math.min(city.h - 3, ny));
                _addFire(sb, nx, ny, 7, 11, 240, f.fuel - 1);
                _addScorch(sb, nx, ny - 2, 5);
                f.fuel--;
            }
        }
        if (f.age >= f.maxAge) sb.fires.splice(fi, 1);
    }

    // 2. Craters age (rim fire flickers down gently over time while crater stays permanent)
    for (var ci = 0; ci < sb.craters.length; ci++) {
        sb.craters[ci].age++;
        if (sb.craters[ci].fireLife > 0) sb.craters[ci].fireLife--;
    }

    // 3. Persistent burning car wrecks
    for (var wi = 0; wi < sb.wrecks.length; wi++) {
        sb.wrecks[wi].age++;
        if (sb.wrecks[wi].fireLife > 0) sb.wrecks[wi].fireLife--;
    }

    // 4. Runaway car bombs speeding toward targetX
    for (var ri = sb.runaways.length - 1; ri >= 0; ri--) {
        var rw = sb.runaways[ri];
        rw.age++;
        rw.x += rw.dir * rw.speed;
        // Trail exhaust fire sparks
        _pushParticle(sb, {
            x: rw.dir > 0 ? rw.x - 1 : rw.x + rw.w + 1,
            y: rw.y + rw.h - 3,
            vx: -rw.dir * (0.6 + r() * 0.7),
            vy: -0.5 - r() * 0.6,
            col: (tick & 1) ? Sp.P.HOT : Sp.P.FLAME,
            age: 0,
            life: 9,
            grav: 0.04,
            ignites: false
        });
        var centerX = rw.x + rw.w * 0.5;
        var reached = (rw.dir > 0 && centerX >= rw.targetX) || (rw.dir < 0 && centerX <= rw.targetX);
        if (reached || rw.age > 70) {
            sb.runaways.splice(ri, 1);
            _addWreck(sb, city, rw.x, rw.y, rw.dir);
            caption = detonate(sb, city, sim, centerX, rw.y + rw.h * 0.5, 11);
            if (sb.spillQueue.length > 0) sb.spillQueue[sb.spillQueue.length - 1].kind = "wreck";
        }
    }

    // 5. Blazing incoming meteors
    for (var mi = sb.meteors.length - 1; mi >= 0; mi--) {
        var m = sb.meteors[mi];
        m.trail.push({ x: m.x, y: m.y });
        if (m.trail.length > 9) m.trail.shift();
        m.x += m.vx;
        m.y += m.vy;
        m.age++;
        if (m.age >= m.eta) {
            sb.meteors.splice(mi, 1);
            caption = detonate(sb, city, sim, m.tx, m.ty, 12);
        }
    }

    // 6. Lightning bolts
    for (var bi = sb.bolts.length - 1; bi >= 0; bi--) {
        sb.bolts[bi].age++;
        if (sb.bolts[bi].age >= sb.bolts[bi].maxAge) sb.bolts.splice(bi, 1);
    }

    // 7. Blast shockwaves
    for (var bli = sb.blasts.length - 1; bli >= 0; bli--) {
        sb.blasts[bli].age++;
        if (sb.blasts[bli].age >= sb.blasts[bli].maxAge) sb.blasts.splice(bli, 1);
    }

    // 8. Debris, spark & igniting fire-rain particles
    for (var pi = sb.particles.length - 1; pi >= 0; pi--) {
        var p = sb.particles[pi];
        p.x += p.vx;
        p.y += p.vy;
        p.vy += p.grav;
        p.age++;
        if (p.ignites && p.y >= _roofAt(city, p.x)) {
            _addFire(sb, p.x, Math.min(city.h - 3, p.y), 7, 10, 210, 1);
            _addScorch(sb, p.x, p.y, 4);
            sb.particles.splice(pi, 1);
            continue;
        }
        if (p.y >= city.h - 2 && p.vy > 0) {
            p.y = city.h - 2;
            p.vy *= -0.35;
            p.vx *= 0.65;
        }
        if (p.age >= p.life || p.x < -8 || p.x > city.w + 8) {
            sb.particles.splice(pi, 1);
        }
    }

    if ((tick % 6) === 0) _recomputeDamage(sb, city);
    return caption;
}

// ── Back layer: scorch marks, jagged seismic cracks, blown-out craters, wrecks ──
function drawSandboxBack(surf, city, sb, tick) {
    if (!sb) return;

    // 1. Soot & blast scorch halos (circular Bayer dither, zero boxy edges)
    for (var si = 0; si < sb.scorch.length; si++) {
        var sc = sb.scorch[si];
        _radialGlow(surf, sc.x, sc.y, sc.r, Sp.P.CHAR0, 0.72);
    }

    // 2. Persistent jagged seismic cracks (deep 2px INK structural fractures + sparse chipped brick)
    for (var ki = 0; ki < sb.cracks.length; ki++) {
        var cr = sb.cracks[ki].pts;
        for (var j = 0; j < cr.length - 1; j++) {
            surf.line(cr[j].x, cr[j].y, cr[j + 1].x, cr[j + 1].y, Sp.P.INK);
            surf.line(cr[j].x + 1, cr[j].y, cr[j + 1].x + 1, cr[j + 1].y, Sp.P.INK);
            if ((j % 2) === 0) {
                surf.px(cr[j].x - 1, cr[j].y, Sp.P.CHAR3);
                surf.px(cr[j].x + 2, cr[j].y + 1, Sp.P.SMOKE);
            }
        }
    }

    // 3. Persistent blown-out jagged blast craters
    for (var ci = 0; ci < sb.craters.length; ci++) {
        var ct = sb.craters[ci];
        var rad = ct.r;
        var y0 = Math.max(0, ct.y - rad - 2);
        var y1 = Math.min(city.h - 1, ct.y + rad + 2);
        var x0 = Math.max(0, ct.x - rad - 2);
        var x1 = Math.min(city.w - 1, ct.x + rad + 2);
        for (var py = y0; py <= y1; py++) {
            var dy = py - ct.y;
            for (var px = x0; px <= x1; px++) {
                if (py < _roofAt(city, px) - 1) continue;
                var dx = px - ct.x;
                var angBucket = Math.floor((Math.atan2(dy, dx) + Math.PI) * 2.5);
                var jag = (_hash2(angBucket, ct.seed, 19) - 0.5) * 3.8;
                var d = Math.sqrt(dx * dx + dy * dy) + jag;
                if (d < rad * 0.68) {
                    surf.px(px, py, Sp.P.INK);
                } else if (d < rad * 0.88) {
                    surf.px(px, py, ((px + py + ct.seed) & 3) === 0 ? Sp.P.COAL : Sp.P.CHAR0);
                } else if (d < rad + 1.1) {
                    // Jagged broken brick / asphalt edge
                    var edgeH = _hash2(px, py, ct.seed);
                    surf.px(px, py, edgeH < 0.35 ? Sp.P.ASH : (edgeH < 0.72 ? Sp.P.CHAR3 : Sp.P.BONE2));
                }
            }
        }
        // Subtle smoldering ember rim inside crater
        if (ct.fireLife > 0) {
            var pulse = ((tick + ci) >> 1) & 1;
            surf.px(ct.x - Math.floor(rad * 0.4), ct.y + Math.floor(rad * 0.5), pulse ? Sp.P.EMBER : Sp.P.BLOOD);
            surf.px(ct.x + Math.floor(rad * 0.3), ct.y + Math.floor(rad * 0.45), pulse ? Sp.P.FLAME : Sp.P.EMBER);
        }
    }

    // 4. Charred burning car wrecks + ember oil puddles on street
    for (var wi = 0; wi < sb.wrecks.length; wi++) {
        var wr = sb.wrecks[wi];
        // Glowing ember oil puddle under the wreck
        _radialGlow(surf, wr.x + 9, wr.y + 8, 9, Sp.P.BLOOD, 0.58);
        surf.rect(wr.x + 2, wr.y + 8, 14, 2, Sp.P.COAL);
        if ((tick + wi) % 4 < 2) surf.rect(wr.x + 5, wr.y + 8, 5, 1, Sp.P.EMBER);
        // Twisted charred sedan husk
        surf.rect(wr.x + 1, wr.y + 4, 16, 4, Sp.P.INK);
        surf.rect(wr.x + 2, wr.y + 5, 14, 2, Sp.P.CHAR1);
        surf.rect(wr.x + 4, wr.y + 2, 8, 3, Sp.P.CHAR0);
        surf.rect(wr.x + 5, wr.y + 2, 6, 1, Sp.P.ASH); // twisted roof rim
        surf.px(wr.x + 3, wr.y + 7, Sp.P.CHAR3);
        surf.px(wr.x + 13, wr.y + 7, Sp.P.CHAR3);
        if (wr.fireLife > 0) {
            surf.drawFire(wr.x + 8, wr.y + 4, 10, 12, tick + wi * 5, 0.95);
        }
    }
}

// ── Front layer: runaway cars, sandbox fires, meteors, lightning, blasts, particles, reticle ──
function drawSandboxFront(surf, city, sb, tick, activeTool, hoverX, hoverY, hoverInside) {
    if (!sb) return;

    // 1. Speeding flaming runaway car bombs
    for (var ri = 0; ri < sb.runaways.length; ri++) {
        var rw = sb.runaways[ri];
        var spr = rw.kind === "taxi" ? Sp.CAR_TAXI : Sp.CAR_SEDAN;
        var flip = rw.dir < 0;
        var rx = Math.round(rw.x);
        var ry = Math.round(rw.y);
        surf.sprite(spr, rx, ry, flip);
        // Hood & cabin roaring with flame as it tears down the block!
        surf.drawFire(rx + Math.round(rw.w * 0.5), ry + 2, 8, 10, tick + ri * 3, 1.0);
    }

    // 2. Living sandbox fires + circular Bayer heat glow
    for (var fi = 0; fi < sb.fires.length; fi++) {
        var f = sb.fires[fi];
        var fade = f.age > f.maxAge - 32 ? Math.max(0.2, (f.maxAge - f.age) / 32) : 1.0;
        _radialGlow(surf, f.x, f.y - Math.round(f.h * 0.35), Math.round(f.w * 1.15), Sp.P.BLOOD, 0.42 * fade);
        surf.drawFire(f.x, f.y, f.w, f.h, tick + fi * 7, fade);
    }

    // 3. Blazing diagonal incoming meteors (chunky 3-band fireball + thick comet trail)
    for (var mi = 0; mi < sb.meteors.length; mi++) {
        var m = sb.meteors[mi];
        for (var ti = 0; ti < m.trail.length; ti++) {
            var tp = m.trail[ti];
            var u = (ti + 1) / m.trail.length;
            var tc = u > 0.72 ? Sp.P.CORE : (u > 0.45 ? Sp.P.FLAME : (u > 0.22 ? Sp.P.EMBER : Sp.P.BLOOD));
            surf.circleFill(Math.round(tp.x), Math.round(tp.y), Math.max(1, Math.round(u * 3.0)), tc);
        }
        _radialGlow(surf, m.x, m.y, 11, Sp.P.FLAME, 0.72);
        surf.circleFill(Math.round(m.x), Math.round(m.y), 4, Sp.P.FLAME);
        surf.circleFill(Math.round(m.x), Math.round(m.y), 3, Sp.P.CORE);
        surf.circleFill(Math.round(m.x), Math.round(m.y), 1, Sp.P.HOT);
    }

    // 4. Forked sky-to-target lightning bolts
    for (var bi = 0; bi < sb.bolts.length; bi++) {
        var b = sb.bolts[bi];
        var bright = b.age < 4;
        var mainCol = bright ? Sp.P.HOT : (b.age < 8 ? Sp.P.CORE : Sp.P.FLAME);
        var glowCol = bright ? Sp.P.CORE : Sp.P.EMBER;
        if (b.age < 9) {
            _radialGlow(surf, b.tx, b.ty, bright ? 16 : 10, glowCol, bright ? 0.78 : 0.45);
            for (var j = 0; j < b.pts.length - 1; j++) {
                var p0 = b.pts[j], p1 = b.pts[j + 1];
                if (bright) surf.line(p0.x + 1, p0.y, p1.x + 1, p1.y, Sp.P.CORE);
                surf.line(p0.x, p0.y, p1.x, p1.y, mainCol);
            }
            for (var fk = 0; fk < b.forks.length; fk++) {
                var fpts = b.forks[fk];
                for (var fj = 0; fj < fpts.length - 1; fj++) {
                    surf.line(fpts[fj].x, fpts[fj].y, fpts[fj + 1].x, fpts[fj + 1].y, bright ? Sp.P.CORE : Sp.P.EMBER);
                }
            }
        }
    }

    // 5. Detonation flashes & expanding shockwave rings (layered fiery burst, never flat discs!)
    for (var bli = 0; bli < sb.blasts.length; bli++) {
        var bl = sb.blasts[bli];
        var u = bl.age / bl.maxAge;
        if (bl.age < 4) {
            _radialGlow(surf, bl.x, bl.y, Math.round(bl.r * 2.2), Sp.P.FLAME, 0.85);
            surf.circleFill(bl.x, bl.y, Math.round(bl.r * (0.9 + bl.age * 0.10)), Sp.P.CORE);
            surf.circleFill(bl.x, bl.y, Math.round(bl.r * 0.65), Sp.P.HOT);
        } else if (bl.age < 10) {
            _radialGlow(surf, bl.x, bl.y, Math.round(bl.r * 1.9), Sp.P.EMBER, 0.58 * (1 - u));
            var outerR = Math.max(3, Math.round(bl.r * (1.12 - u * 0.75)));
            surf.circleFill(bl.x, bl.y, outerR, Sp.P.EMBER);
            surf.drawFire(bl.x, bl.y + Math.floor(outerR * 0.6), outerR * 2, outerR * 2, tick + bli * 5, 1.0);
            if (bl.age < 8) {
                surf.circleFill(bl.x, bl.y, Math.max(2, Math.round(outerR * 0.52)), Sp.P.CORE);
                surf.circleFill(bl.x, bl.y, Math.max(1, Math.round(outerR * 0.25)), Sp.P.HOT);
            }
        }
        // Crisp 1px expanding shockwave ring
        var ringR = Math.round(bl.r * (0.65 + u * 2.2));
        var ringCol = u < 0.35 ? Sp.P.HOT : (u < 0.65 ? Sp.P.CORE : Sp.P.EMBER);
        var segs = Math.max(16, ringR * 3);
        for (var rs = 0; rs < segs; rs++) {
            var a = (rs / segs) * Math.PI * 2;
            surf.px(Math.round(bl.x + Math.cos(a) * ringR), Math.round(bl.y + Math.sin(a) * ringR), ringCol);
        }
    }

    // 6. Flying masonry bricks, embers & sparks
    for (var pi = 0; pi < sb.particles.length; pi++) {
        var p = sb.particles[pi];
        surf.px(Math.round(p.x), Math.round(p.y), p.col);
        if (p.ignites) surf.px(Math.round(p.x), Math.round(p.y) - 1, Sp.P.EMBER);
    }

    // 7. Crisp Bayer-dithered restoration scanline wave on RESET
    if (sb.rebuildWave > 0) {
        var rwU = 1 - (sb.rebuildWave / 14);
        var rwY = Math.round(rwU * city.h);
        surf.ditherMask(0, Math.max(0, rwY - 10), city.w, 12, Sp.P.CORE, 0.52);
        surf.rect(0, rwY, city.w, 2, Sp.P.HOT);
    }

    // 8. In-canvas PS2 pixel aiming reticle when hovering with a destructive tool!
    if (hoverInside && activeTool && activeTool !== "poke") {
        _drawReticle(surf, city, activeTool, hoverX, hoverY, tick);
    }
}

function _drawBracket(surf, cx, cy, half, hi) {
    // 4 crisp corner brackets with 1px INK backing so they pop over bright windows!
    var h = half;
    surf.rect(cx - h - 1, cy - h - 1, 5, 2, Sp.P.INK); surf.rect(cx - h - 1, cy - h - 1, 2, 5, Sp.P.INK);
    surf.rect(cx + h - 3, cy - h - 1, 5, 2, Sp.P.INK); surf.rect(cx + h, cy - h - 1, 2, 5, Sp.P.INK);
    surf.rect(cx - h - 1, cy + h, 5, 2, Sp.P.INK);     surf.rect(cx - h - 1, cy + h - 3, 2, 5, Sp.P.INK);
    surf.rect(cx + h - 3, cy + h, 5, 2, Sp.P.INK);     surf.rect(cx + h, cy + h - 3, 2, 5, Sp.P.INK);

    surf.rect(cx - h, cy - h, 3, 1, hi);     surf.rect(cx - h, cy - h, 1, 3, hi);
    surf.rect(cx + h - 2, cy - h, 3, 1, hi); surf.rect(cx + h, cy - h, 1, 3, hi);
    surf.rect(cx - h, cy + h, 3, 1, hi);     surf.rect(cx - h, cy + h - 2, 1, 3, hi);
    surf.rect(cx + h - 2, cy + h, 3, 1, hi); surf.rect(cx + h, cy + h - 2, 1, 3, hi);
}

function _drawReticle(surf, city, tool, ax, ay, tick) {
    var cx = Math.max(2, Math.min(city.w - 3, Math.round(ax)));
    var cy = Math.max(2, Math.min(city.h - 3, Math.round(ay)));
    var blink = (tick & 2) === 0;
    var hi = blink ? Sp.P.HOT : Sp.P.CORE;
    var lo = Sp.P.EMBER;

    if (tool === "fire") {
        // Flickering arson crosshair with INK backing
        surf.rect(cx - 5, cy - 1, 4, 3, Sp.P.INK);
        surf.rect(cx + 2, cy - 1, 4, 3, Sp.P.INK);
        surf.rect(cx - 1, cy - 5, 3, 4, Sp.P.INK);
        surf.rect(cx - 1, cy + 2, 3, 4, Sp.P.INK);
        surf.rect(cx - 4, cy, 2, 1, lo);
        surf.rect(cx + 3, cy, 2, 1, lo);
        surf.rect(cx, cy - 4, 1, 2, hi);
        surf.rect(cx, cy + 3, 1, 2, lo);
        surf.px(cx, cy, Sp.P.HOT);
    } else if (tool === "bomb") {
        // Pulsing blast-radius dotted circle + high-contrast corner brackets
        var rad = blink ? 10 : 9;
        for (var i = 0; i < 16; i++) {
            var a = (i / 16) * Math.PI * 2;
            var rx = Math.round(cx + Math.cos(a) * rad);
            var ry = Math.round(cy + Math.sin(a) * rad);
            surf.px(rx + 1, ry + 1, Sp.P.INK);
            surf.px(rx, ry, (i & 1) ? hi : lo);
        }
        _drawBracket(surf, cx, cy, 5, hi);
        surf.rect(cx - 1, cy - 1, 3, 3, Sp.P.INK);
        surf.px(cx, cy, Sp.P.HOT);
    } else if (tool === "bolt") {
        // Vertical dashed sky drop-line + high-contrast strike crosshair
        for (var y = (tick & 3); y < cy - 5; y += 6) {
            surf.rect(cx + 1, y, 1, 2, Sp.P.INK);
            surf.rect(cx, y, 1, 2, (y & 4) ? hi : Sp.P.FLAME);
        }
        _drawBracket(surf, cx, cy, 5, hi);
        surf.rect(cx - 1, cy - 1, 3, 3, Sp.P.INK);
        surf.px(cx, cy, Sp.P.HOT);
    } else if (tool === "meteor") {
        // Diagonal incoming impact vector + high-contrast corner brackets
        var fromRight = cx < city.w * 0.62;
        var sgn = fromRight ? 1 : -1;
        for (var d = 7; d <= 36; d += 5) {
            var tx = cx + Math.round(sgn * d * 0.48);
            var ty = cy - Math.round(d * 0.88);
            if (ty < 0 || tx < 0 || tx >= city.w) break;
            surf.px(tx + 1, ty + 1, Sp.P.INK);
            surf.rect(tx, ty, 2, 1, ((d + tick) & 2) ? hi : Sp.P.FLAME);
        }
        _drawBracket(surf, cx, cy, 6, hi);
        surf.rect(cx - 1, cy - 1, 3, 3, Sp.P.INK);
        surf.px(cx, cy, Sp.P.HOT);
    } else if (tool === "wreck") {
        // Projected road impact zone brackets with INK backing
        var ry2 = city.roadY + 5;
        _drawBracket(surf, cx, ry2, 6, hi);
        surf.rect(cx - 3, ry2 - 1, 7, 3, Sp.P.INK);
        surf.rect(cx - 2, ry2, 5, 1, lo);
        surf.px(cx, ry2, Sp.P.HOT);
    }
}
