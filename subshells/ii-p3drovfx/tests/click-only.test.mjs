// Nothing is downloaded or compiled by itself: a helper is fetched or built only from a function that a
// button (or the tabletSetup IPC command) calls.
import assert from "node:assert/strict"
import { readdirSync, readFileSync } from "node:fs"

const root = new URL("../qml/services", import.meta.url).pathname
const bad = []
for (const file of readdirSync(root, { recursive: true }).map(String).filter(f => f.endsWith(".qml") && f !== "RustHelperBuild.qml")) {
  let inside = ""
  for (const line of readFileSync(`${root}/${file}`, "utf8").split("\n")) {
    const head = line.match(/^ {4}(?:function (\w+)|(?:readonly )?(?:property [\w<>]+ )?(\w+))\s*[(:]/)
    if (head) inside = head[1] ?? head[2]
    if (/helperBuild\??\.(fetch|install|build)\(\)|\binstallHelper\(\)\s*;/.test(line) && !/^(installHelper|buildHelper)$/.test(inside))
      bad.push(`${file}: ${line.trim()} (inside ${inside})`)
  }
}
assert.deepEqual(bad, [], bad.join("\n"))
console.log("click-only: helpers start from a click")
