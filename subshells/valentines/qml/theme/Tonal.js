/* SPDX-License-Identifier: GPL-3.0-only */
.pragma library

var Pink = "#E84C8B";
var DefaultSeed = Pink;

function clamp(v, lo, hi) {
    return v < lo ? lo : (v > hi ? hi : v);
}

function toLinear(v) {
    return v <= 0.04045 ? v / 12.92 : Math.pow((v + 0.055) / 1.055, 2.4);
}

function fromLinear(v) {
    var x = clamp(v, 0.0, 1.0);
    var s = x <= 0.0031308 ? x * 12.92 : 1.055 * Math.pow(x, 1.0 / 2.4) - 0.055;
    return clamp(s, 0.0, 1.0);
}

function parseHex(hex) {
    if (!hex || typeof hex !== "string")
        return { r: 0.91, g: 0.298, b: 0.545 };
    var s = hex.trim();
    if (s.charAt(0) === "#") s = s.slice(1);
    if (s.length === 8) s = s.slice(2);
    if (s.length === 3) {
        s = s[0] + s[0] + s[1] + s[1] + s[2] + s[2];
    }
    if (s.length !== 6)
        return { r: 0.91, g: 0.298, b: 0.545 };
    var n = parseInt(s, 16);
    if (isNaN(n))
        return { r: 0.91, g: 0.298, b: 0.545 };
    return {
        r: ((n >> 16) & 255) / 255.0,
        g: ((n >> 8) & 255) / 255.0,
        b: (n & 255) / 255.0
    };
}

function rgbToHex(r, g, b, a) {
    var rr = Math.round(clamp(r, 0, 1) * 255).toString(16);
    var gg = Math.round(clamp(g, 0, 1) * 255).toString(16);
    var bb = Math.round(clamp(b, 0, 1) * 255).toString(16);
    if (rr.length < 2) rr = "0" + rr;
    if (gg.length < 2) gg = "0" + gg;
    if (bb.length < 2) bb = "0" + bb;
    if (a === undefined || a >= 0.999) {
        return "#" + rr + gg + bb;
    }
    var aa = Math.round(clamp(a, 0, 1) * 255).toString(16);
    if (aa.length < 2) aa = "0" + aa;
    return "#" + aa + rr + gg + bb;
}

function cbrt(x) {
    return x < 0 ? -Math.pow(-x, 1.0 / 3.0) : Math.pow(x, 1.0 / 3.0);
}

function oklchFromRgb(r, g, b) {
    var lr = toLinear(r);
    var lg = toLinear(g);
    var lb = toLinear(b);
    var l = cbrt(0.4122214708 * lr + 0.5363325363 * lg + 0.0514459929 * lb);
    var m = cbrt(0.2119034982 * lr + 0.6806995451 * lg + 0.1073969566 * lb);
    var s = cbrt(0.0883024619 * lr + 0.2817188376 * lg + 0.6299787005 * lb);
    var L = 0.2104542553 * l + 0.7936177850 * m - 0.0040720468 * s;
    var A = 1.9779984951 * l - 2.4285922050 * m + 0.4505937099 * s;
    var B = 0.0259040371 * l + 0.7827717662 * m - 0.8086757660 * s;
    return { L: L, C: Math.sqrt(A * A + B * B), H: Math.atan2(B, A) };
}

function linearFromOklch(L, C, H) {
    var a = C * Math.cos(H);
    var b = C * Math.sin(H);
    var l1 = Math.pow(L + 0.3963377774 * a + 0.2158037573 * b, 3);
    var m1 = Math.pow(L - 0.1055613458 * a - 0.0638541728 * b, 3);
    var s1 = Math.pow(L - 0.0894841775 * a - 1.2914855480 * b, 3);
    return [
        4.0767416621 * l1 - 3.3077115913 * m1 + 0.2309699292 * s1,
        -1.2684380046 * l1 + 2.6097574011 * m1 - 0.3413193965 * s1,
        -0.0041960863 * l1 - 0.7034186147 * m1 + 1.7076147010 * s1
    ];
}

function inGamut(L, C, H) {
    var v = linearFromOklch(L, C, H);
    return v[0] >= -0.0001 && v[0] <= 1.0001
        && v[1] >= -0.0001 && v[1] <= 1.0001
        && v[2] >= -0.0001 && v[2] <= 1.0001;
}

function fromOklch(L, C, H, alpha) {
    var targetC = C;
    if (!inGamut(L, C, H)) {
        var lo = 0.0;
        var hi = C;
        for (var i = 0; i < 18; ++i) {
            var mid = (lo + hi) * 0.5;
            if (inGamut(L, mid, H)) lo = mid;
            else hi = mid;
        }
        targetC = lo;
    }
    var v = linearFromOklch(L, targetC, H);
    return rgbToHex(fromLinear(v[0]), fromLinear(v[1]), fromLinear(v[2]), alpha === undefined ? 1.0 : alpha);
}

function compositeOver(fgHex, fgAlpha, bgHex, bgAlpha) {
    var fg = parseHex(fgHex);
    var bg = parseHex(bgHex);
    var fa = clamp(fgAlpha, 0, 1);
    var ba = clamp(bgAlpha, 0, 1);
    var outA = fa + ba * (1.0 - fa);
    if (outA <= 0.0001) return "#00000000";
    var r = (fg.r * fa + bg.r * ba * (1.0 - fa)) / outA;
    var g = (fg.g * fa + bg.g * ba * (1.0 - fa)) / outA;
    var b = (fg.b * fa + bg.b * ba * (1.0 - fa)) / outA;
    return rgbToHex(r, g, b, outA);
}

function scheme(seedHex, black) {
    var rgb = parseHex(seedHex || DefaultSeed);
    var lch = oklchFromRgb(rgb.r, rgb.g, rgb.b);
    var k = clamp(lch.C / 0.08, 0.15, 1.0);
    var h = lch.H;
    var s = black ? 0.0 : 1.0;

    function tone(l, chroma, alpha) {
        return fromOklch(l, chroma * k, h, alpha === undefined ? 1.0 : alpha);
    }

    var glassVeilRgb = fromOklch(black ? 0.12 : 0.20, 0.016 * k * s, h, 1.0);
    var glassFillRgb = fromOklch(black ? 0.16 : 0.22, 0.018 * k * s, h, 1.0);
    var chromeRgb = tone(0.30, 0.05);

    return {
        seed: seedHex || DefaultSeed,
        black: !!black,
        background: black ? "#000000" : tone(0.155, 0.012),
        surface: tone(0.19, 0.018 * s),
        surface2: tone(0.245, 0.022 * s),
        skeleton: tone(0.18, 0.014 * s),
        primary: tone(0.82, 0.11),
        onPrimary: tone(0.27, 0.06),
        container: tone(0.37, 0.075),
        onContainer: tone(0.93, 0.04),
        glassVeil: tone(black ? 0.12 : 0.20, 0.016 * s, 0.62),
        glassFill: tone(black ? 0.16 : 0.22, 0.018 * s, 0.93),
        mediaGlassVeil: compositeOver(chromeRgb, 0.50, glassVeilRgb, 0.62),
        mediaGlassFill: compositeOver(chromeRgb, 0.62, glassFillRgb, 0.93),
        glassLens: tone(0.37, 0.075, 0.78),
        washFloor: black ? tone(0.14, 0.03) : tone(0.19, 0.03),
        washHigh: tone(0.40, 0.075),
        washMid: tone(0.34, 0.065),
        washLow: tone(0.29, 0.055),
        chrome: chromeRgb
    };
}
