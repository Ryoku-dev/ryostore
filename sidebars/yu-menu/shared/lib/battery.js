.pragma library

// Which devices run on a battery. `devices` are { kind, name, level (0..1),
// present, laptop, charging }; kind is UPower's name for the device type.

var KINDS = {
    "Mouse": { icon: "mouse", word: "Mouse" },
    "Touchpad": { icon: "mouse", word: "Touchpad" },
    "Keyboard": { icon: "keyboard", word: "Keyboard" },
    "Headset": { icon: "headphones", word: "Headphones" },
    "Headphones": { icon: "headphones", word: "Headphones" },
    "Gaming Input": { icon: "gamepad", word: "Controller" }
};

function describe(d) {
    var kind = d.laptop ? { icon: "battery", word: "Battery" }
        : KINDS[d.kind] || { icon: "battery", word: "Device" };
    var percent = Math.round(Math.max(0, Math.min(1, d.level)) * 100);
    return {
        name: d.name || "", icon: kind.icon, word: kind.word, percent: percent, laptop: d.laptop === true,
        charging: d.charging === true, low: percent <= 15 && d.charging !== true
    };
}

// the laptop's first, then whatever runs out soonest. A device that reports
// nothing is left out, and so are the mains and phones, which have their item.
function list(devices) {
    var out = [];
    for (var i = 0; i < (devices || []).length; i++) {
        var d = devices[i];
        if (!d || d.present === false || !(d.level > 0) || (!d.laptop && !KINDS[d.kind]))
            continue;
        out.push(describe(d));
    }
    return out.sort(function(a, b) { return (b.laptop - a.laptop) || (a.percent - b.percent); });
}
