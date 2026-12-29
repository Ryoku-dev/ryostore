import QtQuick

// The Tacet playhead of sunet-waveform-reference.html: light only, added to
// what is under it (tacet_light.frag): a bloom, an anamorphic flare, a
// pillar, four turning rays, a soft core, rings and twinkling motes. The
// owner sets the place and the bands each frame and calls ring() and
// mote(); a ring or a mote is sent once, when it is born, and the shader
// moves and fades it on `now`.
ShaderEffect {
    id: root

    // The reference's px in ours.
    property real k: 1
    property real head: 0
    property real cy: height / 2
    property real br: 0
    property real bass: 0
    property real mid: 0
    property real treb: 0
    property real rms: 0
    property real flash: 0
    // The light's clock and the playing clock (still in a pause), seconds.
    property real now: 0
    property real tt: 0

    readonly property vector2d size: Qt.vector2d(root.width, root.height)
    property var ringBorn: new Array(8).fill(-10)
    property var moteBorn: new Array(64).fill(-10)

    function oldest(list) {
        let i = 0;
        for (let j = 1; j < list.length; j++)
            if (list[j] < list[i])
                i = j;
        return i;
    }
    // A ring at the playhead: big for a click or a seek, else a beat's.
    function ring(big) {
        const i = root.oldest(root.ringBorn);
        root.ringBorn[i] = root.now;
        root["r" + i] = Qt.vector4d(root.now, big ? 1 : 0, 0, 0);
    }
    // A mote born at (x, y), moving at (vx, vy) px a second.
    function mote(x, y, vx, vy, size, twinkle) {
        const i = root.oldest(root.moteBorn);
        root.moteBorn[i] = root.now;
        root["m" + i] = Qt.vector4d(x, y, vx, vy);
        root["n" + i] = Qt.vector4d(root.now, size, twinkle, 0);
    }

    property vector4d r0: Qt.vector4d(-10, 0, 0, 0)
    property vector4d r1: Qt.vector4d(-10, 0, 0, 0)
    property vector4d r2: Qt.vector4d(-10, 0, 0, 0)
    property vector4d r3: Qt.vector4d(-10, 0, 0, 0)
    property vector4d r4: Qt.vector4d(-10, 0, 0, 0)
    property vector4d r5: Qt.vector4d(-10, 0, 0, 0)
    property vector4d r6: Qt.vector4d(-10, 0, 0, 0)
    property vector4d r7: Qt.vector4d(-10, 0, 0, 0)
    property vector4d m0
    property vector4d m1
    property vector4d m2
    property vector4d m3
    property vector4d m4
    property vector4d m5
    property vector4d m6
    property vector4d m7
    property vector4d m8
    property vector4d m9
    property vector4d m10
    property vector4d m11
    property vector4d m12
    property vector4d m13
    property vector4d m14
    property vector4d m15
    property vector4d m16
    property vector4d m17
    property vector4d m18
    property vector4d m19
    property vector4d m20
    property vector4d m21
    property vector4d m22
    property vector4d m23
    property vector4d m24
    property vector4d m25
    property vector4d m26
    property vector4d m27
    property vector4d m28
    property vector4d m29
    property vector4d m30
    property vector4d m31
    property vector4d m32
    property vector4d m33
    property vector4d m34
    property vector4d m35
    property vector4d m36
    property vector4d m37
    property vector4d m38
    property vector4d m39
    property vector4d m40
    property vector4d m41
    property vector4d m42
    property vector4d m43
    property vector4d m44
    property vector4d m45
    property vector4d m46
    property vector4d m47
    property vector4d m48
    property vector4d m49
    property vector4d m50
    property vector4d m51
    property vector4d m52
    property vector4d m53
    property vector4d m54
    property vector4d m55
    property vector4d m56
    property vector4d m57
    property vector4d m58
    property vector4d m59
    property vector4d m60
    property vector4d m61
    property vector4d m62
    property vector4d m63
    property vector4d n0: Qt.vector4d(-10, 0, 0, 0)
    property vector4d n1: Qt.vector4d(-10, 0, 0, 0)
    property vector4d n2: Qt.vector4d(-10, 0, 0, 0)
    property vector4d n3: Qt.vector4d(-10, 0, 0, 0)
    property vector4d n4: Qt.vector4d(-10, 0, 0, 0)
    property vector4d n5: Qt.vector4d(-10, 0, 0, 0)
    property vector4d n6: Qt.vector4d(-10, 0, 0, 0)
    property vector4d n7: Qt.vector4d(-10, 0, 0, 0)
    property vector4d n8: Qt.vector4d(-10, 0, 0, 0)
    property vector4d n9: Qt.vector4d(-10, 0, 0, 0)
    property vector4d n10: Qt.vector4d(-10, 0, 0, 0)
    property vector4d n11: Qt.vector4d(-10, 0, 0, 0)
    property vector4d n12: Qt.vector4d(-10, 0, 0, 0)
    property vector4d n13: Qt.vector4d(-10, 0, 0, 0)
    property vector4d n14: Qt.vector4d(-10, 0, 0, 0)
    property vector4d n15: Qt.vector4d(-10, 0, 0, 0)
    property vector4d n16: Qt.vector4d(-10, 0, 0, 0)
    property vector4d n17: Qt.vector4d(-10, 0, 0, 0)
    property vector4d n18: Qt.vector4d(-10, 0, 0, 0)
    property vector4d n19: Qt.vector4d(-10, 0, 0, 0)
    property vector4d n20: Qt.vector4d(-10, 0, 0, 0)
    property vector4d n21: Qt.vector4d(-10, 0, 0, 0)
    property vector4d n22: Qt.vector4d(-10, 0, 0, 0)
    property vector4d n23: Qt.vector4d(-10, 0, 0, 0)
    property vector4d n24: Qt.vector4d(-10, 0, 0, 0)
    property vector4d n25: Qt.vector4d(-10, 0, 0, 0)
    property vector4d n26: Qt.vector4d(-10, 0, 0, 0)
    property vector4d n27: Qt.vector4d(-10, 0, 0, 0)
    property vector4d n28: Qt.vector4d(-10, 0, 0, 0)
    property vector4d n29: Qt.vector4d(-10, 0, 0, 0)
    property vector4d n30: Qt.vector4d(-10, 0, 0, 0)
    property vector4d n31: Qt.vector4d(-10, 0, 0, 0)
    property vector4d n32: Qt.vector4d(-10, 0, 0, 0)
    property vector4d n33: Qt.vector4d(-10, 0, 0, 0)
    property vector4d n34: Qt.vector4d(-10, 0, 0, 0)
    property vector4d n35: Qt.vector4d(-10, 0, 0, 0)
    property vector4d n36: Qt.vector4d(-10, 0, 0, 0)
    property vector4d n37: Qt.vector4d(-10, 0, 0, 0)
    property vector4d n38: Qt.vector4d(-10, 0, 0, 0)
    property vector4d n39: Qt.vector4d(-10, 0, 0, 0)
    property vector4d n40: Qt.vector4d(-10, 0, 0, 0)
    property vector4d n41: Qt.vector4d(-10, 0, 0, 0)
    property vector4d n42: Qt.vector4d(-10, 0, 0, 0)
    property vector4d n43: Qt.vector4d(-10, 0, 0, 0)
    property vector4d n44: Qt.vector4d(-10, 0, 0, 0)
    property vector4d n45: Qt.vector4d(-10, 0, 0, 0)
    property vector4d n46: Qt.vector4d(-10, 0, 0, 0)
    property vector4d n47: Qt.vector4d(-10, 0, 0, 0)
    property vector4d n48: Qt.vector4d(-10, 0, 0, 0)
    property vector4d n49: Qt.vector4d(-10, 0, 0, 0)
    property vector4d n50: Qt.vector4d(-10, 0, 0, 0)
    property vector4d n51: Qt.vector4d(-10, 0, 0, 0)
    property vector4d n52: Qt.vector4d(-10, 0, 0, 0)
    property vector4d n53: Qt.vector4d(-10, 0, 0, 0)
    property vector4d n54: Qt.vector4d(-10, 0, 0, 0)
    property vector4d n55: Qt.vector4d(-10, 0, 0, 0)
    property vector4d n56: Qt.vector4d(-10, 0, 0, 0)
    property vector4d n57: Qt.vector4d(-10, 0, 0, 0)
    property vector4d n58: Qt.vector4d(-10, 0, 0, 0)
    property vector4d n59: Qt.vector4d(-10, 0, 0, 0)
    property vector4d n60: Qt.vector4d(-10, 0, 0, 0)
    property vector4d n61: Qt.vector4d(-10, 0, 0, 0)
    property vector4d n62: Qt.vector4d(-10, 0, 0, 0)
    property vector4d n63: Qt.vector4d(-10, 0, 0, 0)

    readonly property real day: Theme.light ? 1 : 0
    fragmentShader: Qt.resolvedUrl("../shaders/tacet_light.frag.qsb")
}
