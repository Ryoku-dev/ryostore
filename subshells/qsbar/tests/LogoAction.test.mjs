import assert from "node:assert/strict";
import { readFile } from "node:fs/promises";
import vm from "node:vm";

const source = await readFile(new URL("../qml/modules/LogoAction.js", import.meta.url), "utf8");
const logo = {};
vm.runInNewContext(source.replace(/^\.pragma library\s*/, ""), logo);

const calls = [];
const bar = { openBarSettings: () => calls.push("settings") };
const bus = { run: command => calls.push(command) };
const shell = { requestSurfaceActive: surface => calls.push(surface) };
for (const [value, expected] of [
    [undefined, "launcher"], ["unsupported", "launcher"], ["search", "launcher"],
    ["settings", "settings"], ["hub", "hub open"]
]) {
    const action = logo.selected({ logoAction: value });
    assert.ok(logo.labels[action]);
    logo.open(action, bar, bus, shell);
    assert.deepEqual(calls.splice(0), [expected]);
}
