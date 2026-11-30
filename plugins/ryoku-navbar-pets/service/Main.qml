pragma ComponentBehavior: Bound

import QtQuick
import "../content/Pets.js" as Pets

// Headless simulation for the bar pet and its scene. It owns no UI: views only
// read pets/ball/treats/particles and call the action functions. State lives in
// memory; only user choices are persisted through pluginApi.saveSetting.
Item {
    id: svc

    property var pluginApi
    readonly property var settings: pluginApi ? pluginApi.pluginSettings : null
    readonly property bool ready: !!(pluginApi && pluginApi.pluginDir)

    function _str(key, fallback) {
        return settings && settings[key] !== undefined && String(settings[key]).length > 0
            ? String(settings[key]) : fallback;
    }
    function _int(key, fallback) {
        if (settings && settings[key] !== undefined) {
            var n = Number(settings[key]);
            return isFinite(n) ? n : fallback;
        }
        return fallback;
    }
    function _bool(key, fallback) {
        return settings && settings[key] !== undefined ? !!settings[key] : fallback;
    }
    function save(key, value) {
        if (pluginApi && pluginApi.saveSetting) pluginApi.saveSetting(key, value);
    }

    readonly property string pet: svc._str("pet", "mixed")
    readonly property string theme: svc._str("theme", "dawn")
    readonly property int companions: Math.min(4, Math.max(1, svc._int("companions", 2)))
    readonly property bool ballEnabled: svc._bool("ball", true)
    readonly property bool reducedMotion: svc._bool("reducedMotion", false)
    readonly property int pixelScale: Math.min(4, Math.max(1, svc._int("pixelScale", 2)))
    readonly property var palette: Pets.theme(svc.theme)

    readonly property real sceneWidth: 320
    readonly property real sceneHeight: 160
    readonly property int spriteSize: 32

    property var pets: []
    property var treats: []
    property var particles: []
    property var ball: ({ x: 150, y: 40, vx: 1.6, vy: 0.4, active: true })
    property int treatsGiven: 0
    property int playCount: 0
    property string lastAction: ""

    function rand(a, b) { return a + Math.random() * (b - a); }
    function clamp(v, lo, hi) { return Math.max(lo, Math.min(hi, v)); }

    function speciesFor(index) {
        if (svc.pet !== "mixed") return svc.pet;
        var ids = ["cat", "dog", "panda", "fox", "rat", "frog", "bird", "dragon"];
        return ids[(index * 3 + 1) % ids.length];
    }

    function spawnPet(index) {
        return {
            id: svc.speciesFor(index),
            x: svc.rand(10, svc.sceneWidth - svc.spriteSize - 10),
            y: svc.sceneHeight - svc.spriteSize - 4,
            vx: svc.rand(-0.55, 0.55),
            vy: 0,
            phase: 0,
            mood: "calm",
            hop: 0,
            target: -1
        };
    }

    function populate() {
        var next = [];
        for (var i = 0; i < svc.companions; i++) next.push(svc.spawnPet(i));
        svc.pets = next;
        svc.treats = [];
        svc.particles = [];
    }

    function addParticle(x, y, kind) {
        var list = svc.particles.slice();
        list.push({ x: x, y: y, kind: kind, life: 40 });
        if (list.length > 24) list.shift();
        svc.particles = list;
    }

    function giveTreat() {
        if (!svc.pets.length) return;
        var idx = Math.floor(Math.random() * svc.pets.length);
        var pet = svc.pets[idx];
        var list = svc.treats.slice();
        list.push({ x: svc.clamp(pet.x + svc.rand(-50, 50), 4, svc.sceneWidth - 12),
                    y: svc.sceneHeight - 16, index: idx, life: 220 });
        svc.treats = list;
        svc.treatsGiven++;
        svc.lastAction = "Treat for the " + Pets.byId(pet.id).name.toLowerCase() + "!";
    }

    function playBall() {
        svc.ball = { x: svc.rand(40, 260), y: 24, vx: svc.rand(-2.2, 2.2), vy: svc.rand(-1, 1), active: true };
        svc.playCount++;
        svc.lastAction = "Ball is bouncing";
    }

    function toggleBall() {
        if (!svc.ball.active) {
            svc.playBall();
        } else {
            var b = svc.ball;
            svc.ball = { x: b.x, y: b.y, vx: b.vx, vy: b.vy, active: false };
            svc.lastAction = "Ball parked";
        }
    }

    function petAll() {
        var next = svc.pets.map(function (p) {
            p.mood = "happy";
            p.hop = 8;
            return p;
        });
        svc.pets = next;
        for (var i = 0; i < next.length; i++)
            svc.addParticle(next[i].x + 16, next[i].y + 4, "heart");
        svc.lastAction = "Head pats for everyone";
    }

    function setPet(id) { svc.save("pet", id); svc.populate(); }
    function setTheme(id) { svc.save("theme", id); }
    function cycleTheme() {
        var ids = Pets.THEMES.map(function (t) { return t.id; });
        var at = ids.indexOf(svc.theme);
        svc.save("theme", ids[(at + 1) % ids.length]);
    }
    function setCompanions(n) {
        svc.save("companions", svc.clamp(Math.round(n), 1, 4));
        svc.populate();
    }
    function setReducedMotion(on) { svc.save("reducedMotion", !!on); }
    function setBall(on) {
        var b = svc.ball;
        svc.save("ball", !!on);
        svc.ball = { x: b.x, y: b.y, vx: b.vx, vy: b.vy, active: !!on };
    }
    function setPixelScale(n) { svc.save("pixelScale", svc.clamp(Math.round(n), 1, 4)); }

    function tick() {
        if (!svc.pets.length) return;
        var step = svc.reducedMotion ? 0.35 : 1;
        var nextPets = svc.pets.map(function (p) { return {
            id: p.id, x: p.x, y: p.y, vx: p.vx, vy: p.vy,
            phase: p.phase, mood: p.mood === "happy" ? "happy" : "calm",
            hop: p.hop, target: p.target
        }; });

        var b = svc.ball;
        if (b.active) {
            b.vy += 0.22 * step;
            b.x += b.vx * step;
            b.y += b.vy * step;
            if (b.x < 6 || b.x > svc.sceneWidth - 18) { b.vx *= -0.85; b.x = svc.clamp(b.x, 6, svc.sceneWidth - 18); }
            if (b.y > svc.sceneHeight - 12) { b.vy = -Math.abs(b.vy) * 0.78; b.y = svc.sceneHeight - 12; }
            b.vx *= 0.995;
        }

        var nextTreats = [];
        for (var t = 0; t < svc.treats.length; t++) {
            var treat = svc.treats[t];
            treat.life -= step;
            var target = nextPets[treat.index];
            if (target && treat.life > 0) {
                var dx = treat.x - target.x;
                var dy = treat.y - target.y;
                var dist = Math.sqrt(dx * dx + dy * dy) || 1;
                target.target = treat.index;
                if (!svc.reducedMotion) {
                    target.vx += (dx / dist) * 0.16 * step;
                    if (dy < -8) target.vy -= 0.9 * step;
                }
                if (dist < 14) {
                    target.mood = "happy";
                    svc.addParticle(treat.x, treat.y, "crumb");
                    svc.lastAction = Pets.byId(target.id).name + " enjoyed the treat";
                    continue;
                }
            }
            if (treat.life > 0) nextTreats.push(treat);
        }

        for (var i = 0; i < nextPets.length; i++) {
            var pet = nextPets[i];
            if (!svc.reducedMotion) {
                if (pet.hop > 0) { pet.vy -= 0.6 * step; pet.hop--; }
                else pet.vy += 0.5 * step;
                pet.x += pet.vx * step;
                pet.y += pet.vy * step;
                pet.vx *= 0.96;
                if (pet.y > svc.sceneHeight - svc.spriteSize - 4) {
                    pet.y = svc.sceneHeight - svc.spriteSize - 4;
                    pet.vy = 0;
                }
                if (pet.y < 8) { pet.y = 8; pet.vy = Math.abs(pet.vy) * 0.5; }
                if (pet.x < 2 || pet.x > svc.sceneWidth - svc.spriteSize - 2) {
                    pet.vx *= -0.8;
                    pet.x = svc.clamp(pet.x, 2, svc.sceneWidth - svc.spriteSize - 2);
                }
                if (Math.abs(pet.vx) > 0.12) pet.phase = (pet.phase + 1) % 2;
                if (pet.mood === "happy" && Math.random() < 0.02) pet.mood = "calm";
            }
        }

        var nextParticles = [];
        for (var q = 0; q < svc.particles.length; q++) {
            var part = svc.particles[q];
            part.life -= step;
            part.y -= 0.35 * step;
            if (part.life > 0) nextParticles.push(part);
        }

        svc.ball = b;
        svc.treats = nextTreats;
        svc.particles = nextParticles;
        svc.pets = nextPets;
    }

    Timer {
        running: svc.ready
        interval: svc.reducedMotion ? 240 : 50
        repeat: true
        onTriggered: svc.tick()
    }

    onReadyChanged: if (svc.ready) svc.populate()
    onCompanionsChanged: if (svc.ready && svc.pets.length !== svc.companions) svc.populate()
    onPetChanged: if (svc.ready) svc.populate()
    Component.onCompleted: if (svc.ready) svc.populate()
}
