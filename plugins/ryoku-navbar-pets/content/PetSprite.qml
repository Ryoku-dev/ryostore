pragma ComponentBehavior: Bound

import QtQuick
import "Pets.js" as Pets

// One original 16x16 pixel pet, drawn from rect definitions in Pets.js.
// Canvas keeps a whole scene cheap: no image assets, no per-pixel rectangles.
Canvas {
    id: root
    property string pet: "cat"
    property int phase: 0
    property real pixelScale: 2
    property string mood: "calm"

    width: 16 * root.pixelScale
    height: 16 * root.pixelScale
    antialiasing: false

    onPetChanged: root.requestPaint()
    onPhaseChanged: root.requestPaint()
    onPixelScaleChanged: root.requestPaint()
    onMoodChanged: root.requestPaint()

    onPaint: {
        var ctx = root.getContext("2d");
        ctx.reset();
        ctx.clearRect(0, 0, root.width, root.height);
        var parts = Pets.sprite(root.pet, root.phase);
        for (var i = 0; i < parts.length; i++) {
            var p = parts[i];
            ctx.fillStyle = p.c;
            ctx.fillRect(p.x * root.pixelScale, p.y * root.pixelScale,
                         p.w * root.pixelScale, p.h * root.pixelScale);
        }
        if (root.mood === "happy") {
            ctx.fillStyle = "#ffd166";
            ctx.fillRect(11 * root.pixelScale, 2 * root.pixelScale, root.pixelScale, root.pixelScale);
            ctx.fillRect(13 * root.pixelScale, 4 * root.pixelScale, root.pixelScale, root.pixelScale);
        }
    }
}
