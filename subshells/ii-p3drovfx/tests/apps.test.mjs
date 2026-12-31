// The stand-alone apps start through qml/apps/ryoku/launch.sh, which lays the item out again in the
// cache folder. A folder missing there, or an app started without it, opens no window and nothing
// else fails: this builds every app's runtime with a stand-in `qs` and follows its imports.
import assert from "node:assert/strict"
import { execFileSync } from "node:child_process"
import { chmodSync, existsSync, mkdtempSync, readdirSync, readFileSync, rmSync, statSync, writeFileSync } from "node:fs"
import { tmpdir } from "node:os"
import { dirname, join, normalize } from "node:path"

const item = new URL("..", import.meta.url).pathname
const launcher = join(item, "qml/apps/ryoku/launch.sh")
const script = readFileSync(launcher, "utf8")
const apps = script.match(/^([a-z |]+)\) ;;$/m)[1].split("|").map(s => s.trim()).filter(s => s !== "files")
const host = readFileSync(join(item, "qml/ryoku/StandaloneApps.qml"), "utf8")
const quitList = host.match(/for \(const app of (\[[^\]]+\])\)/)[1]

for (const app of apps) {
  // music, video and the text editor start through the maker's own scripts
  const byScript = { music: "ytmusic", video: "video", texteditor: "texteditor" }[app]
  assert.ok(host.includes(byScript ? `root.script("${byScript}"` : `root.start("${app}"`), `${app}: nothing in StandaloneApps.qml opens it`)
  if (byScript) assert.ok(readFileSync(join(item, "data/scripts", byScript, "launch.sh"), "utf8").includes(`launch.sh" runner ${app})`), `${app}: its script skips the app launcher`)
  assert.ok(quitList.includes(`"${app}"`), `${app}: not closed when the shell goes`)
}

const temp = mkdtempSync(join(tmpdir(), "ii-apps-"))
try {
  writeFileSync(join(temp, "qs"), "#!/bin/sh\nexit 1\n")
  chmodSync(join(temp, "qs"), 0o755)
  const env = { PATH: `${temp}:/usr/bin:/bin`, HOME: temp, XDG_CACHE_HOME: join(temp, "cache") }
  // twice over one cache: a second start must not write into the item
  for (const app of [...apps, ...apps]) execFileSync("sh", [launcher, "open", app, "0", "-", "-", "open"], { env })
  const runtime = join(temp, "cache/ryoku/subshells/ii-p3drovfx/apps-runtime")

  const missing = []
  const seen = new Set()
  const queue = []
  for (const app of apps) {
    const entry = join(runtime, "qml/apps", `${app}.qml`)
    assert.ok(existsSync(join(runtime, "run", `${app}.qml`)) && existsSync(entry), `${app}: no runner or entry`)
    queue.push(entry)
  }
  while (queue.length) {
    const file = queue.pop()
    if (seen.has(file)) continue
    seen.add(file)
    // a script can import another script, never a folder: the whole chain of types above it fails
    for (const [, path] of file.endsWith(".js") ? readFileSync(file, "utf8").matchAll(/^\.import\s+"([^"]+)"/gm) : [])
      assert.ok(path.endsWith(".js"), `${file}: .import "${path}" is a folder`)
    for (const [, path] of readFileSync(file, "utf8").matchAll(/^\.?import\s+"([^"]+)"/gm)) {
      // as QML does it: against the path the file was reached by, not through the link
      const target = normalize(join(dirname(file), path))
      // Ryoku draws the wallpaper, so ii's folder for it has not shipped for a long time
      if (path === "wallpaper" && file.includes("/modules/ii/background/")) continue
      if (!existsSync(target)) missing.push(`${file.slice(runtime.length)}: "${path}"`)
      else if (!statSync(target).isDirectory()) queue.push(target)
      else for (const name of readdirSync(target)) if (/\.(qml|js)$/.test(name)) queue.push(join(target, name))
    }
  }
  assert.deepEqual(missing, [], `imports that resolve to nothing in the apps' runtime:\n${missing.join("\n")}`)

  // a service folder whose service has an app stand-in must name the stand-in
  for (const dir of readdirSync(join(runtime, "qml/services"))) {
    const qmldir = join(runtime, "qml/services", dir, "qmldir")
    if (!existsSync(qmldir)) continue
    const found = readFileSync(qmldir, "utf8").match(/^singleton \w+ [\d.]+ (\S+)$/m)
    if (found && existsSync(join(item, "qml/apps/services", found[1].split("/").pop())))
      assert.ok(existsSync(normalize(join(dirname(qmldir), found[1]))), `services/${dir}: ${found[1]} is not there`)
  }
  assert.ok(!existsSync(join(item, "qml/services/googleCalendar/qmldir.tmp")), "launch.sh wrote into the item")
  console.log(`apps: ${apps.length} build, ${seen.size} files, every import resolves`)
} finally {
  rmSync(temp, { recursive: true, force: true })
}

// data/apps.json: what another subshell runs to open one of them, with no shell of ii's running
for (const { id, entry, args } of JSON.parse(readFileSync(join(item, "data/apps.json"), "utf8"))) {
  assert.ok(statSync(join(item, entry)).mode & 0o111, `${id}: ${entry} cannot be run`)
  if (args.length) assert.deepEqual([args[1], apps.includes(args[1])], [id, true], `${id}: opens another app`)
}

// Upstream's apps see every singleton in apps/services by its file; here the qmldir has to name it,
// or the name reads as undefined and only that part of an app breaks.
const services = join(item, "qml/apps/services")
const named = readFileSync(join(services, "qmldir"), "utf8")
for (const file of readdirSync(services))
  if (file.endsWith(".qml") && readFileSync(join(services, file), "utf8").includes("pragma Singleton"))
    assert.match(named, new RegExp(`^singleton ${file.slice(0, -4)} `, "m"), `apps/services/qmldir does not name ${file}`)
