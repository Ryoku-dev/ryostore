import QtQuick
import shell.services as Ryoku

// Diegetic 6-slot radial Specimen Disc Quick Control Ring (Eridu-inspired, Strata-original).
// Canvas dial repaints strictly on toggle/hover state changes (0% idle CPU).
Rectangle {
    id: deck
    required property var style
    signal mediaRequested()

    property int hoveredSlot: -1

    width: parent ? parent.width : 364
    height: 248
    radius: style.cardRadius
    color: style.cardFill
    border.width: style.cardBorderWidth
    border.color: style.cardBorder
    clip: true

    readonly property var slots: [
        { idx: "01", id: "wifi",  label: "WI-FI",     icon: "wifi",  on: Boolean(Ryoku.Toggles?.wifiOn),    sub: Boolean(Ryoku.Toggles?.wifiOn) ? "Connected" : "Off" },
        { idx: "02", id: "bt",    label: "BLUETOOTH", icon: "bt",    on: Boolean(Ryoku.Toggles?.btOn),      sub: Boolean(Ryoku.Toggles?.btOn) ? "Active" : "Off" },
        { idx: "03", id: "night", label: "NIGHT",     icon: "night", on: Boolean(Ryoku.Toggles?.nightOn),   sub: Boolean(Ryoku.Toggles?.nightOn) ? "Warm" : "Off" },
        { idx: "04", id: "dnd",   label: "QUIET",     icon: "dnd",   on: Boolean(Ryoku.Toggles?.dnd),       sub: Boolean(Ryoku.Toggles?.dnd) ? "Silenced" : "Off" },
        { idx: "05", id: "awake", label: "AWAKE",     icon: "awake", on: Boolean(Ryoku.Toggles?.keepAwake), sub: Boolean(Ryoku.Toggles?.keepAwake) ? "Holding" : "Auto" },
        { idx: "06", id: "media", label: "MEDIA",     icon: "disc",  on: Boolean(Ryoku.Media?.playing),     sub: Boolean(Ryoku.Media?.playing) ? "Spinning" : "Open Hub" }
    ]

    readonly property int activeCount: {
        let n = 0;
        for (let i = 0; i < slots.length; i++) if (slots[i].on) n++;
        return n;
    }

    function activateSlot(slotId) {
        if (slotId === "wifi" && Ryoku.Toggles?.toggleWifi) Ryoku.Toggles.toggleWifi();
        else if (slotId === "bt" && Ryoku.Toggles?.toggleBt) Ryoku.Toggles.toggleBt();
        else if (slotId === "night" && Ryoku.Toggles?.toggleNight) Ryoku.Toggles.toggleNight();
        else if (slotId === "dnd" && Ryoku.Toggles?.toggleDnd) Ryoku.Toggles.toggleDnd();
        else if (slotId === "awake" && Ryoku.Toggles?.toggleCaffeine) Ryoku.Toggles.toggleCaffeine();
        else if (slotId === "media") deck.mediaRequested();
    }

    // Header micro-bar
    Item {
        anchors { top: parent.top; topMargin: 10; left: parent.left; leftMargin: 12; right: parent.right; rightMargin: 12 }
        height: 15
        Text {
            anchors.left: parent.left
            text: "02 · SPECIMEN DISC DECK"
            color: deck.style.fgMuted
            font { family: deck.style.fontMono; pixelSize: 9; weight: Font.Bold; letterSpacing: 0.9 }
        }
        Text {
            anchors.right: parent.right
            text: deck.activeCount + " / 6 ACTIVE"
            color: deck.style.primary
            font { family: deck.style.fontMono; pixelSize: 9; weight: Font.Bold }
        }
    }

    // Radial Dial Stage (centered)
    Item {
        id: dialStage
        anchors { horizontalCenter: parent.horizontalCenter; top: parent.top; topMargin: 28 }
        width: 214
        height: 214

        readonly property real cx: width / 2
        readonly property real cy: height / 2
        readonly property real orbitR: 78

        // Precision calibrated rings + active radial sector arcs
        Canvas {
            id: dialCanvas
            anchors.fill: parent
            property int sigCount: deck.activeCount
            property int sigHover: deck.hoveredSlot
            property color colPri: deck.style.primary
            property color colLine: deck.style.wash(0.14)
            property color colTick: deck.style.wash(0.24)

            onSigCountChanged: requestPaint()
            onSigHoverChanged: requestPaint()
            onColPriChanged: requestPaint()
            onColLineChanged: requestPaint()

            onPaint: {
                const ctx = getContext("2d");
                ctx.clearRect(0, 0, width, height);
                const cx = width / 2;
                const cy = height / 2;

                // Subtle outer & inner guide rings
                ctx.strokeStyle = colLine;
                ctx.lineWidth = 1;
                ctx.beginPath(); ctx.arc(cx, cy, 98, 0, Math.PI * 2); ctx.stroke();
                ctx.beginPath(); ctx.arc(cx, cy, 52, 0, Math.PI * 2); ctx.stroke();

                // 24 calibrated radial micro-ticks
                ctx.strokeStyle = colTick;
                for (let t = 0; t < 24; t++) {
                    const a = (t * Math.PI * 2) / 24;
                    const r1 = (t % 4 === 0) ? 92 : 95;
                    ctx.beginPath();
                    ctx.moveTo(cx + Math.cos(a) * r1, cy + Math.sin(a) * r1);
                    ctx.lineTo(cx + Math.cos(a) * 98, cy + Math.sin(a) * 98);
                    ctx.stroke();
                }

                // Active sector arcs on the inner ring for each enabled disc slot
                for (let i = 0; i < deck.slots.length; i++) {
                    const s = deck.slots[i];
                    if (!s.on && i !== deck.hoveredSlot) continue;
                    const centerA = (-Math.PI / 2) + (i * Math.PI / 3);
                    ctx.strokeStyle = s.on ? colPri : colTick;
                    ctx.lineWidth = (i === deck.hoveredSlot) ? 3.2 : 2.2;
                    ctx.lineCap = "round";
                    ctx.beginPath();
                    ctx.arc(cx, cy, 52, centerA - 0.34, centerA + 0.34);
                    ctx.stroke();
                }
            }
        }

        // Central Core Status Readout Hub
        Rectangle {
            anchors.centerIn: parent
            width: 82; height: 82; radius: 41
            color: Qt.alpha(deck.style.surface, 0.86)
            border.width: 1
            border.color: deck.hoveredSlot >= 0 ? Qt.alpha(deck.style.primary, 0.65) : deck.style.frameBorder

            Column {
                anchors.centerIn: parent
                spacing: 2
                width: parent.width - 12

                Text {
                    width: parent.width; horizontalAlignment: Text.AlignHCenter; elide: Text.ElideRight
                    text: deck.hoveredSlot >= 0 ? deck.slots[deck.hoveredSlot].idx : "CORE"
                    color: deck.style.primary
                    font { family: deck.style.fontMono; pixelSize: 9; weight: Font.Black; letterSpacing: 0.8 }
                }
                Text {
                    width: parent.width; horizontalAlignment: Text.AlignHCenter; elide: Text.ElideRight
                    text: deck.hoveredSlot >= 0 ? deck.slots[deck.hoveredSlot].label : (Math.round(Ryoku.Sysinfo.cpu * 100) + "%")
                    color: deck.style.fg
                    font { family: deck.style.fontDisplay; pixelSize: deck.hoveredSlot >= 0 ? 12 : 18; weight: Font.Bold }
                }
                Text {
                    width: parent.width; horizontalAlignment: Text.AlignHCenter; elide: Text.ElideRight
                    text: deck.hoveredSlot >= 0 ? deck.slots[deck.hoveredSlot].sub : ("RAM " + Ryoku.Sysinfo.memUsedGiB.toFixed(1) + "G")
                    color: deck.style.fgMuted
                    font { family: deck.style.fontMono; pixelSize: 9 }
                }
            }
        }

        // 6 Radial Specimen Disc Slots
        Repeater {
            model: deck.slots.length
            Item {
                id: slotWrap
                required property int index
                readonly property var slot: deck.slots[index]
                readonly property real angleRad: (-Math.PI / 2) + (index * Math.PI / 3)
                width: 44
                height: 44
                x: Math.round(dialStage.cx + Math.cos(angleRad) * dialStage.orbitR - width / 2)
                y: Math.round(dialStage.cy + Math.sin(angleRad) * dialStage.orbitR - height / 2)

                Rectangle {
                    anchors.fill: parent
                    radius: deck.style.styleName === "lithic" ? 8 : 22
                    color: slotWrap.slot.on
                        ? deck.style.primary
                        : (slotArea.containsMouse ? deck.style.hoverFill : Qt.alpha(deck.style.surface, 0.82))
                    border.width: slotWrap.slot.on ? 0 : 1
                    border.color: slotArea.containsMouse ? deck.style.primary : deck.style.frameBorder
                    scale: slotArea.pressed ? 0.88 : (slotArea.containsMouse ? 1.10 : 1.0)
                    Behavior on color { enabled: !deck.style.reduceMotion; ColorAnimation { duration: 150 } }
                    Behavior on scale { enabled: !deck.style.reduceMotion; NumberAnimation { duration: 130; easing.type: Easing.OutBack } }

                    // Subtle concentric disc groove ring
                    Rectangle {
                        anchors { fill: parent; margins: 3 }
                        radius: Math.max(4, parent.radius - 3)
                        color: Qt.rgba(0, 0, 0, 0.002)
                        border.width: 1
                        border.color: slotWrap.slot.on ? Qt.alpha(deck.style.accentFg, 0.22) : deck.style.wash(0.08)
                    }

                    StrataIcon {
                        anchors.centerIn: parent
                        width: 16; height: 16
                        name: slotWrap.slot.icon
                        tint: slotWrap.slot.on ? deck.style.accentFg : (slotArea.containsMouse ? deck.style.primary : deck.style.fg)
                    }
                }

                MouseArea {
                    id: slotArea
                    anchors.fill: parent
                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor
                    onEntered: deck.hoveredSlot = slotWrap.index
                    onExited: if (deck.hoveredSlot === slotWrap.index) deck.hoveredSlot = -1
                    onClicked: deck.activateSlot(slotWrap.slot.id)
                }
            }
        }
    }
}
