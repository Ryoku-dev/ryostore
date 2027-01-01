// SPDX-License-Identifier: GPL-3.0-only
// Deterministic seeded city generator & integer pixel-buffer renderer for PixelCity.
// Round 2: varied silhouettes (setback garden, billboard truss, HOTEL blade sign,
// glass-block stairwell, arched windows, painted faded wall ad, satellite dishes,
// dynamic laundry lines), rich window life, and size-robust responsive floor counts
// from 240x600 to 360x1440 (px = 2..4).
.pragma library
.import "Sprites.js" as Sp

function makeRng(seed) {
    var s = seed >>> 0;
    return function() {
        s = (s + 0x6D2B79F5) >>> 0;
        var t = Math.imul(s ^ (s >>> 15), 1 | s);
        t = (t + Math.imul(t ^ (t >>> 7), 61 | t)) ^ t;
        return ((t ^ (t >>> 14)) >>> 0) / 4294967296;
    };
}

function packColor(c) {
    var r = Math.max(0, Math.min(255, Math.round(c.r * 255)));
    var g = Math.max(0, Math.min(255, Math.round(c.g * 255)));
    var b = Math.max(0, Math.min(255, Math.round(c.b * 255)));
    return ((255 << 24) | (b << 16) | (g << 8) | r) >>> 0;
}

function makePalette(pyro) {
    return [
        packColor(pyro.ink),   // 0
        packColor(pyro.char0), // 1
        packColor(pyro.char1), // 2
        packColor(pyro.char2), // 3
        packColor(pyro.char3), // 4
        packColor(pyro.smoke), // 5
        packColor(pyro.ash),   // 6
        packColor(pyro.bone),  // 7
        packColor(pyro.bone2), // 8
        packColor(pyro.coal),  // 9
        packColor(pyro.blood), // 10
        packColor(pyro.ember), // 11
        packColor(pyro.flame), // 12
        packColor(pyro.core),  // 13
        packColor(pyro.hot)    // 14
    ];
}

// ── Pixel-buffer drawing primitives ────────────────────────────────────
function Surface(w, h, pal) {
    this.w = w;
    this.h = h;
    this.pal = pal;
    this.buf = new Uint32Array(w * h);
}

Surface.prototype.clear = function(colIdx) {
    this.buf.fill(this.pal[colIdx]);
};

Surface.prototype.px = function(x, y, colIdx) {
    var ix = x | 0;
    var iy = y | 0;
    if (ix < 0 || ix >= this.w || iy < 0 || iy >= this.h) return;
    this.buf[iy * this.w + ix] = this.pal[colIdx];
};

Surface.prototype.pxRaw = function(x, y, col32) {
    var ix = x | 0;
    var iy = y | 0;
    if (ix < 0 || ix >= this.w || iy < 0 || iy >= this.h) return;
    this.buf[iy * this.w + ix] = col32;
};

Surface.prototype.rect = function(x, y, w, h, colIdx) {
    var x0 = Math.max(0, x | 0);
    var y0 = Math.max(0, y | 0);
    var x1 = Math.min(this.w, (x + w) | 0);
    var y1 = Math.min(this.h, (y + h) | 0);
    var c = this.pal[colIdx];
    var rw = this.w;
    var b = this.buf;
    for (var py = y0; py < y1; py++) {
        var row = py * rw;
        for (var px = x0; px < x1; px++) b[row + px] = c;
    }
};

Surface.prototype.rectOutline = function(x, y, w, h, colIdx) {
    this.rect(x, y, w, 1, colIdx);
    this.rect(x, y + h - 1, w, 1, colIdx);
    this.rect(x, y, 1, h, colIdx);
    this.rect(x + w - 1, y, 1, h, colIdx);
};

Surface.prototype.ditherV = function(x, y, w, h, colA, colB) {
    var x0 = Math.max(0, x | 0);
    var y0 = Math.max(0, y | 0);
    var x1 = Math.min(this.w, (x + w) | 0);
    var y1 = Math.min(this.h, (y + h) | 0);
    var ca = this.pal[colA];
    var cb = this.pal[colB];
    var rw = this.w;
    var b = this.buf;
    var denom = Math.max(1, h - 1);
    for (var py = y0; py < y1; py++) {
        var row = py * rw;
        var by = (py & 3) << 2;
        var thresh = ((py - y) / denom) * 16;
        for (var px = x0; px < x1; px++) {
            b[row + px] = Sp.BAYER4[by | (px & 3)] < thresh ? cb : ca;
        }
    }
};

Surface.prototype.ditherMask = function(x, y, w, h, colIdx, t) {
    var x0 = Math.max(0, x | 0);
    var y0 = Math.max(0, y | 0);
    var x1 = Math.min(this.w, (x + w) | 0);
    var y1 = Math.min(this.h, (y + h) | 0);
    var c = this.pal[colIdx];
    var rw = this.w;
    var b = this.buf;
    var thresh = t * 16;
    for (var py = y0; py < y1; py++) {
        var row = py * rw;
        var by = (py & 3) << 2;
        for (var px = x0; px < x1; px++) {
            if (Sp.BAYER4[by | (px & 3)] < thresh) b[row + px] = c;
        }
    }
};

Surface.prototype.line = function(x0, y0, x1, y1, colIdx) {
    x0 = x0 | 0; y0 = y0 | 0; x1 = x1 | 0; y1 = y1 | 0;
    var dx = Math.abs(x1 - x0);
    var dy = -Math.abs(y1 - y0);
    var sx = x0 < x1 ? 1 : -1;
    var sy = y0 < y1 ? 1 : -1;
    var err = dx + dy;
    var c = this.pal[colIdx];
    var guard = 0;
    while (guard++ < 1200) {
        this.pxRaw(x0, y0, c);
        if (x0 === x1 && y0 === y1) break;
        var e2 = err << 1;
        if (e2 >= dy) { err += dy; x0 += sx; }
        if (e2 <= dx) { err += dx; y0 += sy; }
    }
};

Surface.prototype.circleFill = function(cx, cy, r, colIdx) {
    var rr = r * r;
    var c = this.pal[colIdx];
    for (var dy = -r; dy <= r; dy++) {
        for (var dx = -r; dx <= r; dx++) {
            if (dx * dx + dy * dy <= rr) this.pxRaw((cx + dx) | 0, (cy + dy) | 0, c);
        }
    }
};

Surface.prototype.sprite = function(rows, x, y, flipX, remap) {
    var h = rows.length;
    if (h === 0) return;
    var w = rows[0].length;
    var bx = x | 0;
    var by = y | 0;
    for (var sy = 0; sy < h; sy++) {
        var r = rows[sy];
        for (var sx = 0; sx < r.length; sx++) {
            var ch = r.charAt(sx);
            if (ch === "." || ch === " ") continue;
            var idx = Sp.CHAR_TO_IDX[ch];
            if (idx === undefined) continue;
            if (remap && remap[idx] !== undefined) idx = remap[idx];
            var dx = flipX ? (w - 1 - sx) : sx;
            this.px(bx + dx, by + sy, idx);
        }
    }
};

Surface.prototype.text = function(str, x, y, colIdx, spacing, flickerIdx, scale) {
    var cx = x | 0;
    var cy = y | 0;
    var sc = scale || 1;
    var sp = spacing === undefined ? 1 : spacing;
    var s = str.toUpperCase();
    for (var i = 0; i < s.length; i++) {
        if (flickerIdx !== undefined && i === flickerIdx) {
            cx += 3 * sc + sp;
            continue;
        }
        var ch = s.charAt(i);
        var g = Sp.FONT_3X5[ch];
        if (!g) { cx += 3 * sc + sp; continue; }
        for (var gy = 0; gy < 5; gy++) {
            var row = g[gy];
            for (var gx = 0; gx < 3; gx++) {
                if (row.charAt(gx) === "#") {
                    if (sc === 1) this.px(cx + gx, cy + gy, colIdx);
                    else this.rect(cx + gx * sc, cy + gy * sc, sc, sc, colIdx);
                }
            }
        }
        cx += 3 * sc + sp;
    }
};

Surface.prototype.drawFire = function(cx, baseY, width, height, tick, intensity) {
    var ramp = [Sp.P.COAL, Sp.P.BLOOD, Sp.P.EMBER, Sp.P.FLAME, Sp.P.CORE, Sp.P.HOT];
    var h = Math.max(2, Math.round(height * intensity));
    var hw = Math.max(1, Math.round(width * 0.5));
    for (var dy = 0; dy < h; dy++) {
        var py = (baseY - dy) | 0;
        var normY = dy / h;
        var wave = Math.sin((tick * 0.9) + dy * 0.85) * 0.9 + Math.cos((tick * 0.55) - dy * 0.4) * 0.5;
        var rowW = Math.max(1, Math.round(hw * (1 - normY * 0.82)));
        var shiftX = Math.round(wave * normY);
        for (var dx = -rowW; dx <= rowW; dx++) {
            var px = (cx + dx + shiftX) | 0;
            var dist = Math.abs(dx) / Math.max(1, rowW + 0.5);
            var heat = (1 - normY * 0.93) * 1.18 - dist * 0.56 + (Math.sin(tick * 1.3 + px * 1.7 + py * 0.9) * 0.12);
            if (heat < 0.08) continue;
            var fIdx = heat * 5.2;
            var i0 = Math.max(0, Math.min(4, Math.floor(fIdx)));
            var frac = fIdx - i0;
            var bayer = Sp.BAYER4[((py & 3) << 2) | (px & 3)] / 16;
            var col = (frac > bayer && i0 < 5) ? ramp[i0 + 1] : ramp[i0];
            this.px(px, py, col);
        }
    }
};

