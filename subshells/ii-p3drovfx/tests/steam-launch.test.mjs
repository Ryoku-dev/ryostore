// With no Steam and nothing taking steam:// links, a launch must say so instead of doing nothing.
import assert from "node:assert/strict";
import { execFileSync } from "node:child_process";
import { chmodSync, mkdtempSync, rmSync, writeFileSync } from "node:fs";
import { tmpdir } from "node:os";
import { fileURLToPath } from "node:url";

const helper = fileURLToPath(new URL("../data/scripts/filemanager/games_helper.py", import.meta.url));
const python = execFileSync("sh", ["-c", "command -v python3"], { encoding: "utf8" }).trim();
const dir = mkdtempSync(`${tmpdir()}/steam-`);
const tool = (name, body) => { writeFileSync(`${dir}/${name}`, `#!/bin/sh\n${body}\n`); chmodSync(`${dir}/${name}`, 0o755); };
const resolve = () => execFileSync(python, ["-c",
    `import runpy; print(runpy.run_path(${JSON.stringify(helper)})["_resolve_steam_cmd"]("7"))`],
    { env: { PATH: dir, HOME: dir, PYTHONDONTWRITEBYTECODE: "1" }, encoding: "utf8" }).trim();

tool("xdg-open", "exit 0");
tool("xdg-mime", "exit 0");
assert.equal(resolve(), "[]");
tool("xdg-mime", "echo steam.desktop");
assert.match(resolve(), /xdg-open', 'steam:\/\/rungameid\/7'/);
tool("steam", "exit 0");
assert.match(resolve(), /\/steam', 'steam:\/\/rungameid\/7'/);
rmSync(dir, { recursive: true });
console.log("steam launch: OK");
