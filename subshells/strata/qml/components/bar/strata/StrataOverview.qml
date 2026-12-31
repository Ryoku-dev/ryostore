import QtQuick
import Quickshell
import Ryoku.Ui.Singletons
import shell.services as Ryoku

// Lazily loaded Overview: Editorial display header, clickable Daybar timeline,
// diegetic Specimen Disc quick-control ring, volume slider, and system tray.
Column {
    id: pane
    required property var style
    required property var config
    required property var activity
    property var dateObj: new Date()
    property var audioSink: null
    property string output: ""
    property bool focusActive: false
    property string focusLabel: "25m"
    property real focusProgress: 0.0
    property int hoveredBlockIdx: -1
    signal interactingChanged(bool busy)
    signal requestTab(string tabName)
    signal toggleFocusSprint()
    signal closeTray()

    width: parent ? parent.width : 364
    spacing: 12

    opacity: 0
    property real enterOffset: 8
    transform: Translate {
        y: pane.enterOffset
        Behavior on y { enabled: !pane.style.reduceMotion; NumberAnimation { duration: 220; easing.type: Easing.OutExpo } }
    }
    Behavior on opacity { enabled: !pane.style.reduceMotion; NumberAnimation { duration: 200; easing.type: Easing.OutCubic } }

    Component.onCompleted: {
        Ryoku.Sysinfo.setActive(pane, true);
        opacity = 1;
        enterOffset = 0;
    }
    Component.onDestruction: Ryoku.Sysinfo.setActive(pane, false)

    function jumpToBlock(blk) {
        if (!blk) return;
        let jumped = false;
        if (blk.winId !== undefined && blk.winId !== null && typeof Wm.focusWindow === "function") {
            Wm.focusWindow(blk.winId);
            jumped = true;
        }
        if (!jumped && blk.wsId !== undefined && blk.wsId !== null && typeof Wm.focusWorkspace === "function") {
            Wm.focusWorkspace(blk.wsId);
            jumped = true;
        }
        if (jumped) pane.closeTray();
    }

    // EDITORIAL INDUSTRIAL DISPLAY HEADER
    Item {
        width: parent.width
        height: 46

        Row {
            anchors { left: parent.left; verticalCenter: parent.verticalCenter }
            spacing: 12

            Text {
                anchors.verticalCenter: parent.verticalCenter
                text: Qt.formatDateTime(pane.dateObj, "HH:mm")
                color: pane.style.fg
                font { family: pane.style.fontDisplay; pixelSize: 34; weight: Font.Black; letterSpacing: 0.6 }
            }

            Column {
                anchors.verticalCenter: parent.verticalCenter
                spacing: 2
                Text {
                    text: Qt.formatDateTime(pane.dateObj, "ddd, d MMM").toUpperCase()
                    color: pane.style.primary
                    font { family: pane.style.fontMono; pixelSize: 10; weight: Font.Black; letterSpacing: 0.9 }
                }
                Text {
                    text: "CPU " + Math.round(Ryoku.Sysinfo.cpu * 100) + "% · " + Ryoku.Sysinfo.memUsedGiB.toFixed(1) + "G"
                        + (Ryoku.Battery.present ? (" · " + Ryoku.Battery.pct + "%") : "")
                    color: pane.style.fgMuted
                    font { family: pane.style.fontMono; pixelSize: 10; weight: Font.Medium }
                }
            }
        }

        Row {
            anchors { right: parent.right; verticalCenter: parent.verticalCenter }
            spacing: 6

            // Zero-Timer 25m Focus Sprint pill
            Rectangle {
                height: 26
                width: focRow.implicitWidth + 16
                radius: 13
                color: pane.focusActive ? pane.style.accentWash(0.24) : (focArea.containsMouse ? pane.style.hoverFill : pane.style.cardFill)
                border.width: pane.focusActive ? 1 : pane.style.cardBorderWidth
                border.color: pane.focusActive ? pane.style.primary : pane.style.cardBorder
                scale: focArea.pressed ? 0.94 : 1.0
                Behavior on scale { enabled: !pane.style.reduceMotion; NumberAnimation { duration: 90 } }

                Row {
                    id: focRow
                    anchors.centerIn: parent
                    spacing: 5
                    Rectangle {
                        width: 6; height: 6; radius: 3
                        anchors.verticalCenter: parent.verticalCenter
                        color: pane.focusActive ? pane.style.tertiary : pane.style.primary
                    }
                    Text {
                        anchors.verticalCenter: parent.verticalCenter
                        text: pane.focusActive ? pane.focusLabel : "25m Focus"
                        color: pane.focusActive ? pane.style.fg : pane.style.fgMuted
                        font { family: pane.style.fontMono; pixelSize: 10; weight: Font.Bold }
                    }
                }

                MouseArea {
                    id: focArea
                    anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor
                    onClicked: pane.toggleFocusSprint()
                }
            }

            Rectangle {
                visible: Ryoku.Recorder.active
                height: 26; width: recTxt.implicitWidth + 14; radius: 13
                color: Qt.alpha(pane.style.error, 0.20)
                Text {
                    id: recTxt; anchors.centerIn: parent
                    text: "REC " + Ryoku.Recorder.elapsedText
                    color: pane.style.error
                    font { family: pane.style.fontMono; pixelSize: 10; weight: Font.Bold }
                }
            }
        }
    }

    // 01 · CLICKABLE INTERACTIVE DAYBAR TIMELINE
    Rectangle {
        width: parent.width
        implicitHeight: daybarCol.implicitHeight + 22
        radius: pane.style.cardRadius
        color: pane.style.cardFill
        border.width: pane.style.cardBorderWidth
        border.color: pane.style.cardBorder

        Column {
            id: daybarCol
            anchors { left: parent.left; right: parent.right; top: parent.top; margins: 11 }
            spacing: 8

            Item {
                width: parent.width; height: 15
                Text {
                    anchors.left: parent.left
                    text: "01 · DAYBAR TIMELINE"
                    color: pane.style.fgMuted
                    font { family: pane.style.fontMono; pixelSize: 9; weight: Font.Bold; letterSpacing: 0.9 }
                }
                Text {
                    anchors.right: parent.right
                    text: {
                        if (pane.hoveredBlockIdx >= 0 && pane.hoveredBlockIdx < pane.activity.blocks.length) {
                            const hb = pane.activity.blocks[pane.hoveredBlockIdx];
                            return hb.app + " · " + pane.activity.fmtDuration(hb.sec) + " · jump";
                        }
                        return pane.activity.totalMinutes + "m tracked";
                    }
                    color: pane.hoveredBlockIdx >= 0 ? pane.style.tertiary : pane.style.primary
                    font { family: pane.style.fontMono; pixelSize: 9; weight: Font.Bold }
                }
            }

            Row {
                id: ribbonRow
                width: parent.width
                height: 26
                spacing: 4

                readonly property var widths: {
                    const blks = pane.activity.blocks || [];
                    const n = blks.length;
                    if (n === 0) return [];
                    const avail = Math.max(40, width - (n - 1) * 4);
                    let total = 0;
                    for (let i = 0; i < n; i++) total += Math.max(10, blks[i].sec);
                    const minW = Math.min(44, Math.floor(avail / n));
                    const raw = [];
                    let sum = 0;
                    for (let i = 0; i < n; i++) {
                        const w = Math.max(minW, avail * (Math.max(10, blks[i].sec) / total));
                        raw.push(w);
                        sum += w;
                    }
                    const k = sum > avail ? (avail / sum) : 1.0;
                    return raw.map(w => Math.max(14, Math.floor(w * k)));
                }

                Repeater {
                    model: pane.activity.blocks.length
                    Rectangle {
                        id: seg
                        required property int index
                        readonly property var blk: pane.activity.blocks[index]
                        readonly property bool canJump: (blk.winId !== undefined && blk.winId !== null) || (blk.wsId !== undefined && blk.wsId !== null)
                        width: ribbonRow.widths[index] || 40
                        height: parent.height
                        radius: Math.max(4, pane.style.cardRadius - 6)
                        color: blk.live
                            ? pane.style.primary
                            : (segArea.containsMouse ? pane.style.accentWash(0.32) : (index % 2 === 0 ? Qt.alpha(pane.style.tertiary, 0.28) : pane.style.wash(0.11)))
                        scale: segArea.pressed ? 0.96 : 1.0
                        Behavior on width { enabled: !pane.style.reduceMotion; NumberAnimation { duration: 220; easing.type: Easing.OutCubic } }
                        Behavior on color { enabled: !pane.style.reduceMotion; ColorAnimation { duration: 120 } }
                        Behavior on scale { enabled: !pane.style.reduceMotion; NumberAnimation { duration: 80 } }

                        Text {
                            visible: parent.width >= 36
                            anchors { fill: parent; leftMargin: 6; rightMargin: 6 }
                            verticalAlignment: Text.AlignVCenter
                            elide: Text.ElideRight
                            text: seg.blk.app
                            color: seg.blk.live ? pane.style.accentFg : pane.style.fg
                            font { family: pane.style.fontSans; pixelSize: 10; weight: seg.blk.live ? Font.Bold : Font.Medium }
                        }

                        MouseArea {
                            id: segArea
                            anchors.fill: parent
                            hoverEnabled: true
                            cursorShape: seg.canJump ? Qt.PointingHandCursor : Qt.ArrowCursor
                            onEntered: pane.hoveredBlockIdx = seg.index
                            onExited: if (pane.hoveredBlockIdx === seg.index) pane.hoveredBlockIdx = -1
                            onClicked: pane.jumpToBlock(seg.blk)
                        }
                    }
                }
            }

            // Clickable 3-column aggregated legend
            Row {
                width: parent.width
                spacing: 8
                Repeater {
                    model: pane.activity.topApps.length
                    Item {
                        id: legItem
                        required property int index
                        readonly property var item: pane.activity.topApps[index]
                        width: Math.floor((parent.width - 16) / 3)
                        height: 18
                        Row {
                            anchors.fill: parent
                            spacing: 5
                            Rectangle {
                                width: 6; height: 6; radius: 3
                                anchors.verticalCenter: parent.verticalCenter
                                color: legItem.item.live ? pane.style.primary : pane.style.tertiary
                            }
                            Text {
                                width: parent.width - 11
                                anchors.verticalCenter: parent.verticalCenter
                                elide: Text.ElideRight
                                text: legItem.item.app + " · " + pane.activity.fmtDuration(legItem.item.sec)
                                color: legHov.containsMouse ? pane.style.primary : (legItem.item.live ? pane.style.fg : pane.style.fgMuted)
                                font { family: pane.style.fontSans; pixelSize: 11; weight: legItem.item.live ? Font.DemiBold : Font.Normal }
                            }
                        }
                        MouseArea {
                            id: legHov
                            anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor
                            onClicked: pane.jumpToBlock(legItem.item)
                        }
                    }
                }
            }
        }
    }

    // 02 · DIEGETIC SPECIMEN DISC RING (default) OR CLASSIC CARDS (configurable in Settings!)
    StrataDiscRing {
        visible: pane.config.quickControlStyle !== "cards"
        style: pane.style
        onMediaRequested: pane.requestTab("media")
    }

    Grid {
        visible: pane.config.quickControlStyle === "cards"
        width: parent.width
        columns: 3
        spacing: 8

        Repeater {
            model: [
                { id: "wifi",  label: "Wi-Fi",     on: Boolean(Ryoku.Toggles?.wifiOn),    sub: Boolean(Ryoku.Toggles?.wifiOn) ? "Connected" : "Off" },
                { id: "bt",    label: "Bluetooth", on: Boolean(Ryoku.Toggles?.btOn),      sub: Boolean(Ryoku.Toggles?.btOn) ? "Active" : "Off" },
                { id: "night", label: "Night",     on: Boolean(Ryoku.Toggles?.nightOn),   sub: Boolean(Ryoku.Toggles?.nightOn) ? "Warm" : "Off" },
                { id: "dnd",   label: "Quiet",     on: Boolean(Ryoku.Toggles?.dnd),       sub: Boolean(Ryoku.Toggles?.dnd) ? "Silenced" : "Off" },
                { id: "awake", label: "Awake",     on: Boolean(Ryoku.Toggles?.keepAwake), sub: Boolean(Ryoku.Toggles?.keepAwake) ? "Holding" : "Auto" },
                { id: "media", label: "Media",     on: Boolean(Ryoku.Media?.playing),     sub: Boolean(Ryoku.Media?.playing) ? "Playing" : "Open" }
            ]

            Rectangle {
                id: tCard
                required property var modelData
                width: Math.floor((pane.width - 16) / 3)
                height: 50
                radius: pane.style.cardRadius
                color: modelData.on ? pane.style.accentWash(0.22) : (tArea.containsMouse ? pane.style.hoverFill : pane.style.cardFill)
                border.width: modelData.on ? 1 : pane.style.cardBorderWidth
                border.color: modelData.on ? Qt.alpha(pane.style.primary, 0.55) : pane.style.cardBorder
                scale: tArea.pressed ? 0.96 : 1.0
                Behavior on color { enabled: !pane.style.reduceMotion; ColorAnimation { duration: 140 } }
                Behavior on scale { enabled: !pane.style.reduceMotion; NumberAnimation { duration: 90 } }

                Column {
                    anchors { left: parent.left; leftMargin: 11; right: parent.right; rightMargin: 8; verticalCenter: parent.verticalCenter }
                    spacing: 2
                    Text { width: parent.width; elide: Text.ElideRight; text: tCard.modelData.label; color: pane.style.fg; font { family: pane.style.fontSans; pixelSize: 12; weight: Font.DemiBold } }
                    Text { width: parent.width; elide: Text.ElideRight; text: tCard.modelData.sub; color: tCard.modelData.on ? pane.style.primary : pane.style.fgMuted; font { family: pane.style.fontSans; pixelSize: 10 } }
                }

                MouseArea {
                    id: tArea; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor
                    onClicked: {
                        const k = tCard.modelData.id;
                        if (k === "wifi" && Ryoku.Toggles?.toggleWifi) Ryoku.Toggles.toggleWifi();
                        else if (k === "bt" && Ryoku.Toggles?.toggleBt) Ryoku.Toggles.toggleBt();
                        else if (k === "night" && Ryoku.Toggles?.toggleNight) Ryoku.Toggles.toggleNight();
                        else if (k === "dnd" && Ryoku.Toggles?.toggleDnd) Ryoku.Toggles.toggleDnd();
                        else if (k === "awake" && Ryoku.Toggles?.toggleCaffeine) Ryoku.Toggles.toggleCaffeine();
                        else if (k === "media") pane.requestTab("media");
                    }
                }
            }
        }
    }

    // 03 · OUTPUT VOLUME CARD
    Rectangle {
        width: parent.width
        height: 54
        radius: pane.style.cardRadius
        color: pane.style.cardFill
        border.width: pane.style.cardBorderWidth
        border.color: pane.style.cardBorder

        Column {
            anchors { fill: parent; margins: 11 }
            spacing: 4
            Item {
                width: parent.width; height: 15
                Text {
                    anchors.left: parent.left; anchors.verticalCenter: parent.verticalCenter
                    text: pane.audioSink?.muted ? "Audio · Muted" : "Output Volume"
                    color: pane.style.fg
                    font { family: pane.style.fontSans; pixelSize: 12; weight: Font.DemiBold }
                }
                Text {
                    anchors.right: parent.right; anchors.verticalCenter: parent.verticalCenter
                    text: Math.round((pane.audioSink?.volume ?? 0) * 100) + "%"
                    color: pane.audioSink?.muted ? pane.style.error : pane.style.primary
                    font { family: pane.style.fontMono; pixelSize: 11; weight: Font.Bold }
                }
            }
            StrataSlider {
                style: pane.style
                value: pane.audioSink?.volume ?? 0
                muted: Boolean(pane.audioSink?.muted)
                onDraggingChanged: pane.interactingChanged(dragging)
                onMoved: v => {
                    if (!pane.audioSink) return;
                    if (pane.audioSink.muted) pane.audioSink.muted = false;
                    pane.audioSink.volume = v;
                }
            }
        }
    }

    // SYSTEM TRAY STRIP
    Rectangle {
        visible: Ryoku.Tray.items.length > 0
        width: parent.width
        height: 44
        radius: pane.style.cardRadius
        color: pane.style.cardFill
        border.width: pane.style.cardBorderWidth
        border.color: pane.style.cardBorder

        Row {
            anchors { left: parent.left; leftMargin: 12; verticalCenter: parent.verticalCenter }
            spacing: 8
            Text {
                anchors.verticalCenter: parent.verticalCenter
                text: "Tray"
                color: pane.style.fgMuted
                font { family: pane.style.fontSans; pixelSize: 11; weight: Font.DemiBold }
            }
            Repeater {
                model: Ryoku.Tray.items
                Rectangle {
                    id: tPill
                    required property var modelData
                    width: 28; height: 28; radius: 8
                    anchors.verticalCenter: parent.verticalCenter
                    color: tHov.containsMouse ? pane.style.hoverFill : "transparent"
                    scale: tHov.pressed ? 0.90 : 1.0
                    Behavior on scale { enabled: !pane.style.reduceMotion; NumberAnimation { duration: 90 } }

                    Image {
                        id: tIcon
                        anchors.centerIn: parent
                        width: 17; height: 17
                        source: tPill.modelData.iconPath
                            ? "file://" + tPill.modelData.iconPath
                            : Quickshell.iconPath(tPill.modelData.iconName || "", "application-x-executable")
                    }
                    MouseArea {
                        id: tHov
                        anchors.fill: parent
                        hoverEnabled: true
                        acceptedButtons: Qt.LeftButton | Qt.RightButton
                        cursorShape: Qt.PointingHandCursor
                        onClicked: event => {
                            const p = tIcon.mapToItem(null, event.x, event.y);
                            if (event.button === Qt.RightButton) Ryoku.Tray.contextMenu(tPill.modelData.service, p.x, p.y);
                            else Ryoku.Tray.activate(tPill.modelData.service, p.x, p.y);
                        }
                    }
                }
            }
        }
    }
}
