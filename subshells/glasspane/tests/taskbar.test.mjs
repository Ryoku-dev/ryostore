import {createRequire} from "node:module"
import assert from "node:assert/strict"
import test from "node:test"
const require=createRequire(import.meta.url)
const M=require("../qml/shared/TaskbarModel.js")
test("centre is independent of asymmetric side groups",()=>{
    const a=M.layout(1920,150,240,44,true,true,236,true)
    assert.equal(a.searchWidth,188)
    assert.equal(a.x+a.total/2,960)
})
test("narrow taskbar bounds the app strip",()=>{
    const a=M.layout(680,130,200,44,true,true,480,true)
    assert.ok(a.x>=138)
    assert.ok(a.x+a.total<=472)
    assert.ok(a.appWidth<480)
})
test("left alignment and hidden modules",()=>{
    const a=M.layout(1920,150,240,44,false,false,236,false)
    assert.equal(a.x,158)
    assert.equal(a.searchWidth,0)
})
test("drag reorder stays within the pin list",()=>{
    assert.deepEqual(M.reorder(["a","b","c"],"a",10),["b","c","a"])
    assert.deepEqual(M.reorder(["a","b","c"],"c",-2),["c","a","b"])
    assert.deepEqual(M.reorder(["a","b"],"x",1),["a","b"])
})

test("workspace previews use opaque IDs rather than ambiguous display labels",()=>{
    const windows=[{workspace:"2",output:"DP-1"},{workspace:"1",output:"HDMI-A-1"}]
    assert.equal(M.workspaceWindows(windows,"11","DP-1").length,0)
    assert.equal(M.workspaceWindows(windows,"2","DP-1").length,1)
    assert.equal(M.workspaceWindows(windows,"1","DP-1").length,0)
})

test("floating frame reserves its margin and keeps the app group centred",()=>{
    const f=M.frame(48,true)
    assert.deepEqual(f,{height:48,margin:8,clearance:8,zone:64,radius:8})
    const a=M.layout(1920-2*f.margin,150,240,44,true,true,236,true)
    assert.equal(f.margin+a.x+a.total/2,960)
    assert.deepEqual(M.frame(48,false),{height:48,margin:0,clearance:0,zone:48,radius:0})
    assert.equal(M.frame(100,true).zone,80)
})