// Hard-edged stepped Bayer-dithered light cone (zero alpha blur!)
Surface.prototype.lightCone = function(apexX, apexY, topW, botW, height, colIdx, strength, invertDarkOnly) {
    var y0 = apexY | 0;
    var h = height | 0;
    var rw = this.w;
    var b = this.buf;
    var col32 = this.pal[colIdx];
    var d0 = this.pal[0], d1 = this.pal[1], d2 = this.pal[2], d3 = this.pal[3];
    for (var dy = 0; dy < h; dy++) {
        var py = y0 + dy;
        if (py < 0 || py >= this.h) continue;
        var t = dy / Math.max(1, h - 1);
        var halfW = (topW + (botW - topW) * t) * 0.5;
        var xStart = Math.max(0, Math.floor(apexX - halfW));
        var xEnd = Math.min(this.w - 1, Math.ceil(apexX + halfW));
        var by = (py & 3) << 2;
        var falloff = (1 - t * 0.82) * strength;
        for (var px = xStart; px <= xEnd; px++) {
            var edge = Math.abs(px - apexX) / Math.max(1, halfW);
            var local = falloff * (1 - edge * edge * 0.85);
            if (local <= 0) continue;
            if (Sp.BAYER4[by | (px & 3)] < local * 16) {
                var off = py * rw + px;
                if (invertDarkOnly) {
                    var cur = b[off];
                    if (cur === d0 || cur === d1 || cur === d2 || cur === d3) b[off] = col32;
                } else {
                    b[off] = col32;
                }
            }
        }
    }
};

// Stepped diagonal Bayer searchlight cone sweeping the sky!
Surface.prototype.searchlight = function(baseX, baseY, angleRad, len, spreadRad, colIdx, strength) {
    var dirX = Math.sin(angleRad);
    var dirY = -Math.cos(angleRad);
    var perpX = Math.cos(angleRad);
    var perpY = Math.sin(angleRad);
    var halfTan = Math.tan(spreadRad);
    for (var d = 0; d < len; d++) {
        var cx = baseX + dirX * d;
        var cy = baseY + dirY * d;
        var hw = 1 + d * halfTan;
        var fade = (1 - (d / len) * 0.65) * strength;
        for (var s = -Math.ceil(hw); s <= Math.ceil(hw); s++) {
            var px = Math.round(cx + perpX * s);
            var py = Math.round(cy + perpY * s);
            if (px < 0 || px >= this.w || py < 0 || py >= this.h) continue;
            var e = Math.abs(s) / Math.max(1, hw);
            var val = fade * (1 - e * e * 0.8);
            var by = Sp.BAYER4[((py & 3) << 2) | (px & 3)] / 16;
            if (by < val) {
                this.px(px, py, (e < 0.35 && d < len * 0.72) ? Sp.P.CORE : colIdx);
            }
        }
    }
};

// Draw potted silhouette plant on setback roof / window
function drawPlantSilhouette(surf, x, y, h) {
    surf.rect(x, y - 2, 4, 3, Sp.P.CHAR3);
    surf.rect(x - 1, y - 3, 6, 1, Sp.P.SMOKE);
    surf.rect(x + 1, y - h, 2, h - 3, Sp.P.CHAR3);
    surf.rect(x, y - h + 1, 4, 2, Sp.P.SMOKE);
    surf.px(x + 1, y - h - 1, Sp.P.CHAR3);
    surf.px(x + 3, y - h + 2, Sp.P.CHAR3);
}

