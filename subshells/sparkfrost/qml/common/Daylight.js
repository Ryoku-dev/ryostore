.pragma library

// Sunrise and sunset in local hours for a place and a day, computed here (no
// network), as the almanacs do it: within a minute or two. `set` can be past
// 24 and `rise` below 0 far from the clock's own meridian. `apart`: the place
// lies in another time zone than the clock, so its day is as long as there,
// but around the clock's noon.
function hours(date, latitude, longitude) {
    const rad = Math.PI / 180, zone = -date.getTimezoneOffset() / 60;
    const noonUtc = Date.UTC(date.getFullYear(), date.getMonth(), date.getDate(), 12) - zone * 3600000;
    const c = (noonUtc / 86400000 - 10957.5) / 36525;
    const L = (280.46646 + c * 36000.76983) * rad, M = (357.52911 + c * 35999.05029) * rad, e = 0.016708634 - c * 0.000042037;
    const lon = L + ((1.914602 - c * 0.004817) * Math.sin(M) + 0.019993 * Math.sin(2 * M) + 0.000289 * Math.sin(3 * M) - 0.00569) * rad;
    const tilt = (23.439291 - c * 0.0130042) * rad, y = Math.pow(Math.tan(tilt / 2), 2);
    const decl = Math.asin(Math.sin(tilt) * Math.sin(lon));
    const eot = 4 / rad * (y * Math.sin(2 * L) - 2 * e * Math.sin(M) + 4 * e * y * Math.sin(M) * Math.cos(2 * L) - 0.5 * y * y * Math.sin(4 * L) - 1.25 * e * e * Math.sin(2 * M));
    let noon = 12 - longitude / 15 - eot / 60 + zone;
    const apart = Math.abs(noon - 12) > 4;
    if (apart)
        noon = 12;
    const phi = Math.max(-89.9, Math.min(89.9, latitude)) * rad;
    const x = (Math.sin(-0.833 * rad) - Math.sin(phi) * Math.sin(decl)) / (Math.cos(phi) * Math.cos(decl));
    // Near the poles: a sun that hardly sets, or only a glow at noon.
    const half = x <= -1 ? 11.9 : (x >= 1 ? 0.1 : Math.max(0.1, Math.min(11.9, Math.acos(x) / rad / 15)));
    return { rise: noon - half, set: noon + half, apart: apart, polar: x <= -1 ? 1 : (x >= 1 ? -1 : 0) };
}
// An hour of `hours` as 0..24.
function onClock(h) { return ((h % 24) + 24) % 24; }

// The moon: `at`, how far it is through its month, 0..1 (0 new, 0.25 first
// quarter, 0.5 full), and `lit`, how much of its face shines. The largest
// terms of its true motion, so it is right to about an hour.
function moon(date) {
    const rad = Math.PI / 180, c = (date.getTime() / 86400000 - 10957.5) / 36525;
    const D = (297.8501921 + 445267.1114034 * c) * rad, M = (357.5291092 + 35999.0502909 * c) * rad;
    const N = (134.9633964 + 477198.8675055 * c) * rad, F = (93.2720950 + 483202.0175233 * c) * rad;
    const more = 6.289 * Math.sin(N) - 2.1 * Math.sin(M) + 1.274 * Math.sin(2 * D - N) + 0.658 * Math.sin(2 * D) + 0.214 * Math.sin(2 * N) - 0.114 * Math.sin(2 * F) - 0.11 * Math.sin(D) + 0.059 * Math.sin(2 * D - 2 * N) + 0.057 * Math.sin(2 * D - M - N) + 0.053 * Math.sin(2 * D + N);
    const at = (((D / rad + more) / 360) % 1 + 1) % 1;
    return { at: at, lit: (1 - Math.cos(2 * Math.PI * at)) / 2 };
}
// Its name: "new", "waxing", "first", "gibbous", "full", "waning", "last",
// "old". The four named days are a day wide either side.
function phase(at) {
    const near = [["new", 0], ["first", 0.25], ["full", 0.5], ["last", 0.75], ["new", 1]].find(p => Math.abs(at - p[1]) < 0.034);
    return near ? near[0] : ["waxing", "gibbous", "waning", "old"][Math.floor(at * 4) % 4];
}

// What the landscape celebrates at a moment, each 0..1: fireworks, a string
// of lights on the branch, lanterns on the water, bats, hearts. `own` is the
// person's birthday as "MM-DD", or "".
var FEASTS = {
    newyear: { works: 0.55, lights: 1, lanterns: 0, bats: 0, hearts: 0 },
    midnight: { works: 1, lights: 1, lanterns: 0, bats: 0, hearts: 0 },
    christmas: { works: 0, lights: 1, lanterns: 0, bats: 0, hearts: 0 },
    valentine: { works: 0, lights: 0, lanterns: 0, bats: 0, hearts: 1 },
    tanabata: { works: 0, lights: 0, lanterns: 1, bats: 0, hearts: 0 },
    halloween: { works: 0, lights: 0, lanterns: 0, bats: 1, hearts: 0 },
    birthday: { works: 0.55, lights: 0, lanterns: 1, bats: 0, hearts: 0 },
    none: { works: 0, lights: 0, lanterns: 0, bats: 0, hearts: 0 }
};
function feast(date, own) {
    const m = date.getMonth() + 1, d = date.getDate(), h = date.getHours(), day = m * 100 + d;
    if (day === 101 && h === 0 && date.getMinutes() < 20)
        return "midnight";
    if (day === 1231 && h >= 16 || day === 101)
        return "newyear";
    if (own === (m < 10 ? "0" : "") + m + "-" + (d < 10 ? "0" : "") + d)
        return "birthday";
    if (day >= 1220)
        return "christmas";
    return ({ 214: "valentine", 707: "tanabata", 1031: "halloween" })[day] ?? "none";
}

// Where the year is, 0..4 from the first of March: 0..1 spring, 1..2 summer,
// 2..3 autumn, 3..4 winter; half a year off south of the equator.
function year(date, latitude) {
    const y = date.getFullYear(), m = date.getMonth();
    const at = ((m + 10) % 12) + (date.getDate() - 1) / new Date(y, m + 1, 0).getDate();
    return (at / 3 + (latitude < 0 ? 2 : 0)) % 4;
}
// How much of each season shows, spring first; one gives way to the next
// over about eleven days.
function seasons(at) {
    const out = [0, 0, 0, 0], a = ((at % 4) + 4) % 4, i = Math.floor(a), k = a - i, e = 0.06;
    const soft = x => x * x * (3 - 2 * x);
    const into = k < e ? soft(0.5 + k / e / 2) : (k > 1 - e ? soft(0.5 + (1 - k) / e / 2) : 1);
    out[i] = into;
    out[(i + (k < 0.5 ? 3 : 1)) % 4] = 1 - into;
    return out;
}
