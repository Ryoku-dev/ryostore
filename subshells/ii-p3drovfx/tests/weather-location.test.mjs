import assert from "node:assert/strict"
import { readFileSync } from "node:fs"

// Weather asks for a place over https only, and by address only while location is on.
const item = new URL("..", import.meta.url).pathname
for (const file of ["qml/services/Weather.qml", "qml/apps/services/WeatherAppService.qml"]) {
  const code = readFileSync(item + file, "utf8").split("\n").filter(l => !/^\s*\/\//.test(l)).join("\n")
  assert.doesNotMatch(code, /"http:\/\/(?!localhost|127\.)/, `${file}: a plain http address`)
}
assert.match(readFileSync(item + "qml/apps/services/WeatherAppService.qml", "utf8"), /_locationResolving \|\| Config\.options\?\.bar\?\.weather\?\.enableGPS === false\) return/, "the app locates by address with location off")
console.log("weather-location: ok")
