/* SPDX-License-Identifier: GPL-3.0-only */
import QtQuick
import QtQuick3D
import "../theme"
import "Lowpoly.js" as LP

// Chunky low-poly PS2 octagonal ceramic ashtray (~116 triangles) for the 2 a.m.
// desk overview. Features a recessed ash bowl, four corner lip notches, and a
// small heap of ash + butt stub inside. Strict 15-colour Pyro palette.
Node {
    id: tray

    property Material ink: InkMaterial {}
    property vector3d lightPos: Qt.vector3d(-40, 45, 20)
    property real lightPower: 0.9

    Ps2Material {
        id: mat
        lightPos: tray.lightPos
        lightPower: tray.lightPower
        lightRange: 260
        ambient: 0.30
        keyPower: 0.72
    }

    function buildTray() {
        var b = new LP.Builder(71);
        var outer = LP.chamferRect(58, 58, 14);
        var base = LP.chamferRect(52, 52, 12);
        var rimW = 8;
        var sm = Pyro.smoke.toString(), c3 = Pyro.char3.toString(), c1 = Pyro.char1.toString();
        var b2 = Pyro.bone2.toString(), ash = Pyro.ash.toString(), ink = Pyro.ink.toString();
        var c0 = Pyro.char0.toString(), coal = Pyro.coal.toString();
        // Heavy tapered octagonal ceramic body — bright ash/smoke rim bevels so octagon pops off char floor
        var ring0 = base.map(function(p) { return [p[0], 0, p[1]]; });
        var ring1 = outer.map(function(p) { return [p[0], 11, p[1]]; });
        var ref = [0, 5.5, 0];
        for (var i = 0; i < outer.length; i++) {
            var k = (i + 1) % outer.length;
            b.quad(ring0[i], ring0[k], ring1[k], ring1[i], i % 2 === 0 ? sm : c3, ref);
        }
        b.cap(ring0, c1, ref);

        // Thick bright-rimmed octagonal walls with 4 cigarette rest gaps
        var half = 29;
        var inner = half - rimW;
        b.box(-half + 10, 11, -half, half - 10, 15.0, -inner, { side: sm, top: b2 });
        b.box(-half + 10, 11, inner, half - 10, 15.0, half, { side: sm, top: b2 });
        b.box(-half, 11, -half + 10, -inner, 15.0, half - 10, { side: c3, top: ash });
        b.box(inner, 11, -half + 10, half, 15.0, half - 10, { side: c3, top: ash });

        // Recessed dark bowl floor + subtle ash heap + snuffed butt
        b.box(-inner, 5, -inner, inner, 6.2, inner, { side: ink, top: c0 });
        b.box(-7, 6.2, -5, 6, 7.6, 7, { side: c3, top: sm });
        b.box(-3, 7.6, -2, 4, 8.6, 3, { side: sm, top: ash });
        b.cylX(-11, 1, 2.2, 6, { side: b2, start: sm, end: coal }, [2, 8.4, -8]);
        return b;
    }

    PropPart {
        mesh: tray.buildTray()
        material: mat
        inkMaterial: tray.ink
    }
}
