.pragma library

// The equalizer's presets, in the order they are offered: music, then one
// per kind of game, then "custom", which is yours and always last. Gains in
// dB for the ten bands at 31, 63, 125, 250, 500, 1k, 2k, 4k, 8k, 16k Hz.
// Why each curve looks the way it does: docs/egalizator-jocuri.md.
//
// The bands overlap (Q 1.0), so what you hear is their sum, not the sliders:
// two neighbours at +4 dB give about +5 dB between them. The presets are
// drawn on that sum, and everything below (the pre-amp, the curve on the
// page) works on it, with the filters exactly as PipeWire computes them.
const frequencies = [31, 63, 125, 250, 500, 1000, 2000, 4000, 8000, 16000];

const presets = [
    { key: "flat", group: "music", gains: [0, 0, 0, 0, 0, 0, 0, 0, 0, 0] },
    { key: "bass", group: "music", gains: [4, 4.5, 2, 0.5, 0, 0, 0, 0, 0, 0] },
    { key: "treble", group: "music", gains: [0, 0, 0, 0, 0, 0, 0.5, 1.5, 3.5, 5] },
    { key: "vocal", group: "music", gains: [-2, -2, -1, 0, 0.5, 2, 2.5, 1.5, 0, -0.5] },
    { key: "pop", group: "music", gains: [-0.5, 1, 1, 0.5, 1, 2.5, 2.5, 1, 0, 0] },
    { key: "rock", group: "music", gains: [3, 3.5, 2, -0.5, -1.5, -0.5, 1, 2, 3, 3] },
    { key: "jazz", group: "music", gains: [2, 2.5, 2, 1, -0.5, -1, 0, 1, 2, 2.5] },
    { key: "classic", group: "music", gains: [3, 2.5, 1, 0, 0, -1, -1, -0.5, 0.5, 1.5] },

    { key: "shooter", group: "game", gains: [-8, -3, -1, 0, 0, 0.5, 2, 3, 2, 0] },
    { key: "moba", group: "game", gains: [0, 1, 0, -1, -0.5, 0, 1, 1.5, 2.5, 2] },
    { key: "rpg", group: "game", gains: [3, 3, 2, 1, 0, 0, 0, 1, 2, 1] },
    { key: "racing", group: "game", gains: [-1, 0, 1, 1.5, 1, 1.5, 1, 1, 0.5, 0] },
    { key: "horror", group: "game", gains: [1, 2, 1, 0, 0, 1, 2, 2, 1.5, 0] },
    { key: "fighting", group: "game", gains: [0, 0, 0, 0, 0, 0, 0, 0, 0, 0] },
    { key: "rhythm", group: "game", gains: [0, 0, 0, 0, 0, 0, 0, 0, 0, 0] },
    { key: "mmo", group: "game", gains: [1, 2, 0.5, -1, 0, 0, 0.5, 1, 1, 0] },
    { key: "strategy", group: "game", gains: [0, 1, 0, -1, 0, 0.5, 1.5, 1.5, 1, 0] },
    { key: "survival", group: "game", gains: [-4, -2, -0.5, 0.5, 1, 0.5, 1.5, 2, 2, 0.5] },
    { key: "voice", group: "game", gains: [-12, -4, -2, -1, 0, 1, 3, 3, 1, 0] },

    { key: "custom", group: "custom", gains: null }
];

// Keys that older versions saved, and what they are now: the competitive,
// battle royale, tactical and hero shooter curves became one.
const renamed = {
    competitive: "shooter",
    battleRoyale: "shooter",
    tactical: "shooter",
    hero: "shooter"
};

function current(key) {
    return renamed[key] ?? key;
}

function byKey(key) {
    const k = current(key);
    return presets.find(p => p.key === k) ?? null;
}

function inGroup(group) {
    return presets.filter(p => p.group === group);
}

// ── What the bands do together

// The filters as the EQ runs them: a low shelf at 31 Hz and a high shelf at
// 16 kHz (Q 0.7), peaks between (Q 1.0), at 48 kHz.
const rate = 48000;
const shelfQ = 0.7;
const peakQ = 1.0;

function kindOf(i) {
    return i === 0 ? "bq_lowshelf" : (i === 9 ? "bq_highshelf" : "bq_peaking");
}
function qOf(i) {
    return (i === 0 || i === 9) ? shelfQ : peakQ;
}

