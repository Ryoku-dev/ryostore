import QtQuick

// Single unified geometric icon set (1.65px rounded stroke grammar).
// Paints strictly on load/tint change (0% idle CPU) with zero mixed icon fonts.
Canvas {
    id: icon
    property string name: "play"
    property color tint: "#ffffff"

    width: 16
    height: 16

    onTintChanged: requestPaint()
    onNameChanged: requestPaint()

    onPaint: {
        const ctx = getContext("2d");
        ctx.clearRect(0, 0, width, height);
        ctx.fillStyle = tint;
        ctx.strokeStyle = tint;
        ctx.lineCap = "round";
        ctx.lineJoin = "round";
        ctx.lineWidth = 1.65;

        const w = width;
        const h = height;

        if (name === "play") {
            ctx.beginPath();
            ctx.moveTo(w * 0.28, h * 0.17);
            ctx.lineTo(w * 0.84, h * 0.50);
            ctx.lineTo(w * 0.28, h * 0.83);
            ctx.closePath();
            ctx.fill();
        } else if (name === "pause") {
            ctx.fillRect(w * 0.22, h * 0.18, w * 0.21, h * 0.64);
            ctx.fillRect(w * 0.57, h * 0.18, w * 0.21, h * 0.64);
        } else if (name === "prev") {
            ctx.fillRect(w * 0.16, h * 0.21, w * 0.12, h * 0.58);
            ctx.beginPath();
            ctx.moveTo(w * 0.82, h * 0.21);
            ctx.lineTo(w * 0.34, h * 0.50);
            ctx.lineTo(w * 0.82, h * 0.79);
            ctx.closePath();
            ctx.fill();
        } else if (name === "next") {
            ctx.beginPath();
            ctx.moveTo(w * 0.18, h * 0.21);
            ctx.lineTo(w * 0.66, h * 0.50);
            ctx.lineTo(w * 0.18, h * 0.79);
            ctx.closePath();
            ctx.fill();
            ctx.fillRect(w * 0.72, h * 0.21, w * 0.12, h * 0.58);
        } else if (name === "shuffle") {
            ctx.beginPath();
            ctx.moveTo(w * 0.14, h * 0.30); ctx.lineTo(w * 0.38, h * 0.30);
            ctx.lineTo(w * 0.64, h * 0.70); ctx.lineTo(w * 0.86, h * 0.70);
            ctx.moveTo(w * 0.14, h * 0.70); ctx.lineTo(w * 0.38, h * 0.70);
            ctx.lineTo(w * 0.64, h * 0.30); ctx.lineTo(w * 0.86, h * 0.30);
            ctx.moveTo(w * 0.76, h * 0.20); ctx.lineTo(w * 0.87, h * 0.30); ctx.lineTo(w * 0.76, h * 0.40);
            ctx.moveTo(w * 0.76, h * 0.60); ctx.lineTo(w * 0.87, h * 0.70); ctx.lineTo(w * 0.76, h * 0.80);
            ctx.stroke();
        } else if (name === "repeat" || name === "repeat-one") {
            ctx.beginPath();
            ctx.moveTo(w * 0.18, h * 0.46); ctx.lineTo(w * 0.18, h * 0.32); ctx.lineTo(w * 0.80, h * 0.32);
            ctx.moveTo(w * 0.70, h * 0.20); ctx.lineTo(w * 0.83, h * 0.32); ctx.lineTo(w * 0.70, h * 0.44);
            ctx.moveTo(w * 0.82, h * 0.54); ctx.lineTo(w * 0.82, h * 0.68); ctx.lineTo(w * 0.20, h * 0.68);
            ctx.moveTo(w * 0.30, h * 0.56); ctx.lineTo(w * 0.17, h * 0.68); ctx.lineTo(w * 0.30, h * 0.80);
            ctx.stroke();
            if (name === "repeat-one") ctx.fillRect(w * 0.46, h * 0.41, w * 0.09, h * 0.18);
        } else if (name === "speaker" || name === "muted") {
            ctx.beginPath();
            ctx.moveTo(w * 0.14, h * 0.38); ctx.lineTo(w * 0.32, h * 0.38);
            ctx.lineTo(w * 0.54, h * 0.18); ctx.lineTo(w * 0.54, h * 0.82);
            ctx.lineTo(w * 0.32, h * 0.62); ctx.lineTo(w * 0.14, h * 0.62);
            ctx.closePath();
            ctx.fill();
            if (name === "speaker") {
                ctx.beginPath(); ctx.arc(w * 0.56, h * 0.50, w * 0.17, -0.75, 0.75); ctx.stroke();
                ctx.beginPath(); ctx.arc(w * 0.56, h * 0.50, w * 0.30, -0.75, 0.75); ctx.stroke();
            } else {
                ctx.beginPath();
                ctx.moveTo(w * 0.66, h * 0.34); ctx.lineTo(w * 0.88, h * 0.66);
                ctx.moveTo(w * 0.88, h * 0.34); ctx.lineTo(w * 0.66, h * 0.66);
                ctx.stroke();
            }
        } else if (name === "mic" || name === "mic-muted") {
            ctx.beginPath();
            ctx.roundedRect ? ctx.roundedRect(w * 0.36, h * 0.14, w * 0.28, h * 0.44, w * 0.14, w * 0.14)
                            : ctx.rect(w * 0.36, h * 0.14, w * 0.28, h * 0.44);
            ctx.fill();
            ctx.beginPath(); ctx.arc(w * 0.50, h * 0.50, w * 0.26, 0.15, Math.PI - 0.15); ctx.stroke();
            ctx.beginPath();
            ctx.moveTo(w * 0.50, h * 0.76); ctx.lineTo(w * 0.50, h * 0.88);
            ctx.moveTo(w * 0.34, h * 0.88); ctx.lineTo(w * 0.66, h * 0.88);
            ctx.stroke();
            if (name === "mic-muted") {
                ctx.beginPath(); ctx.moveTo(w * 0.18, h * 0.18); ctx.lineTo(w * 0.82, h * 0.82); ctx.stroke();
            }
        } else if (name === "wifi") {
            ctx.beginPath(); ctx.arc(w * 0.50, h * 0.78, w * 0.46, -Math.PI * 0.78, -Math.PI * 0.22); ctx.stroke();
            ctx.beginPath(); ctx.arc(w * 0.50, h * 0.78, w * 0.28, -Math.PI * 0.76, -Math.PI * 0.24); ctx.stroke();
            ctx.beginPath(); ctx.arc(w * 0.50, h * 0.78, w * 0.08, 0, Math.PI * 2); ctx.fill();
        } else if (name === "bt") {
            ctx.beginPath();
            ctx.moveTo(w * 0.28, h * 0.32); ctx.lineTo(w * 0.74, h * 0.68);
            ctx.lineTo(w * 0.50, h * 0.86); ctx.lineTo(w * 0.50, h * 0.14);
            ctx.lineTo(w * 0.74, h * 0.32); ctx.lineTo(w * 0.28, h * 0.68);
            ctx.stroke();
        } else if (name === "night") {
            ctx.beginPath();
            ctx.arc(w * 0.54, h * 0.50, w * 0.32, 0.45, Math.PI * 1.72);
            ctx.quadraticCurveTo(w * 0.42, h * 0.48, w * 0.54 + Math.cos(0.45) * w * 0.32, h * 0.50 + Math.sin(0.45) * w * 0.32);
            ctx.stroke();
        } else if (name === "dnd") {
            ctx.beginPath(); ctx.arc(w * 0.50, h * 0.50, w * 0.34, 0, Math.PI * 2); ctx.stroke();
            ctx.beginPath(); ctx.moveTo(w * 0.32, h * 0.50); ctx.lineTo(w * 0.68, h * 0.50); ctx.stroke();
        } else if (name === "awake") {
            // Precision sun / stay-awake eye
            ctx.beginPath(); ctx.arc(w * 0.50, h * 0.50, w * 0.18, 0, Math.PI * 2); ctx.stroke();
            for (let i = 0; i < 4; i++) {
                const a = i * Math.PI * 0.5;
                ctx.beginPath();
                ctx.moveTo(w * 0.50 + Math.cos(a) * w * 0.28, h * 0.50 + Math.sin(a) * h * 0.28);
                ctx.lineTo(w * 0.50 + Math.cos(a) * w * 0.40, h * 0.50 + Math.sin(a) * h * 0.40);
                ctx.stroke();
            }
        } else if (name === "disc") {
            ctx.beginPath(); ctx.arc(w * 0.50, h * 0.50, w * 0.36, 0, Math.PI * 2); ctx.stroke();
            ctx.beginPath(); ctx.arc(w * 0.50, h * 0.50, w * 0.11, 0, Math.PI * 2); ctx.fill();
        } else if (name === "timeline") {
            ctx.beginPath();
            ctx.moveTo(w * 0.14, h * 0.32); ctx.lineTo(w * 0.56, h * 0.32);
            ctx.moveTo(w * 0.26, h * 0.54); ctx.lineTo(w * 0.86, h * 0.54);
            ctx.moveTo(w * 0.14, h * 0.76); ctx.lineTo(w * 0.68, h * 0.76);
            ctx.stroke();
            ctx.fillRect(w * 0.66, h * 0.16, w * 0.08, h * 0.68);
        } else if (name === "window") {
            ctx.strokeRect(w * 0.16, h * 0.20, w * 0.68, h * 0.60);
            ctx.beginPath(); ctx.moveTo(w * 0.16, h * 0.39); ctx.lineTo(w * 0.84, h * 0.39); ctx.stroke();
        } else if (name === "settings") {
            ctx.beginPath();
            ctx.moveTo(w * 0.16, h * 0.28); ctx.lineTo(w * 0.84, h * 0.28);
            ctx.moveTo(w * 0.16, h * 0.50); ctx.lineTo(w * 0.84, h * 0.50);
            ctx.moveTo(w * 0.16, h * 0.72); ctx.lineTo(w * 0.84, h * 0.72);
            ctx.stroke();
            ctx.beginPath(); ctx.arc(w * 0.36, h * 0.28, w * 0.10, 0, Math.PI * 2); ctx.fill();
            ctx.beginPath(); ctx.arc(w * 0.66, h * 0.50, w * 0.10, 0, Math.PI * 2); ctx.fill();
            ctx.beginPath(); ctx.arc(w * 0.42, h * 0.72, w * 0.10, 0, Math.PI * 2); ctx.fill();
        } else if (name === "power") {
            ctx.beginPath(); ctx.arc(w * 0.50, h * 0.55, w * 0.29, -1.05, Math.PI + 1.05); ctx.stroke();
            ctx.beginPath(); ctx.moveTo(w * 0.50, h * 0.14); ctx.lineTo(w * 0.50, h * 0.47); ctx.stroke();
        } else if (name === "close") {
            ctx.beginPath();
            ctx.moveTo(w * 0.24, h * 0.24); ctx.lineTo(w * 0.76, h * 0.76);
            ctx.moveTo(w * 0.76, h * 0.24); ctx.lineTo(w * 0.24, h * 0.76);
            ctx.stroke();
        }
    }
}
