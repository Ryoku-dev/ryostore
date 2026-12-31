// ii's lock draws nothing until it is told the session is locked (1.2.5 to 1.3.9: a black lock).
import assert from "node:assert/strict";
import { readFileSync } from "node:fs";

const main = readFileSync(new URL("../qml/components/lockscreen/ii-p3drovfx-lock/Main.qml", import.meta.url), "utf8");

assert.match(main, /^import "\.\.\/\.\.\/\.\."$/m, "GlobalStates is not imported");
assert.match(main, /GlobalStates\.screenLocked = true;/);
// Still faded out: no password field left, so Ryoku's lock screen takes over.
assert.match(main, /if \(!\(surface\.item\?\.edgeProgress > 0\)\) surface\.active = false/);
console.log("lock adapter: OK");
