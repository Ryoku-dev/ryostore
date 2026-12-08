pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import Quickshell.Io

// Polls the DeepSeek account balance through bin/deepseek-balance and exposes
// it to the glyph and the panel. The key itself never enters this plugin: the
// script reads it from a file the user owns (`keyFile`, default
// ~/.config/ryoku/deepseek.key).
Item {
    id: svc

    property var pluginApi
    readonly property var settings: pluginApi ? pluginApi.pluginSettings : null

    // -- parsed state --
    property bool ok: false
    property bool available: true
    property string error: ""
    property var balances: []
    property double checkedAt: 0
    property var peaks: ({})
    property double peakAt: 0
    property bool refreshing: false
    // A refresh asked for while one was already running (the handle can land
    // mid-poll). Re-run on exit instead of dropping the request.
    property bool pending: false
    // Advances once a minute so the relative age label stays honest.
    property int ageTick: 0

    // -- settings, each read behind its default (R5) --
    readonly property int pollMin: {
        const value = Number(settings ? settings.pollMin : 15);
        return (isNaN(value) || value < 1) ? 15 : Math.min(value, 1440);
    }
    readonly property string currency: String((settings && settings.currency) || "auto").toUpperCase();
    readonly property bool showMark: settings ? settings.showMark !== false : true;
    readonly property string keyFile: {
        const value = settings ? String(settings.keyFile || "").trim() : "";
        return value.length > 0 ? value : "~/.config/ryoku/deepseek.key";
    }
    readonly property real lowAmount: {
        const value = Number(settings ? settings.lowWarnBelow : 10);
        return isNaN(value) || value < 0 ? 10 : value;
    }
    readonly property bool scaleToTopUp: settings ? settings.scaleToTopUp !== false : true;
    // Optional: the key typed into Ryoku Settings. Empty means "read the file".
    readonly property string apiKey: settings ? String(settings.apiKey || "").trim() : "";

    // The balance the glyph draws: the chosen currency, or the first funded
    // wallet when the setting is "auto".
    readonly property var primary: {
        if (!balances || balances.length === 0)
            return null;
        if (currency !== "AUTO") {
            for (let i = 0; i < balances.length; i++)
                if (String(balances[i].currency).toUpperCase() === currency)
                    return balances[i];
            return null;
        }
        for (let i = 0; i < balances.length; i++)
            if (Number(balances[i].total) > 0)
                return balances[i];
        // Every wallet is empty: stay on the one that was funded last instead
        // of hopping to whatever the API lists first.
        for (let i = 0; i < balances.length; i++)
            if (String(balances[i].currency).toUpperCase() === svc.lastCurrency)
                return balances[i];
        return balances[0];
    }
    // The wallet auto picked last while it still had money, so an empty account
    // keeps showing the currency the figure was counting down in.
    property string lastCurrency: ""
    onBalancesChanged: {
        if (currency !== "AUTO")
            return;
        for (let i = 0; i < balances.length; i++) {
            if (Number(balances[i].total) > 0) {
                svc.lastCurrency = String(balances[i].currency).toUpperCase();
                return;
            }
        }
    }
    // The high-water mark this wallet reached, learned from real top-ups and
    // kept in peak.json across restarts.
    readonly property real peak: {
        if (!primary || !peaks)
            return 0;
        return Number(peaks[String(primary.currency).toUpperCase()] || 0);
    }
    // Where the red ramp tops out: the biggest top-up seen, never below the
    // hand-set amount, or just the amount when learning is off.
    readonly property real scale: {
        if (!primary)
            return 0;
        if (!scaleToTopUp)
            return lowAmount;
        return Math.max(lowAmount, svc.peak);
    }
    readonly property bool scaleFromTopUp: scaleToTopUp && svc.peak > lowAmount

    // How close the wallet is to empty: 0 with room left, 1 at zero. Squared so
    // the tint stays quiet until the figure really closes in on nothing.
    readonly property real heat: {
        if (!primary || scale <= 0)
            return 0;
        const total = Math.max(0, Number(primary.total));
        const raw = 1 - Math.min(1, total / scale);
        return Math.max(0, Math.min(1, raw * raw));
    }
    readonly property bool low: heat > 0.02

    // Blend two palette colours, used by both views so the glyph and the panel
    // redden together.
    function mix(from, to, amount) {
        const t = Math.max(0, Math.min(1, amount));
        return Qt.rgba(from.r + (to.r - from.r) * t,
                       from.g + (to.g - from.g) * t,
                       from.b + (to.b - from.b) * t,
                       1);
    }

    function binPath() {
        return pluginApi ? pluginApi.pluginDir + "/bin/deepseek-balance" : "";
    }

    // The host hands pluginApi over after this item loads, so the first tick of
    // the timer can fire before there is anything to run. Ask again as soon as
    // the handle lands.
    onPluginApiChanged: if (pluginApi) svc.refresh()
    Component.onCompleted: if (pluginApi) svc.refresh()

    function refresh() {
        if (!pluginApi)
            return;
        if (pollProc.running) {
            svc.pending = true;
            return;
        }
        svc.refreshing = true;
        // The key never rides on the command line; the collector reads it from
        // the environment when it was typed into the settings instead of a file.
        pollProc.environment = svc.apiKey.length > 0 ? ({ DEEPSEEK_API_KEY: svc.apiKey }) : ({});
        pollProc.command = [svc.binPath(), "--key-file", svc.keyFile,
                            "--state-dir", pluginApi.stateDir || ""];
        pollProc.running = true;
    }

    function symbol(code) {
        const name = String(code || "").toUpperCase();
        if (name === "USD")
            return "$";
        if (name === "CNY")
            return "\u00a5";
        return "";
    }

    function money(amount, code) {
        const value = Number(amount);
        if (isNaN(value))
            return "\u2014";
        const text = value.toFixed(2);
        const sign = svc.symbol(code);
        return sign.length > 0 ? sign + text : String(code || "") + " " + text;
    }

    function relative(timestamp) {
        if (!timestamp)
            return "";
        const seconds = Math.max(0, Math.round(Date.now() / 1000 - Number(timestamp)));
        if (seconds < 60)
            return "just now";
        const minutes = Math.round(seconds / 60);
        if (minutes < 60)
            return minutes + " min ago";
        const hours = Math.round(minutes / 60);
        if (hours < 24)
            return hours + " h ago";
        return Math.round(hours / 24) + " d ago";
    }

    Timer {
        interval: svc.pollMin * 60000
        running: pluginApi !== null && pluginApi !== undefined
        repeat: true
        triggeredOnStart: true
        onTriggered: svc.refresh()
    }

    // Drives the relative age label without re-asking the API.
    Timer {        interval: 60000
        running: true
        repeat: true
        onTriggered: svc.ageTick += 1
    }

    function applyPoll(code) {
        let data = null;
        try {
            data = JSON.parse(pollOut.text || "{}");
        } catch (error) {
            data = null;
        }
        if (!data || typeof data !== "object") {
            svc.ok = false;
            svc.error = "collector failed (exit " + code + ")";
            return;
        }
        svc.ok = data.ok === true;
        svc.error = svc.ok ? "" : String(data.error || "balance unavailable");
        if (svc.ok) {
            svc.available = data.available !== false;
            svc.balances = Array.isArray(data.balances) ? data.balances : [];
            svc.peaks = data.peaks && typeof data.peaks === "object" ? data.peaks : ({});
            svc.peakAt = Number(data.peakAt) || 0;
            svc.checkedAt = Number(data.checkedAt) || (Date.now() / 1000);
        }
    }

    Process {
        id: pollProc
        stdout: StdioCollector { id: pollOut }
        onExited: function (code) {
            svc.refreshing = false;
            svc.applyPoll(code);
            // A refresh that arrived mid-poll runs now, with the settings the
            // handle carries.
            if (svc.pending) {
                svc.pending = false;
                svc.refresh();
            }
        }
    }
}
