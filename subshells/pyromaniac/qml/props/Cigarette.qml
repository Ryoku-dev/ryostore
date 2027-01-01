/* SPDX-License-Identifier: GPL-3.0-only */
import QtQuick
import QtQuick3D
import "../theme"
import "Lowpoly.js" as LP

// A seven-sided cigarette along +X, filter at x = 0, tip at x = length.
// `burn` 0..1 lights the tip (emissive ember -> core) and grows a short ash.
Node {
    id: cig

    property real burn: 0
    property real heat: 0             // flicker on top of burn, 0..1
    property real puff: 0             // 0..1 keystroke drag flare
    property Material ink: InkMaterial {}
    property vector3d lightPos: Qt.vector3d(90, -30, 30)
    property real lightPower: 0
    readonly property real length: 86
    readonly property real radius: 4.2
    readonly property Node tip: tipAnchor

    Ps2Material {
        id: mat
        lightPos: cig.lightPos
        lightPower: cig.lightPower
        lightRange: 200
        keyPower: 0.6
    }

    Ps2Material {
        id: tipMat
        lightPos: cig.lightPos
        lightPower: cig.lightPower
        lightRange: 200
        emissive: cig.puff > 0.35 ? Pyro.hot : (cig.burn > 0.55 ? Pyro.core : Pyro.ember)
        glow: Math.min(1.35, Math.min(1, cig.burn * 1.4) * (0.7 + 0.3 * cig.heat) + cig.puff * 0.6)
    }

    function buildBody() {
        var b = new LP.Builder(7);
        var r = cig.radius, s = 7;
        var b2 = Pyro.bone2.toString(), ash = Pyro.ash.toString(), c3 = Pyro.char3.toString();
        var blood = Pyro.blood.toString(), ink = Pyro.ink.toString(), bone = Pyro.bone.toString(), coal = Pyro.coal.toString();
        // Warm bone2/char3 cork filter strictly within the active 15-colour palette
        b.cylX(0, 23.6, r, s, {
            sides: [b2, ash, b2, b2, c3, b2, ash],
            start: ash
        });
        // Bold blood + ink band separating filter and paper
        b.cylX(23.6, 25.4, r + 0.12, s, { side: blood });
        b.cylX(25.4, 26.2, r + 0.08, s, { side: ink });
        // Crisp bone paper tube
        b.cylX(26.2, cig.length - 6.2, r, s, { side: bone });
        // Charred coal paper collar right behind the glowing cherry
        b.cylX(cig.length - 6.2, cig.length - 4.0, r - 0.05, s, { side: coal });
        return b;
    }

    function buildTip() {
        var b = new LP.Builder(9);
        b.cylX(0, 4.2, [cig.radius, cig.radius - 0.3], 7, { side: Pyro.char3.toString(), end: Pyro.char2.toString() });
        return b;
    }

    function buildAsh() {
        var b = new LP.Builder(13);
        var sm = Pyro.smoke.toString(), ash = Pyro.ash.toString(), c3 = Pyro.char3.toString(), b2 = Pyro.bone2.toString();
        b.cylX(0, 3.5, [cig.radius - 0.25, cig.radius - 0.7], 7, {
            sides: [sm, ash, c3, sm, ash, sm, c3]
        });
        b.cylX(3.5, 6.8, [cig.radius - 0.7, cig.radius - 1.5], 7, { side: ash, end: b2 });
        return b;
    }

    PropPart { mesh: cig.buildBody(); material: mat; inkMaterial: cig.ink }

    PropPart {
        x: cig.length - 4
        mesh: cig.buildTip(); material: tipMat; inkMaterial: cig.ink
    }

    PropPart {
        x: cig.length - 4 + 4 * (1 - Math.max(0, cig.burn - 0.6) / 0.4)
        visible: cig.burn > 0.6
        scale.x: Math.max(0.01, (cig.burn - 0.6) / 0.4)
        mesh: cig.buildAsh(); material: mat; inkMaterial: cig.ink
    }

    Node {
        id: tipAnchor
        x: cig.length + (cig.burn > 0.6 ? 6 * (cig.burn - 0.6) / 0.4 : 0)
    }
}
