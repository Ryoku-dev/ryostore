import QtQuick
import Quickshell

// Shared emblem renderer: supports Strata, Ryoku, Arch Linux, CachyOS, NixOS, Void,
// Custom Image/SVG (with ~ expansion), and Custom Symbol/Monogram.
Item {
    id: logo
    property string preset: "strata"
    property string customPath: ""
    property string customSymbol: "λ"
    property bool circularMask: false
    property bool hovered: false
    property color primaryColor: "#8ab4f8"
    property color tertiaryColor: "#81d4c4"
    property color textColor: "#eef4fc"

    width: 22
    height: 22

    readonly property string resolvedImageUrl: {
        const raw = String(customPath || "").trim();
        if (!raw) return "";
        if (raw.startsWith("file://") || raw.startsWith("qrc:/")) return raw;
        if (raw.startsWith("~/")) return "file://" + Quickshell.env("HOME") + raw.slice(1);
        if (raw.startsWith("/")) return "file://" + raw;
        return "file://" + Quickshell.env("HOME") + "/" + raw;
    }

    readonly property bool useCustomImage: preset === "custom_image" && resolvedImageUrl.length > 0
    readonly property bool useCustomSymbol: preset === "custom_symbol"

    // 1. Custom PNG / SVG / WebP Image
    Rectangle {
        visible: logo.useCustomImage
        anchors.fill: parent
        radius: logo.circularMask ? width / 2 : 4
        color: "transparent"
        clip: true

        Image {
            id: customImg
            anchors.fill: parent
            source: logo.useCustomImage ? logo.resolvedImageUrl : ""
            fillMode: logo.circularMask ? Image.PreserveAspectCrop : Image.PreserveAspectFit
            asynchronous: true
            smooth: true
            mipmap: true
            sourceSize.width: Math.max(48, Math.round(logo.width * 2))
            sourceSize.height: Math.max(48, Math.round(logo.height * 2))
        }
    }

    // 2. Custom Symbol / Glyph / Monogram
    Text {
        visible: logo.useCustomSymbol
        anchors.centerIn: parent
        text: String(logo.customSymbol || "λ").slice(0, 3)
        color: logo.primaryColor
        font {
            pixelSize: Math.max(11, Math.round(logo.height * 0.72))
            weight: Font.Bold
        }
    }

    // 3. Built-in Strata 3-Layer Kinetic Bars (also safe fallback if custom image fails)
    Column {
        id: barsCol
        visible: (!logo.useCustomImage && !logo.useCustomSymbol && logo.preset === "strata")
                 || (logo.useCustomImage && customImg.status === Image.Error)
                 || (logo.preset === "custom_image" && !logo.useCustomImage)
        anchors.centerIn: parent
        spacing: Math.max(3, Math.round(logo.height * 0.16))

        readonly property real barW: Math.round(logo.width * 0.76)
        readonly property real barH: Math.max(2, Math.round(logo.height * 0.11))
        readonly property real shift: Math.max(2, Math.round(logo.width * 0.10))

        Rectangle {
            width: barsCol.barW; height: barsCol.barH; radius: height / 2
            x: logo.hovered ? 0 : -barsCol.shift
            color: logo.primaryColor
            Behavior on x { NumberAnimation { duration: 150; easing.type: Easing.OutCubic } }
        }
        Rectangle {
            width: barsCol.barW; height: barsCol.barH; radius: height / 2
            x: 0
            color: logo.tertiaryColor
        }
        Rectangle {
            width: barsCol.barW; height: barsCol.barH; radius: height / 2
            x: logo.hovered ? 0 : barsCol.shift
            color: logo.primaryColor
            Behavior on x { NumberAnimation { duration: 150; easing.type: Easing.OutCubic } }
        }
    }

    // 4. Crisp Vector Distro & Brand Marks (Ryoku, Arch, CachyOS, NixOS, Void)
    Canvas {
        id: vec
        anchors.fill: parent
        visible: !logo.useCustomImage && !logo.useCustomSymbol
                 && logo.preset !== "strata" && logo.preset !== "custom_image"

        onVisibleChanged: if (visible) requestPaint()
        onWidthChanged: if (visible) requestPaint()
        onHeightChanged: if (visible) requestPaint()

        Connections {
            target: logo
            function onPresetChanged() { if (vec.visible) vec.requestPaint(); }
            function onPrimaryColorChanged() { if (vec.visible) vec.requestPaint(); }
            function onTertiaryColorChanged() { if (vec.visible) vec.requestPaint(); }
        }

        onPaint: {
            const ctx = getContext("2d");
            ctx.clearRect(0, 0, width, height);
            const w = width;
            const h = height;
            const cx = w * 0.5;
            const cy = h * 0.5;

            ctx.lineCap = "round";
            ctx.lineJoin = "round";

            if (logo.preset === "ryoku") {
                // Ryoku stylized crest: precision outer ring + rising double-strata wave
                ctx.strokeStyle = logo.primaryColor;
                ctx.lineWidth = Math.max(1.6, w * 0.085);
                ctx.beginPath();
                ctx.arc(cx, cy, w * 0.40, 0, Math.PI * 2);
                ctx.stroke();

                ctx.strokeStyle = logo.tertiaryColor;
                ctx.lineWidth = Math.max(1.5, w * 0.08);
                ctx.beginPath();
                ctx.moveTo(w * 0.24, h * 0.56);
                ctx.quadraticCurveTo(w * 0.40, h * 0.28, w * 0.54, h * 0.50);
                ctx.quadraticCurveTo(w * 0.66, h * 0.68, w * 0.78, h * 0.42);
                ctx.stroke();

                ctx.fillStyle = logo.primaryColor;
                ctx.beginPath();
                ctx.arc(w * 0.50, h * 0.30, w * 0.065, 0, Math.PI * 2);
                ctx.fill();

            } else if (logo.preset === "arch") {
                // Classic Arch Linux pointed A silhouette with curved inner arch
                ctx.fillStyle = logo.primaryColor;
                ctx.beginPath();
                ctx.moveTo(w * 0.50, h * 0.08);
                ctx.quadraticCurveTo(w * 0.44, h * 0.25, w * 0.36, h * 0.40);
                ctx.quadraticCurveTo(w * 0.44, h * 0.44, w * 0.49, h * 0.47);
                ctx.quadraticCurveTo(w * 0.41, h * 0.46, w * 0.33, h * 0.44);
                ctx.quadraticCurveTo(w * 0.23, h * 0.66, w * 0.12, h * 0.89);
                ctx.quadraticCurveTo(w * 0.27, h * 0.80, w * 0.40, h * 0.78);
                ctx.quadraticCurveTo(w * 0.39, h * 0.66, w * 0.44, h * 0.60);
                ctx.quadraticCurveTo(w * 0.50, h * 0.54, w * 0.56, h * 0.60);
                ctx.quadraticCurveTo(w * 0.61, h * 0.66, w * 0.60, h * 0.78);
                ctx.quadraticCurveTo(w * 0.73, h * 0.80, w * 0.88, h * 0.89);
                ctx.quadraticCurveTo(w * 0.75, h * 0.63, w * 0.66, h * 0.44);
                ctx.quadraticCurveTo(w * 0.58, h * 0.28, w * 0.50, h * 0.08);
                ctx.closePath();
                ctx.fill();

            } else if (logo.preset === "cachyos") {
                // CachyOS geometric faceted C + 3 floating crystal hex/dots
                ctx.fillStyle = logo.primaryColor;
                ctx.beginPath();
                ctx.moveTo(w * 0.68, h * 0.16);
                ctx.lineTo(w * 0.31, h * 0.16);
                ctx.lineTo(w * 0.12, h * 0.50);
                ctx.lineTo(w * 0.31, h * 0.84);
                ctx.lineTo(w * 0.68, h * 0.84);
                ctx.lineTo(w * 0.76, h * 0.69);
                ctx.lineTo(w * 0.40, h * 0.69);
                ctx.lineTo(w * 0.29, h * 0.50);
                ctx.lineTo(w * 0.40, h * 0.31);
                ctx.lineTo(w * 0.76, h * 0.31);
                ctx.closePath();
                ctx.fill();

                // 3 iconic CachyOS crystal nodes on the right
                ctx.fillStyle = logo.tertiaryColor;
                ctx.beginPath(); ctx.arc(w * 0.64, h * 0.44, w * 0.075, 0, Math.PI * 2); ctx.fill();
                ctx.beginPath(); ctx.arc(w * 0.83, h * 0.50, w * 0.065, 0, Math.PI * 2); ctx.fill();
                ctx.beginPath(); ctx.arc(w * 0.74, h * 0.60, w * 0.050, 0, Math.PI * 2); ctx.fill();

            } else if (logo.preset === "nixos") {
                // NixOS 6-fold interlocking hexagonal lambda bars
                const r = w * 0.39;
                ctx.lineWidth = Math.max(1.8, w * 0.105);
                for (let i = 0; i < 6; i++) {
                    const ang = (i * Math.PI) / 3;
                    ctx.save();
                    ctx.translate(cx, cy);
                    ctx.rotate(ang);
                    ctx.strokeStyle = (i % 2 === 0) ? logo.primaryColor : logo.tertiaryColor;
                    ctx.beginPath();
                    ctx.moveTo(-r * 0.42, -r * 0.54);
                    ctx.lineTo(r * 0.64, -r * 0.54);
                    ctx.moveTo(r * 0.12, -r * 0.54);
                    ctx.lineTo(r * 0.46, -r * 0.96);
                    ctx.stroke();
                    ctx.restore();
                }

            } else if (logo.preset === "void") {
                // Void Linux iconic twin split arcs + core dot
                ctx.strokeStyle = logo.primaryColor;
                ctx.lineWidth = Math.max(2.0, w * 0.11);
                ctx.beginPath();
                ctx.arc(cx, cy, w * 0.36, -Math.PI * 0.72, Math.PI * 0.18);
                ctx.stroke();

                ctx.strokeStyle = logo.tertiaryColor;
                ctx.beginPath();
                ctx.arc(cx, cy, w * 0.36, Math.PI * 0.28, Math.PI * 1.18);
                ctx.stroke();

                ctx.fillStyle = logo.primaryColor;
                ctx.beginPath();
                ctx.arc(cx, cy, w * 0.12, 0, Math.PI * 2);
                ctx.fill();
            }
        }
    }
}
