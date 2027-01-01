// The programs app removes through Ryoku's own command in a terminal, never as root by itself, and never
// offers the desktop's own packages, the kernel or a name that is not a package.
import assert from "node:assert/strict"
import { execFileSync } from "node:child_process"
import { mkdirSync, mkdtempSync, readFileSync, rmSync, symlinkSync, writeFileSync } from "node:fs"
import { tmpdir } from "node:os"
import { dirname, join } from "node:path"

const script = new URL("../data/scripts/programs/programs.py", import.meta.url).pathname
const probe = `
import importlib.util, json, sys
spec = importlib.util.spec_from_file_location("programs", sys.argv[1]); m = importlib.util.module_from_spec(spec); spec.loader.exec_module(m)
class C: native_kind = m.Pacman.kind
print(json.dumps({
  "kept": [p for p in ["ryoku-desktop", "ryoku-shell", "linux", "linux-cachyos-lts", "base", "base-devel", "limine", "niri", "quickshell", "hyprland", "-Rdd", "a b", "x;y"] if m.is_protected(p)],
  "free": [p for p in ["firefox", "gimp", "lib32-gtk3"] if m.is_protected(p)],
  "command": m.Catalog.command(C(), {"kind": m.Pacman.kind, "id": "gimp", "package": "gimp"}, False),
  "root": m.root_allowed("/opt/thing"),
}))`
const got = JSON.parse(execFileSync("python3", ["-I", "-c", probe, script], { encoding: "utf8" }))
assert.equal(got.kept.length, 13, `offered for removal: missing from ${got.kept}`)
assert.deepEqual(got.free, [])
assert.deepEqual(got.command, ["ryoku-pkg-remove", "gimp"])
assert.equal(got.root, false)
assert.ok(!readFileSync(script, "utf8").includes("--unused"), "a removal takes along only what its plan showed")
const sheet = readFileSync(new URL("../qml/apps/programs/components/ProgramSheet.qml", import.meta.url), "utf8")
assert.match(sheet, /chosen: root\.leftovers\.filter\(l => root\.take\.includes\(l\.path\)\)/, "settings and data go only when ticked")

// A hand-made launcher removes its own file and launcher, never the folder by itself. The folder is one more
// line only when it is plainly that program's: ~/scripts/rip must never take ~/scripts.
const home = mkdtempSync(join(tmpdir(), "programs-"))
const put = (rel, text = "#!/bin/sh\n") => { mkdirSync(dirname(join(home, rel)), { recursive: true }); writeFileSync(join(home, rel), text, { mode: 0o755 }) }
const launcher = (id, name, exec) => put(`.local/share/applications/${id}.desktop`, `[Desktop Entry]\nType=Application\nName=${name}\nExec=${exec}\n`)
const cases = {
  rip: ["scripts/rip", "scripts/other.sh"], workbench: ["work/workbench", "work/notes.txt"],
  little: ["Apps/little", "Apps/other.bin"], x: ["bin/x"], tool: ["code/tool/tool", "code/tool/.git/HEAD"],
  homer: ["homer"], direct: ["direct/direct", "direct/data"], linked: ["Apps/linked/linked"],
  inner: ["Apps/inner/inner", "Apps/inner/src/.git/HEAD"], big: ["Apps/big/big", "Apps/big/helper"],
  zorble: ["Apps/zorble-1.2/zorble", "Apps/zorble-1.2/lib/data"],
  ryoku: ["tools/ryoku"], aws: ["tools/aws"],
}
// keys and the desktop's own data are never offered, whatever a launcher is called
put(".local/share/ryoku/vault/note"); put(".aws/credentials")
for (const [name, files] of Object.entries(cases)) files.forEach(f => put(f))
symlinkSync(join(home, "Apps"), join(home, "link"))
for (const [name, [exe]] of Object.entries(cases)) launcher(name, name, join(home, name === "linked" ? "link/linked/linked" : exe))
launcher("helper", "Helper", join(home, "Apps/big/helper"))
const plans = JSON.parse(execFileSync("python3", ["-I", "-c", `
import importlib.util, json, sys
spec = importlib.util.spec_from_file_location("programs", sys.argv[1]); m = importlib.util.module_from_spec(spec); spec.loader.exec_module(m)
m.native_manager = lambda: None; m.flatpaks = lambda: {}; m.data_dirs = lambda: [str(m.DATA_HOME)]
c = m.Catalog(cached=False)
out = {}
for p in c.programs.values():
    plan = c.plan(p)
    out[p["entries"][0].id] = {"files": [f["path"] for f in plan["files"]], "blocked": plan["blocked"], "offers": [[l["path"], l["kind"], l.get("files")] for l in plan["leftovers"]]}
c.native = type("R", (), {"kind": "rpm", "simulate": lambda self, p: {"removes": [p]}})()
out["rpm"] = c.plan({"key": "rpm:calf", "kind": "rpm", "id": "calf", "package": "calf", "locked": "", "entries": []})["blocked"]
print(json.dumps(out))`, script], { encoding: "utf8", env: { PATH: process.env.PATH, HOME: home } }))
for (const [name, [exe]] of Object.entries(cases)) {
  const plan = plans[name]
  assert.equal(plan.blocked, "", name)
  assert.deepEqual(plan.files.sort(), [join(home, exe), join(home, `.local/share/applications/${name}.desktop`)].sort(), `${name}: only its file and launcher`)
  assert.deepEqual(plan.offers, name === "zorble" ? [[join(home, "Apps/zorble-1.2"), "folder", 2]] : [], `${name}: folder offer`)
}
assert.equal(plans.rpm, "error", "off Arch the remover would translate the name, so nothing is removed")
rmSync(home, { recursive: true })
