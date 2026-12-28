.pragma library
// Upstream's words for a program Ryoku has a part of its own for. Each becomes a text upstream has translated, so it
// reads right in every language; the two sentences only the settings show stay English.
var words = {
    "EasyEffects": "Equalizer",
    "EasyEffects Equalizer": "Equalizer",
    "EasyEffects | Right-click to configure": "Equalizer",
    "EasyEffects output • %1": "%1",
    "Toggle EasyEffects": "Equalizer",
    "Enable or disable audio effects": "Ryoku's 10-band equalizer",
    "Enable EasyEffects": "Equalizer",
    "Disable EasyEffects": "Equalizer",
    "Load or unload the native 10-band EasyEffects equalizer integration": "Ryoku's 10-band equalizer",
    "Load the native 10-band EasyEffects equalizer and its shell integration. Disabled means the equalizer panel and IPC owner are not constructed.": "Ryoku's 10-band equalizer. Off, Material shows no button and no panel for it."
}

function own(text) { return words.hasOwnProperty(text) ? words[text] : text }
