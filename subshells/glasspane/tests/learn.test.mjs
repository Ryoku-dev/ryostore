import {createRequire} from "node:module"
import assert from "node:assert/strict"
import test from "node:test"
const require=createRequire(import.meta.url)
const M=require("../qml/shared/Learn.js")
test("unique complete topics",()=>{
    assert.equal(new Set(M.entries.map(e=>e.id)).size,M.entries.length)
    for(const e of M.entries) assert.ok(e.title && e.body && e.page)
})
test("search crosses pages and matches command text",()=>{
    assert.ok(M.search("sudo").some(e=>e.id==="sudo"))
    assert.ok(M.search("tiling","faq").length>0)
    assert.equal(M.search("nonexistent topic").length,0)
})
test("distribution detection and relevant guidance first",()=>{
    assert.equal(M.distroId('NAME="NixOS"\nID=nixos\n'),"nixos")
    assert.equal(M.distroId('ID="arch"'),"arch")
    assert.deepEqual(M.search("","packages","nixos").slice(0,3).map(e=>e.id),["nixos","nix-shell","nix-profile"])
    assert.ok(M.search("","packages","nixos").some(e=>e.ecosystem==="arch"))
})
test("educational destructive examples are explicit",()=>{
    assert.equal(M.entries.find(e=>e.id==="rm").command,"rm -i notes-copy.txt")
    assert.ok(M.entries.find(e=>e.id==="arch-upgrade").body.includes("changes your system"))
    assert.ok(!M.entries.some(e=>/rm\s+-rf|pacman\s+-Sy\s/.test(e.command || "")))
})

test("package guides are isolated across all supported systems",()=>{
    for(const id of ["nixos","arch","fedora","void","flatpak"]) {
        const rows=M.packageTopics(id)
        assert.ok(rows.length>=3)
        assert.ok(rows.every(e=>e.ecosystem===id))
        assert.equal(M.defaultEcosystem(id),id)
    }
    assert.equal(M.defaultEcosystem("unknown"),"flatpak")
    assert.ok(M.packageTopics("fedora").some(e=>e.command==="sudo dnf upgrade"))
    assert.ok(M.packageTopics("void").some(e=>e.command==="sudo xbps-install -Su"))
})
