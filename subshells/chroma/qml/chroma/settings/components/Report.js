.pragma library

// CHROMA's diagnostic report (chroma-settingsctl `report` / `copy-report`,
// aethctl/chroma-shell ac23177b), rebuilt on Ryoku's seams for the About and
// Config pages. Upstream's sections stay: health comes from Ryoku's doctor in
// its read-only mode, system facts from Ryoku's ryoku-sysinfo helper (the one
// Settings' About page reads), monitors from Ryoku's window-manager facade
// (handed in as JSON) and configuration from the item's own settings. It runs
// once, when the user asks for it, and lands on the clipboard through wl-copy.

var sysinfoFields = [
    "user", "host", "os", "arch", "kernel", "shell", "cpu", "cores", "gpu", "gpu2",
    "memory", "memoryPercent", "storage", "storagePercent", "uptime", "packages",
    "resolution", "refresh", "codename", "packageManager"
]

var script = [
    "{",
    "  printf '=== CHROMA HEALTH ===\\n'",
    "  ryoku doctor --check 2>&1",
    "  printf '\\n=== SYSTEM ===\\n'",
    "  ryoku-sysinfo 2>/dev/null | paste -d '\\t' <(printf '%s\\n' " + sysinfoFields.join(" ") + ") - \\",
    "    | awk -F '\\t' 'NF == 2 && $1 != \"\" && $2 != \"\" { print $1 \": \" $2 }'",
    "  printf '\\n=== MONITORS ===\\n'",
    "  printf '%s\\n' \"$1\"",
    "  printf '\\n=== CONFIGURATION ===\\n'",
    "  printf '%s\\n' \"$2\"",
    "} | wl-copy && printf 'DIAGNOSTIC REPORT COPIED TO CLIPBOARD\\n'"
].join("\n")

function command(monitors, configuration) {
    return ["bash", "-c", script, "chroma-report",
        JSON.stringify(monitors || [], null, 2), String(configuration || "")]
}

function configuration(settings, extra) {
    var lines = [
        "settings: " + settings.settingsPath,
        "style preset: " + settings.stylePreset,
        "colour treatment: " + settings.colorTreatment,
        "bar: " + settings.barPosition + " on " + settings.barMonitor + ", " + settings.barHeight + "px",
        "density: " + settings.density
    ]
    return lines.concat(extra || []).join("\n")
}
