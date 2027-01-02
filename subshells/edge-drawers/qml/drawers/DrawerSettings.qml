import QtQuick
import Quickshell
import "settings.js" as Settings

// The settings of all drawers: one file of ours, which only this writes. It has the
// layout of the four edges (layout.js, ADR-0004), what every drawer shares (its strip,
// how it opens and closes), and each drawer's own, one object under its id.
Item {
    id: conf

    property bool lead: true             // false for an old version that an update replaced
    property bool held: false            // nothing is saved for now
    required property string style

    // what every drawer has of its own
    readonly property var look: ({
        gap: 8, width: 360, height: 0, opacity: 96, fontSize: 13,
        hoverThickness: 6, stripLength: 180, stripText: ""
    })
    readonly property var defaults: ({
        // the first layout. A drawer added later stays out of it, so it
        // starts off for everyone.
        layout: { right: { anchor: "end", items: ["system", "todo"], separators: [24, 8, 24] } },
        shared: {
            strip: true, stripLabel: true, stripFill: true, stripColor: "accent", stripThickness: 6, stripOpacity: 70, stripClick: false,
            openDelay: 120, closeOnLeave: true, closeDelay: 500, pinOnClick: true
        },
        drawers: {
            todo: Object.assign({}, conf.look, {
                width: 440, maxRows: 14, sort: "open-first", hideDone: false, showDates: true, dateFormat: "relative", confirmClear: false, folder: ""
            }),
            system: Object.assign({}, conf.look, {
                width: 380,
                showCpu: true, showGpu: true, showMem: true, showDisks: true, showNet: true, showBattery: true, showTop: true
            }),
            calendar: Object.assign({}, conf.look, { weekStart: "auto", stripShows: "time", timeFormat: "HH:mm", stripLines: "one", maxRows: 3 }),
            notes: Object.assign({}, conf.look, { width: 560, folder: "", vim: false, vimEscape: "" }),
            tray: Object.assign({}, conf.look, { stripShows: "icons", maxRows: 8 }),
            // no drawer, but kept like one's: what the tile shows on the desktop
            tile: { shown: false, image: "", click: "settings", command: "" }
        }
    })
    readonly property string config: Quickshell.env("XDG_CONFIG_HOME") || (Quickshell.env("HOME") + "/.config")
    property var stored: ({})
    property bool known: false           // read, or found missing
    property string problem: ""          // with the settings file
    JsonFile {
        id: settingsFile
        dir: conf.config + "/ryoku/subshells/edge-drawers"
        name: "settings"
        what: "settings file"
        lead: conf.lead
        value: conf.stored
        // one that is damaged changes nothing: the last good ones stay
        read: text => {
            let all = {};
            if (text !== "") try { all = JSON.parse(text); } catch (e) { all = null; }
            const ok = all !== null && typeof all === "object" && !Array.isArray(all);
            if (ok) conf.stored = all;
            conf.known = true;
            return { damaged: !ok };
        }
        onProblem: text => { conf.problem = text; conf.known = true; }
        onWritableChanged: if (settingsFile.writable) conf.commit()
    }
    // an edit shows at once and is dropped when the stored copy carries it
    property var pending: ({})
    onStoredChanged: {
        const left = Settings.settle(conf.stored, conf.pending);
        if (Object.keys(left).length !== Object.keys(conf.pending).length) conf.pending = left;
    }
    readonly property var cfg: Settings.resolve(conf.defaults, conf.stored, conf.pending, { stripStyle: conf.style })

    // Edits apply live and are saved by commit(), when a settings page is left or
    // a drawer closes. The Arrange view saves once, when it is left. What could
    // not be saved is tried again with the next one.
    function set(key, value) { const p = Object.assign({}, conf.pending); p[key] = value; conf.pending = p; }
    function commit() {
        if (conf.held) return;
        const out = Settings.changes(conf.stored, conf.pending);
        if (Object.keys(out).length === 0) return;
        const next = Object.assign({}, conf.stored, out);
        if (settingsFile.save(next)) conf.stored = next;
    }

    // what every drawer shares, or only these of it, as it was at first
    function resetShared(keys) { for (const k of keys || Object.keys(conf.defaults.shared)) conf.set(k, conf.defaults.shared[k]); }
}
