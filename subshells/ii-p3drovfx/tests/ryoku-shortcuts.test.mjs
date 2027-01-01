// Ryoku's Hyprland never reads what ii's shortcut editor writes, so no button may lead to it.
import assert from "node:assert/strict";
import { readFileSync } from "node:fs";

const read = path => readFileSync(new URL(`../qml/${path}`, import.meta.url), "utf8");

assert.match(read("services/HyprlandGui.qml"),
    /function openTab\(tab: string\) \{[^}]*?tab === "shortcuts"\)\s*return RyokuHost\.route\(\["hub", "open", "shortcuts"\]\);/);
// The hub's cards and deep links open no sub-page, so its Shortcuts page stays shut.
assert.match(read("modules/settings/configs/HyprlandConfig.qml"),
    /function showPage\(id: string\) \{\s*\/\/ Ryoku:[^\n]*\n\s*\}/);
console.log("ryoku shortcuts: OK");
