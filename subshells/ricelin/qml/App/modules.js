.pragma library
var modules = [
    {id:"glyph", label:"Glyph", kanji:"時"}, {id:"clock", label:"Clock", icon:"clock"},
    {id:"date", label:"Date", icon:"type"}, {id:"clockdate", label:"Clock & date", icon:"clock"},
    {id:"workspaces", label:"Workspaces", icon:"layers"}, {id:"weather", label:"Weather", icon:"cloud"},
    {id:"battery", label:"Battery", icon:"bolt"}, {id:"musicbars", label:"Music bars", icon:"waves"},
    {id:"live", label:"Live activity", icon:"check"}, {id:"minimized", label:"Minimized windows", icon:"minimize"},
    {id:"tray", label:"Tray", icon:"app-window"}, {id:"dnd", label:"Do not disturb", icon:"dnd"},
    {id:"wifi", label:"Wi-Fi", icon:"wifi"}, {id:"bt", label:"Bluetooth", icon:"bluetooth"},
    {id:"inbox", label:"Notifications", icon:"inbox"}, {id:"mixer", label:"Mixer", icon:"mixer"},
    {id:"sysmon", label:"System monitor", icon:"monitor"}, {id:"recorder", label:"Recorder", icon:"video"},
    {id:"settings", label:"Settings", icon:"cog"}, {id:"power", label:"Power", icon:"shutdown"}
];
var actionIds = ["battery", "wifi", "bt", "inbox", "mixer", "sysmon", "recorder", "settings", "power"];
var actions = [
    {label:"Default", value:"default"}, {label:"Open its panel", value:"open"},
    {label:"Toggle Wi-Fi", value:"toggle-wifi"}, {label:"Toggle Bluetooth", value:"toggle-bt"},
    {label:"Toggle do not disturb", value:"toggle-dnd"}, {label:"Toggle game mode", value:"toggle-game"},
    {label:"Stop recording", value:"stop-recording"}, {label:"Nothing", value:"none"},
    {label:"Run command", value:"cmd"}
];
function info(id) {
    if (id === "div") return {id:"div", label:"Divider", kanji:"|"};
    return modules.find(m => m.id === id) || {id:id, label:id + " (unavailable)"};
}
