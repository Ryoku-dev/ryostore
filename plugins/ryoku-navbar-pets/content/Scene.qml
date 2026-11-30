pragma ComponentBehavior: Bound

import QtQuick
import "Pets.js" as Pets

// The shared pixel scene. Both the bar panel and the desktop tile mount this.
Item {
    id: root
    property var service
    property real s: 1
    property bool interactive: true
    signal sceneClicked()

    readonly property var palette: root.service ? root.service.palette : Pets.theme("dawn")
    readonly property int scale: root.service ? root.service.pixelScale : 2

    implicitWidth: 320 * root.s
    implicitHeight: 160 * root.s

    Canvas {
        id: backdrop
        anchors.fill: parent
        antialiasing: false
        Connections {
            target: root
            function onPaletteChanged() { backdrop.requestPaint() }
            function onSChanged() { backdrop.requestPaint() }
        }
        onPaint: {
            var ctx = backdrop.getContext("2d");
            var w = backdrop.width, h = backdrop.height;
            var g = ctx.createLinearGradient(0, 0, 0, h);
            g.addColorStop(0, root.palette.skyTop);
            g.addColorStop(1, root.palette.skyBottom);
            ctx.fillStyle = g;
            ctx.fillRect(0, 0, w, h);

            // a few fixed stars/specks for depth
            ctx.fillStyle = root.palette.tint;
            ctx.globalAlpha = 0.45;
            for (var i = 0; i < 18; i++) {
                var sx = ((i * 71 + 13) % 310) / 320 * w;
                var sy = ((i * 37 + 9) % 70) / 160 * h;
                ctx.fillRect(sx, sy, Math.max(1, 1.5 * root.s), Math.max(1, 1.5 * root.s));
            }
            ctx.globalAlpha = 1;

            // far ridge
            ctx.fillStyle = root.palette.far;
            ctx.beginPath();
            ctx.moveTo(0, h * 0.72);
            ctx.lineTo(w * 0.18, h * 0.48);
            ctx.lineTo(w * 0.34, h * 0.66);
            ctx.lineTo(w * 0.55, h * 0.38);
            ctx.lineTo(w * 0.78, h * 0.64);
            ctx.lineTo(w, h * 0.46);
            ctx.lineTo(w, h);
            ctx.lineTo(0, h);
            ctx.closePath();
            ctx.fill();

            // near ridge
            ctx.fillStyle = root.palette.near;
            ctx.beginPath();
            ctx.moveTo(0, h * 0.86);
            ctx.lineTo(w * 0.24, h * 0.64);
            ctx.lineTo(w * 0.48, h * 0.84);
            ctx.lineTo(w * 0.72, h * 0.60);
            ctx.lineTo(w, h * 0.80);
            ctx.lineTo(w, h);
            ctx.lineTo(0, h);
            ctx.closePath();
            ctx.fill();

            ctx.fillStyle = root.palette.ground;
            ctx.fillRect(0, h * 0.94, w, h * 0.06);
        }
    }

    // Bouncing ball.
    Rectangle {
        visible: !!root.service && root.service.ball.active
        x: (root.service ? root.service.ball.x : 0) * root.s
        y: (root.service ? root.service.ball.y : 0) * root.s
        width: 12 * root.s
        height: 12 * root.s
        radius: 6 * root.s
        color: root.palette.tint
        border.color: root.palette.ground
        border.width: 1
    }

    // Treats on the ground.
    Repeater {
        model: root.service ? root.service.treats : []
        delegate: Rectangle {
            required property var modelData
            x: modelData.x * root.s
            y: modelData.y * root.s
            width: 7 * root.s
            height: 7 * root.s
            radius: 1
            color: "#f2c14e"
            border.color: "#7a4a24"
            border.width: 1
        }
    }

    // Pets.
    Repeater {
        model: root.service ? root.service.pets : []
        delegate: PetSprite {
            required property var modelData
            x: modelData.x * root.s
            y: modelData.y * root.s
            pet: modelData.id
            phase: modelData.phase
            mood: modelData.mood
            pixelScale: root.scale * root.s
        }
    }

    // Hearts and crumbs.
    Repeater {
        model: root.service ? root.service.particles : []
        delegate: Text {
            required property var modelData
            x: modelData.x * root.s
            y: modelData.y * root.s
            text: modelData.kind === "heart" ? "♥" : "•"
            color: modelData.kind === "heart" ? "#ff8fa3" : "#f2c14e"
            font.pixelSize: 12 * root.s
            opacity: Math.min(1, modelData.life / 20)
        }
    }

    MouseArea {
        anchors.fill: parent
        enabled: root.interactive
        onClicked: root.sceneClicked()
    }
}