// ── Responsive City Generator ──────────────────────────────────────────
function buildCity(artW, artH, seed, pyro) {
    var rng = makeRng(seed);
    var pal = makePalette(pyro);
    var surf = new Surface(artW, artH, pal);

    // Fixed-scale street level (NEVER squash sprites!)
    var roadH = 22;
    var sidewalkH = 12;
    var shopH = 38;
    var roadY = artH - roadH;
    var sidewalkY = roadY - sidewalkH;
    var shopTopY = sidewalkY - shopH;

    // Proportional widths for 3 strongly distinct buildings (scales 240..360+)
    var b0W = Math.floor(artW * 0.34);
    var b1X = b0W + 2;                                      // 2px alley gap!
    var b1W = Math.floor(artW * 0.32);
    var b2X = b1X + b1W + 2;                                // 2px alley gap!
    var b2W = artW - b2X;

    // Strong asymmetric skyline heights (responsive to artH ~175..466+)
    var skyHead = Math.max(46, Math.min(82, Math.round(artH * 0.19)));
    var roof1 = skyHead;                                    // tallest center tower
    var roof0 = skyHead + Math.round(Math.min(48, Math.max(24, artH * 0.10))); // lower left setback!
    var roof2 = skyHead + Math.round(Math.min(28, Math.max(12, artH * 0.055))); // medium right

    // Ensure enough room for floors even at 240x700 (artH ~233)
    if (shopTopY - roof0 < 62) {
        roof1 = Math.max(36, shopTopY - 110);
        roof2 = roof1 + 12;
        roof0 = roof1 + 24;
    }

    var buildings = [
        { id: 0, x: 0,   y: roof0, w: b0W, h: shopTopY - roof0, wallCol: Sp.P.CHAR2, altCol: Sp.P.CHAR1, trimCol: Sp.P.CHAR3, style: "arched" },
        { id: 1, x: b1X, y: roof1, w: b1W, h: shopTopY - roof1, wallCol: Sp.P.CHAR1, altCol: Sp.P.CHAR2, trimCol: Sp.P.SMOKE, style: "glassblock" },
        { id: 2, x: b2X, y: roof2, w: b2W, h: shopTopY - roof2, wallCol: Sp.P.CHAR2, altCol: Sp.P.CHAR3, trimCol: Sp.P.CHAR3, style: "industrial" }
    ];

    // 1. Night sky (ink -> char0 Bayer transition + warm horizon wisps)
    surf.clear(Sp.P.INK);
    surf.ditherV(0, Math.round(roof1 * 0.12), artW, Math.round(roof1 * 0.36), Sp.P.INK, Sp.P.CHAR0);
    surf.rect(0, Math.round(roof1 * 0.48), artW, shopTopY, Sp.P.CHAR0);

    for (var ci = 0; ci < 3; ci++) {
        var cx = Math.floor(rng() * Math.max(10, artW - 22));
        var cy = Math.floor(6 + rng() * Math.max(12, roof1 - 22));
        var cw = 18 + Math.floor(rng() * 18);
        surf.ditherMask(cx, cy, cw, 2, Sp.P.CHAR1, 0.5);
        surf.ditherMask(cx + 4, cy - 1, cw - 8, 1, Sp.P.CHAR1, 0.35);
    }

    // Crescent moon (top right)
    var moonX = artW - 15;
    var moonY = 13;
    surf.circleFill(moonX, moonY, 4, Sp.P.BONE2);
    surf.circleFill(moonX + 2, moonY - 1, 4, Sp.P.INK);
    surf.px(moonX - 3, moonY - 2, Sp.P.BONE);
    surf.px(moonX - 4, moonY, Sp.P.BONE);
    surf.px(moonX - 3, moonY + 2, Sp.P.BONE);

    // Stars
    var stars = [];
    for (var si = 0; si < 30; si++) {
        var sx = Math.floor(rng() * artW);
        var sy = Math.floor(2 + rng() * Math.max(10, roof0 - 8));
        if (Math.abs(sx - moonX) < 8 && Math.abs(sy - moonY) < 8) continue;
        var sCol = rng() < 0.24 ? Sp.P.ASH : Sp.P.SMOKE;
        surf.px(sx, sy, sCol);
        stars.push({ x: sx, y: sy, col: sCol, twinkle: rng() < 0.35, phase: Math.floor(rng() * 20) });
    }

    // 2. Far silhouette skyline towers (deep depth)
    var farCols = [
        { x: 0, w: Math.round(artW * 0.14), h: 28 },
        { x: Math.round(artW * 0.13), w: Math.round(artW * 0.12), h: 18 },
        { x: Math.round(artW * 0.25), w: Math.round(artW * 0.14), h: 34 },
        { x: Math.round(artW * 0.62), w: Math.round(artW * 0.14), h: 28 },
        { x: Math.round(artW * 0.77), w: Math.round(artW * 0.12), h: 19 },
        { x: Math.round(artW * 0.88), w: Math.round(artW * 0.14), h: 31 }
    ];
    for (var bi = 0; bi < farCols.length; bi++) {
        var bt = farCols[bi];
        var bTop = Math.max(18, roof1 + 10 - bt.h);
        surf.rect(bt.x, bTop, bt.w, roof0 + 30 - bTop, Sp.P.CHAR1);
        surf.rect(bt.x, bTop, bt.w, 1, Sp.P.CHAR2);
        for (var fy = bTop + 3; fy < roof0 + 6; fy += 4) {
            for (var fx = bt.x + 2; fx < bt.x + bt.w - 2; fx += 3) {
                if (rng() < 0.26) {
                    surf.px(fx, fy, rng() < 0.25 ? Sp.P.FLAME : (rng() < 0.5 ? Sp.P.EMBER : Sp.P.COAL));
                }
            }
        }
    }
    var mastX = Math.min(artW - 4, Math.round(artW * 0.94));
    var mastTop = Math.max(6, roof1 - 24);
    surf.line(mastX, roof2, mastX, mastTop, Sp.P.CHAR3);
    surf.px(mastX - 1, mastTop + 4, Sp.P.CHAR3);
    surf.px(mastX + 1, mastTop + 4, Sp.P.CHAR3);
    var beacons = [{ x: mastX, y: mastTop, phase: 0 }];

    // 3. Memorable Rooftop Structures
    // ── Left setback terrace garden + water tower! ──
    var wtX = 3;
    var wtW = Math.min(15, Math.max(11, Math.floor(b0W * 0.42)));
    var wtTankY = roof0 - 22;
    var wtTankH = 12;
    surf.line(wtX + 1, roof0, wtX + 3, wtTankY + wtTankH, Sp.P.CHAR3);
    surf.line(wtX + wtW - 2, roof0, wtX + wtW - 4, wtTankY + wtTankH, Sp.P.CHAR3);
    surf.line(wtX + 5, roof0, wtX + 5, wtTankY + wtTankH, Sp.P.CHAR2);
    surf.line(wtX + 2, roof0 - 5, wtX + wtW - 3, wtTankY + wtTankH + 2, Sp.P.INK);
    surf.line(wtX + wtW - 3, roof0 - 5, wtX + 2, wtTankY + wtTankH + 2, Sp.P.INK);
    surf.rect(wtX, wtTankY, wtW, wtTankH, Sp.P.CHAR3);
    surf.rect(wtX, wtTankY, 1, wtTankH, Sp.P.SMOKE);
    surf.rect(wtX + wtW - 2, wtTankY, 2, wtTankH, Sp.P.INK);
    surf.rect(wtX + 4, wtTankY, 1, wtTankH, Sp.P.CHAR2);
    surf.rect(wtX + 8, wtTankY, 1, wtTankH, Sp.P.CHAR2);
    surf.rect(wtX, wtTankY + 2, wtW, 1, Sp.P.INK);
    surf.rect(wtX, wtTankY + 6, wtW, 1, Sp.P.INK);
    surf.rect(wtX, wtTankY + 10, wtW, 1, Sp.P.INK);
    for (var ry = 0; ry < 6; ry++) {
        var rSpan = Math.max(2, wtW + 2 - ry * 2);
        var rx = wtX - 1 + ry;
        surf.rect(rx, wtTankY - 1 - ry, rSpan, 1, ry > 3 ? Sp.P.ASH : Sp.P.SMOKE);
        surf.px(rx + rSpan - 1, wtTankY - 1 - ry, Sp.P.INK);
    }
    // Setback garden silhouettes on left roof!
    if (b0W > 22) {
        surf.rect(b0W - 14, roof0 - 3, 14, 3, Sp.P.CHAR2);
        surf.rect(b0W - 14, roof0 - 3, 14, 1, Sp.P.SMOKE);
        drawPlantSilhouette(surf, b0W - 12, roof0 - 3, 8);
        drawPlantSilhouette(surf, b0W - 6, roof0 - 3, 6);
    }
    var chimneyLeft = { x: Math.max(2, b0W - 16), y: roof0 - 9, w: 5, h: 9 };

    // ── Center tower: bold rooftop billboard steel frame + bulkhead + antenna + dish! ──
    var bbW = Math.min(30, b1W - 2);
    var bbX = b1X + Math.floor((b1W - bbW) / 2);
    var bbH = 11;
    var bbY = roof1 - bbH - 5;
    // Steel truss legs
    surf.rect(bbX + 2, bbY + bbH, 2, 5, Sp.P.CHAR3);
    surf.rect(bbX + bbW - 4, bbY + bbH, 2, 5, Sp.P.CHAR3);
    surf.line(bbX + 4, bbY + bbH, bbX + 9, roof1, Sp.P.SMOKE);
    surf.line(bbX + bbW - 5, bbY + bbH, bbX + bbW - 10, roof1, Sp.P.SMOKE);
    // Billboard iron frame
    surf.rect(bbX - 1, bbY - 1, bbW + 2, bbH + 2, Sp.P.INK);
    surf.rect(bbX, bbY, bbW, bbH, Sp.P.CHAR0);
    surf.rectOutline(bbX, bbY, bbW, bbH, Sp.P.CHAR3);
    var roofSign = {
        x: bbX + 1,
        y: bbY + 1,
        w: bbW - 2,
        h: bbH - 2,
        word: "OPEN",
        col: Sp.P.EMBER,
        hiCol: Sp.P.CORE,
        flickerIdx: 2,
        type: "billboard"
    };
    // TV antenna rising past billboard
    var antX = b1X + Math.floor(b1W * 0.2);
    surf.line(antX, roof1, antX, Math.max(3, bbY - 12), Sp.P.SMOKE);
    surf.line(antX - 4, Math.max(5, bbY - 9), antX + 4, Math.max(5, bbY - 9), Sp.P.SMOKE);
    surf.line(antX - 2, Math.max(3, bbY - 12), antX + 2, Math.max(3, bbY - 12), Sp.P.ASH);
    beacons.push({ x: antX, y: Math.max(2, bbY - 13), phase: 6 });

    // ── Right building: stepped parapet + chimney + exhaust vent + satellite dish! ──
    // Stepped gable
    surf.rect(b2X + 2, roof2 - 4, Math.max(8, b2W - 10), 4, Sp.P.CHAR2);
    surf.rect(b2X + 2, roof2 - 4, Math.max(8, b2W - 10), 1, Sp.P.SMOKE);
    var ventX = b2X + 3;
    var ventY = roof2 - 10;
    surf.rect(ventX, ventY, 6, 6, Sp.P.SMOKE);
    surf.rect(ventX - 1, ventY - 1, 8, 2, Sp.P.ASH);
    surf.rect(ventX + 1, ventY + 2, 4, 3, Sp.P.INK);
    var roofChimney = { x: Math.min(artW - 12, b2X + Math.floor(b2W * 0.45)), y: roof2 - 13, w: 8, h: 13 };
    surf.rect(roofChimney.x, roofChimney.y, roofChimney.w, roofChimney.h, Sp.P.CHAR3);
    surf.rect(roofChimney.x - 1, roofChimney.y, roofChimney.w + 2, 2, Sp.P.SMOKE);
    surf.rect(roofChimney.x + roofChimney.w - 1, roofChimney.y, 1, roofChimney.h, Sp.P.INK);
    // Satellite dish pointed toward upper-left sky!
    var dishX = artW - 8;
    var dishY = roof2 - 6;
    surf.rect(dishX, dishY + 3, 2, 4, Sp.P.SMOKE);
    surf.line(dishX - 3, dishY - 1, dishX + 2, dishY + 4, Sp.P.ASH);
    surf.line(dishX - 2, dishY - 2, dishX + 3, dishY + 3, Sp.P.BONE2);
    surf.line(dishX - 1, dishY + 1, dishX - 4, dishY - 2, Sp.P.SMOKE);
    surf.px(dishX - 4, dishY - 2, Sp.P.ASH);

    // 4. Alley gaps (2px deep ink shafts)
    surf.rect(b0W, roof1, 2, shopTopY - roof1, Sp.P.INK);
    surf.rect(b1X + b1W, roof1, 2, shopTopY - roof1, Sp.P.INK);

    // 5. Building Facades (brick coursing, cornices, pilasters, faded wall ad!)
    for (var i = 0; i < buildings.length; i++) {
        var bld = buildings[i];
        surf.rect(bld.x, bld.y, bld.w, bld.h, bld.wallCol);

        for (var by = bld.y + 5; by < bld.y + bld.h; by += 3) {
            var offset = ((by / 3) | 0) % 2 === 0 ? 0 : 3;
            for (var bx = bld.x + offset; bx < bld.x + bld.w - 1; bx += 6) {
                if (rng() < 0.44) surf.rect(bx, by, 4, 2, bld.altCol);
                if (rng() < 0.14) surf.px(bx + 1, by, Sp.P.CHAR3);
            }
            if (rng() < 0.35) surf.ditherMask(bld.x + 1, by + 2, bld.w - 2, 1, Sp.P.INK, 0.24);
        }

        // Edge shading
        surf.rect(bld.x, bld.y, 1, bld.h, bld.id === 1 ? Sp.P.CHAR3 : Sp.P.CHAR1);
        surf.rect(bld.x + bld.w - 1, bld.y, 1, bld.h, Sp.P.INK);

        // Heavy overhanging cornice
        surf.rect(bld.x, bld.y, bld.w, 2, Sp.P.SMOKE);
        surf.rect(bld.x, bld.y + 2, bld.w, 2, bld.trimCol);
        surf.rect(bld.x, bld.y + 4, bld.w, 1, Sp.P.INK);
        for (var dx = bld.x + 1; dx < bld.x + bld.w - 1; dx += 4) {
            surf.rect(dx, bld.y + 4, 2, 2, Sp.P.CHAR3);
            surf.px(dx + 1, bld.y + 5, Sp.P.INK);
        }

        // Bottom belt course
        surf.rect(bld.x, shopTopY - 3, bld.w, 2, Sp.P.SMOKE);
        surf.rect(bld.x, shopTopY - 1, bld.w, 1, Sp.P.INK);
    }

    // Drainpipe on center left edge
    surf.rect(b1X + 1, roof1 + 6, 2, shopTopY - roof1 - 6, Sp.P.CHAR0);
    surf.rect(b1X + 1, roof1 + 6, 1, shopTopY - roof1 - 6, Sp.P.CHAR3);
    for (var py = roof1 + 14; py < shopTopY; py += 20) surf.rect(b1X, py, 4, 1, Sp.P.SMOKE);

    // ── Big Faded Painted Wall Ad on right building side bay (breaks up grid!) ──
    var adY = roof2 + 34;
    var adH = 38;
    var adW = Math.min(b2W - 4, 28);
    var adX = b2X + Math.floor((b2W - adW) / 2);
    if (adY + adH < shopTopY - 30 && adW >= 20) {
        surf.rect(adX, adY, adW, adH, Sp.P.COAL);
        surf.ditherMask(adX + 1, adY + 1, adW - 2, adH - 2, Sp.P.CHAR2, 0.16);
        surf.rectOutline(adX, adY, adW, adH, Sp.P.BLOOD);
        surf.text("CIGS", adX + Math.floor((adW - 15) / 2), adY + 5, Sp.P.BONE, 1, -1);
        surf.text("2FOR", adX + Math.floor((adW - 15) / 2), adY + 14, Sp.P.BONE2, 1, -1);
        surf.text("ONE",  adX + Math.floor((adW - 11) / 2), adY + 23, Sp.P.FLAME, 1, -1);
        surf.rect(adX + 4, adY + 32, adW - 10, 2, Sp.P.BONE2);
        surf.rect(adX + adW - 6, adY + 32, 3, 2, Sp.P.EMBER);
    }

    // ── Vertical "HOTEL" blade sign with a dead letter protruding between Center & Right! ──
    var bladeSign = {
        x: b1X + b1W - 2,
        y: roof1 + 36,
        w: 7,
        h: 34,
        word: "HOTEL",
        col: Sp.P.FLAME,
        hiCol: Sp.P.HOT,
        flickerIdx: 1, // dead/sputtering 'O' -> "H TEL"
        type: "blade"
    };
    surf.rect(bladeSign.x - 1, bladeSign.y - 1, bladeSign.w + 2, bladeSign.h + 2, Sp.P.INK);
    surf.rect(bladeSign.x, bladeSign.y, bladeSign.w, bladeSign.h, Sp.P.CHAR0);
    surf.rect(bladeSign.x - 3, bladeSign.y + 4, 3, 1, Sp.P.ASH);
    surf.rect(bladeSign.x - 3, bladeSign.y + bladeSign.h - 5, 3, 1, Sp.P.ASH);

    // 6. Varied, Responsive Addressable Windows!
    var windows = [];
    var winId = 0;
    var floorH = 27; // fixed crisp floor pitch -> taller strips add more floors!

    function addWindowsForBuilding(bld, style) {
        var topPad = 14;
        var botPad = 10;
        var usableH = bld.h - topPad - botPad;
        var floors = Math.max(2, Math.floor(usableH / floorH));
        var stepY = Math.floor(usableH / floors);

        var winW = style === "glassblock" ? 7 : 8;
        var winH = 14;
        var cols = style === "glassblock"
            ? Math.max(2, Math.min(3, Math.floor((bld.w - 6) / 10)))
            : Math.max(2, Math.floor((bld.w - 5) / 12));
        if (bld.w < 26) cols = 2;
        var totalW = cols * winW;
        var gapX = Math.max(2, Math.floor((bld.w - 4 - totalW) / (cols + 1)));

        for (var fl = 0; fl < floors; fl++) {
            var wy = bld.y + topPad + fl * stepY;
            // Subtle masonry belt ledge every 2 floors
            if (fl > 0 && fl % 2 === 0) {
                surf.rect(bld.x, wy - 6, bld.w, 1, Sp.P.CHAR3);
                surf.rect(bld.x, wy - 5, bld.w, 1, Sp.P.INK);
            }
            for (var c = 0; c < cols; c++) {
                var wx = bld.x + 2 + gapX + c * (winW + gapX);
                var isGlassBlock = (style === "glassblock" && c === Math.floor(cols / 2));

                // Skip windows occluded by painted wall ad on right building!
                if (bld.id === 2 && adY + adH < shopTopY - 30 && adW >= 18) {
                    if (wy + winH > adY - 2 && wy < adY + adH + 2) continue;
                }

                // Recessed ink shadow & lintel/sill
                var isArched = (style === "arched" && fl <= 1);
                surf.rect(wx - 1, wy - 1, winW + 2, winH + 2, Sp.P.INK);
                if (isArched) {
                    // Arched stone voussoir header!
                    surf.rect(wx, wy - 3, winW, 2, Sp.P.SMOKE);
                    surf.rect(wx + 1, wy - 4, winW - 2, 1, Sp.P.ASH);
                    surf.px(wx + Math.floor(winW / 2), wy - 4, Sp.P.BONE2);
                } else {
                    surf.rect(wx - 2, wy - 3, winW + 4, 2, Sp.P.SMOKE);
                    surf.rect(wx - 1, wy - 2, winW + 2, 1, Sp.P.CHAR3);
                }
                surf.rect(wx - 2, wy + winH, winW + 4, 1, Sp.P.ASH);
                surf.rect(wx - 2, wy + winH + 1, winW + 4, 1, Sp.P.INK);

                var hasAC = !isGlassBlock && !isArched && rng() < 0.22 && fl > 0;
                var hasPlant = !hasAC && !isGlassBlock && rng() < 0.16;

                var lit = isGlassBlock ? (rng() < 0.72) : (rng() < 0.42);
                var heatRoll = rng();
                var heat = isGlassBlock ? 1 : (heatRoll < 0.24 ? 0 : (heatRoll < 0.68 ? 1 : 2));

                // Rich interior life: >= 55% of lit windows have a living scene!
                var scenes = ["", "", "", "desk", "tv", "smoke", "dance", "iron", "cat", "plant"];
                var scene = isGlassBlock ? "" : scenes[Math.floor(rng() * scenes.length)];

                windows.push({
                    id: winId++,
                    bld: bld.id,
                    floor: floors - 1 - fl,
                    row: fl,
                    col: c,
                    x: wx, y: wy, w: winW, h: winH,
                    isGlassBlock: isGlassBlock,
                    isArched: isArched,
                    lit: lit,
                    baseLit: lit,
                    heat: heat,
                    curtain: isGlassBlock ? 0 : Math.floor(rng() * 4),
                    hasAC: hasAC,
                    hasPlant: hasPlant,
                    scene: scene,
                    overrideMode: "",
                    flickerTick: Math.floor(rng() * 40),
                    candlePhase: Math.floor(rng() * 12)
                });
            }
        }
        return floors;
    }

    var fl0 = addWindowsForBuilding(buildings[0], "arched");
    var fl1 = addWindowsForBuilding(buildings[1], "glassblock");
    var fl2 = addWindowsForBuilding(buildings[2], "industrial");
    var maxRows = Math.max(fl0, fl1, fl2);

    // 7. Iron Fire Escapes (left building spans dynamically across all floors!)
    var feLandings = [];
    var feX0 = buildings[0].x + 2;
    var feW0 = buildings[0].w - 5;
    var step0 = Math.floor((buildings[0].h - 24) / fl0);
    for (var fi = 1; fi < fl0; fi++) {
        var fy = buildings[0].y + 14 + fi * step0 - 2;
        if (fy > shopTopY - 12) continue;
        feLandings.push({ bld: 0, floor: fl0 - 1 - fi, x: feX0 + 2, w: feW0 - 4, y: fy });
    }
    var feX1 = buildings[1].x + 2;
    var feW1 = Math.min(13, Math.floor(b1W * 0.42));
    var step1 = Math.floor((buildings[1].h - 24) / fl1);
    for (var f1 = 1; f1 < fl1; f1++) {
        var f1y = buildings[1].y + 14 + f1 * step1 - 1;
        if (f1y > shopTopY - 12) continue;
        feLandings.push({ bld: 1, floor: fl1 - 1 - f1, x: feX1 + 1, w: feW1 - 2, y: f1y });
    }
    // Drop-down emergency ladder at bottom of left fire escape
    var botFe = null;
    for (var bfi = feLandings.length - 1; bfi >= 0; bfi--) {
        if (feLandings[bfi].bld === 0) { botFe = feLandings[bfi]; break; }
    }
    if (botFe) {
        surf.line(botFe.x + 2, botFe.y, botFe.x + 2, shopTopY - 2, Sp.P.INK);
        surf.line(botFe.x + 5, botFe.y, botFe.x + 5, shopTopY - 2, Sp.P.INK);
        for (var ly = botFe.y + 3; ly < shopTopY - 2; ly += 4) {
            surf.rect(botFe.x + 2, ly, 4, 1, Sp.P.CHAR3);
        }
    }

    // 8. Laundry lines strung across alley gaps & front facade bays!
    var laundryLines = [];
    if (shopTopY - roof0 > 90) {
        laundryLines.push({
            x0: buildings[0].x + buildings[0].w - 11, y0: roof0 + 34,
            x1: buildings[1].x + 11, y1: roof0 + 38,
            items: [
                { t: 0.18, col: Sp.P.BONE2, w: 4, h: 5 },
                { t: 0.42, col: Sp.P.EMBER, w: 3, h: 4 },
                { t: 0.65, col: Sp.P.ASH,   w: 4, h: 6 },
                { t: 0.84, col: Sp.P.BLOOD, w: 3, h: 4 }
            ]
        });
    }
    if (shopTopY - roof2 > 130) {
        laundryLines.push({
            x0: buildings[1].x + buildings[1].w - 10, y0: roof2 + 76,
            x1: buildings[2].x + 16, y1: roof2 + 80,
            items: [
                { t: 0.22, col: Sp.P.ASH,   w: 4, h: 5 },
                { t: 0.50, col: Sp.P.BONE,  w: 3, h: 6 },
                { t: 0.78, col: Sp.P.CHAR3, w: 4, h: 4 }
            ]
        });
    }

    // 9. Ground-floor Storefronts
    surf.rect(0, shopTopY, artW, shopH, Sp.P.CHAR1);
    surf.rect(0, shopTopY, artW, 1, Sp.P.INK);

    // Left: Corner Bodega
    var bodega = { x: 0, y: shopTopY, w: b0W, h: shopH };
    surf.rect(bodega.x + 1, shopTopY + 1, bodega.w - 1, shopH - 1, Sp.P.CHAR2);
    surf.rect(bodega.x, shopTopY + 1, bodega.w, 8, Sp.P.INK);
    surf.rect(bodega.x + 1, shopTopY + 2, bodega.w - 2, 6, Sp.P.COAL);
    var deliSign = {
        x: bodega.x + 2, y: shopTopY + 2, w: bodega.w - 4, h: 5,
        word: "DELI", col: Sp.P.CORE, hiCol: Sp.P.HOT, flickerIdx: 1, type: "shop"
    };
    var awY = shopTopY + 9;
    for (var ax = 0; ax < bodega.w; ax++) {
        var sc = ((ax / 3) | 0) % 2 === 0 ? Sp.P.BLOOD : Sp.P.BONE2;
        surf.rect(bodega.x + ax, awY, 1, 5, sc);
        if (ax % 3 !== 1) surf.px(bodega.x + ax, awY + 5, sc);
        surf.px(bodega.x + ax, awY + 6, Sp.P.INK);
    }
    var bwX = 2, bwY = awY + 8, bwW = Math.max(10, bodega.w - 13), bwH = sidewalkY - bwY - 3;
    surf.rect(bwX - 1, bwY - 1, bwW + 2, bwH + 2, Sp.P.INK);
    surf.rect(bwX, bwY, bwW, bwH, Sp.P.EMBER);
    surf.rect(bwX, bwY, bwW, 6, Sp.P.FLAME);
    surf.rect(bwX + 1, bwY + 1, bwW - 2, 3, Sp.P.CORE);
    for (var sy = bwY + 5; sy < bwY + bwH - 2; sy += 4) {
        surf.rect(bwX + 1, sy, bwW - 2, 1, Sp.P.COAL);
        for (var cx2 = bwX + 2; cx2 < bwX + bwW - 2; cx2 += 3) {
            surf.rect(cx2, sy - 2, 2, 2, ((cx2 + sy) % 2 === 0) ? Sp.P.BONE2 : Sp.P.BLOOD);
        }
    }
    surf.rect(0, sidewalkY - 3, bwW + 4, 3, Sp.P.CHAR3);
    var bdX = bwX + bwW + 2, bdW = Math.max(6, bodega.w - bdX - 1);
    surf.rect(bdX, awY + 7, bdW, sidewalkY - (awY + 7), Sp.P.INK);
    surf.rect(bdX + 1, awY + 8, bdW - 2, 10, Sp.P.FLAME);
    surf.rect(bdX + 2, awY + 9, Math.max(2, bdW - 4), 8, Sp.P.CORE);
    surf.rect(bdX + 1, awY + 19, bdW - 2, sidewalkY - (awY + 19), Sp.P.CHAR3);
    surf.px(bdX + 2, awY + 21, Sp.P.ASH);
    surf.rect(2, sidewalkY - 4, 4, 4, Sp.P.BLOOD);
    surf.rect(3, sidewalkY - 3, 2, 2, Sp.P.INK);

    // Center: 24H Laundromat + Stairwell
    var laundry = { x: b1X, y: shopTopY, w: b1W, h: shopH };
    surf.rect(laundry.x, shopTopY + 1, laundry.w, shopH - 1, Sp.P.CHAR2);
    surf.rect(laundry.x, shopTopY + 1, laundry.w, 8, Sp.P.INK);
    surf.rect(laundry.x + 1, shopTopY + 2, laundry.w - 2, 6, Sp.P.CHAR0);
    var washSign = {
        x: laundry.x + 2, y: shopTopY + 2, w: Math.min(18, laundry.w - 4), h: 5,
        word: "WASH", col: Sp.P.FLAME, hiCol: Sp.P.HOT, flickerIdx: -1, type: "shop"
    };
    var washSubSign = laundry.w >= 32 ? {
        x: laundry.x + 21, y: shopTopY + 2, w: Math.min(13, laundry.w - 22), h: 5,
        word: "24H", col: Sp.P.EMBER, hiCol: Sp.P.CORE, flickerIdx: -1, type: "shop"
    } : null;

    var stX = laundry.x + 1, stW = 8;
    surf.rect(stX, shopTopY + 10, stW, sidewalkY - (shopTopY + 10), Sp.P.INK);
    surf.rect(stX + 1, shopTopY + 11, stW - 2, 4, Sp.P.FLAME);
    surf.rect(stX + 1, shopTopY + 16, stW - 2, sidewalkY - (shopTopY + 16), Sp.P.CHAR3);
    surf.rect(stX + 2, shopTopY + 18, stW - 4, 8, Sp.P.EMBER);
    surf.px(stX + 5, shopTopY + 28, Sp.P.CORE);

    var lwX = laundry.x + 11, lwY = shopTopY + 10, lwW = Math.max(12, laundry.w - 13), lwH = sidewalkY - lwY - 2;
    surf.rect(lwX - 1, lwY - 1, lwW + 2, lwH + 2, Sp.P.INK);
    surf.rect(lwX, lwY, lwW, lwH, Sp.P.CHAR2);
    surf.rect(lwX, lwY, lwW, 6, Sp.P.ASH);
    surf.ditherV(lwX, lwY + 1, lwW, 4, Sp.P.BONE2, Sp.P.SMOKE);
    surf.rect(lwX + 2, lwY + 1, Math.max(4, lwW - 4), 1, Sp.P.HOT);
    surf.rect(lwX + 1, lwY + 2, Math.max(6, lwW - 2), 1, Sp.P.CORE);
    var drums = [];
    var nDrums = Math.max(2, Math.min(3, Math.floor((lwW - 2) / 6)));
    for (var di = 0; di < nDrums; di++) {
        var dcx = lwX + 4 + di * 6;
        var dcy = lwY + lwH - 7;
        drums.push({ cx: dcx, cy: dcy, r: 2 });
        surf.rect(dcx - 2, dcy - 4, 5, 9, Sp.P.BONE2);
        surf.rect(dcx - 2, dcy - 4, 5, 1, Sp.P.BONE);
        surf.rect(dcx - 1, dcy - 3, 3, 1, Sp.P.SMOKE);
        surf.px(dcx + 1, dcy - 3, Sp.P.EMBER);
        surf.rect(dcx - 1, dcy - 1, 3, 4, Sp.P.INK);
        surf.rect(dcx - 2, dcy, 5, 2, Sp.P.INK);
    }
    var arcadeSpot = { x: lwX + lwW - 4, y: lwY + 6, w: 4, h: 12 };

    // Right: Alley + Dumpster + Bus Stop
    var alley = { x: b2X, y: shopTopY, w: b2W, h: shopH };
    var alcW = Math.min(18, Math.floor(b2W * 0.54));
    surf.rect(alley.x, shopTopY + 1, alcW, shopH - 1, Sp.P.CHAR0);
    surf.rect(alley.x, shopTopY + 1, alcW, 2, Sp.P.INK);
    surf.rect(alley.x + 2, shopTopY + 4, 4, 7, Sp.P.SMOKE);
    surf.rect(alley.x + 3, shopTopY + 6, 2, 3, Sp.P.INK);
    surf.px(alley.x + 3, shopTopY + 7, Sp.P.EMBER);

    var dumpster = { x: alley.x + 1, y: sidewalkY - 12, w: Math.min(14, alcW - 2), h: 12 };
    surf.rect(dumpster.x + 1, dumpster.y - 1, dumpster.w, dumpster.h + 1, Sp.P.INK);
    surf.rect(dumpster.x, dumpster.y + 2, dumpster.w, dumpster.h - 2, Sp.P.CHAR3);
    surf.rect(dumpster.x, dumpster.y + 2, 2, dumpster.h - 2, Sp.P.SMOKE);
    surf.rect(dumpster.x + dumpster.w - 2, dumpster.y + 2, 2, dumpster.h - 2, Sp.P.CHAR2);
    surf.rect(dumpster.x, dumpster.y + 6, dumpster.w, 1, Sp.P.INK);
    surf.rect(dumpster.x - 1, dumpster.y, dumpster.w + 2, 2, Sp.P.ASH);
    surf.rect(dumpster.x - 1, dumpster.y + 2, dumpster.w + 2, 1, Sp.P.INK);
    surf.rect(dumpster.x + 2, dumpster.y - 2, 4, 2, Sp.P.CHAR2);
    surf.rect(dumpster.x + Math.min(dumpster.w - 5, 6), dumpster.y - 3, 5, 3, Sp.P.SMOKE);

    var busStop = { x: alley.x + alcW + 1, y: sidewalkY - 22, w: Math.max(10, b2W - alcW - 1), h: 22, benchY: sidewalkY - 5 };
    surf.rect(busStop.x - 1, shopTopY + 1, busStop.w + 2, shopH - 1, Sp.P.CHAR2);
    surf.rect(busStop.x - 1, busStop.y, busStop.w + 2, 2, Sp.P.ASH);
    surf.rect(busStop.x - 1, busStop.y + 2, busStop.w + 2, 1, Sp.P.INK);
    surf.rect(busStop.x, busStop.y + 3, 1, 19, Sp.P.SMOKE);
    surf.rect(busStop.x + busStop.w - 1, busStop.y + 3, 1, 19, Sp.P.SMOKE);
    surf.rect(busStop.x + 2, busStop.y + 5, 5, 10, Sp.P.INK);
    surf.rect(busStop.x + 3, busStop.y + 6, 3, 8, Sp.P.BONE2);
    surf.px(busStop.x + 4, busStop.y + 8, Sp.P.EMBER);
    surf.rect(busStop.x + 2, busStop.benchY, Math.max(4, busStop.w - 3), 2, Sp.P.CHAR3);
    var bpX = busStop.x - 1;
    surf.rect(bpX, busStop.y - 6, 1, 28, Sp.P.SMOKE);
    surf.rect(bpX - 2, busStop.y - 11, 5, 5, Sp.P.EMBER);
    surf.rect(bpX - 1, busStop.y - 10, 3, 3, Sp.P.BONE);
    surf.px(bpX, busStop.y - 9, Sp.P.INK);

    // 10. Sidewalk, curb, hydrant, vent
    surf.rect(0, sidewalkY, artW, sidewalkH - 2, Sp.P.CHAR3);
    for (var sx0 = 0; sx0 < artW; sx0 += 12) surf.rect(sx0, sidewalkY, 1, sidewalkH - 2, Sp.P.CHAR2);
    surf.rect(0, sidewalkY, artW, 1, Sp.P.SMOKE);
    surf.rect(0, roadY - 2, artW, 1, Sp.P.ASH);
    surf.rect(0, roadY - 1, artW, 1, Sp.P.INK);

    var ventStreet = { x: b1X + 4, y: sidewalkY + 2 };
    surf.rect(ventStreet.x, ventStreet.y, 7, 3, Sp.P.INK);
    surf.rect(ventStreet.x + 1, ventStreet.y + 1, 5, 1, Sp.P.CHAR3);
    surf.px(ventStreet.x + 2, ventStreet.y + 1, Sp.P.INK);
    surf.px(ventStreet.x + 4, ventStreet.y + 1, Sp.P.INK);

    surf.rect(Math.max(0, b0W - 4), sidewalkY - 7, 4, 7, Sp.P.EMBER);
    surf.rect(Math.max(0, b0W - 3), sidewalkY - 6, 2, 2, Sp.P.BONE);
    surf.rect(Math.max(0, b0W - 4), sidewalkY - 3, 4, 1, Sp.P.INK);

    surf.rect(b0W + 1, sidewalkY + 1, 2, 5, Sp.P.BLOOD);
    surf.rect(b0W, sidewalkY + 2, 4, 1, Sp.P.EMBER);
    surf.px(b0W + 1, sidewalkY, Sp.P.EMBER);

    // 11. Streetlamps positioned cleanly inside alley seams
    var lamps = [
        { poleX: b0W, lampX: b0W - 3, lampY: sidewalkY - 36, phase: 0 },
        { poleX: b1X + b1W, lampX: b1X + b1W + 2, lampY: sidewalkY - 36, phase: 11 }
    ];
    for (var li = 0; li < lamps.length; li++) {
        var lp = lamps[li];
        surf.rect(lp.poleX, lp.lampY + 2, 2, (sidewalkY + 5) - (lp.lampY + 2), Sp.P.CHAR0);
        surf.rect(lp.poleX, lp.lampY + 2, 1, (sidewalkY + 5) - (lp.lampY + 2), Sp.P.SMOKE);
        surf.rect(lp.poleX - 1, sidewalkY + 4, 4, 2, Sp.P.CHAR2);
        var armX = Math.min(lp.lampX, lp.poleX);
        var armW = Math.abs(lp.poleX - lp.lampX) + 2;
        surf.rect(armX, lp.lampY, armW, 1, Sp.P.ASH);
        surf.rect(lp.lampX - 1, lp.lampY + 1, 4, 1, Sp.P.CHAR3);
        surf.rect(lp.lampX, lp.lampY + 2, 2, 2, Sp.P.CORE);
        surf.px(lp.lampX, lp.lampY + 3, Sp.P.HOT);
    }

    // 12. Asphalt Road & Crosswalk
    surf.rect(0, roadY, artW, roadH, Sp.P.CHAR0);
    for (var gy = roadY + 1; gy < artH - 1; gy++) {
        for (var gx = 0; gx < artW; gx++) {
            var r = rng();
            if (r < 0.08) surf.px(gx, gy, Sp.P.CHAR1);
            else if (r < 0.11) surf.px(gx, gy, Sp.P.INK);
        }
    }
    var centerLineY = roadY + Math.floor(roadH * 0.48);
    var cwX = b2X + 1, cwW = Math.min(16, Math.max(10, Math.floor(b2W * 0.45)));
    for (var dx0 = 2; dx0 < artW; dx0 += 12) {
        if (dx0 > cwX - 4 && dx0 < cwX + cwW + 4) continue;
        surf.rect(dx0, centerLineY, 6, 1, Sp.P.BONE2);
    }
    for (var cy0 = roadY + 2; cy0 < artH - 3; cy0 += 4) {
        surf.rect(cwX, cy0, cwW, 2, Sp.P.BONE2);
        surf.ditherMask(cwX, cy0 + 1, cwW, 1, Sp.P.ASH, 0.35);
    }
    surf.rect(0, artH - 2, artW, 1, Sp.P.INK);
    surf.rect(0, artH - 1, artW, 1, Sp.P.CHAR1);

    for (var lpi = 0; lpi < lamps.length; lpi++) {
        var plp = lamps[lpi];
        surf.lightCone(plp.lampX + 1, plp.lampY + 4, 4, 24, 40, Sp.P.CHAR3, 0.32, true);
    }

    var feOverlay = {
        left: { x: feX0, w: feW0, landings: feLandings.filter(function(f) { return f.bld === 0; }) },
        center: { x: feX1, w: feW1, landings: feLandings.filter(function(f) { return f.bld === 1; }) }
    };

    var ledges = [
        { x: wtX + 3, y: wtTankY - 1, name: "water_tower" },
        { x: b0W - 10, y: roof0 - 4, name: "garden_ledge" },
        { x: b2X + 6, y: roof2 - 1, name: "roof_right" },
        { x: dumpster.x + 4, y: dumpster.y - 1, name: "dumpster" },
        { x: busStop.x + 4, y: busStop.y - 1, name: "bus_roof" }
    ];
    for (var ldi = 0; ldi < feLandings.length; ldi += Math.max(1, Math.floor(feLandings.length / 3))) {
        ledges.push({ x: feLandings[ldi].x + 6, y: feLandings[ldi].y - 1, name: "fe_" + ldi });
    }

    var puddles = [
        { x: 4, y: roadY + 2, w: Math.round(artW * 0.25), h: 4, col: Sp.P.EMBER },
        { x: Math.round(artW * 0.34), y: roadY + 8, w: Math.round(artW * 0.30), h: 5, col: Sp.P.FLAME },
        { x: Math.round(artW * 0.70), y: roadY + 13, w: Math.round(artW * 0.24), h: 4, col: Sp.P.CORE }
    ];

    return {
        w: artW, h: artH, seed: seed, pal: pal,
        staticBuf: new Uint32Array(surf.buf),
        buildings: buildings,
        windows: windows,
        maxRows: maxRows,
        feLandings: feLandings,
        feOverlay: feOverlay,
        laundryLines: laundryLines,
        stars: stars,
        beacons: beacons,
        signs: { roof: roofSign, blade: bladeSign, deli: deliSign, wash: washSign, washSub: washSubSign },
        bodega: bodega,
        bodegaAwY: awY,
        laundry: laundry,
        drums: drums,
        arcadeSpot: arcadeSpot,
        dumpster: dumpster,
        busStop: busStop,
        lamps: lamps,
        ventStreet: ventStreet,
        ventRoof: { x: ventX + 3, y: ventY - 1 },
        roofChimney: roofChimney,
        chimneyLeft: chimneyLeft,
        ledges: ledges,
        puddles: puddles,
        shopTopY: shopTopY, sidewalkY: sidewalkY, roadY: roadY,
        roof0: roof0, roof1: roof1, roof2: roof2,
        waterTowerTop: { x: wtX + wtW, y: wtTankY + 2 }
    };
}

