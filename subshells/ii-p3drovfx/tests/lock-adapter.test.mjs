// ii's lock draws nothing until it is told the session is locked (1.2.5 to 1.3.9: a black lock).
import assert from "node:assert/strict";
import { readFileSync } from "node:fs";

const main = readFileSync(new URL("../qml/components/lockscreen/ii-p3drovfx-lock/Main.qml", import.meta.url), "utf8");

assert.match(main, /^import "\.\.\/\.\.\/\.\."$/m, "GlobalStates is not imported");
assert.match(main, /GlobalStates\.screenLocked = true;/);
// Still faded out: no password field left, so Ryoku's lock screen takes over.
assert.match(main, /if \(!\(surface\.item\?\.edgeProgress > 0\)\) surface\.active = false/);
// The picture behind it is a still and never delays or replaces the password field.
assert.doesNotMatch(main, /videoUrl|MediaPlayer|VideoOutput/);
assert.match(main, /asynchronous: true\n\s+active: false/);
assert.ok(main.indexOf("id: backdrop") < main.indexOf("id: surface"), "the picture must sit behind the lock surface");
// Waffle's lock draws ii's wallpaper setting, empty until the person picks one.
const waffle = (name) => readFileSync(new URL(`../qml/components/lockscreen/ii-p3drovfx-wlock/${name}.qml`, import.meta.url), "utf8");
assert.match(waffle("WaffleLockSurface"), /source: Config\.options\.background\.wallpaperPath \|\| root\.ryokuWallpaper/);
assert.match(waffle("Main"), /ryokuWallpaper: ryokuStill\.url/);
console.log("lock adapter: OK");