// A biquad, normalized ([b0, b1, b2, a1, a2]), with the formulas of
// PipeWire's biquad.c. A high-pass at 0 Hz is no filter at all.
function biquad(kind, freq, q, gain) {
    const w = Math.PI * Math.min(1, freq * 2 / rate);
    const A = Math.pow(10, (Number(gain) || 0) / 40), c = Math.cos(w), s = Math.sin(w);
    const alpha = s / (2 * q);
    if (kind === "bq_highpass") {
        if (freq <= 0)
            return [1, 0, 0, 0, 0];
        const a0 = 1 + alpha;
        return [(1 + c) / 2 / a0, -(1 + c) / a0, (1 + c) / 2 / a0, -2 * c / a0, (1 - alpha) / a0];
    }
    if (kind === "bq_lowshelf" || kind === "bq_highshelf") {
        const k2 = 2 * Math.sqrt(A) * alpha, p = A + 1, m = A - 1;
        if (kind === "bq_lowshelf") {
            const a0 = p + m * c + k2;
            return [A * (p - m * c + k2) / a0, 2 * A * (m - p * c) / a0, A * (p - m * c - k2) / a0, -2 * (m + p * c) / a0, (p + m * c - k2) / a0];
        }
        const a0 = p - m * c + k2;
        return [A * (p + m * c + k2) / a0, -2 * A * (m + p * c) / a0, A * (p + m * c - k2) / a0, 2 * (m - p * c) / a0, (p - m * c - k2) / a0];
    }
    const a0 = 1 + alpha / A;
    return [(1 + alpha * A) / a0, -2 * c / a0, (1 - alpha * A) / a0, -2 * c / a0, (1 - alpha / A) / a0];
}

// One of the ten bands.
function coefficients(i, gain) {
    return biquad(kindOf(i), frequencies[i], qOf(i), gain);
}

// The stages besides the ten bands, all optional: a high-pass in front of
// small speakers (highpass, Hz) and the bass that comes back at low volume
// (loud, dB; a low shelf at 135 Hz, Q 0.4).
const highpassQ = 0.707;
const loudFreq = 135;
const loudQ = 0.4;

function allCoefficients(gains, extra) {
    const out = [];
    for (let i = 0; i < 10; i++)
        out.push(coefficients(i, gains[i] ?? 0));
    if ((extra?.highpass ?? 0) > 0)
        out.push(biquad("bq_highpass", extra.highpass, highpassQ, 0));
    if ((extra?.loud ?? 0) !== 0)
        out.push(biquad("bq_lowshelf", loudFreq, loudQ, extra.loud));
    return out;
}

// |H|² of one biquad at a frequency given by cos ω and cos 2ω.
function stage(k, c1, c2) {
    const num = k[0] * k[0] + k[1] * k[1] + k[2] * k[2] + 2 * (k[0] * k[1] + k[1] * k[2]) * c1 + 2 * k[0] * k[2] * c2;
    const den = 1 + k[3] * k[3] + k[4] * k[4] + 2 * (k[3] + k[3] * k[4]) * c1 + 2 * k[4] * c2;
    return num / den;
}
function power(cs, c1, c2) {
    let p = 1;
    for (let i = 0; i < cs.length; i++)
        p *= stage(cs[i], c1, c2);
    return p;
}

// What the ten bands (and the extra stages) do together, in dB, at each of
// the frequencies.
function responseDb(gains, freqs, extra) {
    const cs = allCoefficients(gains, extra);
    const out = [];
    for (let j = 0; j < freqs.length; j++) {
        const c1 = Math.cos(2 * Math.PI * freqs[j] / rate);
        out.push(10 * Math.log10(power(cs, c1, 2 * c1 * c1 - 1)));
    }
    return out;
}

// The grid the sum is looked at on: every 1/48 octave from 10 Hz to 20 kHz
// (below 20 Hz too, where the 31 Hz shelf has its whole boost), with the band
// centres on top. Loudness is weighed like LUFS (the K filter of BS.1770) on
// pink noise, which has the same power in every octave, so each point of the
// logarithmic grid from 20 Hz up counts the same before the K filter.
const kWeighting = [
    [1.53512485958697, -2.69169618940638, 1.19839281085285, -1.69065929318241, 0.73248077421585],
    [1.0, -2.0, 1.0, -1.99004745483398, 0.99007225036621]
];
const grid = (() => {
    const pts = [];
    let weight = 0;
    function add(f, counts) {
        const c1 = Math.cos(2 * Math.PI * f / rate), c2 = 2 * c1 * c1 - 1;
        const k = counts ? power(kWeighting, c1, c2) : 0;
        weight += k;
        pts.push({ f: f, c1: c1, c2: c2, k: k });
    }
    for (let i = 0; 10 * Math.pow(2, i / 48) < 20000; i++) {
        const f = 10 * Math.pow(2, i / 48);
        add(f, f >= 20);
    }
    add(20000, true);
    for (const f of frequencies)
        add(f, false);
    return { pts: pts, weight: weight };
})();