// ── Dynamic window rendering with 7 living scenes! ─────────────────────
function drawWindow(surf, win, tick, eventOverride) {
    var x = win.x, y = win.y, w = win.w, h = win.h;
    if (win.smashed) {
        // Blown-out charred window frame with jagged broken glass shards
        surf.rect(x, y, w, h, Sp.P.INK);
        surf.rect(x + 1, y + 1, w - 2, h - 2, Sp.P.CHAR0);
        surf.px(x + 1, y + 1, Sp.P.ASH);
        surf.px(x + 2, y + 1, Sp.P.CHAR3);
        surf.px(x + w - 2, y + h - 2, Sp.P.ASH);
        surf.px(x + w - 3, y + h - 2, Sp.P.CHAR3);
        surf.px(x + 1, y + h - 2, Sp.P.CHAR2);
        return;
    }
    var mode = win.overrideMode || "";
    var isDarkCut = false;
    var isCandle = false;

    if (eventOverride) {
        if (eventOverride.mode === "power_cut" && eventOverride.cutRows[win.row]) {
            if (eventOverride.candleIds && eventOverride.candleIds[win.id]) isCandle = true;
            else isDarkCut = true;
        } else if (eventOverride.mode === "lock" && eventOverride.cutRows[win.row]) {
            isDarkCut = true;
        } else if (eventOverride.mode === "candle") {
            isCandle = !win.isGlassBlock && ((win.id * 7 + win.row * 3) % 5 !== 0 && (win.id + win.col) % 3 !== 0);
            if (!isCandle) isDarkCut = true;
        }
    }

    if (isDarkCut || mode === "dark" || (!win.lit && mode === "" && !isCandle)) {
        surf.rect(x, y, w, h, Sp.P.INK);
        surf.rect(x + 1, y + 1, w - 2, h - 2, Sp.P.CHAR0);
        surf.px(x + 1, y + 1, Sp.P.CHAR1);
        surf.px(x + 2, y + 2, Sp.P.CHAR2);
    } else if (isCandle || mode === "candle") {
        // Organic candle vigil: varied horizontal placement, flame height & glow
        surf.rect(x, y, w, h, Sp.P.CHAR0);
        var cy = y + h - 3 - (win.id % 2);
        var cx = x + 2 + ((win.id * 3) % Math.max(1, w - 4));
        var flick = ((tick + win.candlePhase) >> 1) & 1;
        surf.ditherMask(x + 1, y + 2, w - 2, h - 3, Sp.P.COAL, 0.65);
        surf.ditherMask(Math.max(x, cx - 2), Math.max(y, cy - 4), 5, 6, Sp.P.BLOOD, 0.6);
        surf.rect(Math.max(x, cx - 1), cy - 2, 3, 3, Sp.P.EMBER);
        surf.px(cx, cy + 1, Sp.P.BONE2);
        surf.px(cx, cy, flick ? Sp.P.HOT : Sp.P.CORE);
        surf.px(cx, cy - 1, flick ? Sp.P.CORE : Sp.P.FLAME);
        if (flick && (win.id & 1)) surf.px(cx, cy - 2, Sp.P.FLAME);
    } else if (mode === "hacker" || mode === "code") {
        var bg = mode === "hacker" ? Sp.P.BLOOD : Sp.P.COAL;
        var lnCol = mode === "hacker" ? Sp.P.FLAME : Sp.P.CORE;
        surf.rect(x, y, w, h, bg);
        var scroll = (tick >> 1) % 3;
        for (var ry = y + 1; ry < y + h - 2; ry += 2) {
            var lineW = 2 + ((ry * 7 + scroll * 3 + win.id) % (w - 2));
            surf.rect(x + 1, ry, Math.min(w - 2, lineW), 1, ((ry + scroll) % 4 === 0) ? Sp.P.HOT : lnCol);
        }
        var headX = x + Math.floor(w / 2) - 1;
        var headBob = (mode === "hacker") ? (tick & 1) : 0;
        surf.rect(headX, y + h - 6 + headBob, 3, 3, Sp.P.INK);
        surf.rect(headX - 1, y + h - 3, 5, 3, Sp.P.INK);
    } else if (mode === "argue") {
        surf.rect(x, y, w, h, Sp.P.EMBER);
        surf.rect(x + 1, y + 1, w - 2, h - 3, Sp.P.FLAME);
        var wave = (tick >> 1) & 1;
        surf.rect(x + 1, y + h - 7, 2, 7, Sp.P.INK);
        surf.px(x + 3, y + h - (wave ? 6 : 5), Sp.P.INK);
        surf.rect(x + w - 3, y + h - 7, 2, 7, Sp.P.INK);
        surf.px(x + w - 4, y + h - (wave ? 4 : 6), Sp.P.INK);
        if (wave) { surf.px(x + 3, y + 2, Sp.P.HOT); surf.px(x + 4, y + 3, Sp.P.CORE); }
    } else if (win.isGlassBlock) {
        // Glass-block stairwell: warm Bayer-checker translucent masonry blocks!
        surf.rect(x, y, w, h, Sp.P.COAL);
        for (var gy = y; gy < y + h; gy += 3) {
            for (var gx = x; gx < x + w; gx += 3) {
                var warm = (((gx + gy + win.row) / 3) | 0) % 2 === 0;
                surf.rect(gx, gy, 2, 2, warm ? Sp.P.EMBER : Sp.P.BLOOD);
                if (warm && win.heat >= 1) surf.px(gx, gy, Sp.P.FLAME);
            }
        }
    } else {
        // Lit residential window with vivid scene life!
        var topC = win.heat === 2 ? Sp.P.CORE : (win.heat === 1 ? Sp.P.FLAME : Sp.P.EMBER);
        var midC = win.heat === 2 ? Sp.P.FLAME : (win.heat === 1 ? Sp.P.EMBER : Sp.P.BLOOD);
        var botC = win.heat === 2 ? Sp.P.HOT : (win.heat === 1 ? Sp.P.CORE : Sp.P.COAL);

        if (win.scene === "tv") {
            // TV flicker cycling char3 / smoke / ash!
            var tvStep = (tick + win.flickerTick) % 9;
            var tvCol = tvStep < 3 ? Sp.P.ASH : (tvStep < 6 ? Sp.P.SMOKE : Sp.P.BONE2);
            surf.rect(x, y, w, h, Sp.P.CHAR3);
            surf.ditherMask(x, y, w, h, tvCol, tvStep % 2 === 0 ? 0.65 : 0.38);
            surf.rect(x + 1, y + h - 5, 3, 5, Sp.P.INK); // watcher head
        } else {
            surf.rect(x, y, w, h, midC);
            surf.rect(x, y + 1, w, Math.max(2, h - 5), topC);
            surf.rect(x + 1, y + Math.max(2, h - 6), Math.max(2, w - 2), 3, botC);

            if (win.scene === "desk") {
                // Desk lamp + hunched silhouette
                surf.rect(x + 1, y + 3, 3, 2, Sp.P.HOT);
                surf.ditherMask(x, y + 5, 5, 5, Sp.P.CORE, 0.55);
                surf.rect(x + w - 4, y + h - 7, 3, 3, Sp.P.CHAR0);
                surf.rect(x + w - 5, y + h - 4, 4, 4, Sp.P.CHAR0);
                surf.rect(x, y + h - 2, w, 2, Sp.P.INK);
            } else if (win.scene === "smoke") {
                // Leaning window smoker + blinking ember tip!
                surf.rect(x + 2, y + h - 7, 2, 3, Sp.P.CHAR0);
                surf.rect(x + 1, y + h - 4, 4, 4, Sp.P.CHAR0);
                var tipOn = ((tick + win.id) % 8) < 3;
                surf.px(x + 5, y + h - 5, tipOn ? Sp.P.HOT : Sp.P.EMBER);
                if (tipOn) surf.px(x + 5, y + h - 7 - ((tick >> 1) & 1), Sp.P.ASH);
            } else if (win.scene === "dance") {
                // Two silhouettes bobbing in opposite phase!
                var b0 = ((tick + win.id) >> 1) & 1;
                var b1 = 1 - b0;
                surf.rect(x + 1, y + h - 7 - b0, 2, 2, Sp.P.INK);
                surf.rect(x + 1, y + h - 5 - b0, 2, 5 + b0, Sp.P.INK);
                surf.rect(x + w - 3, y + h - 7 - b1, 2, 2, Sp.P.INK);
                surf.rect(x + w - 3, y + h - 5 - b1, 2, 5 + b1, Sp.P.INK);
            } else if (win.scene === "iron") {
                // Ironing board + rising steam pixel
                surf.rect(x + 1, y + h - 3, 5, 1, Sp.P.INK);
                surf.rect(x + 2, y + h - 2, 1, 2, Sp.P.INK);
                surf.rect(x + 4, y + h - 8, 2, 2, Sp.P.CHAR0);
                surf.rect(x + 4, y + h - 6, 3, 6, Sp.P.CHAR0);
                if (((tick + win.id) & 3) === 0) surf.px(x + 2, y + h - 5 - (tick & 1), Sp.P.BONE2);
            } else if (win.scene === "cat") {
                // Perched cat silhouette in window with glowing core eyes!
                surf.rect(x + 2, y + h - 4, 4, 4, Sp.P.INK);
                surf.px(x + 2, y + h - 5, Sp.P.INK);
                surf.px(x + 5, y + h - 5, Sp.P.INK);
                surf.px(x + 3, y + h - 3, Sp.P.CORE);
                surf.px(x + 4, y + h - 3, Sp.P.CORE);
            } else if (win.scene === "plant") {
                // Tall dark potted silhouette framed against warm glass
                surf.rect(x + 2, y + h - 3, 3, 3, Sp.P.CHAR3);
                surf.rect(x + 3, y + h - 7, 1, 4, Sp.P.INK);
                surf.px(x + 2, y + h - 6, Sp.P.CHAR3);
                surf.px(x + 4, y + h - 7, Sp.P.CHAR3);
                surf.px(x + 3, y + h - 8, Sp.P.SMOKE);
            }
        }

        // Curtains/blinds
        if (win.curtain === 1 && win.scene !== "tv") {
            surf.rect(x, y, w, Math.floor(h * 0.3), Sp.P.CHAR2);
            surf.rect(x, y + Math.floor(h * 0.3), w, 1, Sp.P.INK);
        } else if (win.curtain === 2) {
            surf.rect(x, y, 2, h, Sp.P.CHAR3);
            surf.rect(x + w - 2, y, 2, h, Sp.P.CHAR3);
        } else if (win.curtain === 3 && win.scene === "") {
            surf.rect(x, y, w, Math.floor(h * 0.55), Sp.P.BLOOD);
            surf.rect(x, y + Math.floor(h * 0.55), w, 1, Sp.P.INK);
        }
    }

    // Mullions (skip for glass-block stairwell)
    if (!win.isGlassBlock) {
        var midY = y + Math.floor(h * 0.48);
        surf.rect(x, midY, w, 1, Sp.P.INK);
        if (w >= 7) surf.rect(x + Math.floor(w * 0.5), y, 1, h, Sp.P.INK);
    }

    // Re-stamp sill AC / plant on top
    if (win.hasAC) {
        surf.rect(x + 1, y + h - 5, w - 2, 5, Sp.P.ASH);
        surf.rect(x + 2, y + h - 4, w - 4, 3, Sp.P.CHAR2);
        surf.px(x + 3, y + h - 3, Sp.P.SMOKE);
        surf.px(x + 5, y + h - 3, Sp.P.SMOKE);
    } else if (win.hasPlant) {
        surf.px(x + 1, y + h - 1, Sp.P.EMBER);
        surf.px(x + 2, y + h - 1, Sp.P.BLOOD);
        surf.px(x + 1, y + h - 2, Sp.P.SMOKE);
        surf.px(x + 2, y + h - 3, Sp.P.CHAR3);
    }
}

