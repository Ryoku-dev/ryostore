/* SPDX-License-Identifier: GPL-3.0-only */
import QtQuick
import QtQuick3D
import "../theme"
import "Lowpoly.js" as LP

// A blood-red enamel flip-top lighter, ~200 triangles. Local origin is the
// centre of the base; +Y up, the lid hinges on the +X side about the Z axis.
// `lid` 0 = shut, 1 = flipped open. `wheel` is the flint wheel's angle.
Node {
    id: lighter

    property real lid: 0
    property real wheel: 0
    property real flame: 0            // 0..1, how lit (drives the light)
    property Material ink: InkMaterial {}
    readonly property Node wick: wickAnchor
    readonly property alias material: mat

    readonly property real bw: 38
    readonly property real bd: 13
    readonly property real bh: 38
    readonly property real lh: 21

    readonly property string enamel: Pyro.blood.toString()
    readonly property string enamelDark: Qt.darker(Pyro.blood, 1.45).toString()
    readonly property string steel: Pyro.ash.toString()
    readonly property string steelDark: Pyro.smoke.toString()
    readonly property string bone: Pyro.bone2.toString()
    readonly property string ink0: Pyro.ink.toString()

    Ps2Material {
        id: mat
        lightPos: lighter.mapPositionToScene(Qt.vector3d(-4, lighter.bh + 30, 0))
        lightPower: 1.25 * lighter.flame
        lightRange: 220
        ambient: 0.34
        keyPower: 0.78
    }

    function buildBody() {
        var b = new LP.Builder(11);
        var prof = LP.chamferRect(bw, bd, 3.2);
        var foot = LP.chamferRect(bw - 1.6, bd - 1.4, 2.8);
        b.prism(foot, 0, 2.0, { side: enamelDark, bottom: ink0 });
        b.prism(prof, 2.0, bh - 1.2, { side: enamel, top: null });
        // crisp seam lip along top of casing
        b.prism(prof, bh - 1.2, bh, { side: enamelDark, top: steelDark });
        // emblem: a bone diamond with an ink hairline and blood flame cut into it, front face
        var z = bd / 2 + 0.08, cx = 0, cy = bh * 0.49, inner = [0, bh / 2, 0];
        b.quad([cx, cy + 8.0, z], [cx + 6.8, cy, z], [cx, cy - 8.0, z], [cx - 6.8, cy, z], ink0, inner);
        b.quad([cx, cy + 6.9, z + 0.03], [cx + 5.7, cy, z + 0.03], [cx, cy - 6.9, z + 0.03], [cx - 5.7, cy, z + 0.03], bone, inner);
        b.tri([cx - 2.1, cy - 3.4, z + 0.06], [cx + 2.1, cy - 3.4, z + 0.06], [cx + 0.6, cy + 4.4, z + 0.06], enamel, inner);
        b.tri([cx - 2.1, cy - 3.4, z + 0.06], [cx + 0.6, cy + 4.4, z + 0.06], [cx - 1.5, cy + 1.1, z + 0.06], enamel, inner);
        return b;
    }

    function buildInsert() {
        var b = new LP.Builder(23);
        // chimney: a steel box, front and back perforated with ink holes
        var x0 = -14, x1 = 8, z0 = -5, z1 = 5, y0 = bh, y1 = bh + 15;
        b.box(x0, y0, z0, x1, y1, z1, { side: steel, top: null });
        b.box(x0 + 1.2, y1 - 0.4, z0 + 1.2, x1 - 1.2, y1 - 0.1, z1 - 1.2, { side: steelDark, top: ink0 });
        for (var r = 0; r < 2; r++) {
            for (var c = 0; c < 4; c++) {
                var hx = x0 + 3 + c * 5, hy = y0 + 5 + r * 5;
                var mid = [(x0 + x1) / 2, (y0 + y1) / 2, 0];
                b.quad([hx, hy, z1 + 0.05], [hx + 2.4, hy, z1 + 0.05], [hx + 2.4, hy + 2.4, z1 + 0.05], [hx, hy + 2.4, z1 + 0.05], ink0, mid);
                b.quad([hx, hy, z0 - 0.05], [hx, hy + 2.4, z0 - 0.05], [hx + 2.4, hy + 2.4, z0 - 0.05], [hx + 2.4, hy, z0 - 0.05], ink0, mid);
            }
        }
        // cam spring arm and rivet plate on the right
        b.box(x1, y0, -1.6, x1 + 6.5, y0 + 7.5, 1.6, { side: steelDark, top: steel });
        b.box(x1 + 5.5, y0 + 5.5, -1.2, x1 + 9.2, y0 + 8.6, 1.2, { side: steel, top: bone });
        // charred braided wick
        b.box(-6, y1 - 2, -1.4, -3.2, y1 + 2.2, 1.4, { side: Pyro.char3.toString(), top: ink0 });
        return b;
    }

    function buildWheel() {
        var b = new LP.Builder(31);
        // Alternating knurled steel/dark teeth so spinning 540 deg visibly flashes
        b.cylZ(-3.2, 3.2, 4.2, 8, {
            sides: [steel, steelDark, steel, steelDark, steel, steelDark, steel, steelDark],
            start: steel,
            end: steel
        });
        b.cylZ(-4.2, 4.2, 1.4, 6, { side: steel, start: steelDark, end: steelDark });
        return b;
    }

    function buildLid() {
        // lid profile hangs left of its hinge at x = 0
        var b = new LP.Builder(41);
        var prof = LP.chamferRectRight(bw, bd, 3.2);
        b.prism(prof, 0, 1.2, { side: enamelDark, bottom: ink0 });
        b.prism(prof, 1.2, lh - 2.6, { side: enamel, bottom: null });
        // domed top: a smaller chamfered cap
        var top = LP.chamferRectRight(bw - 2.4, bd - 2.4, 3).map(function(p) { return [p[0] - 1.2, p[1]]; });
        var ring0 = prof.map(function(p) { return [p[0], lh - 2.6, p[1]]; });
        var ring1 = top.map(function(p) { return [p[0], lh, p[1]]; });
        var ref = [-bw / 2, lh / 2, 0];
        for (var i = 0; i < prof.length; i++) {
            var k = (i + 1) % prof.length;
            b.quad(ring0[i], ring0[k], ring1[k], ring1[i], enamel, ref);
        }
        b.cap(ring1, enamel, ref);
        return b;
    }

    function buildHinge() {
        var b = new LP.Builder(53);
        b.cylZ(-4.5, 4.5, 2.0, 6, { side: steel, start: steelDark, end: steelDark });
        return b;
    }

    PropPart { mesh: lighter.buildBody(); material: mat; inkMaterial: lighter.ink }
    PropPart { mesh: lighter.buildInsert(); material: mat; inkMaterial: lighter.ink }

    PropPart {
        position: Qt.vector3d(3.4, lighter.bh + 13.8, 0)
        eulerRotation.z: lighter.wheel
        mesh: lighter.buildWheel(); material: mat; inkMaterial: lighter.ink
    }

    PropPart {
        position: Qt.vector3d(lighter.bw / 2 + 1.2, lighter.bh + 0.3, 0)
        mesh: lighter.buildHinge(); material: mat; inkMaterial: lighter.ink
    }

    Node {
        id: lidPivot
        position: Qt.vector3d(lighter.bw / 2, lighter.bh + 0.3, 0)
        eulerRotation.z: -158 * lighter.lid
        PropPart { mesh: lighter.buildLid(); material: mat; inkMaterial: lighter.ink }
    }

    Node {
        id: wickAnchor
        position: Qt.vector3d(-4.6, lighter.bh + 17.5, 0)
    }
}
