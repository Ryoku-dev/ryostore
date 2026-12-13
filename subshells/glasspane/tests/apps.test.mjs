import {createRequire} from "node:module"
import assert from "node:assert/strict"
import test from "node:test"
const require=createRequire(import.meta.url)
const M=require("../qml/shared/AppModel.js")
const apps=[{id:"firefox",name:"Firefox"},{id:"org.gnome.Nautilus.desktop",name:"Files"},{id:"kitty",name:"Kitty",genericName:"Terminal"},{id:"ryoku-hub",name:"Ryoku Settings"}]
test("defaults resolve only installed entries and preserve familiar order",()=>{
    assert.deepEqual(M.starter(apps,[["chromium","firefox"],["org.gnome.Nautilus"],["missing"],["ryoku-hub"]]),["firefox","org.gnome.Nautilus.desktop","ryoku-hub"])
})
test("duplicate desktop identities are removed",()=>{
    assert.deepEqual(M.unique(["Firefox.desktop","firefox","kitty",""]),["Firefox.desktop","kitty"])
})
test("search matches names, identities and generic names",()=>{
    assert.deepEqual(M.search(apps," terminal ").map(a=>a.id),["kitty"])
    assert.deepEqual(M.search(apps,"nautilus").map(a=>a.id),["org.gnome.Nautilus.desktop"])
    assert.equal(M.search(apps,"no such app").length,0)
})
test("recent apps are ordered, deduplicated and bounded",()=>{
    assert.deepEqual(M.recent(["kitty","firefox"],"firefox"),["firefox","kitty"])
    assert.equal(M.recent(Array.from({length:40},(_,i)=>"app"+i),"new").length,24)
})