function drawSign(surf, sign, tick, overrideWord, overrideFlicker, overrideCol, forceDead) {
    if (!sign) return;
    var word = overrideWord !== undefined ? overrideWord : sign.word;
    var flick = overrideFlicker !== undefined ? overrideFlicker : -1;
    var col = forceDead ? Sp.P.CHAR2 : (overrideCol !== undefined ? overrideCol : sign.col);
    var bg = Sp.P.CHAR0;

    if (sign.type === "blade") {
        surf.rect(sign.x, sign.y, sign.w, sign.h, bg);
        for (var i = 0; i < word.length; i++) {
            var dead = forceDead || (i === flick);
            var c = dead ? Sp.P.CHAR2 : ((tick % 16 < 2 && i === 0) ? sign.hiCol : col);
            surf.text(word.charAt(i), sign.x + 2, sign.y + 2 + i * 6, c, 0, -1, 1);
        }
        return;
    }

    if (sign.type === "billboard") {
        surf.rect(sign.x, sign.y, sign.w, sign.h, bg);
        var tw = word.length * 4 - 1;
        var tx = sign.x + Math.floor((sign.w - tw) / 2);
        var ty = sign.y + Math.floor((sign.h - 5) / 2);
        surf.text(word, tx, ty, col, 1, forceDead ? -9 : flick, 1);
        if (!forceDead && word.length > 0 && (tick % 8 === 0) && flick < 0) {
            surf.text(word.charAt(0), tx, ty, sign.hiCol, 1, -1, 1);
        }
        return;
    }

    surf.rect(sign.x, sign.y, sign.w, sign.h, sign.word === "DELI" ? Sp.P.COAL : bg);
    var stw = word.length * 4 - 1;
    var sx = sign.x + Math.floor((sign.w - stw) / 2);
    surf.text(word, sx, sign.y, col, 1, forceDead ? -9 : flick, 1);
}

