.pragma library

// The sound behind the Redare progress bar: cava's raw frames turned into
// the four bands its glyphs and light follow, smoothed and with the beats
// found as sunet-waveform-reference.html does it. Pure functions, so they
// can be tested outside the shell on cava's real output.

var BARS = 16;

// Per-band gains, applied before the clamp to 0..1. 1 means none: a band
// gets one only if it reads consistently too low on real music.
var GAINS = {
    bass: 1.0,
    mid: 1.0,
    treb: 1.0
};

// One raw ascii frame, "12;340;…;0;", as bars 0..1; null if it is not a
// whole frame of `bars` values.
function parse(line, bars) {
    var n = bars || BARS;
    var parts = String(line).trim().split(";");
    if (parts.length > 0 && parts[parts.length - 1] === "")
        parts.pop();
    if (parts.length !== n)
        return null;
    var out = new Array(n);
    for (var i = 0; i < n; i++) {
        if (parts[i] === "")
            return null;
        var v = Number(parts[i]);
        if (!isFinite(v) || v < 0)
            return null;
        out[i] = v >= 1000 ? 1 : v / 1000;
    }
    return out;
}

function mean(a, from, to) {
    var s = 0;
    for (var i = from; i <= to; i++)
        s += a[i];
    return s / (to - from + 1);
}

// Bars 0–2 are the bass, 3–8 the mids, 9–15 the treble; the loudness is
// mixed from the three.
function bands(levels, gains) {
    var g = gains || GAINS;
    var bass = Math.min(1, mean(levels, 0, 2) * g.bass);
    var mid = Math.min(1, mean(levels, 3, 8) * g.mid);
    var treb = Math.min(1, mean(levels, 9, 15) * g.treb);
    return {
        bass: bass,
        mid: mid,
        treb: treb,
        rms: 0.45 * bass + 0.35 * mid + 0.2 * treb
    };
}

// The same bands from any number of levels (the shared feed may not have
// 16): the first 3/16 are the bass, the next 6/16 the mids, the rest the
// treble.
function bandsOf(levels, gains) {
    var n = levels ? levels.length : 0;
    if (n === BARS)
        return bands(levels, gains);
    if (n < 3)
        return { bass: 0, mid: 0, treb: 0, rms: 0 };
    var a = Math.max(1, Math.round(n * 3 / 16)), b = Math.max(a + 1, Math.round(n * 9 / 16));
    var g = gains || GAINS;
    var bass = Math.min(1, mean(levels, 0, a - 1) * g.bass);
    var mid = Math.min(1, mean(levels, a, b - 1) * g.mid);
    var treb = Math.min(1, mean(levels, b, n - 1) * g.treb);
    return { bass: bass, mid: mid, treb: treb, rms: 0.45 * bass + 0.35 * mid + 0.2 * treb };
}

// The reference changes a value by a share each frame at 60 frames a
// second. For a frame of dt seconds this is the share that moves it the
// same in the same time, so a 240 Hz screen looks as the reference does.
function share(c, dt) {
    return 1 - Math.pow(1 - c, dt * 60);
}
// …and a factor applied each frame (0.88 for the beat flash).
function decay(f, dt) {
    return Math.pow(f, dt * 60);
}

function state() {
    return {
        bass: 0,
        mid: 0,
        treb: 0,
        rms: 0,
        bassAvg: 0.2,
        beatCd: 0
    };
}

var KEYS = ["bass", "mid", "treb", "rms"];

// smoothBands(): fast attack (0.55 a frame), slow release (0.10); toward
// silence when nothing plays.
function smooth(S, raw, playing, dt) {
    var up = share(0.55, dt), down = share(0.10, dt);
    for (var i = 0; i < KEYS.length; i++) {
        var k = KEYS[i];
        var target = playing && raw ? raw[k] : 0;
        S[k] += (target - S[k]) * (target > S[k] ? up : down);
    }
}

// detectBeat(): a bass onset over the slow average, at most one per 180 ms.
function beat(S, dt) {
    S.bassAvg += (S.bass - S.bassAvg) * share(0.02, dt);
    S.beatCd -= dt;
    if (S.bass > S.bassAvg * 1.35 && S.bass > 0.3 && S.beatCd <= 0) {
        S.beatCd = 0.18;
        return true;
    }
    return false;
}

// The device cava should listen at, from the devices the shown player's
// streams play on: the default device if one of them is it, else the
// first; the default device when the player has no stream there; "" when
// nothing is known.
function pickDevice(devices, defaultDevice) {
    var list = (devices || []).filter(function (d) {
        return !!d;
    });
    if (list.length === 0)
        return defaultDevice || "";
    if (defaultDevice && list.indexOf(defaultDevice) >= 0)
        return defaultDevice;
    return list[0];
}

// A device's monitor, or cava's own choice when there is no device.
function monitorOf(device) {
    return device ? device + ".monitor" : "auto";
}

function sourceFor(devices, defaultDevice) {
    return monitorOf(pickDevice(devices, defaultDevice));
}

// A filter's sink (a filter chain's effect_input.X, as the equalizer's)
// hands its sound to effect_output.X, and its own monitor stays silent;
// the name of that output, or "".
function filterOutput(device) {
    var p = "effect_input.";
    return device && device.indexOf(p) === 0 ? "effect_output." + device.slice(p.length) : "";
}

// The config cava reads: the spec's, with the source filled in. Mono
// output, because cava's default stereo output sends the left channel's
// bars high to low first, and bars 0–2 would then be its treble.
function config(source) {
    return ["# SparkFrost: the analyzer of the Redare progress bar. Written each", "# time the bar starts cava; changes here are overwritten.", "[general]", "framerate = 60", "bars = 16", "autosens = 1", "lower_cutoff_freq = 40", "higher_cutoff_freq = 16000", "", "[input]", "method = pipewire", "source = " + source, "", "[output]", "method = raw", "raw_target = /dev/stdout", "data_format = ascii", "ascii_max_range = 1000", "bar_delimiter = 59", "frame_delimiter = 10", "channels = mono", "mono_option = average", "", "[smoothing]", "noise_reduction = 20", ""].join("\n");
}
