// A singleton registered only in a folder of its own (services/x/qmldir) is a plain type to a file that
// does not import that folder: it compiles, and every call on it fails at run time.
import assert from "node:assert/strict"
import { readdirSync, readFileSync } from "node:fs"
import { basename, dirname, join, normalize, relative } from "node:path"

// node imports.test.mjs [another QML root] checks another tree
const root = process.argv[2] ?? new URL("../qml", import.meta.url).pathname
const files = readdirSync(root, { recursive: true }).map(String)

const homes = new Map()
for (const file of files.filter(f => basename(f) === "qmldir"))
  for (const line of readFileSync(join(root, file), "utf8").split("\n")) {
    const [kind, name] = line.trim().split(/\s+/)
    if (kind !== "singleton") continue
    if (!homes.has(name)) homes.set(name, new Set())
    homes.get(name).add(dirname(file))
  }

const broken = []
const qml = files.filter(f => f.endsWith(".qml"))
for (const file of qml) {
  const text = readFileSync(join(root, file), "utf8")
  const lines = text.split("\n")
  const code = lines.filter(l => !/^\s*(\/\/|\*|\/\*|import\s)/.test(l)).join("\n").replace(/"(?:[^"\\\n]|\\.)*"/g, "''")
  const reach = new Set([dirname(file)])
  const aliases = new Set()
  for (const line of lines) {
    const found = line.match(/^import\s+(?:"([^"]+)"|[\w.]+(?:\s+[\d.]+)?)(?:\s+as\s+(\w+))?/)
    if (!found) continue
    if (found[2]) aliases.add(found[2])
    else if (found[1]) reach.add(normalize(join(dirname(file), found[1])).replace(/\/$/, ""))
  }
  const used = new Set([...code.matchAll(/(?<![\w.])([A-Z]\w+)\./g)].map(m => m[1]))
  for (const name of used) {
    const where = homes.get(name)
    if (!where || aliases.has(name) || basename(file) === `${name}.qml` || [...where].some(d => reach.has(d))) continue
    broken.push(`${file}: ${name} needs one of ${[...where].map(d => `"${relative(dirname(file), d) || "."}"`).join(", ")}`)
  }
}
// A folder with a qmldir offers only what that file lists.
const listed = new Map()
for (const file of files.filter(f => basename(f) === "qmldir"))
  listed.set(dirname(file), new Set(readFileSync(join(root, file), "utf8").split("\n").map(l => l.trim().split(/\s+/)).map(w => (w[0] === "singleton" || w[0] === "internal" ? w[1] : w[0]))))
const present = new Set(qml)
for (const file of qml) {
  const text = readFileSync(join(root, file), "utf8")
  const reach = [dirname(file), ...[...text.matchAll(/^import\s+"([^"]+)"\s*;?\s*$/gm)].map(m => normalize(join(dirname(file), m[1])).replace(/\/$/, ""))]
  for (const name of new Set([...text.matchAll(/^\s*(?:[\w.]+:\s*)?([A-Z]\w+)\s*\{/gm)].map(m => m[1]))) {
    const here = reach.filter(d => present.has(join(d, `${name}.qml`)))
    if (!here.length || here.some(d => d === dirname(file) || !listed.has(d) || listed.get(d).has(name))) continue
    broken.push(`${file}: ${name} is not listed in ${here[0]}/qmldir`)
  }
}

assert.deepEqual(broken, [], broken.join("\n"))
console.log(`imports: ${qml.length} files checked`)
