/* SPDX-License-Identifier: GPL-3.0-only */
import QtQuick
import QtQuick3D
import "../theme"
import "Lowpoly.js" as LP

// Low-poly PS2 matchbox (~180 triangles) for the Pyromaniac Control Center.
// Local origin is the box centre; +Y is the direction the inner drawer slides
// out and matches emerge from. Strictly follows reactive Pyro.* palette tokens.
Node {
    id: box

    property real drawerOpen: 0       // 0 = shut, 1 = slid open revealing matches
    property real flame: 0            // 0..1 warm point light from the pulled-out match
    property int highlightSlot: -1    // 0..5 match slot nudged slightly up on hover
    property int pulledSlot: -1       // 0..5 match slot hidden because it's pulled out
    property vector3d lightPos: Qt.vector3d(0, 90, 40)
    property Material ink: InkMaterial {}
    readonly property alias material: mat

    readonly property real bw: 54
    readonly property real bh: 74
    readonly property real bd: 24
    readonly property real slideDist: 28

    Ps2Material {
        id: mat
        lightPos: box.lightPos
        lightPower: 1.35 * box.flame
        lightRange: 280
        ambient: 0.36
        keyPower: 0.80
    }

    function buildSleeve() {
        var b = new LP.Builder(61);
        var w = box.bw * 0.5, h = box.bh * 0.5, d = box.bd * 0.5;
        var labelCol = Pyro.blood.toString();
        var labelDark = Qt.darker(Pyro.blood, 1.45).toString();
        var bone = Pyro.bone2.toString();
        var boneHi = Pyro.bone.toString();
        var ink0 = Pyro.ink.toString();
        var coal = Pyro.coal.toString();
        var ember = Pyro.ember.toString();
        var flame = Pyro.flame.toString();
        var c3 = Pyro.char3.toString();
        var c2 = Pyro.char2.toString();

        // Outer hollow-looking sleeve walls (top left open for sliding drawer)
        var t = 2.6;
        // Back wall
        b.box(-w, -h, -d, w, h, -d + t, { side: labelDark, top: c3, bottom: ink0 });
        // Front wall
        b.box(-w, -h, d - t, w, h, d, { side: labelCol, top: c3, bottom: ink0 });
        // Left wall
        b.box(-w, -h, -d + t, -w + t, h, d - t, { side: labelDark, top: c3, bottom: ink0 });
        // Right striker wall (alternating rough striker blocks on the +X face)
        b.box(w - t, -h, -d + t, w, h, d - t, { side: c2, top: c3, bottom: ink0 });
        for (var s = 0; s < 6; s++) {
            var sy0 = -h + 4 + s * 11;
            var sy1 = sy0 + 7;
            b.box(w, sy0, -d + 3, w + 0.7, sy1, d - 3, {
                side: (s % 2 === 0) ? coal : c3,
                top: (s % 2 === 0) ? ember : c2,
                bottom: ink0
            });
        }
        // Bottom cap
        b.box(-w + t, -h, -d + t, w - t, -h + 2.5, d - t, { side: ink0, bottom: ink0, top: c2 });

        // Front label graphic: bone placard + ink frame + diamond flame emblem
        var fz = d + 0.14;
        var inner = [0, 0, 0];
        b.quad([-19, -24, fz], [19, -24, fz], [19, 24, fz], [-19, 24, fz], ink0, inner);
        b.quad([-16.5, -21.5, fz + 0.06], [16.5, -21.5, fz + 0.06], [16.5, 21.5, fz + 0.06], [-16.5, 21.5, fz + 0.06], bone, inner);
        // Inner top/bottom ink rule bars on label
        b.quad([-13, 15, fz + 0.12], [13, 15, fz + 0.12], [13, 17, fz + 0.12], [-13, 17, fz + 0.12], ink0, inner);
        b.quad([-13, -17, fz + 0.12], [13, -17, fz + 0.12], [13, -15, fz + 0.12], [-13, -15, fz + 0.12], ink0, inner);
        // Stylized low-poly flame emblem in centre of label
        b.tri([-7, -7, fz + 0.14], [7, -7, fz + 0.14], [1, 10, fz + 0.14], ember, inner);
        b.tri([-7, -7, fz + 0.14], [1, 10, fz + 0.14], [-5, 3, fz + 0.14], labelCol, inner);
        b.tri([-3, -5, fz + 0.20], [3, -5, fz + 0.20], [0.5, 4.5, fz + 0.20], flame, inner);
        // Tiny crossed match-head accent at bottom of label
        b.quad([-3, -12, fz + 0.18], [3, -12, fz + 0.18], [3, -9.5, fz + 0.18], [-3, -9.5, fz + 0.18], boneHi, inner);

        return b;
    }

    function buildDrawer() {
        var b = new LP.Builder(67);
        var w = box.bw * 0.5 - 3.2;
        var h = box.bh * 0.5 - 2.0;
        var d = box.bd * 0.5 - 3.2;
        var wood = Pyro.bone2.toString();
        var woodDark = Pyro.ash.toString();
        var ink0 = Pyro.ink.toString();
        var c1 = Pyro.char1.toString();
        var t = 2.0;

        // Drawer front/back/sides + recessed dark bed
        b.box(-w, -h, -d, w, h, -d + t, { side: woodDark, top: wood });
        b.box(-w, -h, d - t, w, h, d, { side: wood, top: wood });
        b.box(-w, -h, -d + t, -w + t, h, d - t, { side: woodDark, top: wood });
        b.box(w - t, -h, -d + t, w, h, d - t, { side: woodDark, top: wood });
        b.box(-w + t, -h, -d + t, w - t, h - 14, d - t, { side: c1, top: ink0 });
        return b;
    }

    function buildMatchHead(slotIdx) {
        var b = new LP.Builder(80 + slotIdx * 7);
        var cols = [
            Pyro.ember.toString(),
            Pyro.flame.toString(),
            Pyro.blood.toString(),
            Pyro.core.toString(),
            Pyro.ember.toString(),
            Pyro.blood.toString()
        ];
        var wood = Pyro.bone2.toString();
        var woodDark = Pyro.ash.toString();
        var headCol = cols[slotIdx % cols.length];
        var prof = LP.chamferRect(4.4, 4.4, 1.0);
        // Short visible upper wooden shaft inside the open tray
        b.box(-1.5, -18, -1.5, 1.5, 4, 1.5, { side: wood, top: woodDark });
        // Chunky bulbous match head peeking cleanly above the tray lip
        b.prism(prof, 4, 12, { side: headCol, top: Pyro.flame.toString(), bottom: Pyro.coal.toString() });
        return b;
    }

    // Outer sleeve
    PropPart {
        mesh: box.buildSleeve()
        material: mat
        inkMaterial: box.ink
    }

    // Sliding inner tray + packed row of 6 match heads
    Node {
        id: drawerNode
        position.y: box.drawerOpen * box.slideDist

        PropPart {
            mesh: box.buildDrawer()
            material: mat
            inkMaterial: box.ink
        }

        Repeater3D {
            model: 6
            delegate: Node {
                id: slotNode
                required property int index
                visible: slotNode.index !== box.pulledSlot
                readonly property real xOff: -15.5 + slotNode.index * 6.2
                readonly property real nudgeY: (slotNode.index === box.highlightSlot) ? 7.0 : 0.0
                position: Qt.vector3d(slotNode.xOff, box.bh * 0.5 - 10 + slotNode.nudgeY, (slotNode.index % 2 === 0) ? 2.2 : -2.2)

                PropPart {
                    mesh: box.buildMatchHead(slotNode.index)
                    material: mat
                    inkMaterial: box.ink
                }
            }
        }
    }
}
