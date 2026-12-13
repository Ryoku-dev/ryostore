pragma ComponentBehavior: Bound
import QtQuick
import "../Singletons"
import "app.js" as App

AppPage {
    id: page
    pageId: "presets"
    readonly property var keys: ["idleModules", "hoverModules", "hoverActions", "liveOrder", "liveOff", "expandMode", "openDelay", "closeDelay", "pillHeight", "pillRounding", "idleWidth", "pillOpacity", "topGap", "appGap", "uiScale", "showGlyphs", "musicViz", "uiFont", "restGlyph", "time12h", "clockSeconds", "dateStyle", "dateLang", "weekStart"]
    readonly property var defaults: ({
        idleModules: ["glyph", "clock", "div", "live"],
        hoverModules: ["workspaces", "div", "clockdate", "div", "weather", "minimized", "tray", "dnd", "wifi", "bt", "battery", "inbox", "mixer", "sysmon", "recorder", "settings", "power"],
        hoverActions: {}, liveOrder: ["timer", "recording", "message", "music"], liveOff: ["recording", "message", "music"],
        expandMode: "hover", openDelay: 0, closeDelay: 300,
        pillHeight: 38, pillRounding: 18, idleWidth: 160, pillOpacity: 1, topGap: 1, appGap: 1, uiScale: 1,
        showGlyphs: true, musicViz: true, uiFont: "", restGlyph: "時", time12h: false, clockSeconds: false,
        dateStyle: "ddd d MMM", dateLang: "en", weekStart: "mon"
    })
    readonly property var builtins: [
        {id:"ricelin", name:"Ricelin", desc:"Glyph, clock and live activity", user:false, values:complete({})},
        {id:"minimal", name:"Minimal", desc:"A smaller pill with just the clock", user:false, values:complete({idleModules:["clock"], showGlyphs:false, pillHeight:34, idleWidth:140})},
        {id:"info", name:"Info", desc:"Workspaces, clock, activity and date", user:false, values:complete({idleModules:["workspaces", "div", "clock", "live", "div", "date"]})}
    ]
    readonly property var users: Array.isArray(Flags.presetData?.user) ? Flags.presetData.user : []
    readonly property string activeId: String(Flags.presetData?.active || "")
    function clone(value) { return JSON.parse(JSON.stringify(value)); }
    function complete(values) { return Object.assign(clone(defaults), clone(values || {})); }
    function current() {
        const out = {};
        for (const key of keys) out[key] = clone(Flags[key]);
        return out;
    }
    function matches(values) {
        const v = complete(values);
        for (const key of keys) if (JSON.stringify(Flags[key]) !== JSON.stringify(v[key])) return false;
        return true;
    }
    function updateStore(users, active) { Flags.presetData = {user: clone(users), active: active}; }
    function applyPreset(preset) {
        const values = complete(preset.values);
        for (const key of keys) Flags[key] = clone(values[key]);
        updateStore(users, preset.id);
        App.toast("Applied " + preset.name);
    }
    function saveNamed(raw) {
        const name = String(raw).trim().slice(0, 40);
        if (!name) return;
        const list = clone(users);
        let item = list.find(x => String(x.name).toLowerCase() === name.toLowerCase());
        if (item) item.values = current();
        else { item = {id: "u" + Date.now().toString(36), name: name, values: current()}; list.push(item); }
        updateStore(list, item.id);
        nameIn.text = "";
        App.toast("Saved " + name);
    }
    function rename(id, raw) {
        const name = String(raw).trim().slice(0, 40);
        if (!name) return;
        const list = clone(users), item = list.find(x => x.id === id);
        if (item) { item.name = name; updateStore(list, activeId); }
    }
    function remove(id) { updateStore(users.filter(x => x.id !== id), activeId === id ? "" : activeId); }
    function reset() { applyPreset(builtins[0]); }

    AppGroup {
        title: "Built in"
        hint: "Pill settings only; the system theme and colours stay unchanged"
        AppRow { key: "presets.builtin"; block: true; CardGrid { presets: page.builtins } }
    }
    AppGroup {
        title: "Yours"
        AppRow {
            label: "Save current as preset"; key: "presets.save"
            Row {
                spacing: 8 * page.s
                AppField { id: nameIn; fieldWidth: 170; placeholder: "Name"; maxLength: 40; onAccepted: value => page.saveNamed(value) }
                AppButton { text: "Save"; kind: "primary"; enabled: nameIn.text.trim().length > 0; onClicked: page.saveNamed(nameIn.text) }
            }
        }
        AppRow { key: "presets.user"; block: true; CardGrid { presets: page.users } }
    }
    component CardGrid: Item {
        id: grid
        property var presets: []
        readonly property real gap: 12 * page.s
        readonly property int cols: Math.max(1, Math.min(3, Math.floor((width + gap) / (220 * page.s + gap))))
        width: parent ? parent.width : 0
        implicitHeight: flow.implicitHeight
        Flow {
            id: flow
            width: parent.width
            spacing: grid.gap
            Repeater {
                model: grid.presets
                PresetsCard {
                    id: card
                    required property var modelData
                    width: Math.floor((grid.width - (grid.cols - 1) * grid.gap) / grid.cols)
                    name: modelData.name
                    desc: modelData.desc || "Saved pill appearance"
                    values: page.complete(modelData.values)
                    user: modelData.user === true || String(modelData.id).charAt(0) === "u"
                    status: page.activeId === modelData.id ? (page.matches(modelData.values) ? "active" : "modified") : ""
                    onApply: page.applyPreset(modelData)
                    onRenamed: value => page.rename(modelData.id, value)
                    onRemoved: page.remove(modelData.id)
                }
            }
        }
    }
}
