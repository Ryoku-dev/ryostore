.pragma library
// Two-way conversions for the "shared" rows of data/settings-map.json. The rules
// and examples are written there; tests/test_settings_map.py runs them.

var UPSTREAM_LOCALE = {
    en: "en_US", es: "es_419", ar: "ar_SA", de: "de_DE", fr: "fr_FR", he: "he_HE", hi: "hi_IN",
    id: "id_ID", it: "it_IT", ja: "ja_JP", ko: "ko_KR", ru: "ru_RU", tr: "tr_TR", uk: "uk_UA", vi: "vi_VN"
}
// Ryoku's languages (ryoku-i18n langs.json)
var RYOKU_LANGUAGES = ["en", "ar", "bn", "cs", "de", "el", "es", "fa", "fi", "fr", "he", "hi", "hu", "id", "it", "ja",
    "ko", "ml", "mr", "nb", "nl", "pl", "pt", "pt_BR", "ro", "ru", "sv", "ta", "te", "th", "tr", "uk", "vi", "zh_CN", "zh_TW"]

function clamp(value, low, high) { return Math.max(low, Math.min(high, Math.round(Number(value)))) }

var converters = {
    clock24: {
        toRyoku: function (format) { return !/a/i.test(String(format)) },
        fromRyoku: function (is24) { return is24 ? "hh:mm" : "h:mm ap" }
    },
    tempUnit: {
        toRyoku: function (uscs) { return uscs ? "fahrenheit" : "celsius" },
        // context.fahrenheit: what the person's region uses, for Ryoku's "auto"
        fromRyoku: function (unit, context) {
            return unit === "auto" ? !!(context && context.fahrenheit) : unit === "fahrenheit"
        }
    },
    language: {
        toRyoku: function (locale) {
            var code = String(locale)
            if (RYOKU_LANGUAGES.indexOf(code) >= 0)
                return code
            var short = code.split("_")[0]
            return RYOKU_LANGUAGES.indexOf(short) >= 0 ? short : "auto"
        },
        fromRyoku: function (code) { return UPSTREAM_LOCALE[code] || String(code) }
    },
    negate: {
        toRyoku: function (value) { return !value },
        fromRyoku: function (value) { return !value }
    },
    screenEdge: {
        toRyoku: function (edge) { return String(edge) },
        fromRyoku: function (edge) { return edge === "auto" ? "bottom" : String(edge) }
    },
    dockIconSize: {
        toRyoku: function (size) { return clamp(size, 28, 72) },
        fromRyoku: function (size) { return clamp(size, 28, 64) }
    },
    warningPercent: {
        toRyoku: function (percent) { return clamp(percent, 5, 50) },
        fromRyoku: function (percent) { return Number(percent) }
    },
    criticalPercent: {
        toRyoku: function (percent) { return clamp(percent, 1, 49) },
        fromRyoku: function (percent) { return Number(percent) }
    },
    soundPercent: {
        toRyoku: function (fraction) { return clamp(Number(fraction) * 100, 0, 100) },
        fromRyoku: function (percent) { return Number(percent) / 100 }
    },
    soundFile: {
        toRyoku: function (value) {
            var file = String(value || "").replace(/^file:\/\//, "")
            return file.charAt(0) === "/" ? file : ""
        },
        fromRyoku: function (file) { return String(file || "") }
    },
    program: {
        toRyoku: function (name) { return String(name) },
        fromRyoku: function (command) { return String(command).trim().split(/\s+/)[0].split("/").pop() || "kitty" }
    },
    idleSeconds: {
        toRyoku: function (seconds) { return Number(seconds) > 0 ? Math.ceil(Number(seconds) / 60) * 60 : 0 },
        fromRyoku: function (seconds) { return Number(seconds) }
    },
    nightSchedule: {
        toRyoku: function (automatic) { return automatic ? "clock" : "off" },
        fromRyoku: function (schedule) { return schedule !== "off" }
    },
    minutesOfDay: {
        toRyoku: function (time) {
            var parts = String(time).split(":")
            return (clamp(parts[0] || 0, 0, 23) * 60) + clamp(parts[1] || 0, 0, 59)
        },
        fromRyoku: function (minutes) {
            var total = clamp(minutes, 0, 1439)
            function two(n) { return (n < 10 ? "0" : "") + n }
            return two(Math.floor(total / 60)) + ":" + two(total % 60)
        }
    },
    screenList: {
        toRyoku: function (list) { return list && list.length > 0 ? String(list[0]) : "all" },
        fromRyoku: function (screen) { return screen && screen !== "all" && screen !== "focused" ? [String(screen)] : [] }
    },
    videoCodec: {
        toRyoku: function (codec) {
            var name = String(codec)
            return /av1/.test(name) ? "av1" : /hevc|265/.test(name) ? "hevc" : "h264"
        },
        fromRyoku: function (codec) { return String(codec) }
    },
    bitrateMode: {
        toRyoku: function (mode) { return mode === "cbr" ? "cbr" : "quality" },
        fromRyoku: function (mode) { return mode === "cbr" ? "cbr" : "qp" }
    },
    videoBitrate: {
        toRyoku: function (kbps) { return clamp(kbps, 500, 200000) },
        fromRyoku: function (kbps) { return Number(kbps) }
    },
    recordEncoder: {
        toRyoku: function (mode) { return mode === "software" ? "cpu" : "gpu" },
        fromRyoku: function (encoder) { return encoder === "cpu" ? "software" : "auto" }
    },
    audioBitrate: {
        toRyoku: function (kbps) { return clamp(kbps, 0, 1024) },
        fromRyoku: function (kbps) { return Number(kbps) > 0 ? Number(kbps) : 192 }
    }
}

function toRyoku(name, value) {
    return name ? converters[name].toRyoku(value) : value
}

function fromRyoku(name, value, context) {
    return name ? converters[name].fromRyoku(value, context) : value
}

// Options whose choice is stored under another name. What is stored under the option's own name is nobody's choice:
// Shima 3 wrote its defaults out and every look up to 4.0.5 brought one, and `ryoku doctor` up to 2.1.1 removes it.
var moved = {
    "iris.surround.music": "iris.surround.musicDrives"
}

// option -> [Ryoku setting, converter] for the "shared" rows, and Ryoku's own default of each setting.
// Both are copies of data/settings-map.json, which is not read at runtime; test_settings_map.py keeps them equal.
var shared = {
    "ansi.dock.edge": ["dock.edge", "screenEdge"],
    "ansi.notifications.pictures": ["notifications.show_images", ""],
    "appearance.iconTheme": ["hub:icon-theme", ""],
    "appearance.typography.mainFont": ["fontFamily", ""],
    "appearance.typography.monospaceFont": ["terminalFontFamily", ""],
    "apps.pinned": ["state:dock.pinned", ""],
    "apps.terminal": ["file:desktop.terminal", "program"],
    "background.multiMonitor.enable": ["file:ryogami.perScreen", ""],
    "background.wallpaperPath": ["state:session.wallpaper", ""],
    "background.wallpapersByMonitor": ["file:ryogami.screens", ""],
    "battery.critical": ["batteryAlerts.criticalPercent", "criticalPercent"],
    "battery.low": ["batteryAlerts.warningPercent", "warningPercent"],
    "hotspot.band": ["nm:hotspot.band", ""],
    "hotspot.password": ["nm:hotspot.password", ""],
    "hotspot.ssid": ["nm:hotspot.ssid", ""],
    "idle.lockTimeout": ["hub:idle.ac.lockSec", "idleSeconds"],
    "idle.onBattery.lockTimeout": ["hub:idle.battery.lockSec", "idleSeconds"],
    "idle.onBattery.screenOffTimeout": ["hub:idle.battery.screenOffSec", "idleSeconds"],
    "idle.onBattery.suspendTimeout": ["hub:idle.battery.suspendSec", "idleSeconds"],
    "idle.screenOffTimeout": ["hub:idle.ac.screenOffSec", "idleSeconds"],
    "idle.suspendTimeout": ["hub:idle.ac.suspendSec", "idleSeconds"],
    "iris.dock.autoHide": ["dock.autohide", ""],
    "iris.dock.badges": ["dock.shima.badges", ""],
    "iris.dock.iconSize": ["dock.size", "dockIconSize"],
    "iris.dock.launcher": ["dock.shima.launcher", ""],
    "iris.dock.magnification": ["dock.magnify", ""],
    "iris.dock.magnifySize": ["dock.shima.magnifySize", ""],
    "iris.dock.material": ["dock.shima.material", ""],
    "iris.dock.notch": ["dock.shima.notch", ""],
    "iris.dock.position": ["dock.edge", ""],
    "iris.dock.reserveSpace": ["dock.shima.reserveSpace", ""],
    "iris.dock.revealOnEmpty": ["dock.shima.revealOnEmpty", ""],
    "iris.dock.shape": ["dock.shima.shape", ""],
    "language.ui": ["language", "language"],
    "light.night.automatic": ["daemon:nightlight.schedule", "nightSchedule"],
    "light.night.colorTemperature": ["daemon:nightlight.temperature", ""],
    "light.night.enabled": ["daemon:nightlight.on", ""],
    "light.night.from": ["daemon:nightlight.startAt", "minutesOfDay"],
    "light.night.to": ["daemon:nightlight.stopAt", "minutesOfDay"],
    "material.dock.iconSize": ["dock.size", "dockIconSize"],
    "material.dock.pinnedOnStartup": ["dock.autohide", "negate"],
    "material.dock.position": ["dock.edge", "screenEdge"],
    "material.sidebar.widgets.worldClock_settings.use24Hour": ["general.clock_format_24_h", ""],
    "nihil.dock.iconSize": ["dock.size", "dockIconSize"],
    "nihil.dock.position": ["dock.edge", "screenEdge"],
    "notifications.screenList": ["notifications.screen", "screenList"],
    "notifications.silent": ["state:flags.dnd", ""],
    "performance.compositorBlur": ["theme.effects.glass", ""],
    "performance.lowPower": ["state:perf.lowPower", ""],
    "performance.reduceAnimations": ["theme.motion.reduce", ""],
    "regionSelector.savePath": ["file:ryoshot.saveDir", ""],
    "screenRecord.accelerationMode": ["daemon:record.encoder", "recordEncoder"],
    "screenRecord.audioBitrateKbps": ["daemon:record.audioBitrate", "audioBitrate"],
    "screenRecord.audioCodec": ["daemon:record.audioCodec", ""],
    "screenRecord.bitrateMode": ["daemon:record.bitrateMode", "bitrateMode"],
    "screenRecord.fps": ["daemon:record.fps", ""],
    "screenRecord.frameRateMode": ["daemon:record.framerateMode", ""],
    "screenRecord.savePath": ["daemon:record.directory", ""],
    "screenRecord.videoBitrateKbps": ["daemon:record.bitrate", "videoBitrate"],
    "screenRecord.videoCodec": ["daemon:record.codec", "videoCodec"],
    "screenRecord.videoQuality": ["daemon:record.quality", ""],
    "sounds.battery": ["sounds.events.battery-low.enabled", ""],
    "sounds.events.batteryFull": ["sounds.events.battery-full.file", "soundFile"],
    "sounds.events.batteryLow": ["sounds.events.battery-low.file", "soundFile"],
    "sounds.events.deviceAdded": ["sounds.events.device-added.file", "soundFile"],
    "sounds.events.deviceRemoved": ["sounds.events.device-removed.file", "soundFile"],
    "sounds.events.notification": ["sounds.events.notification.file", "soundFile"],
    "sounds.events.notificationCritical": ["sounds.events.notification-critical.file", "soundFile"],
    "sounds.events.powerPlug": ["sounds.events.power-plug.file", "soundFile"],
    "sounds.events.powerUnplug": ["sounds.events.power-unplug.file", "soundFile"],
    "sounds.events.screenshot": ["sounds.events.shutter.file", "soundFile"],
    "sounds.events.volume": ["sounds.events.volume-change.file", "soundFile"],
    "sounds.notifications": ["sounds.events.notification.enabled", ""],
    "sounds.volume": ["sounds.volume", "soundPercent"],
    "time.format": ["general.clock_format_24_h", "clock24"],
    "wallpapers.directory": ["file:ryogami.library", ""],
    "weather.city": ["weatherLocation", ""],
    "weather.useUSCS": ["weatherUnit", "tempUnit"]
}
var defaults = {
    "file:desktop.terminal": "",
    "file:ryogami.perScreen": false,
    "state:session.wallpaper": "",
    "file:ryogami.screens": [],
    "nm:hotspot.band": "",
    "nm:hotspot.password": "",
    "nm:hotspot.ssid": "",
    "state:perf.lowPower": false,
    "file:ryogami.library": "",
    "dock.edge": "auto",
    "notifications.show_images": false,
    "hub:icon-theme": "",
    "fontFamily": "Geologica",
    "terminalFontFamily": "JetBrainsMono Nerd Font",
    "state:dock.pinned": [],
    "batteryAlerts.criticalPercent": 10,
    "batteryAlerts.warningPercent": 25,
    "hub:idle.ac.lockSec": 600,
    "hub:idle.battery.lockSec": 300,
    "hub:idle.battery.screenOffSec": 330,
    "hub:idle.battery.suspendSec": 900,
    "hub:idle.ac.screenOffSec": 660,
    "hub:idle.ac.suspendSec": 1800,
    "dock.autohide": false,
    "dock.shima.badges": true,
    "dock.size": 44,
    "dock.shima.launcher": true,
    "dock.magnify": true,
    "dock.shima.magnifySize": 150,
    "dock.shima.material": "inherit",
    "dock.shima.notch": true,
    "dock.shima.reserveSpace": true,
    "dock.shima.revealOnEmpty": true,
    "dock.shima.shape": "auto",
    "language": "auto",
    "daemon:nightlight.schedule": "off",
    "daemon:nightlight.temperature": 4000,
    "daemon:nightlight.on": false,
    "daemon:nightlight.startAt": 1320,
    "daemon:nightlight.stopAt": 420,
    "general.clock_format_24_h": false,
    "notifications.screen": "all",
    "state:flags.dnd": false,
    "theme.effects.glass": true,
    "theme.motion.reduce": false,
    "file:ryoshot.saveDir": "",
    "daemon:record.encoder": "gpu",
    "daemon:record.audioBitrate": 0,
    "daemon:record.audioCodec": "opus",
    "daemon:record.bitrateMode": "quality",
    "daemon:record.fps": 60,
    "daemon:record.framerateMode": "cfr",
    "daemon:record.directory": "",
    "daemon:record.bitrate": 20000,
    "daemon:record.codec": "h264",
    "daemon:record.quality": "very_high",
    "sounds.events.battery-low.enabled": true,
    "sounds.events.battery-full.file": "",
    "sounds.events.battery-low.file": "",
    "sounds.events.device-added.file": "",
    "sounds.events.device-removed.file": "",
    "sounds.events.notification.file": "",
    "sounds.events.notification-critical.file": "",
    "sounds.events.power-plug.file": "",
    "sounds.events.power-unplug.file": "",
    "sounds.events.shutter.file": "",
    "sounds.events.volume-change.file": "",
    "sounds.events.notification.enabled": true,
    "sounds.volume": 100,
    "weatherLocation": "",
    "weatherUnit": "auto"
}
