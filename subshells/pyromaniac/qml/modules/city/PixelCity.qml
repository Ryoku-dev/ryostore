/* SPDX-License-Identifier: GPL-3.0-only */
import QtQuick
import "../../theme"
import "Sprites.js" as Sp
import "CityGen.js" as Gen
import "CityEvents.js" as Ev
import "CitySandbox.js" as Sb

// Interactive 2 a.m. pixel-art city strip for Pyromaniac.
// Authored at low logical resolution (artW x artH, default ~106 x 345) and
// scaled up nearest-neighbour by integer px. Strict 15-colour Pyro palette.
Item {
    id: root
    clip: true

    // ── public interface (exact contract) ──────────────────────────────
    property int workspace: 1
    property int workspaceCount: 1
    property int windowCount: 0
    property string focusedApp: ""
    property bool running: true
    property bool reducedMotion: false
    property int px: 3
    property int seed: 1987
    property bool followPalette: true
    property string activeTool: "poke"

    readonly property string currentEvent: _currentEvent
    readonly property int damagePct: _damagePct
    readonly property int activeFires: _activeFires
    readonly property int activeCraters: _activeCraters
    signal eventStarted(string name, string caption)
    signal spillover(var burst)

    function poke(artX, artY) {
        _handleClick(artX, artY);
    }

    function useTool(toolName, artX, artY) {
        if (!_ready || !_city || !_sim || !_sb) return;
        var t = String(toolName || activeTool || "poke").toLowerCase();
        if (t === "quake") { triggerQuake(); return; }
        if (t === "reset") { resetCity(); return; }
        if (t === "poke") { _handleClick(artX, artY); return; }
        var cap = Sb.applyTool(_sb, _city, _sim, t, artX, artY, false);
        _syncSandboxStats();
        if (cap) {
            _currentEvent = "sandbox_" + t;
            eventStarted(_currentEvent, cap);
        }
        _renderFrame();
    }

    function triggerQuake() {
        if (!_ready || !_city || !_sim || !_sb) return;
        var cap = Sb.triggerQuake(_sb, _city, _sim);
        _syncSandboxStats();
        if (cap) {
            _currentEvent = "sandbox_quake";
            eventStarted(_currentEvent, cap);
        }
        _renderFrame();
    }

    function resetCity() {
        if (!_ready || !_city || !_sim || !_sb) return;
        var cap = Sb.resetSandbox(_sb, _city, _sim);
        _syncSandboxStats();
        if (cap) {
            _currentEvent = "sandbox_reset";
            eventStarted(_currentEvent, cap);
        }
        _renderFrame();
    }

    // Shell reaction hook: "launcher" | "overview" | "settings" | "lock" | "unlock"
    function react(kind) {
        if (!_ready || !_city || !_ev || !_sim) return;
        var id = "react_" + String(kind || "").toLowerCase();
        if (Ev.EVENTS[id]) {
            _startEvent(id, { priority: 5 });
        }
    }

    // ── internal state ─────────────────────────────────────────────────
    property string _currentEvent: ""
    property int _prevWorkspace: -1
    property int _prevWindowCount: -1
    property string _prevFocusedApp: ""
    property bool _ready: false
    property bool _booted: false
    property int _shakeX: 0
    property int _shakeY: 0
    property int _lastWsEventTick: -999
    property int _damagePct: 0
    property int _activeFires: 0
    property int _activeCraters: 0
    property int _hoverX: -1
    property int _hoverY: -1
    property bool _hoverInside: false
    property int _lastDragX: -999
    property int _lastDragY: -999

    readonly property int artW: Math.max(48, Math.ceil(width / Math.max(1, px)))
    readonly property int artH: Math.max(120, Math.ceil(height / Math.max(1, px)))

    // JS state objects kept off reactive properties for speed
    property var _city: null
    property var _sim: null
    property var _ev: null
    property var _sb: null
    property var _surf: null
    property bool _staticDirty: true
    function _activePalObj() {
        return followPalette ? {
            ink: Pyro.ink, char0: Pyro.char0, char1: Pyro.char1,
            char2: Pyro.char2, char3: Pyro.char3, smoke: Pyro.smoke,
            ash: Pyro.ash, bone: Pyro.bone, bone2: Pyro.bone2,
            coal: Pyro.coal, blood: Pyro.blood, ember: Pyro.ember,
            flame: Pyro.flame, core: Pyro.core, hot: Pyro.hot
        } : {
            ink: Pyro.baseInk, char0: Pyro.baseChar0, char1: Pyro.baseChar1,
            char2: Pyro.baseChar2, char3: Pyro.baseChar3, smoke: Pyro.baseSmoke,
            ash: Pyro.baseAsh, bone: Pyro.baseBone, bone2: Pyro.baseBone2,
            coal: Pyro.baseCoal, blood: Pyro.baseBlood, ember: Pyro.baseEmber,
            flame: Pyro.baseFlame, core: Pyro.baseCore, hot: Pyro.baseHot
        };
    }

    readonly property var _hexPal: followPalette ? [
        Pyro.ink.toString(), Pyro.char0.toString(), Pyro.char1.toString(),
        Pyro.char2.toString(), Pyro.char3.toString(), Pyro.smoke.toString(),
        Pyro.ash.toString(), Pyro.bone.toString(), Pyro.bone2.toString(),
        Pyro.coal.toString(), Pyro.blood.toString(), Pyro.ember.toString(),
        Pyro.flame.toString(), Pyro.core.toString(), Pyro.hot.toString()
    ] : [
        Pyro.baseInk.toString(), Pyro.baseChar0.toString(), Pyro.baseChar1.toString(),
        Pyro.baseChar2.toString(), Pyro.baseChar3.toString(), Pyro.baseSmoke.toString(),
        Pyro.baseAsh.toString(), Pyro.baseBone.toString(), Pyro.baseBone2.toString(),
        Pyro.baseCoal.toString(), Pyro.baseBlood.toString(), Pyro.baseEmber.toString(),
        Pyro.baseFlame.toString(), Pyro.baseCore.toString(), Pyro.baseHot.toString()
    ]
    readonly property string _palKey: _hexPal.join(",")
    property var _colToHex: null

    function _rebuildPalette() {
        if (!_ready || !_city || !_surf) return;
        var oldPal = _city.pal;
        var newPal = Gen.makePalette(_activePalObj());
        var remap = {};
        for (var i = 0; i < oldPal.length; i++) {
            remap[oldPal[i]] = newPal[i];
        }
        var sb = _city.staticBuf;
        for (var j = 0; j < sb.length; j++) {
            var mapped = remap[sb[j]];
            if (mapped !== undefined) sb[j] = mapped;
        }
        var db = _surf.buf;
        for (var k = 0; k < db.length; k++) {
            var dmapped = remap[db[k]];
            if (dmapped !== undefined) db[k] = dmapped;
        }
        _city.pal = newPal;
        _surf.pal = newPal;
        _colToHex = _buildColMap(newPal);
        _staticDirty = true;
        staticCanvas.requestPaint();
        _renderFrame();
    }

    on_PalKeyChanged: _rebuildPalette()

    function _buildColMap(pal) {
        var m = {};
        for (var i = 0; i < pal.length; i++) {
            m[pal[i]] = _hexPal[i];
        }
        return m;
    }

    function _flushRLE(ctx, buf, refBuf, w, h, colMap) {
        // Horizontal run-length spans grouped by color: exact, zero AA, ultra fast.
        var byCol = {};
        for (var y = 0; y < h; y++) {
            var row = y * w;
            var x = 0;
            while (x < w) {
                var c = buf[row + x];
                if (refBuf && c === refBuf[row + x]) {
                    x++;
                    continue;
                }
                var x0 = x;
                x++;
                while (x < w && buf[row + x] === c && (!refBuf || buf[row + x] !== refBuf[row + x])) {
                    x++;
                }
                var list = byCol[c];
                if (!list) { list = []; byCol[c] = list; }
                list.push(x0, y, x - x0);
            }
        }
        for (var k in byCol) {
            var hex = colMap[k];
            if (!hex) continue;
            ctx.fillStyle = hex;
            var arr = byCol[k];
            for (var i = 0; i < arr.length; i += 3) {
                ctx.fillRect(arr[i], arr[i + 1], arr[i + 2], 1);
            }
        }
    }

    function _spawnPed(dirOverride, typeOverride, withDog) {
        var r = _sim.rng;
        var dir = dirOverride !== undefined ? dirOverride : (r() < 0.5 ? 1 : -1);
        var type = typeOverride !== undefined ? typeOverride : Math.floor(r() * Sp.PED_TYPES.length);
        var startX = dir > 0 ? -8 : _city.w + 2;
        var speed = 0.28 + r() * 0.28;
        var ped = {
            x: startX,
            y: _city.sidewalkY + 4 + Math.floor(r() * 3),
            dir: dir,
            speed: speed,
            type: type,
            walkTick: Math.floor(r() * 20),
            state: "walk", // "walk" | "panic" | "chat" | "share_light" | "pet_dog" | "feed_pigeons" | "deli_stop" | "admire_cat" | "react_*"
            stateTimer: 0,
            interactCd: 24 + Math.floor(r() * 48),
            hasDog: !!withDog,
            hasCoffee: r() < 0.16,
            droppedBag: false,
            bagX: 0
        };
        _sim.peds.push(ped);
        return ped;
    }

    function _spawnVehicle(kindOverride, dirOverride) {
        var r = _sim.rng;
        var kind = kindOverride;
        if (!kind) {
            var roll = r();
            kind = roll < 0.45 ? "sedan" : (roll < 0.78 ? "taxi" : "bus");
        }
        var dir = dirOverride !== undefined ? dirOverride : (r() < 0.55 ? 1 : -1);
        var spr = kind === "bus" ? Sp.CITY_BUS : (kind === "taxi" ? Sp.CAR_TAXI : Sp.CAR_SEDAN);
        var w = spr[0].length;
        var laneY = dir > 0 ? (_city.roadY + 1) : (_city.roadY + 9);
        if (kind === "bus") laneY = _city.roadY + 1;
        _sim.vehicles.push({
            kind: kind,
            x: dir > 0 ? (-w - 6) : (_city.w + 6),
            y: laneY,
            dir: dir,
            speed: kind === "bus" ? 0.65 : (0.95 + r() * 0.45),
            w: w,
            h: spr.length
        });
    }

    function _spawnSteam(x, y, vx, vy, life) {
        if (_sim.steam.length > 36) return;
        _sim.steam.push({ x: x, y: y, vx: vx, vy: vy, age: 0, life: life });
    }

    function _initCity() {
        // Ignore collapsed/hidden panel geometry so workspace/fullscreen toggles NEVER reset the city!
        if (width < 120 || height < 240 || artW < 48 || artH < 120) return;
        if (_city && _city.w === artW && _city.h === artH && _city.seed === seed) return;

        var hadExisting = !!(_city && _sim && _sb);
        var prevSb = hadExisting ? _sb : null;
        var prevPeds = hadExisting ? _sim.peds : null;
        var prevVehs = hadExisting ? _sim.vehicles : null;
        var prevTick = hadExisting ? _sim.tick : 0;

        _city = Gen.buildCity(artW, artH, seed, _activePalObj());
        for (var owi = 0; owi < _city.windows.length; owi++) {
            _city.windows[owi]._origLit = _city.windows[owi].lit;
            _city.windows[owi].smashed = false;
            _city.windows[owi]._heat = 0;
        }
        _colToHex = _buildColMap(_city.pal);
        _surf = new Gen.Surface(artW, artH, _city.pal);
        _ev = _ev || Ev.createEventState();
        _sb = prevSb || Sb.createSandboxState();

        // Clamp preserved sandbox destruction safely if the user resized cityWidth
        if (prevSb) {
            for (var ci = 0; ci < _sb.craters.length; ci++) {
                _sb.craters[ci].x = Math.max(4, Math.min(artW - 4, _sb.craters[ci].x));
                _sb.craters[ci].y = Math.max(4, Math.min(artH - 4, _sb.craters[ci].y));
            }
            for (var fi = 0; fi < _sb.fires.length; fi++) {
                _sb.fires[fi].x = Math.max(4, Math.min(artW - 4, _sb.fires[fi].x));
                _sb.fires[fi].y = Math.max(4, Math.min(artH - 4, _sb.fires[fi].y));
            }
            for (var wri = 0; wri < _sb.wrecks.length; wri++) {
                _sb.wrecks[wri].x = Math.max(4, Math.min(artW - 22, _sb.wrecks[wri].x));
                _sb.wrecks[wri].y = Math.max(_city.roadY, Math.min(artH - 10, _sb.wrecks[wri].y));
            }
        }
        _syncSandboxStats();
        var rng = Gen.makeRng(seed ^ 0x51A7);
        _sim = {
            tick: prevTick,
            rng: rng,
            peds: [],
            vehicles: [],
            crumbs: [],
            pigeons: [
                { x: _city.buildings[2].x + 22, y: _city.roof2 - 1, baseY: _city.roof2 - 1, fly: false, vx: 0, vy: 0, peck: 0, dir: -1, happy: 0 },
                { x: _city.buildings[2].x + 5, y: _city.sidewalkY + 3, baseY: _city.sidewalkY + 3, fly: false, vx: 0, vy: 0, peck: 5, dir: 1, happy: 0 },
                { x: _city.buildings[2].x + 11, y: _city.sidewalkY + 4, baseY: _city.sidewalkY + 4, fly: false, vx: 0, vy: 0, peck: 11, dir: -1, happy: 0 }
            ],
            steam: [],
            cat: { ledgeIdx: 4, x: 0, y: 0, startX: 0, startY: 0, targetIdx: 4, jumpT: -1, tailTick: 0 },
            smoker: {
                x: _city.feOverlay.left.landings.length > 2 ? _city.feOverlay.left.landings[2].x + 3 : 8,
                y: _city.feOverlay.left.landings.length > 2 ? _city.feOverlay.left.landings[2].y : 140
            },
            busCommuter: {
                x: _city.busStop.x + 5,
                y: _city.sidewalkY + 2,
                phoneTick: 0
            },
            dumpsterFire: 0,
            signFlicker: -1,
            deliFlicker: -1,
            lampBuzz: 0,
            lighterFlash: 0,
            shake: 0,
            wsFlash: null,
            locked: false,
            cursorOver: false,
            nextVehTick: prevTick + 18,
            nextWinTick: prevTick + 32
        };
        if (_city.ledges.length > 0) {
            var li = Math.min(_sim.cat.ledgeIdx, _city.ledges.length - 1);
            _sim.cat.ledgeIdx = li;
            _sim.cat.x = _city.ledges[li].x;
            _sim.cat.y = _city.ledges[li].y;
        }
        if (prevPeds && prevPeds.length > 0) {
            for (var ppi = 0; ppi < prevPeds.length; ppi++) {
                var pp = prevPeds[ppi];
                pp.x = Math.max(4, Math.min(artW - 10, pp.x));
                pp.y = _city.sidewalkY + 4 + (ppi % 3);
                _sim.peds.push(pp);
            }
        } else {
            // Seed initial visible street life immediately on frame 0!
            var p0 = _spawnPed(1, 0, true); p0.x = 16;
            var p1 = _spawnPed(-1, 2, false); p1.x = 58;
            var p2 = _spawnPed(1, 1, false); p2.x = 76;
        }
        if (prevVehs && prevVehs.length > 0) {
            for (var pvi = 0; pvi < prevVehs.length; pvi++) {
                var pv = prevVehs[pvi];
                pv.y = pv.dir > 0 ? (_city.roadY + 1) : (_city.roadY + 9);
                _sim.vehicles.push(pv);
            }
        } else {
            _spawnVehicle("taxi", 1);
            _sim.vehicles[0].x = 24;
        }

        _prevWorkspace = workspace;
        _prevWindowCount = windowCount;
        _prevFocusedApp = focusedApp;
        _staticDirty = true;
        _ready = true;
        staticCanvas.requestPaint();
        // Trigger initial app beat once after first full layout
        if (!_booted && artW >= 80 && artH >= 200) {
            _booted = true;
            var initAppEv = Ev.pickForApp(focusedApp);
            if (initAppEv) _startEvent(initAppEv, { app: focusedApp });
        }
        _renderFrame();
    }

    function _syncSandboxStats() {
        if (!_sb) return;
        if (_damagePct !== _sb.damagePct) _damagePct = _sb.damagePct;
        if (_activeFires !== _sb.fireCount) _activeFires = _sb.fireCount;
        if (_activeCraters !== _sb.craterCount) _activeCraters = _sb.craterCount;
        if (_sb.spillQueue && _sb.spillQueue.length > 0) {
            var q = _sb.spillQueue;
            _sb.spillQueue = [];
            for (var i = 0; i < q.length; i++) spillover(q[i]);
        }
    }

    function _startEvent(id, opts) {
        if (!_ready || !_city || !_ev || !_sim) return;
        var prio = (opts && opts.priority) ? opts.priority : 1;
        if (_ev.active && _ev.active.priority > prio && _ev.active.age < 24) {
            return; // let higher-priority workspace/big/click event breathe
        }
        var ev = Ev.triggerEvent(_ev, id, _city, _sim.tick, _sim, opts);
        if (ev) {
            _currentEvent = ev.id;
            eventStarted(ev.id, ev.caption);
            // Clear colliding ambient street cars only for true road-blocking spectacles
            if (id === "traffic_jam" || id === "parking_fight"
                || id === "car_explosion" || id === "gas_main_rupture" || id === "riot_bonfire") {
                _sim.vehicles = [];
            }
            // Emit subtle desktop spillover when explicit catastrophe events are triggered
            if (id === "building_blast") spillover({ kind: "bomb", artX: ev.data.bx || (_city.w - 8), artY: ev.data.by || Math.round(_city.h * 0.45), intensity: 0.9 });
            else if (id === "earthquake") spillover({ kind: "quake", artX: _city.w - 3, artY: Math.round(_city.h * 0.5), intensity: 0.75 });
            else if (id === "transformer_blowout") spillover({ kind: "bolt", artX: ev.data.tx || (_city.w - 6), artY: ev.data.ty || Math.round(_city.shopTopY), intensity: 0.8 });
            else if (id === "roof_collapse_fire") spillover({ kind: "bomb", artX: _city.w - 8, artY: _city.roof2 + 6, intensity: 0.7 });
            _renderFrame();
        }
    }

    function _handleWorkspaceChange(nextWs) {
        if (!_ready || !_city || !_ev || !_sim) return;
        if (_prevWorkspace < 0 || nextWs === _prevWorkspace) {
            _prevWorkspace = nextWs;
            return;
        }
        var delta = nextWs - _prevWorkspace;
        _prevWorkspace = nextWs;

        // Calm, classy workspace-switch acknowledgment (NEVER resets city or triggers disasters!):
        // 1. Rooftop billboard flashes "WS N" + warm directional window-glint shimmer
        _sim.wsFlash = {
            label: "WS " + nextWs,
            timer: 18,
            maxTimer: 18,
            dir: delta > 0 ? 1 : -1
        };
        // 2. Gentle passing cab if the street is quiet
        if (_sim.vehicles.length < 2 && _sim.rng() < 0.55) {
            _spawnVehicle(delta > 0 ? "taxi" : "sedan", delta > 0 ? 1 : -1);
        }
        // 3. Only start a gentle slice-of-life vignette when the city is quiet & off cooldown
        if (!_ev.active && (_sim.tick - _lastWsEventTick) >= 90) {
            _lastWsEventTick = _sim.tick;
            var isBig = Math.abs(delta) > 1;
            var pool = isBig ? "big" : (delta > 0 ? "start" : "winddown");
            var id = Ev.pickFromPool(_ev, pool, nextWs * 5 + _sim.tick, _sim.rng);
            if (id) _startEvent(id, { ws: nextWs, delta: delta, priority: 1 });
        }
    }

    function _handleWindowCountChange(nextCount) {
        if (!_ready || !_city || !_ev || !_sim) return;
        if (_prevWindowCount < 0 || nextCount === _prevWindowCount) {
            _prevWindowCount = nextCount;
            return;
        }
        var prev = _prevWindowCount;
        _prevWindowCount = nextCount;
        if (nextCount > 4 && prev <= 4) {
            var cid = Ev.pickFromPool(_ev, "crowd", nextCount + _sim.tick, _sim.rng);
            if (cid) _startEvent(cid, { windowCount: nextCount, priority: 2 });
        } else if (nextCount === 0 && prev > 0) {
            var qid = Ev.pickFromPool(_ev, "quiet", _sim.tick, _sim.rng);
            if (qid) _startEvent(qid, { windowCount: 0, priority: 2 });
        }
    }

    function _handleFocusedAppChange(nextApp) {
        if (!_ready || !_city || !_ev || !_sim) return;
        if (nextApp === _prevFocusedApp) return;
        _prevFocusedApp = nextApp;
        var id = Ev.pickForApp(nextApp);
        if (id && _ev.lastId !== id) {
            _startEvent(id, { app: nextApp, priority: 1 });
        }
    }

    function _handleClick(artX, artY) {
        if (!_ready || !_city) return;
        var hit = Gen.hitTest(_city, _sim, artX, artY);
        if (hit.kind === "window") {
            hit.win.lit = !hit.win.lit;
            hit.win.overrideMode = "";
            _renderFrame();
        } else if (hit.kind === "person") {
            var p = hit.ped;
            var reacts = ["react_wave", "react_shrug", "react_smoke", "react_drop"];
            p.state = reacts[Math.floor(_sim.rng() * reacts.length)];
            p.stateTimer = 26;
            p.dir = artX < p.x + 3 ? -1 : 1;
            if (p.state === "react_drop") {
                p.droppedBag = true;
                p.bagX = p.x + (p.dir > 0 ? 5 : -2);
            }
            _renderFrame();
        } else if (hit.kind === "dumpster") {
            _startEvent("dumpster_fire", { priority: 4 });
        } else if (hit.kind === "roof_sign") {
            _startEvent("neon_spell", { priority: 4 });
        } else if (hit.kind === "chimney") {
            _startEvent("chimney_fire", { priority: 4 });
        } else if (hit.kind === "water_tower") {
            _startEvent("kite_tower", { priority: 4 });
        } else if (hit.kind === "cat") {
            if (_city.ledges.length > 1) {
                var nextIdx = (_sim.cat.ledgeIdx + 1 + Math.floor(_sim.rng() * (_city.ledges.length - 1))) % _city.ledges.length;
                _sim.cat.targetIdx = nextIdx;
                _sim.cat.jumpT = 0;
            }
            _renderFrame();
        } else if (hit.kind === "sky") {
            _startEvent("sky_shoot", { priority: 4 });
        }
    }

    onWorkspaceChanged: _handleWorkspaceChange(workspace)
    onWindowCountChanged: _handleWindowCountChange(windowCount)
    onFocusedAppChanged: _handleFocusedAppChange(focusedApp)

    function _step() {
        if (!_ready || !_city || !_sim) return;
        var t = ++_sim.tick;
        var r = _sim.rng;

        // Occasional sign letter flicker
        if (t % 29 === 0) _sim.signFlicker = _city.signs.roof.flickerIdx;
        else if (t % 29 === 4) _sim.signFlicker = -1;

        if (t % 37 === 0) _sim.deliFlicker = _city.signs.deli.flickerIdx;
        else if (t % 37 === 5) _sim.deliFlicker = -1;

        // Dumpster fire countdown + smoke puffs
        if (_sim.dumpsterFire > 0) {
            _sim.dumpsterFire--;
            if (t % 2 === 0) {
                var dm = _city.dumpster;
                _spawnSteam(dm.x + 5 + Math.floor(r() * 5), dm.y - 4, (r() - 0.5) * 0.25, -0.7 - r() * 0.4, 22);
            }
        }

        // Ambient steam from sidewalk vent & roof exhaust
        if (t % 5 === 0) {
            _spawnSteam(_city.ventStreet.x + 2 + Math.floor(r() * 3), _city.ventStreet.y - 1, (r() - 0.3) * 0.16, -0.35 - r() * 0.2, 20);
        }
        if (t % 7 === 0) {
            _spawnSteam(_city.ventRoof.x + (r() < 0.5 ? 0 : 1), _city.ventRoof.y - 1, 0.2 + r() * 0.15, -0.32 - r() * 0.18, 24);
        }
        // Smoker cigarette curl
        if (t % 11 === 0) {
            _spawnSteam(_sim.smoker.x + 4, _sim.smoker.y - 9, 0.1 + (r() - 0.5) * 0.1, -0.25, 16);
        }

        // Advance steam particles
        for (var sti = _sim.steam.length - 1; sti >= 0; sti--) {
            var sp = _sim.steam[sti];
            sp.x += sp.vx;
            sp.y += sp.vy;
            sp.age++;
            if (sp.age >= sp.life) _sim.steam.splice(sti, 1);
        }

        // Random window switching on/off gently
        if (t >= _sim.nextWinTick) {
            var wi = Math.floor(r() * _city.windows.length);
            var win = _city.windows[wi];
            if (!win.isStair && win.overrideMode === "") {
                win.lit = !win.lit;
            }
            _sim.nextWinTick = t + 36 + Math.floor(r() * 44);
        }

        // Advance sidewalk bread crumbs (fed to pigeons!)
        for (var cri = _sim.crumbs.length - 1; cri >= 0; cri--) {
            _sim.crumbs[cri].life--;
            if (_sim.crumbs[cri].life <= 0) _sim.crumbs.splice(cri, 1);
        }

        // Pedestrians walk both ways + cute social/environment interactions + panic sprinting!
        var calmBlock = !_sim.locked && _sim.shake < 0.2 && (!_sb || _sb.fires.length < 2);
        for (var pi = _sim.peds.length - 1; pi >= 0; pi--) {
            var p = _sim.peds[pi];
            if (p.interactCd > 0) p.interactCd--;
            if (p.state === "panic") {
                p.stateTimer--;
                p.x += p.dir * p.speed;
                p.walkTick += 2;
                // Keep panicked runners darting across the block instead of vanishing instantly
                if (p.x < 3) { p.x = 3; p.dir = 1; }
                else if (p.x > _city.w - 10) { p.x = _city.w - 10; p.dir = -1; }
                else if (r() < 0.04) { p.dir = -p.dir; }
                if (p.stateTimer <= 0) {
                    p.state = "walk";
                    p.speed = 0.28 + r() * 0.28;
                }
            } else if (p.state !== "walk") {
                p.stateTimer--;
                if (p.state === "feed_pigeons" && p.stateTimer === 24 && _sim.crumbs.length < 12) {
                    for (var tc = 0; tc < 3; tc++) {
                        _sim.crumbs.push({
                            x: Math.max(4, Math.min(_city.w - 4, Math.round(p.x + p.dir * (6 + tc * 2)))),
                            y: _city.sidewalkY + 4 + (tc & 1),
                            life: 85 + Math.floor(r() * 35)
                        });
                    }
                }
                if (p.state === "deli_stop" && p.stateTimer === 8) {
                    p.hasCoffee = true;
                }
                if (p.stateTimer <= 0) {
                    p.state = "walk";
                    p.droppedBag = false;
                }
            } else {
                var blocked = false;
                var interacted = false;

                // 1. Cute person-to-person & dog interactions!
                if (calmBlock && p.interactCd <= 0 && p.x > 10 && p.x < _city.w - 16) {
                    for (var pj2 = 0; pj2 < _sim.peds.length; pj2++) {
                        if (pj2 === pi) continue;
                        var o2 = _sim.peds[pj2];
                        if (o2.state !== "walk" || o2.interactCd > 0) continue;
                        var dist2 = Math.abs(o2.x - p.x);
                        if (dist2 >= 7 && dist2 <= 13 && o2.dir !== p.dir) {
                            var rollSocial = r();
                            if ((o2.hasDog || p.hasDog) && rollSocial < 0.45) {
                                p.state = "pet_dog"; o2.state = "pet_dog";
                                p.stateTimer = 38; o2.stateTimer = 38;
                                p.interactCd = 130; o2.interactCd = 130;
                                p.dir = o2.x >= p.x ? 1 : -1;
                                o2.dir = -p.dir;
                                interacted = true;
                                break;
                            } else if (rollSocial < 0.30) {
                                p.state = "chat"; o2.state = "chat";
                                p.stateTimer = 44; o2.stateTimer = 44;
                                p.interactCd = 125; o2.interactCd = 125;
                                p.dir = o2.x >= p.x ? 1 : -1;
                                o2.dir = -p.dir;
                                interacted = true;
                                break;
                            } else if (rollSocial < 0.42) {
                                p.state = "share_light"; o2.state = "share_light";
                                p.stateTimer = 36; o2.stateTimer = 36;
                                p.interactCd = 135; o2.interactCd = 135;
                                p.dir = o2.x >= p.x ? 1 : -1;
                                o2.dir = -p.dir;
                                interacted = true;
                                break;
                            } else {
                                p.interactCd = 40;
                            }
                        }
                    }
                }

                // 2. Cute environment interactions (deli coffee, feeding pigeons, admiring cat)
                if (!interacted && calmBlock && p.interactCd <= 0 && p.x > 6 && p.x < _city.w - 12) {
                    var deliMid = _city.bodega.x + _city.bodega.w * 0.5;
                    if (!p.hasCoffee && Math.abs(p.x - deliMid) < 4 && r() < 0.28) {
                        p.state = "deli_stop";
                        p.stateTimer = 34;
                        p.interactCd = 150;
                        interacted = true;
                    } else if (_sim.cat.y >= _city.sidewalkY - 26 && Math.abs(p.x - _sim.cat.x) < 10 && r() < 0.34) {
                        p.state = "admire_cat";
                        p.stateTimer = 34;
                        p.interactCd = 140;
                        p.dir = _sim.cat.x >= p.x ? 1 : -1;
                        interacted = true;
                    } else {
                        for (var fpg = 0; fpg < _sim.pigeons.length; fpg++) {
                            var pg0 = _sim.pigeons[fpg];
                            if (!pg0.fly && pg0.baseY >= _city.sidewalkY && Math.abs(p.x - pg0.x) < 12 && r() < 0.26) {
                                p.state = "feed_pigeons";
                                p.stateTimer = 36;
                                p.interactCd = 145;
                                p.dir = pg0.x >= p.x ? 1 : -1;
                                pg0.happy = 42;
                                interacted = true;
                                break;
                            }
                        }
                    }
                }

                if (!interacted) {
                    for (var pj = 0; pj < _sim.peds.length; pj++) {
                        if (pj === pi) continue;
                        var o = _sim.peds[pj];
                        if (o.dir === p.dir && (o.x - p.x) * p.dir > 0 && Math.abs(o.x - p.x) < 11) {
                            blocked = true;
                            break;
                        }
                    }
                    p.x += p.dir * (blocked ? p.speed * 0.35 : p.speed);
                    p.walkTick++;
                }
            }
            if (p.state !== "panic" && ((p.dir > 0 && p.x > _city.w + 14) || (p.dir < 0 && p.x < -14))) {
                _sim.peds.splice(pi, 1);
            }
        }
        if (!_sim.locked && _sim.peds.length < 4 && t % 20 === 0) {
            var spawnDir = r() < 0.5 ? 1 : -1;
            var edgeX = spawnDir > 0 ? -8 : _city.w + 2;
            var edgeBusy = false;
            for (var spj = 0; spj < _sim.peds.length; spj++) {
                if (Math.abs(_sim.peds[spj].x - edgeX) < 18) { edgeBusy = true; break; }
            }
            if (!edgeBusy) _spawnPed(spawnDir, undefined, r() < 0.18);
        }

        // Vehicles roll along the road
        for (var vi = _sim.vehicles.length - 1; vi >= 0; vi--) {
            var v = _sim.vehicles[vi];
            v.x += v.dir * v.speed;
            if ((v.dir > 0 && v.x > _city.w + 16) || (v.dir < 0 && v.x < -v.w - 16)) {
                _sim.vehicles.splice(vi, 1);
            }
        }
        if (_sim.vehicles.length < 2 && t >= _sim.nextVehTick) {
            _spawnVehicle();
            _sim.nextVehTick = t + 48 + Math.floor(r() * 55);
        }

        // Cat tail wag + parabolic jump between ledges
        _sim.cat.tailTick = (_sim.cat.tailTick + 1) % 24;
        if (_sim.cat.jumpT >= 0) {
            _sim.cat.jumpT += 0.14;
            var a = _city.ledges[_sim.cat.ledgeIdx];
            var b = _city.ledges[_sim.cat.targetIdx];
            if (_sim.cat.jumpT >= 1) {
                _sim.cat.ledgeIdx = _sim.cat.targetIdx;
                _sim.cat.x = b.x;
                _sim.cat.y = b.y;
                _sim.cat.jumpT = -1;
            } else {
                var u = _sim.cat.jumpT;
                _sim.cat.x = a.x + (b.x - a.x) * u;
                _sim.cat.y = a.y + (b.y - a.y) * u - Math.sin(u * Math.PI) * 18;
            }
        } else if (t % 140 === 0 && _city.ledges.length > 1) {
            _sim.cat.targetIdx = (_sim.cat.ledgeIdx + 1) % _city.ledges.length;
            _sim.cat.jumpT = 0;
        }

        // Pigeons peck, hop toward bread crumbs, or fly back down
        for (var pgi = 0; pgi < _sim.pigeons.length; pgi++) {
            var pg = _sim.pigeons[pgi];
            if (pg.happy > 0) pg.happy--;
            if (pg.fly) {
                pg.x += pg.vx;
                pg.y += pg.vy;
                if (pg.y < -8 || pg.x < -8 || pg.x > _city.w + 8) {
                    pg.fly = false;
                    pg.x = _city.buildings[2].x + 6 + pgi * 6;
                    pg.y = pg.baseY;
                }
            } else {
                if (pg.baseY >= _city.sidewalkY && _sim.crumbs.length > 0) {
                    var cr = _sim.crumbs[pgi % _sim.crumbs.length];
                    var cdx = cr.x - pg.x;
                    if (Math.abs(cdx) > 2) {
                        pg.dir = cdx > 0 ? 1 : -1;
                        pg.x += pg.dir * 0.45;
                        pg.peck = (pg.peck + 2) % 28;
                    } else {
                        pg.peck = 25; // happy pecking!
                    }
                } else {
                    pg.peck = (pg.peck + 1) % 28;
                }
            }
        }

        // Bus stop phone blink
        _sim.busCommuter.phoneTick = (t >> 1) % 16;

        // Lamp buzz, launcher lighter, workspace flash & integer camera shake decay
        if (_sim.lampBuzz > 0) _sim.lampBuzz--;
        if (_sim.lighterFlash > 0) _sim.lighterFlash--;
        if (_sim.wsFlash) {
            _sim.wsFlash.timer--;
            if (_sim.wsFlash.timer <= 0) _sim.wsFlash = null;
        }
        if (_sim.shake > 0.1) {
            var mag = Math.min(4, Math.ceil(_sim.shake));
            _shakeX = Math.round((r() * 2 - 1) * mag);
            _shakeY = Math.round((r() * 2 - 1) * Math.max(1, Math.floor(mag * 0.7)));
            _sim.shake = Math.max(0, _sim.shake - 0.32);
        } else {
            _sim.shake = 0;
            _shakeX = 0;
            _shakeY = 0;
        }

        // Active event progression
        if (_ev.active) {
            Ev.updateEvent(_ev, _city, t, _sim);
            if (!_ev.active) _currentEvent = "";
        } else if (!_sim.locked && t > 0 && t % 260 === 0) {
            // Peaceful ambient slice-of-life vignette every ~21.5 s when idle
            var aid = Ev.pickFromPool(_ev, "ambient", t, r);
            if (aid) _startEvent(aid, {});
        }

        // Persistent sandbox simulation (fires, meteors, lightning, car bombs, debris)
        if (_sb) {
            var sbCap = Sb.updateSandbox(_sb, _city, _sim, t);
            _syncSandboxStats();
            if (sbCap) {
                _currentEvent = "sandbox_impact";
                eventStarted(_currentEvent, sbCap);
            }
        }

        _renderFrame();
    }

    function _drawPed(surf, p, t) {
        var def = Sp.PED_TYPES[p.type];
        var spr = (p.state === "walk" || p.state === "panic") ? def.walk[(p.walkTick >> 1) & 3] : def.idle;
        var flip = p.dir < 0;
        var px = Math.round(p.x);
        var py = Math.round(p.y) - def.h + 1;
        surf.sprite(spr, px, py, flip);
        // Subtle 1px dark ground shadow
        surf.rect(px + 1, Math.round(p.y) + 1, 4, 1, Sp.P.INK);

        // Cute social & environment interaction overlays!
        if (p.state === "panic") {
            // Frantic arms waving overhead + blinking hot/ember panic mark!
            var up = (t & 1) ? 0 : 1;
            surf.px(px - 1, py + 1 + up, Sp.P.BONE2);
            surf.px(px + def.w, py + 2 - up, Sp.P.BONE2);
            if ((t + p.type) % 4 < 2) {
                surf.rect(px + 3, py - 4, 1, 2, Sp.P.HOT);
                surf.px(px + 3, py - 1, Sp.P.EMBER);
            }
        } else if (p.state === "chat") {
            // Friendly wave + alternating pixel speech bubble & warm ember heart!
            var cwX = flip ? px - 1 : px + def.w;
            if ((p.stateTimer >> 2) & 1) surf.px(cwX, py + 3, Sp.P.BONE2);
            if (p.stateTimer > 14 && ((p.dir > 0) === (((t >> 3) & 1) === 0))) {
                // Cute 5x4 bone speech bubble with ink dots
                surf.rect(px + 1, py - 6, 5, 4, Sp.P.BONE);
                surf.px(px + 3, py - 2, Sp.P.BONE);
                surf.px(px + 2, py - 4, Sp.P.INK);
                if ((t >> 1) & 1) surf.px(px + 4, py - 4, Sp.P.INK);
            } else if (p.stateTimer <= 14 && p.dir > 0) {
                // Tiny floating ember heart <3 with crisp INK backing so it pops over bright storefronts!
                var hy = py - 7 - ((14 - p.stateTimer) >> 2);
                surf.rect(px + 1, hy - 1, 5, 4, Sp.P.INK);
                surf.px(px + 2, hy, Sp.P.EMBER); surf.px(px + 4, hy, Sp.P.EMBER);
                surf.rect(px + 2, hy + 1, 3, 1, Sp.P.FLAME);
                surf.px(px + 3, hy + 2, Sp.P.EMBER);
            }
        } else if (p.state === "share_light") {
            // Sharing a 2 a.m. lighter spark between two neighbors!
            var lx = flip ? px - 2 : px + def.w + 1;
            var sparkOn = (p.stateTimer > 8 && p.stateTimer < 30);
            if (sparkOn) {
                surf.rect(lx, py + 3, 2, 2, (t & 1) ? Sp.P.HOT : Sp.P.CORE);
                surf.px(lx, py + 2, Sp.P.FLAME);
                if ((t & 3) === 0) surf.px(lx, py - 1, Sp.P.ASH);
            }
        } else if (p.state === "pet_dog") {
            // Leaning down to pet a neighbor's dog + tiny floating ember heart!
            var pdx = flip ? px - 1 : px + def.w;
            surf.px(pdx, py + 6 + (t & 1), Sp.P.BONE2);
            if ((p.stateTimer % 10) < 6 && !p.hasDog) {
                var dhy = py - 7 - ((t >> 2) & 1);
                surf.rect(px + 1, dhy - 1, 5, 4, Sp.P.INK);
                surf.px(px + 2, dhy, Sp.P.EMBER); surf.px(px + 4, dhy, Sp.P.EMBER);
                surf.rect(px + 2, dhy + 1, 3, 1, Sp.P.FLAME);
                surf.px(px + 3, dhy + 2, Sp.P.EMBER);
            }
        } else if (p.state === "feed_pigeons") {
            // Tossing crumbs onto the sidewalk
            var fdx = flip ? px - 1 : px + def.w;
            surf.px(fdx, py + 4 + ((t >> 1) & 1), Sp.P.BONE2);
            if (p.stateTimer > 20) surf.px(fdx + (flip ? -2 : 2), py + 6, Sp.P.CORE);
        } else if (p.state === "deli_stop") {
            // Pausing at the warm deli window for a hot late-night coffee!
            if (p.stateTimer < 22) {
                surf.rect(px + 2, py - 5, 3, 3, Sp.P.BONE);
                surf.rect(px + 2, py - 4, 3, 1, Sp.P.EMBER);
                if ((t & 2) === 0) surf.px(px + 3, py - 7, Sp.P.ASH);
            }
        } else if (p.state === "admire_cat") {
            // Smiling up at the alley cat with a tiny floating heart
            var chy = py - 7 - ((t >> 2) & 1);
            surf.rect(px + 1, chy - 1, 5, 4, Sp.P.INK);
            surf.px(px + 2, chy, Sp.P.EMBER); surf.px(px + 4, chy, Sp.P.EMBER);
            surf.rect(px + 2, chy + 1, 3, 1, Sp.P.EMBER);
            surf.px(px + 3, chy + 2, Sp.P.CORE);
        } else if (p.state === "react_wave") {
            var wx = flip ? px - 1 : px + def.w;
            surf.px(wx, py + 3 + ((t & 1) ? 0 : 1), Sp.P.BONE2);
            surf.px(wx, py + 2 + ((t & 1) ? 0 : 1), Sp.P.BONE);
        } else if (p.state === "react_shrug") {
            surf.px(px - 1, py + 4, Sp.P.ASH);
            surf.px(px + def.w, py + 4, Sp.P.ASH);
            surf.rect(px + 2, py - 3, 2, 2, Sp.P.CORE);
        } else if (p.state === "react_smoke") {
            var tipX = flip ? px - 2 : px + def.w + 1;
            var bright = _sim.lighterFlash > 56;
            surf.rect(tipX, py + 3, bright ? 2 : 1, bright ? 2 : 1, bright ? Sp.P.HOT : ((t & 2) ? Sp.P.CORE : Sp.P.EMBER));
            if (bright) surf.lightCone(tipX, py - 1, 2, 10, 10, Sp.P.FLAME, 0.55, true);
            else surf.px(tipX, py + 1 - ((t >> 1) & 1), Sp.P.ASH);
        } else if (p.state === "react_drop" && p.droppedBag) {
            surf.rect(Math.round(p.bagX), Math.round(p.y) - 3, 4, 3, Sp.P.BLOOD);
            surf.px(Math.round(p.bagX) + 1, Math.round(p.y) - 4, Sp.P.EMBER);
        }

        // Steaming hot coffee cup held while strolling after visiting the DELI!
        if (p.hasCoffee && p.state === "walk") {
            var cupX = flip ? px - 1 : px + def.w;
            surf.rect(cupX, py + 5, 2, 3, Sp.P.BONE);
            surf.rect(cupX, py + 6, 2, 1, Sp.P.EMBER);
            if (((t + p.type * 3) % 8) < 3) {
                surf.px(cupX, py + 3 - ((t >> 1) & 1), Sp.P.ASH);
            }
        }

        // Leashed dog walker (wags tail extra fast when being petted!)
        if (p.hasDog) {
            var dogX = px + (flip ? 8 : -9);
            var dogY = Math.round(p.y) - 5;
            var dFrame = p.state === "pet_dog" ? (t & 1) : ((p.walkTick >> 1) & 1);
            var dSpr = Sp.DOG_FRAMES[dFrame];
            surf.sprite(dSpr, dogX, dogY, flip);
            surf.line(px + (flip ? 5 : 1), Math.round(p.y) - 5, dogX + (flip ? 1 : 5), dogY + 2, Sp.P.ASH);
            if (p.state === "pet_dog" && (t & 2) === 0) {
                surf.px(dogX + 3, dogY - 2, Sp.P.CORE);
            }
        }
    }

    function _drawVehicle(surf, v, t) {
        var spr = v.kind === "bus" ? Sp.CITY_BUS : (v.kind === "taxi" ? Sp.CAR_TAXI : Sp.CAR_SEDAN);
        var flip = v.dir < 0;
        var vx = Math.round(v.x);
        var vy = Math.round(v.y);
        // Ground contact shadow
        surf.rect(vx + 1, vy + v.h, v.w - 2, 1, Sp.P.INK);
        // Headlight Bayer cone across asphalt
        var frontX = flip ? vx - 1 : vx + v.w;
        var coneDir = flip ? -1 : 1;
        for (var cx = 0; cx < 16; cx++) {
            var spread = 1 + Math.floor(cx / 4);
            for (var dy = -spread; dy <= spread; dy++) {
                var px = frontX + cx * coneDir;
                var py = vy + v.h - 4 + dy;
                var str = (1 - cx / 16) * (1 - Math.abs(dy) / (spread + 1));
                if (Sp.BAYER4[((py & 3) << 2) | (px & 3)] < str * 13) {
                    surf.px(px, py, cx < 5 ? Sp.P.CORE : (cx < 10 ? Sp.P.FLAME : Sp.P.CHAR3));
                }
            }
        }
        surf.sprite(spr, vx, vy, flip);
        // Blink subtle ember brake glow
        if (v.kind === "bus" && ((t >> 2) & 1)) {
            surf.px(flip ? vx + v.w - 1 : vx, vy + 7, Sp.P.EMBER);
        }
    }

    function _renderFrame() {
        if (!_ready || !_city || !_surf) return;
        // 1. Copy cached static city buffer in one typed-array blit (~0.02 ms)
        _surf.buf.set(_city.staticBuf);

        var t = _sim.tick;
        var winOv = Ev.getWindowOverride(_ev);

        // 2. Twinkling stars & distant beacons
        for (var si = 0; si < _city.stars.length; si++) {
            var st = _city.stars[si];
            if (st.twinkle && ((t + st.phase) % 19 === 0)) {
                _surf.px(st.x, st.y, Sp.P.CHAR0);
            }
        }
        for (var bi = 0; bi < _city.beacons.length; bi++) {
            var bc = _city.beacons[bi];
            var on = ((t + bc.phase) % 18) < 4;
            _surf.px(bc.x, bc.y, on ? Sp.P.EMBER : Sp.P.COAL);
            if (on) _surf.px(bc.x, bc.y - 1, Sp.P.BLOOD);
        }

        // 3. Addressable windows (+ glowing horizontal wave sweep on workspace changes!)
        var wsWaveY = -999;
        if (_sim.wsFlash) {
            var wfU = 1 - (_sim.wsFlash.timer / _sim.wsFlash.maxTimer);
            wsWaveY = _sim.wsFlash.dir > 0
                ? (_city.shopTopY - wfU * (_city.shopTopY - _city.roof1))
                : (_city.roof1 + wfU * (_city.shopTopY - _city.roof1));
        }
        for (var wi = 0; wi < _city.windows.length; wi++) {
            var wn = _city.windows[wi];
            Gen.drawWindow(_surf, wn, t, winOv);
            if (wsWaveY > -100 && Math.abs((wn.y + wn.h * 0.5) - wsWaveY) < 12) {
                _surf.rect(wn.x + 1, wn.y + 1, wn.w - 2, wn.h - 2, _sim.wsFlash.dir > 0 ? Sp.P.CORE : Sp.P.EMBER);
            }
        }

        // 4. Fire escapes & swaying laundry lines drawn OVER windows!
        Gen.drawFireEscapes(_surf, _city);
        Gen.drawLaundryLines(_surf, _city, t, _currentEvent === "rain_shower" || _currentEvent === "earthquake");

        // 5. Signs (go dead during power_cut / lock / blackout_vigil; flicker after lightning/quake!)
        var signsDead = Ev.areSignsDead(_ev, t) || (_sb && _sb.blackoutTimer > 0 && ((t % 3) === 0));
        if (_sim.wsFlash && !signsDead) {
            Gen.drawSign(_surf, _city.signs.roof, t, _sim.wsFlash.label, -1, (t & 2) ? Sp.P.HOT : Sp.P.CORE, false);
        } else {
            Gen.drawSign(_surf, _city.signs.roof, t, undefined, _sim.signFlicker, undefined, signsDead);
        }
        Gen.drawSign(_surf, _city.signs.blade, t, undefined, _city.signs.blade.flickerIdx, undefined, signsDead);
        Gen.drawSign(_surf, _city.signs.deli, t, undefined, _sim.deliFlicker, undefined, signsDead);
        Gen.drawSign(_surf, _city.signs.wash, t, undefined, -1, undefined, signsDead);
        if (_city.signs.washSub) {
            Gen.drawSign(_surf, _city.signs.washSub, t, undefined, -1, undefined, signsDead);
        }

        // Dim streetlamps + ground-floor storefronts during power_cut / lock / blackout_vigil
        if (signsDead) {
            for (var dl = 0; dl < _city.lamps.length; dl++) {
                var dlp = _city.lamps[dl];
                _surf.rect(dlp.lampX, dlp.lampY + 2, 2, 2, Sp.P.COAL);
            }
            _surf.rect(_city.bodega.x + 1, _city.bodegaAwY + 7, _city.bodega.w - 2, _city.sidewalkY - (_city.bodegaAwY + 7), Sp.P.CHAR0);
            _surf.rect(_city.laundry.x + 1, _city.shopTopY + 10, _city.laundry.w - 2, _city.sidewalkY - (_city.shopTopY + 10), Sp.P.CHAR0);
            if (_ev.active && _ev.active.id === "blackout_vigil") {
                _surf.px(_city.bodega.x + 8, _city.sidewalkY - 8, Sp.P.HOT);
                _surf.px(_city.bodega.x + 8, _city.sidewalkY - 7, Sp.P.EMBER);
            }
        }

        // Event background layer (fireworks, rooftop party, searchlight, power sweep, chimney fire)
        Ev.drawEventBack(_surf, _city, _ev, t);

        // Persistent sandbox destruction back layer (scorch, seismic cracks, craters, car wrecks)
        if (_sb) Sb.drawSandboxBack(_surf, _city, _sb, t);

        // 6. Laundromat drums (ambient spinning)
        for (var di = 0; di < _city.drums.length; di++) {
            var dr = _city.drums[di];
            _surf.rect(dr.cx - 1, dr.cy - 1, 3, 4, Sp.P.CHAR0);
            _surf.rect(dr.cx - 2, dr.cy, 5, 2, Sp.P.CHAR0);
            if (!signsDead) {
                var rot = (t + di * 3) & 3;
                var ox = (rot === 1 || rot === 2) ? 1 : 0;
                var oy = (rot >= 2) ? 1 : 0;
                _surf.px(dr.cx - 1 + ox, dr.cy + oy, di === 1 ? Sp.P.FLAME : Sp.P.ASH);
                _surf.px(dr.cx + 1 - ox, dr.cy + 1 - oy, Sp.P.BONE2);
            }
        }

        // 7. Fire-escape smoker (stays unless locked!)
        if (!_sim.locked) {
            var sm = _sim.smoker;
            _surf.sprite(Sp.PED_TYPES[1].idle, sm.x, sm.y - 12, false);
            var cigPhase = t % 20;
            var cigCol = (_sim.lighterFlash > 48) ? Sp.P.HOT : (cigPhase < 3 ? Sp.P.HOT : (cigPhase < 6 ? Sp.P.CORE : Sp.P.EMBER));
            _surf.rect(sm.x + 6, sm.y - 9, (_sim.lighterFlash > 48) ? 2 : 1, (_sim.lighterFlash > 48) ? 2 : 1, cigCol);
        }

        // 8. Bus stop commuter checking phone (lights cig on launcher reaction; leaves on lock!)
        if (!_sim.locked) {
            var bc0 = _sim.busCommuter;
            _surf.sprite(Sp.PED_TYPES[0].idle, bc0.x, bc0.y - 12, true);
            if (_sim.lighterFlash > 0) {
                _surf.rect(bc0.x - 1, bc0.y - 8, _sim.lighterFlash > 52 ? 2 : 1, _sim.lighterFlash > 52 ? 2 : 1, Sp.P.HOT);
                if (_sim.lighterFlash > 52) _surf.lightCone(bc0.x, bc0.y - 11, 2, 10, 10, Sp.P.FLAME, 0.55, true);
            } else if (bc0.phoneTick < 12) {
                _surf.px(bc0.x + 1, bc0.y - 7, Sp.P.CORE);
                _surf.px(bc0.x + 2, bc0.y - 9, Sp.P.FLAME);
            }
        }

        // 9. Pedestrians on sidewalk
        for (var pi = 0; pi < _sim.peds.length; pi++) {
            _drawPed(_surf, _sim.peds[pi], t);
        }

        // 10. Cat on ledges (ALWAYS stays even when locked!)
        var catSp = _sim.cat.jumpT >= 0 ? Sp.CAT_LEAP : ((_sim.cat.tailTick > 18) ? Sp.CAT_SIT_TAIL : Sp.CAT_SIT);
        var catX = Math.round(_sim.cat.x);
        var catY = Math.round(_sim.cat.y) - catSp.length + 1;
        _surf.sprite(catSp, catX, catY, false);
        if (_sim.locked) {
            _surf.px(catX + 2, catY + 2, Sp.P.HOT); // glowing eyes in dark lockdown!
        }

        // 11. Pigeons & sidewalk bread crumbs!
        for (var cri2 = 0; cri2 < _sim.crumbs.length; cri2++) {
            var cb = _sim.crumbs[cri2];
            _surf.px(cb.x, cb.y, (cri2 & 1) ? Sp.P.BONE : Sp.P.CORE);
        }
        for (var pgi = 0; pgi < _sim.pigeons.length; pgi++) {
            var pg = _sim.pigeons[pgi];
            var pgSp = pg.fly ? Sp.PIGEON_FLY[(t >> 1) & 1] : (pg.peck > 22 ? Sp.PIGEON_PECK : Sp.PIGEON_IDLE);
            var pgx = Math.round(pg.x);
            var pgy = Math.round(pg.y) - pgSp.length + 1;
            _surf.sprite(pgSp, pgx, pgy, pg.dir < 0);
            if (pg.happy > 0 && (t % 6) < 2) {
                _surf.px(pgx + 2, pgy - 2, Sp.P.CORE);
            }
        }

        // 12. Dumpster fire (if lit)
        if (_sim.dumpsterFire > 0) {
            var d = _city.dumpster;
            _surf.drawFire(d.x + 7, d.y + 1, 12, 16, t, 1.0);
        }

        // 13. Steam & smoke wisps
        for (var sti = 0; sti < _sim.steam.length; sti++) {
            var sp = _sim.steam[sti];
            var u = sp.age / sp.life;
            var sCol = u < 0.35 ? Sp.P.BONE2 : (u < 0.7 ? Sp.P.ASH : Sp.P.SMOKE);
            var sx = Math.round(sp.x);
            var sy = Math.round(sp.y);
            _surf.px(sx, sy, sCol);
            if (u > 0.2 && u < 0.75) _surf.px(sx + 1, sy, Sp.P.SMOKE);
        }

        // 14. Street vehicles
        for (var vi = 0; vi < _sim.vehicles.length; vi++) {
            _drawVehicle(_surf, _sim.vehicles[vi], t);
        }

        // 15. Event foreground layer (rain, hose crew, couch, ambulance, queue, busker, etc.)
        Ev.drawEventFront(_surf, _city, _ev, t);

        // 16. Sandbox foreground layer (fires, meteors, bolts, blasts, debris, reticle)
        if (_sb) Sb.drawSandboxFront(_surf, _city, _sb, t, root.activeTool, root._hoverX, root._hoverY, root._hoverInside);

        // Push dynamic diff to Canvas
        canvas.requestPaint();
    }

    onArtWChanged: _initCity()
    onArtHChanged: _initCity()
    onSeedChanged: _initCity()
    Component.onCompleted: _initCity()

    // Background fill matching night sky
    Rectangle {
        anchors.fill: parent
        color: Pyro.ink
    }

    // Cached static skyline layer (drawn once per resize / seed change)
    Canvas {
        id: staticCanvas
        width: root.artW
        height: root.artH
        x: root._shakeX * root.px
        y: root._shakeY * root.px
        renderTarget: Canvas.Image
        renderStrategy: Canvas.Immediate
        smooth: false
        antialiasing: false
        transformOrigin: Item.TopLeft
        scale: root.px

        onPaint: {
            if (!root._ready || !root._city) return;
            var ctx = getContext("2d");
            ctx.imageSmoothingEnabled = false;
            ctx.fillStyle = root._hexPal[0];
            ctx.fillRect(0, 0, root._city.w, root._city.h);
            root._flushRLE(ctx, root._city.staticBuf, null, root._city.w, root._city.h, root._colToHex);
            root._staticDirty = false;
        }
    }

    // Dynamic overlay layer (only pixels differing from staticBuf, transparent elsewhere)
    Canvas {
        id: canvas
        width: root.artW
        height: root.artH
        x: root._shakeX * root.px
        y: root._shakeY * root.px
        renderTarget: Canvas.Image
        renderStrategy: Canvas.Immediate
        smooth: false
        antialiasing: false
        transformOrigin: Item.TopLeft
        scale: root.px

        onPaint: {
            if (!root._ready || !root._surf || !root._city) return;
            var ctx = getContext("2d");
            ctx.imageSmoothingEnabled = false;
            ctx.clearRect(0, 0, root._surf.w, root._surf.h);
            root._flushRLE(ctx, root._surf.buf, root._city.staticBuf, root._surf.w, root._surf.h, root._colToHex);
        }
    }

    Timer {
        id: tickTimer
        interval: 83 // ~12 fps stepped animation
        repeat: true
        running: root.running && root.visible && !root.reducedMotion && root._ready
        onTriggered: root._step()
    }

    MouseArea {
        id: inputArea
        anchors.fill: parent
        hoverEnabled: true
        acceptedButtons: Qt.LeftButton | Qt.RightButton
        cursorShape: root.activeTool !== "poke"
            ? Qt.CrossCursor
            : (root._sim && root._sim.cursorOver ? Qt.PointingHandCursor : Qt.ArrowCursor)

        onPressed: function(mouse) {
            if (!root._ready || !root._city) return;
            var ax = Math.floor(mouse.x / root.px);
            var ay = Math.floor(mouse.y / root.px);
            root._hoverX = ax;
            root._hoverY = ay;
            root._hoverInside = true;
            if (mouse.button === Qt.RightButton) {
                if (root.activeTool !== "poke") {
                    root.activeTool = "poke";
                    root._renderFrame();
                }
                return;
            }
            if (root.activeTool === "poke") {
                root._handleClick(ax, ay);
            } else {
                root._lastDragX = ax;
                root._lastDragY = ay;
                root.useTool(root.activeTool, ax, ay);
            }
        }
        onPositionChanged: function(mouse) {
            if (!root._ready || !root._city) return;
            var ax = Math.floor(mouse.x / root.px);
            var ay = Math.floor(mouse.y / root.px);
            root._hoverX = ax;
            root._hoverY = ay;
            root._hoverInside = true;
            if (root.activeTool === "poke") {
                var hit = Gen.hitTest(root._city, root._sim, ax, ay);
                root._sim.cursorOver = (hit.kind !== "none" && hit.kind !== "sky");
            } else if ((mouse.buttons & Qt.LeftButton) && root.activeTool === "fire") {
                var dx = ax - root._lastDragX;
                var dy = ay - root._lastDragY;
                if (dx * dx + dy * dy >= 9 && root._sb && root._sim) {
                    root._lastDragX = ax;
                    root._lastDragY = ay;
                    Sb.applyTool(root._sb, root._city, root._sim, "fire", ax, ay, true);
                    root._syncSandboxStats();
                    root._renderFrame();
                }
            } else if (root.reducedMotion) {
                root._renderFrame();
            }
        }
        onExited: {
            root._hoverInside = false;
            if (root._sim) root._sim.cursorOver = false;
            if (root.activeTool !== "poke" && root._ready) root._renderFrame();
        }
    }
}