function drawFireEscapes(surf, city) {
    var ov = city.feOverlay;
    if (!ov) return;
    var left = ov.left;
    for (var i = 0; i < left.landings.length; i++) {
        var fy = left.landings[i].y;
        surf.rect(left.x, fy + 2, left.w, 1, Sp.P.INK);
        surf.rect(left.x, fy, left.w, 2, Sp.P.CHAR0);
        surf.rect(left.x, fy - 5, left.w, 1, Sp.P.CHAR3);
        for (var rx = left.x; rx <= left.x + left.w; rx += 3) surf.rect(rx, fy - 4, 1, 4, Sp.P.INK);
        if (i < left.landings.length - 1) {
            var nextFy = left.landings[i + 1].y;
            var leftSide = (i + 1) % 2 === 0;
            var sx0 = leftSide ? left.x + 4 : left.x + left.w - 5;
            var sx1 = leftSide ? left.x + left.w - 6 : left.x + 6;
            surf.line(sx0, fy + 1, sx1, nextFy, Sp.P.INK);
            surf.line(sx0 + 1, fy + 1, sx1 + 1, nextFy, Sp.P.CHAR3);
        }
    }
    var ctr = ov.center;
    for (var j = 0; j < ctr.landings.length; j++) {
        var cfy = ctr.landings[j].y;
        surf.rect(ctr.x, cfy, ctr.w, 2, Sp.P.INK);
        surf.rect(ctr.x, cfy - 4, ctr.w, 1, Sp.P.CHAR3);
        for (var rx1 = ctr.x; rx1 < ctr.x + ctr.w; rx1 += 3) surf.rect(rx1, cfy - 3, 1, 3, Sp.P.INK);
    }
}