// Of a curve: the highest point of the sum (peak, dB), how much louder it
// makes pink noise to the ear (loudness, dB: the change in LUFS), and its
// highest point between 2 and 5 kHz, where boosts tire the ear first.
function analyse(gains, extra) {
    const cs = allCoefficients(gains, extra);
    let peak = 0, sum = 0, presence = -Infinity;
    for (const p of grid.pts) {
        const h = power(cs, p.c1, p.c2);
        const db = 10 * Math.log10(h);
        peak = Math.max(peak, db);
        if (p.f >= 2000 && p.f <= 5000)
            presence = Math.max(presence, db);
        sum += p.k * h;
    }
    return { peak: peak, loudness: 10 * Math.log10(sum / grid.weight), presence: presence };
}

// The pre-amp in front of the bands, in dB. Two jobs, one number: the same
// 6 dB of room for every curve, Flat included, plus what the curve adds in
// loudness, so a preset changes the colour of the sound and not how loud it
// is; and never less than the peak of the sum and half a dB, so nothing
// clips. Rounded down to half a dB.
const headroom = 6;
function preampFrom(a) {
    const need = Math.max(headroom + a.loudness, a.peak + 0.5);
    return -Math.ceil(need * 2 - 1e-6) / 2;
}
function preampDb(gains, extra) {
    return preampFrom(analyse(gains, extra));
}

// Above this much in the 2–5 kHz range, a curve of your own is flagged:
// it is where the ear is most sensitive.
const presenceLimit = 4;

// ── Layers for the device the equalizer plays into

// SteelSeries Arctis Nova 7: half of AutoEq's ten-band correction (from
// RTINGS' measurement on a B&K 5128): its bass is already up, it dips at
// 250–400 Hz and near 4.5 kHz and peaks near 9 kHz. An estimate, to check
// by ear; the headset's own EQ stays on Flat.
const novaFix = [-2, -1, -3.5, 1, 1, 0, 0, 2, -2.5, 2.5];

// The gains the filter plays: a preset (or your curve) with the layer of the
// device on top. layer: "off" | "headphones" | "nova7" | "speakers".
// opts: { novaFix: bool, deskDip: bool, preset: key }.
// - speakers: no boost at 31 Hz and at most +2 dB at 63 Hz (small drivers
//   cannot move that much air), a high-pass at 55 Hz (highpassOf), and
//   with deskDip -2 dB at 125 and 250 Hz for the hump a desk adds;
// - nova7: novaFix if chosen, and 1 dB less at 8 kHz on the bright presets
//   (Treble, Rock), which would push the headset's own peak at 9 kHz.
function layered(gains, layer, opts) {
    const g = [];
    for (let i = 0; i < 10; i++)
        g.push(Number(gains[i]) || 0);
    if (layer === "speakers") {
        g[0] = Math.min(g[0], 0);
        g[1] = Math.min(g[1], 2);
        if (opts?.deskDip) {
            g[2] -= 2;
            g[3] -= 2;
        }
    } else if (layer === "nova7") {
        if (opts?.novaFix)
            for (let i = 0; i < 10; i++)
                g[i] += novaFix[i];
        if (opts?.preset === "treble" || opts?.preset === "rock")
            g[8] -= 1;
    }
    return g;
}

// The high-pass in front of small speakers, in Hz (0: none).
function highpassOf(layer) {
    return layer === "speakers" ? 55 : 0;
}

// The layer a device asks for, from what PipeWire says about it: its name,
// description and form factor. "off" when it cannot tell (then you choose,
// and the choice is kept for that device).
function layerFor(name, description, formFactor) {
    const text = String(name ?? "") + " " + String(description ?? "");
    const ff = String(formFactor ?? "").toLowerCase();
    if (/arctis[ _-]*nova[ _-]*7/i.test(text))
        return "nova7";
    if (/^(headphone|headset|hands-?free|handset|earbuds?)$/.test(ff) || /head(set|phone)|c[ăa]șt[ie]|casti|earbud|buds|airpods|arctis|hyperx|kraken|blackshark|g ?pro ?x|astro a\d|virtuoso|void/i.test(text))
        return "headphones";
    // A sound card's own output is "internal" whether speakers or headphones
    // are plugged in, so only clear cases count: speakers, TVs and screens.
    if (/^(speaker|hifi|tv)$/.test(ff) || /speaker|boxe|difuzo|hdmi|displayport|\bdp\b|monitor|\btv\b/i.test(text))
        return "speakers";
    return "off";
}

// The extra bass at low volume: +0.525 dB for every dB the volume is below
// the level where it sounded right, up to +10 dB, in half-dB steps. It
// follows ISO 226's equal-loudness curves from 31.5 Hz to 4 kHz within
// 0.2 dB RMS (docs/egalizator-jocuri.md).
function loudnessDb(volumeDb, referenceDb) {
    if (!isFinite(volumeDb))
        return 10;
    const g = 0.525 * (referenceDb - volumeDb);
    return Math.max(0, Math.min(10, Math.round(g * 2) / 2));
}
