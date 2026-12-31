// Every file or folder the QML names inside the item must exist there, and
// none may be asked of Quickshell, whose shell folder here is Ryoku's own.
import assert from "node:assert/strict";
import { existsSync, readFileSync, readdirSync } from "node:fs";
import { join, relative } from "node:path";
import { fileURLToPath } from "node:url";

const item = fileURLToPath(new URL("..", import.meta.url));
const files = readdirSync(join(item, "qml"), { recursive: true })
    .filter(f => /\.(qml|js)$/.test(f))
    .map(f => join(item, "qml", f));

// The apps' stand-in is the one place that has to ask Quickshell.
const adapter = "qml/apps/modules/common/Directories.qml";
const inData = p => p === "scripts" || p.startsWith("scripts/") || p === "defaults" || p.startsWith("defaults/");
const roots = { scriptPath: "data/scripts", assetsPath: "qml/assets", scriptsPath: "data/scripts" };
// Named in the QML and left out on purpose (data/upstream/integration.json).
// A new entry needs the reason nothing on screen can start it.
const absent = {
    "no compiled executables in the Store; the caller falls back to a script or stays off": [
        "data/scripts/gallery/gallery_helper", "data/scripts/filemanager/fs_helper", "data/scripts/appStats/app_stats",
        "data/scripts/bluetooth/agent", "data/scripts/discordVoice/discord_voice_bridge", "data/scripts/thermal/ii-fand",
        "data/scripts/videos/keypress_monitor", "data/scripts/osk/osk_autoshow", "data/scripts/kdeconnect/contacts_monitor",
        "qml/services/jobview_monitor", "data/scripts/tablet/tablet_scroll", "data/scripts/hyprland/drag_monitor",
        "data/scripts/hyprland/workspace_arranger", "data/scripts/hyprland/workspace_profile_manager"],
    "the feature is left out and was so before this update": [
        "data/scripts/thermal/install.sh",
        "data/scripts/startup/ii-startup.py", "qml/modules/common/panels/lock/pam"],
    "upstream's optional file, written by the reader or their build": ["qml/.env", "qml/.active-commit"],
    "video player app left out; its switch is off": ["data/scripts/video/launch.sh"],
    "Liquid Glass and sand transition plugins left out; no page or tile opens them": [
        "qml/integrations/hyprglass/panels.lua", "data/scripts/hyprglass/build-hyprglass-plugin.sh",
        "data/scripts/wallpapers/build-sand-transition-plugin.sh"],
    "music app left out; the section shows only with that switch on": [
        "data/scripts/ytmusic/disk_space.py", "data/scripts/ytmusic/download_options.json"],
    "web app page not shipped; web devices are not offered": ["data/scripts/iiLink/web"],
    "system monitor app left out; its switch is off": ["data/scripts/sysmon/run.sh"],
};
const known = new Set(Object.values(absent).flat()), seen = new Set();

const missing = [], asked = [];

for (const file of files) {
    const name = relative(item, file);
    const code = readFileSync(file, "utf8").split("\n").filter(l => !/^\s*(\/\/|\*|\/\*)/.test(l)).join("\n");
    if (name !== adapter && /Quickshell\.shell(Path|Dir)\b/.test(code))
        asked.push(name);
    const named = [];
    for (const m of code.matchAll(/Directories\.shellPath\(\s*(["'`])([^"'`]*)\1/g))
        named.push(join(inData(m[2]) ? "data" : "qml", m[2]));
    for (const m of code.matchAll(/\$\{Directories\.(scriptPath|assetsPath|scriptsPath)\}\/([^"'`\s;|&)\\]*)/g))
        named.push(join(roots[m[1]], m[2]));
    for (let path of named) {
        // A path built at run time: only its fixed folder can be checked.
        if (path.includes("$"))
            path = path.slice(0, path.lastIndexOf("/", path.indexOf("$")));
        if (existsSync(join(item, path)))
            continue;
        if (known.has(path))
            seen.add(path);
        else
            missing.push(`${name}: ${path}`);
    }
}

assert.deepEqual(asked, [], "these ask Quickshell for the item's own files; use Directories.shellPath");
assert.deepEqual(missing, [], "the QML names paths the item does not ship");
assert.deepEqual([...known].filter(p => !seen.has(p)), [], "listed as left out, but nothing names it or it is shipped");
console.log(`paths: ${files.length} files checked`);
