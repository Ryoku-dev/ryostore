/* SPDX-License-Identifier: GPL-3.0-only */
pragma ComponentBehavior: Bound
import QtQuick
import Quickshell
import Quickshell.Wayland
import "../../theme"
import "../../services"
import "Sprites.js" as Sp

// Click-through overlay mounted right beside CityStrip so heavy sandbox
// destructions fling chunky PS2 pixel debris, lightning tendrils, shockwave
// arcs, and brief Bayer-dissolving scorch marks into the desktop & real windows.
// Zero input capture (mask: Region {}) and auto-hides (0% CPU) whenever idle.
PanelWindow {
    id: spill

    property var targetScreen: null
    property int px: 3
    property int originX: 300
    property int originY: Pyro.barHeight
    property var activeWs: null
    property bool hasFullscreen: false
    property bool reducedMotion: false
    property bool followPalette: true

    screen: targetScreen
    visible: _active && !!targetScreen && !hasFullscreen && !Runtime.locked
    color: "transparent"

    anchors {
        left: true
        right: true
        top: true
        bottom: true
    }

    WlrLayershell.layer: WlrLayer.Overlay
    WlrLayershell.namespace: "pyromaniac-spillover"
    WlrLayershell.keyboardFocus: WlrKeyboardFocus.None
    WlrLayershell.exclusionMode: ExclusionMode.Ignore
    exclusiveZone: 0

    // Empty Wayland input mask: 100% click-through to windows underneath!
    mask: Region {}

    readonly property int fieldW: Math.max(200, width - originX)
    readonly property int fieldH: Math.max(200, height - originY)
    readonly property int artW: Math.max(64, Math.ceil(fieldW / Math.max(1, px)))
    readonly property int artH: Math.max(64, Math.ceil(fieldH / Math.max(1, px)))

    property bool _active: false
    property int _tick: 0
    property var _pieces: []
    property var _waves: []
    property var _arcs: []
    property var _decals: []
    readonly property var _hexPal: followPalette ? [
        Pyro.ink.toString(), Pyro.char0.toString(), Pyro.char1.toString(),
        Pyro.char2.toString(), Pyro.char3.toString(), Pyro.smoke.toString(),
        Pyro.ash.toString(), Pyro.bone.toString(), Pyro.bone2.toString(),
        Pyro.coal.toString(), Pyro.blood.toString(), Pyro.ember.toString(),
        Pyro.flame.toString(), Pyro.core.toString(), Pyro.hot.toString()
    ] : [
        Pyro.baseInk.toString(), Pyro.baseChar0.toString(), Pyro.baseChar1.toString(),
        Pyro.baseChar2.toString(), Pyro.baseChar3.toString(), Pyro.baseSmoke.toString(),
        Pyro.baseAsh.toString(), Pyro.baseBone.toString(), Pyro.baseBone2.toString(),
        Pyro.baseCoal.toString(), Pyro.baseBlood.toString(), Pyro.baseEmber.toString(),
        Pyro.baseFlame.toString(), Pyro.baseCore.toString(), Pyro.baseHot.toString()
    ]

    function _rand() {
        return Math.random();
    }

    function clearAll() {
        _pieces = [];
        _waves = [];
        _arcs = [];
        _decals = [];
        _active = false;
        spillCanvas.requestPaint();
    }

    function _windowArtRects() {
        var out = [];
        if (!activeWs) return out;
        var wins = WmBridge.windowsOn(activeWs.id) || [];
        var s = Math.max(1, px);
        for (var i = 0; i < wins.length; i++) {
            var w = wins[i];
            if (!w || w.width < 40 || w.height < 40) continue;
            var rx = Math.round((w.x - originX) / s);
            var ry = Math.round((w.y - originY) / s);
            var rw = Math.round(w.width / s);
            var rh = Math.round(w.height / s);
            if (rx + rw > 4 && rx < artW && ry + rh > 0 && ry < artH) {
                out.push({ x: Math.max(2, rx), y: Math.max(0, ry), w: rw, h: rh });
            }
        }
        return out;
    }

    function _addDecal(ax, ay, rad) {
        if (ax < 4 || ax > artW - 6 || ay < 4 || ay > artH - 6) return;
        if (_decals.length >= 6) _decals.shift();
        _decals.push({
            x: Math.round(ax),
            y: Math.round(ay),
            r: rad || 4,
            age: 0,
            maxAge: 72
        });
    }

    function _pushPiece(p) {
        if (_pieces.length >= 42) _pieces.shift();
        _pieces.push(p);
    }

    function emitBurst(burst) {
        if (!burst) return;
        if (burst.kind === "clear") {
            clearAll();
            return;
        }
        if (reducedMotion) return;

        var kind = String(burst.kind || "bomb");
        var ay = Math.max(6, Math.min(artH - 8, Math.round(burst.artY || (artH * 0.45))));
        var inten = Math.max(0.4, Math.min(1.25, Number(burst.intensity || 0.85)));
        var winRects = _windowArtRects();
        // Choose a pleasing impact plane: real window interior if available, else crisp sweet-spot reach
        var targetDepth = winRects.length > 0
            ? Math.min(Math.round(artW * 0.46), Math.max(18, winRects[0].x + 12 + Math.floor(_rand() * Math.min(95, winRects[0].w * 0.45))))
            : (24 + Math.floor(_rand() * Math.min(125, artW * 0.34)));

        if (kind === "bomb" || kind === "meteor" || kind === "wreck") {
            var isBig = (kind === "meteor");
            if (_waves.length >= 4) _waves.shift();
            _waves.push({
                y: ay,
                r: 4,
                maxR: Math.round((isBig ? 38 : 26) * inten),
                age: 0,
                maxAge: isBig ? 12 : 9
            });

            var count = isBig ? 10 : (kind === "wreck" ? 8 : 7);
            var scorchBudget = isBig ? 2 : 1;
            for (var i = 0; i < count; i++) {
                var isBrick = i < Math.ceil(count * 0.45);
                var isFlame = !isBrick && i < Math.ceil(count * 0.78);
                var vx = (2.4 + _rand() * (isBig ? 5.6 : 4.2)) * inten;
                var vy = (kind === "wreck" ? -2.8 : -2.2) + (_rand() - 0.5) * 3.4;
                var roll = _rand();
                var col = isBrick ? (roll < 0.5 ? Sp.P.CHAR3 : Sp.P.ASH)
                    : (isFlame ? (roll < 0.5 ? Sp.P.FLAME : Sp.P.EMBER)
                    : (roll < 0.5 ? Sp.P.HOT : Sp.P.CORE));
                _pushPiece({
                    kind: isBrick ? "brick" : (isFlame ? "flame" : "spark"),
                    x: 1,
                    y: ay + (_rand() - 0.5) * 8,
                    vx: vx,
                    vy: vy,
                    grav: isBrick ? 0.22 : (isFlame ? 0.14 : 0.08),
                    col: col,
                    sz: isBrick ? 2 : 1,
                    age: 0,
                    life: 24 + Math.floor(_rand() * 20),
                    bounces: 0,
                    canScorch: i < scorchBudget,
                    scorchAtX: targetDepth + Math.round((_rand() - 0.5) * 28)
                });
            }
        } else if (kind === "bolt") {
            // Short forked electrical tendril crackling across the seam + sparks
            var arcLen = Math.round((26 + _rand() * 34) * inten);
            var pts = [{ x: 0, y: ay }];
            var segs = 5;
            for (var si = 1; si <= segs; si++) {
                pts.push({
                    x: Math.round((arcLen * si) / segs),
                    y: Math.max(4, Math.min(artH - 4, ay + Math.round((_rand() - 0.5) * 18)))
                });
            }
            if (_arcs.length >= 3) _arcs.shift();
            _arcs.push({ pts: pts, age: 0, maxAge: 8 });
            if (_rand() < 0.55) _addDecal(pts[pts.length - 1].x, pts[pts.length - 1].y, 3);

            for (var ei = 0; ei < 6; ei++) {
                _pushPiece({
                    kind: "spark",
                    x: 1 + _rand() * 6,
                    y: ay + (_rand() - 0.5) * 8,
                    vx: (2.2 + _rand() * 4.4) * inten,
                    vy: (_rand() - 0.5) * 3.6,
                    grav: 0.12,
                    col: (ei & 1) ? Sp.P.HOT : Sp.P.CORE,
                    sz: 1,
                    age: 0,
                    life: 14 + Math.floor(_rand() * 12),
                    bounces: 0,
                    canScorch: false,
                    scorchAtX: 9999
                });
            }
        } else if (kind === "quake") {
            // Loose masonry bricks & dust shaking off the right facade edge
            for (var qi = 0; qi < 6; qi++) {
                var qy = Math.max(12, Math.min(artH - 18, ay + Math.round((_rand() - 0.5) * (artH * 0.45))));
                _pushPiece({
                    kind: qi < 4 ? "brick" : "dust",
                    x: 1,
                    y: qy,
                    vx: 0.9 + _rand() * 2.4,
                    vy: -1.1 + _rand() * 1.4,
                    grav: qi < 4 ? 0.24 : 0.06,
                    col: qi < 2 ? Sp.P.ASH : (qi < 4 ? Sp.P.CHAR3 : Sp.P.SMOKE),
                    sz: qi < 4 ? 2 : 1,
                    age: 0,
                    life: 24 + Math.floor(_rand() * 18),
                    bounces: 0,
                    canScorch: false,
                    scorchAtX: 9999
                });
            }
        } else if (kind === "ember") {
            // Gentle glowing embers drifting lazily out of fires near the right border
            for (var em = 0; em < 2; em++) {
                _pushPiece({
                    kind: "spark",
                    x: 1,
                    y: ay + (_rand() - 0.5) * 5,
                    vx: 0.7 + _rand() * 1.4,
                    vy: -0.6 - _rand() * 0.9,
                    grav: -0.01,
                    col: (em === 0) ? Sp.P.FLAME : Sp.P.CORE,
                    sz: 1,
                    age: 0,
                    life: 18 + Math.floor(_rand() * 16),
                    bounces: 0,
                    canScorch: false,
                    scorchAtX: 9999
                });
            }
        }

        _active = true;
        spillCanvas.requestPaint();
    }

    function _step() {
        _tick++;
        var winRects = _pieces.length > 0 ? _windowArtRects() : [];

        for (var wi = _waves.length - 1; wi >= 0; wi--) {
            var wv = _waves[wi];
            wv.age++;
            wv.r = Math.round(4 + (wv.age / wv.maxAge) * wv.maxR);
            if (wv.age >= wv.maxAge) _waves.splice(wi, 1);
        }

        for (var ai = _arcs.length - 1; ai >= 0; ai--) {
            _arcs[ai].age++;
            if (_arcs[ai].age >= _arcs[ai].maxAge) _arcs.splice(ai, 1);
        }

        for (var di = _decals.length - 1; di >= 0; di--) {
            _decals[di].age++;
            if (_decals[di].age >= _decals[di].maxAge) _decals.splice(di, 1);
        }

        for (var pi = _pieces.length - 1; pi >= 0; pi--) {
            var p = _pieces[pi];
            p.prevX = p.x;
            p.prevY = p.y;
            p.x += p.vx;
            p.y += p.vy;
            p.vy += p.grav;
            p.age++;

            // Ricochet off a real window edge or sweet-spot impact plane!
            if (p.canScorch && p.age >= 4 && p.bounces === 0) {
                var hitWin = false;
                for (var rj = 0; rj < winRects.length; rj++) {
                    var wr = winRects[rj];
                    if (p.x >= wr.x && p.x <= wr.x + wr.w && p.y >= wr.y && p.y <= wr.y + wr.h && p.x >= p.scorchAtX) {
                        hitWin = true;
                        break;
                    }
                }
                if (hitWin || p.x >= p.scorchAtX) {
                    p.canScorch = false;
                    p.bounces++;
                    _addDecal(p.x, p.y, p.kind === "brick" ? 4 : 3);
                    p.vx *= -0.32;
                    p.vy = -1.2 - _rand() * 0.9;
                    // Crisp 3-spark ricochet burst on window impact
                    for (var rs = 0; rs < 3; rs++) {
                        _pushPiece({
                            kind: "spark",
                            x: p.x,
                            y: p.y,
                            vx: (rs - 1) * 1.4 + (_rand() - 0.5),
                            vy: -1.4 - _rand() * 1.2,
                            grav: 0.16,
                            col: rs === 0 ? Sp.P.HOT : Sp.P.FLAME,
                            sz: 1,
                            age: 0,
                            life: 10 + Math.floor(_rand() * 8),
                            bounces: 1,
                            canScorch: false,
                            scorchAtX: 9999
                        });
                    }
                }
            }

            // Floor bounce
            if (p.y >= artH - 3 && p.vy > 0) {
                p.y = artH - 3;
                p.vy *= -0.38;
                p.vx *= 0.68;
                p.bounces++;
            }

            if (p.age >= p.life || p.x < -4 || p.x > artW + 6 || p.y < -10) {
                _pieces.splice(pi, 1);
            }
        }

        if (_pieces.length === 0 && _waves.length === 0 && _arcs.length === 0 && _decals.length === 0) {
            _active = false;
        }
        spillCanvas.requestPaint();
    }

    Canvas {
        id: spillCanvas
        x: spill.originX
        y: spill.originY
        width: spill.artW
        height: spill.artH
        transformOrigin: Item.TopLeft
        scale: spill.px
        smooth: false
        antialiasing: false
        renderTarget: Canvas.Image
        renderStrategy: Canvas.Immediate

        onPaint: {
            var ctx = getContext("2d");
            ctx.imageSmoothingEnabled = false;
            ctx.clearRect(0, 0, width, height);
            if (!spill._active) return;

            var pal = spill._hexPal;
            var t = spill._tick;

            function px1(x, y, cIdx) {
                var ix = x | 0, iy = y | 0;
                if (ix < 0 || ix >= width || iy < 0 || iy >= height) return;
                ctx.fillStyle = pal[cIdx];
                ctx.fillRect(ix, iy, 1, 1);
            }
            function linePx(x0, y0, x1, y1, cIdx) {
                x0 = x0 | 0; y0 = y0 | 0; x1 = x1 | 0; y1 = y1 | 0;
                var dx = Math.abs(x1 - x0), dy = -Math.abs(y1 - y0);
                var sx = x0 < x1 ? 1 : -1, sy = y0 < y1 ? 1 : -1;
                var err = dx + dy, guard = 0;
                ctx.fillStyle = pal[cIdx];
                while (guard++ < 400) {
                    if (x0 >= 0 && x0 < width && y0 >= 0 && y0 < height) ctx.fillRect(x0, y0, 1, 1);
                    if (x0 === x1 && y0 === y1) break;
                    var e2 = err << 1;
                    if (e2 >= dy) { err += dy; x0 += sx; }
                    if (e2 <= dx) { err += dx; y0 += sy; }
                }
            }

            // 1. Brief Bayer-dissolving scorch & smoldering ember decals on windows/desktop
            for (var di = 0; di < spill._decals.length; di++) {
                var dc = spill._decals[di];
                var fade = dc.age > dc.maxAge - 26 ? Math.max(0, (dc.maxAge - dc.age) / 26) : 1.0;
                var rad = dc.r;
                var r2 = rad * rad;
                for (var dy = -rad; dy <= rad; dy++) {
                    for (var dx = -rad; dx <= rad; dx++) {
                        var d2 = dx * dx + dy * dy;
                        if (d2 > r2) continue;
                        var px = dc.x + dx;
                        var py = dc.y + dy;
                        var str = (1 - Math.sqrt(d2) / (rad + 0.5)) * 0.85 * fade;
                        if (Sp.BAYER4[((py & 3) << 2) | (px & 3)] < str * 16) {
                            var isRim = d2 > (rad - 1.2) * (rad - 1.2);
                            px1(px, py, d2 < 2.2 ? Sp.P.INK : (isRim ? Sp.P.CHAR3 : Sp.P.CHAR0));
                        }
                    }
                }
                if (dc.age < 42) {
                    px1(dc.x, dc.y, ((t + di) & 2) ? Sp.P.EMBER : Sp.P.FLAME);
                    if (dc.age < 24) px1(dc.x + 1, dc.y, Sp.P.BLOOD);
                    if (dc.age < 16) px1(dc.x, dc.y - 1, Sp.P.CORE);
                }
            }

            // 2. Seam shockwave arcs expanding rightward from the sidebar ink border
            for (var wi = 0; wi < spill._waves.length; wi++) {
                var wv = spill._waves[wi];
                var u = wv.age / wv.maxAge;
                var col = u < 0.35 ? Sp.P.HOT : (u < 0.7 ? Sp.P.CORE : Sp.P.EMBER);
                var segs = Math.max(12, Math.round(wv.r * 1.8));
                for (var rs = 0; rs <= segs; rs++) {
                    var a = -Math.PI * 0.48 + (rs / segs) * Math.PI * 0.96;
                    var sx = Math.round(Math.cos(a) * wv.r);
                    var sy = Math.round(wv.y + Math.sin(a) * wv.r);
                    if (sx >= 0) px1(sx, sy, col);
                }
            }

            // 3. Forked lightning seam tendrils crackling onto the adjacent window edge
            for (var ai = 0; ai < spill._arcs.length; ai++) {
                var arc = spill._arcs[ai];
                var bright = arc.age < 4;
                var acol = bright ? Sp.P.HOT : Sp.P.CORE;
                for (var aj = 0; aj < arc.pts.length - 1; aj++) {
                    var a0 = arc.pts[aj], a1 = arc.pts[aj + 1];
                    if (bright) linePx(a0.x, a0.y + 1, a1.x, a1.y + 1, Sp.P.EMBER);
                    linePx(a0.x, a0.y, a1.x, a1.y, acol);
                }
            }

            // 4. Chunky tumbling PS2 bricks, flaming shards & sparks
            for (var pi = 0; pi < spill._pieces.length; pi++) {
                var p = spill._pieces[pi];
                var ix = Math.round(p.x);
                var iy = Math.round(p.y);
                if (p.kind === "brick") {
                    // Chunky 2x2 tumbling brick with hard 1px INK shadow underside
                    px1(ix + 1, iy + 2, Sp.P.INK);
                    px1(ix + 2, iy + 1, Sp.P.INK);
                    ctx.fillStyle = pal[p.col];
                    ctx.fillRect(ix, iy, 2, 2);
                    if ((p.age + pi) % 4 === 0) px1(ix, iy, Sp.P.BONE2);
                } else if (p.kind === "flame") {
                    // Blazing flying shard with hot tip and ember wake
                    if (p.prevX !== undefined) {
                        px1(Math.round(p.prevX), Math.round(p.prevY), Sp.P.BLOOD);
                    }
                    px1(ix, iy + 1, Sp.P.EMBER);
                    px1(ix, iy, (t & 1) ? Sp.P.CORE : p.col);
                    px1(ix + 1, iy, Sp.P.HOT);
                } else {
                    px1(ix, iy, p.col);
                }
            }
        }
    }

    Timer {
        id: spillTimer
        interval: 66 // 15 fps stepped PS2 animation
        repeat: true
        running: spill.visible && spill._active && !spill.reducedMotion
        onTriggered: spill._step()
    }
}
