// The music player is built on the person's computer, on a click. Before that, starting it must
// only ask (no download, nothing written), and every download has to be pinned.
import assert from "node:assert/strict"
import { spawnSync } from "node:child_process"
import { existsSync, mkdtempSync, readFileSync, rmSync } from "node:fs"
import { tmpdir } from "node:os"
import { join } from "node:path"

const dir = new URL("../data/scripts/ytmusic/", import.meta.url).pathname
const temp = mkdtempSync(join(tmpdir(), "ii-music-"))
try {
  const python = spawnSync("sh", ["-c", "command -v python3"], { encoding: "utf8" }).stdout.trim()
  const run = spawnSync(python, ["-I", "-B", join(dir, "build_backend.py"), "home"],
    { env: { PATH: temp, HOME: temp, XDG_DATA_HOME: join(temp, "data") }, encoding: "utf8" })
  assert.equal(run.status, 3, run.stderr)
  assert.equal(JSON.parse(run.stdout).state, "needed")
  assert.equal(JSON.parse(run.stdout).reason, "java", "no Node.js on PATH: the page has to say so")
  assert.ok(!existsSync(join(temp, "data")), "asking must not write anything")
} finally {
  rmSync(temp, { recursive: true, force: true })
}

for (const lock of ["requirements.txt", "web-login.txt"]) {
  const pins = readFileSync(join(dir, lock), "utf8").split(/^(?=\S+==)/m).filter(block => /^\S+==/.test(block))
  assert.ok(pins.length, `${lock}: no pins`)
  for (const block of pins) assert.match(block, /--hash=sha256:[0-9a-f]{64}/, `${lock}: unhashed ${block.split("\n")[0]}`)
}
const script = readFileSync(join(dir, "build_backend.py"), "utf8")
assert.match(script, /GRADLE_SHA256 = "[0-9a-f]{64}"/)
assert.match(script, /"--require-hashes"/)
const verification = readFileSync(join(dir, "kotlin/gradle/verification-metadata.xml"), "utf8")
assert.match(verification, /<verify-metadata>true<\/verify-metadata>/)
assert.ok(!/<trust /.test(verification), "a trusted artifact skips the checksum")
console.log("music builds only on request, from pinned downloads")
