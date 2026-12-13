import {readFileSync} from "node:fs"
import assert from "node:assert/strict"
import test from "node:test"

const roster=JSON.parse(readFileSync(new URL("../qml/components/desktopWidgets/glasspane-widgets/roster.json",import.meta.url),"utf8"))
test("four independently selectable native desktop widgets",()=>{
    assert.deepEqual(roster.map(x=>x.id),["weather","media","quick","system"])
    assert.equal(new Set(roster.map(x=>x.prefix)).size,4)
    for(const row of roster) {
        assert.match(row.prefix,/^glasspane[A-Z][A-Za-z]+$/)
        assert.deepEqual(row.sizes,["medium","compact"])
        assert.equal(row.kind,"canvas")
        assert.equal(row.style,"original")
    }
})
