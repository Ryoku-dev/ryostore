import assert from "node:assert/strict";
import fs from "node:fs";
import path from "node:path";
import vm from "node:vm";
import { fileURLToPath } from "node:url";
import { test } from "node:test";

const root = path.resolve(path.dirname(fileURLToPath(import.meta.url)), "../qml/components/bar/arcane");
const ctx = vm.createContext({});
vm.runInContext(fs.readFileSync(path.join(root, "Cards.js"), "utf8").replace(/^\.pragma library\s*/, ""), ctx);

test("all nine arcana have distinct IDs and matching artwork", () => {
    assert.equal(ctx.cards.length, 9);
    assert.equal(new Set(ctx.cards.map(c => c.id)).size, 9);
    for (const card of ctx.cards) {
        assert.ok(fs.existsSync(path.join(root, "art", card.id + ".svg")));
        assert.ok(fs.existsSync(path.join(root, "art", card.id + ".png")));
        assert.ok(fs.existsSync(path.join(root, "art", card.id + "-night.png")));
        assert.ok(fs.existsSync(path.join(root, "art", "sigil-" + card.id + ".svg")));
        assert.ok(card.name && card.role && card.number);
    }
});

test("Roman numerals preserve invalid values", () => {
    assert.equal(ctx.roman(4), "IV");
    assert.equal(ctx.roman(19), "XIX");
    assert.equal(ctx.roman(49), "XLIX");
    assert.equal(ctx.roman(0), "0");
});

test("workspaces respect monitor ownership and exclude special workspaces", () => {
    const rows = [{id:1,output:"DP-1"},{id:2,output:"DP-2"},{id:3,output:"DP-1",special:true}];
    assert.equal(ctx.workspaces(rows,"DP-1").length,1);
    assert.equal(ctx.workspaces(rows,"DP-2")[0].id,2);
    assert.equal(ctx.workspaces([{id:1},{id:2,special:true}],"DP-1").length,1);
    assert.equal(ctx.key({id:0,name:"zero"}),0);
});


test("deck navigation wraps in either direction", () => {
    assert.equal(ctx.wrapIndex(-1,9),8);
    assert.equal(ctx.wrapIndex(9,9),0);
    assert.equal(ctx.relativeIndex(8,0,9),-1);
    assert.equal(ctx.relativeIndex(0,8,9),1);
});

test("module ordering preserves every module exactly once", () => {
    const order = ctx.normalizeOrder(["clock","media","clock","unknown"]);
    assert.equal(order.length,ctx.moduleIds.length);
    assert.equal(new Set(order).size,order.length);
    assert.equal(order[0],"clock");
    assert.equal(ctx.moveModule(order,0,1)[0],"media");
});

test("spread layout centers music and clock together without changing order", () => {
    const ids = ["arcane","workspaces","media","clock","audio","settings"];
    const parts = ctx.splitModules(ids);
    assert.equal(Array.from(parts.middle).join(","),"media,clock");
    assert.equal([...parts.left,...parts.middle,...parts.right].join(","),ids.join(","));
});

test("explicit placement is independent of module ordering", () => {
    const order = ["audio","clock","media","arcane","settings"];
    let positions = ctx.positionModule({},"audio","center");
    positions = ctx.positionModule(positions,"clock","left");
    const groups = ctx.groupModules(order,positions);
    assert.equal(Array.from(groups.left).join(","),"clock,arcane");
    assert.equal(Array.from(groups.middle).join(","),"audio,media");
    assert.equal(Array.from(groups.right).join(","),"settings");
    assert.equal(ctx.modulePosition("media",{media:"invalid"}),"center");
});

test("native widget roster uses unique Arcane prefixes", () => {
    const roster = JSON.parse(fs.readFileSync(path.resolve(root,"../../desktopWidgets/arcane-widgets/roster.json"),"utf8"));
    assert.equal(roster.length,15);
    assert.equal(new Set(roster.map(x=>x.prefix)).size,15);
    assert.ok(roster.every(x=>x.prefix.startsWith("arcane") && x.style==="original"));
});

test("visualiser has one roster entry and a native tarot chooser", () => {
    const dir = path.resolve(root,"../../desktopWidgets/arcane-widgets");
    const roster = JSON.parse(fs.readFileSync(path.join(dir,"roster.json"),"utf8"));
    assert.equal(roster.filter(x=>x.id==="visualiser" || x.prefix==="arcaneVisualiser").length,1);
    assert.ok(fs.existsSync(path.join(dir,"options/ArcaneVisualiserOptions.qml")));
    assert.ok(fs.existsSync(path.join(dir,"TarotVisualiser.qml")));
});