// Dynamic swaying laundry lines strung between buildings!
function drawLaundryLines(surf, city, tick, windy) {
    var lines = city.laundryLines;
    if (!lines) return;
    for (var i = 0; i < lines.length; i++) {
        var ln = lines[i];
        surf.line(ln.x0, ln.y0, ln.x1, ln.y1, Sp.P.ASH);
        for (var j = 0; j < ln.items.length; j++) {
            var it = ln.items[j];
            var bx = Math.round(ln.x0 + (ln.x1 - ln.x0) * it.t);
            var sag = Math.round(Math.sin(it.t * Math.PI) * 2);
            var by = Math.round(ln.y0 + (ln.y1 - ln.y0) * it.t) + sag;
            var sway = Math.round(Math.sin(tick * (windy ? 0.8 : 0.2) + j * 1.9 + i) * (windy ? 1.8 : 0.7));
            surf.rect(bx + sway, by + 1, it.w, it.h, it.col);
            surf.rect(bx + sway, by + 1, it.w, 1, Sp.P.INK);
            surf.px(bx + sway + it.w - 1, by + it.h, Sp.P.INK);
        }
    }
}

function hitTest(city, state, ax, ay) {
    var cat = state.cat;
    if (cat && ax >= cat.x - 2 && ax <= cat.x + 9 && ay >= cat.y - 8 && ay <= cat.y + 2) {
        return { kind: "cat" };
    }
    for (var pi = state.peds.length - 1; pi >= 0; pi--) {
        var p = state.peds[pi];
        var ph = Sp.PED_TYPES[p.type].h;
        if (ax >= p.x - 2 && ax <= p.x + 9 && ay >= p.y - ph - 2 && ay <= p.y + 2) {
            return { kind: "person", index: pi, ped: p };
        }
    }
    var d = city.dumpster;
    if (ax >= d.x - 2 && ax <= d.x + d.w + 2 && ay >= d.y - 6 && ay <= d.y + d.h + 2) {
        return { kind: "dumpster" };
    }
    var rs = city.signs && city.signs.roof;
    if (rs && ax >= rs.x - 2 && ax <= rs.x + rs.w + 2 && ay >= rs.y - 2 && ay <= rs.y + rs.h + 2) {
        return { kind: "roof_sign" };
    }
    var ch = city.roofChimney;
    if (ch && ax >= ch.x - 3 && ax <= ch.x + 11 && ay >= ch.y - 8 && ay <= ch.y + 10) {
        return { kind: "chimney" };
    }
    var wt = city.waterTowerTop;
    if (wt && ax >= wt.x - 16 && ax <= wt.x + 6 && ay >= wt.y - 10 && ay <= wt.y + 18) {
        return { kind: "water_tower" };
    }
    for (var wi = 0; wi < city.windows.length; wi++) {
        var w = city.windows[wi];
        if (ax >= w.x - 1 && ax <= w.x + w.w + 1 && ay >= w.y - 1 && ay <= w.y + w.h + 1) {
            return { kind: "window", index: wi, win: w };
        }
    }
    var roofAtX = ax < city.buildings[1].x ? city.roof0 : (ax < city.buildings[2].x ? city.roof1 : city.roof2);
    if (ay >= 0 && ay < roofAtX - 4) return { kind: "sky" };
    return { kind: "none" };
}
