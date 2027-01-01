/* SPDX-License-Identifier: GPL-3.0-only */
import QtQuick
import QtQuick3D
import "../theme"
import "Lowpoly.js" as LP

// Low-poly PS2 wooden matchstick (~68 triangles) pulled out of the Matchbox
// during Control Center menu navigation. Shaft runs along +Y from 0 to `length`.
Node {
    id: stick

    property real lit: 0              // 0 = unlit red tip, 1 = glowing blazing head
    property real heat: 0.5           // flicker modulation 0..1
    property real length: 92
    property Material ink: InkMaterial {}
    property vector3d lightPos: Qt.vector3d(0, 100, 30)
    property real lightPower: 0.9
    readonly property Node tip: tipAnchor

    Ps2Material {
        id: mat
        lightPos: stick.lightPos
        lightPower: stick.lightPower
        lightRange: 260
        ambient: 0.34
        keyPower: 0.72
    }

    Ps2Material {
        id: headMat
        lightPos: stick.lightPos
        lightPower: stick.lightPower
        lightRange: 240
        emissive: stick.lit > 0.6 ? Pyro.core : (stick.lit > 0.25 ? Pyro.ember : Pyro.blood)
        glow: stick.lit * (0.75 + 0.35 * stick.heat)
    }

    function buildShaft() {
        var b = new LP.Builder(97);
        var bone = Pyro.bone.toString();
        var bone2 = Pyro.bone2.toString();
        var ash = Pyro.ash.toString();
        var coal = Pyro.coal.toString();
        var c3 = Pyro.char3.toString();
        var len = stick.length;
        // Clean wooden square-chamfered shaft
        var prof = LP.chamferRect(5.6, 5.6, 1.1);
        b.prism(prof, 0, len - 18, {
            sides: [bone2, ash, bone, bone2, ash, c3, bone2, bone],
            bottom: ash,
            top: null
        });
        // Charred dark collar below the lit head
        b.prism(prof, len - 18, len - 8, {
            side: coal,
            top: null,
            bottom: null
        });
        return b;
    }

    function buildHead() {
        var b = new LP.Builder(101);
        var hCol = stick.lit > 0.5 ? Pyro.coal.toString() : Pyro.blood.toString();
        var hHi = stick.lit > 0.5 ? Pyro.flame.toString() : Pyro.ember.toString();
        var prof0 = LP.chamferRect(6.2, 6.2, 1.4);
        var prof1 = LP.chamferRect(9.2, 9.2, 2.2);
        var prof2 = LP.chamferRect(6.6, 6.6, 1.8);
        var y0 = stick.length - 9;
        var ring0 = prof0.map(function(p) { return [p[0], y0, p[1]]; });
        var ring1 = prof1.map(function(p) { return [p[0], y0 + 6.5, p[1]]; });
        var ring2 = prof2.map(function(p) { return [p[0], y0 + 13.5, p[1]]; });
        var ref = [0, y0 + 6.5, 0];
        for (var i = 0; i < ring0.length; i++) {
            var k = (i + 1) % ring0.length;
            b.quad(ring0[i], ring0[k], ring1[k], ring1[i], hCol, ref);
            b.quad(ring1[i], ring1[k], ring2[k], ring2[i], hHi, ref);
        }
        b.cap(ring2, hHi, ref);
        b.cap(ring0, hCol, ref);
        return b;
    }

    PropPart {
        mesh: stick.buildShaft()
        material: mat
        inkMaterial: stick.ink
    }

    PropPart {
        mesh: stick.buildHead()
        material: headMat
        inkMaterial: stick.ink
    }

    Node {
        id: tipAnchor
        position: Qt.vector3d(0, stick.length + 5, 0)
    }
}
