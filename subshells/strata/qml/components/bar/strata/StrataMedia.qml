import QtQuick
import Quickshell
import Quickshell.Services.Mpris
import shell.services as Ryoku

// Strata 2.9 Sound Deck: full-bleed architectural artwork stage, 36-bar acoustic
// waveform scrubber with hover time preview, ergonomic transport dock, and
// scroll-enabled Audio Console. Lazily loaded (0 MB RAM & 0% CPU when closed).
Column {
    id: hub
    required property var style
    property var audioSink: null
    property var audioSource: null
    property string sinkName: "System Output"
    property string sourceName: "Microphone"
    property int selectedIndex: 0
    property int clockTick: 0
    property bool showRemaining: false
    signal interactingChanged(bool busy)

    width: parent ? parent.width : 364
    spacing: 12

    // Smooth pane entrance
    opacity: 0
    property real enterOffset: 8
    transform: Translate {
        y: hub.enterOffset
        Behavior on y { enabled: !hub.style.reduceMotion; NumberAnimation { duration: 220; easing.type: Easing.OutExpo } }
    }
    Behavior on opacity { enabled: !hub.style.reduceMotion; NumberAnimation { duration: 200; easing.type: Easing.OutCubic } }
    Component.onCompleted: { opacity = 1; enterOffset = 0; }

    readonly property var players: {
        const raw = (Mpris.players && Mpris.players.values) ? Mpris.players.values : [];
        const out = [];
        for (let i = 0; i < raw.length; i++) {
            if (raw[i]) out.push(raw[i]);
        }
        if (out.length === 0 && Ryoku.Media?.player) out.push(Ryoku.Media.player);
        return out;
    }

    readonly property int safeIndex: players.length > 0 ? Math.min(selectedIndex, players.length - 1) : 0
    readonly property var activePlayer: players.length > 0 ? players[safeIndex] : null
    readonly property bool hasPlayer: activePlayer !== null
    readonly property bool isPlaying: Boolean(activePlayer && (activePlayer.isPlaying || activePlayer.playbackState === MprisPlaybackState.Playing))
    readonly property string artUrl: String(activePlayer?.trackArtUrl || "")
    readonly property string trackTitle: String(activePlayer?.trackTitle || (hasPlayer ? (activePlayer.identity || "Active Media") : "Sound Deck"))
    readonly property string trackArtist: String(activePlayer?.trackArtist || (hasPlayer ? (activePlayer.trackAlbum || "Ready to play") : "Open Valen, Spotify, YouTube, or MPV"))
    readonly property string trackAlbum: String(activePlayer?.trackAlbum || "")
    readonly property string playerIdentity: String(activePlayer?.identity || "Standby")
    readonly property real trackLength: Number(activePlayer?.length ?? 0)
    readonly property real trackPosition: {
        const _t = hub.clockTick;
        return Number(activePlayer?.position ?? 0);
    }
    readonly property bool hasTimeline: hasPlayer && trackLength > 0.5 && isFinite(trackLength)
    readonly property real progressRatio: hasTimeline ? Math.max(0, Math.min(1, trackPosition / trackLength)) : 0
    readonly property bool canSeekNow: hasPlayer && Boolean(activePlayer?.canSeek) && hasTimeline

    // Deterministic waveform profile seeded by trackTitle so every song has its own organic contour
    readonly property var waveProfile: {
        const seedStr = String(hub.trackTitle || "strata") + "|" + String(hub.trackArtist || "");
        let seed = 2166136261;
        for (let i = 0; i < seedStr.length; i++) {
            seed ^= seedStr.charCodeAt(i);
            seed = (seed * 16777619) >>> 0;
        }
        const bars = [];
        for (let i = 0; i < 36; i++) {
            seed = (seed * 1664525 + 1013904223) >>> 0;
            const rnd = (seed & 0xffff) / 65535.0;
            const env = 0.34 + 0.66 * Math.sin((i + 1) / 37.0 * Math.PI);
            const contour = 0.24 + 0.76 * (0.55 * rnd + 0.45 * Math.abs(Math.sin(i * 0.44 + rnd * 2.0)));
            bars.push(Math.max(0.18, Math.min(1.0, contour * env)));
        }
        return bars;
    }

    SystemClock {
        precision: SystemClock.Seconds
        onDateChanged: {
            if (hub.isPlaying && hub.hasTimeline) {
                hub.clockTick += 1;
                if (hub.activePlayer && typeof hub.activePlayer.positionChanged === "function") {
                    hub.activePlayer.positionChanged();
                }
            }
        }
    }

    function fmtTime(sec) {
        const s = Math.max(0, Math.floor(Number(sec) || 0));
        const hrs = Math.floor(s / 3600);
        const mins = Math.floor((s % 3600) / 60);
        const rem = s % 60;
        const p2 = n => (n < 10 ? "0" + n : "" + n);
        return hrs > 0 ? (hrs + ":" + p2(mins) + ":" + p2(rem)) : (p2(mins) + ":" + p2(rem));
    }

    function togglePlay() {
        if (activePlayer && typeof activePlayer.togglePlaying === "function") activePlayer.togglePlaying();
        else if (Ryoku.Media?.toggle) Ryoku.Media.toggle();
    }

    function jumpBy(delta) {
        if (!activePlayer) return;
        if (typeof activePlayer.seek === "function") activePlayer.seek(delta);
        else if (hasTimeline) activePlayer.position = Math.max(0, Math.min(trackLength, trackPosition + delta));
        hub.clockTick += 1;
    }

    function cycleLoop() {
        if (!activePlayer || !activePlayer.loopSupported) return;
        if (activePlayer.loopState === MprisLoopState.None) activePlayer.loopState = MprisLoopState.Playlist;
        else if (activePlayer.loopState === MprisLoopState.Playlist) activePlayer.loopState = MprisLoopState.Track;
        else activePlayer.loopState = MprisLoopState.None;
    }

    function stepMasterVolume(deltaY) {
        if (!hub.audioSink) return;
        const step = deltaY > 0 ? 0.05 : -0.05;
        if (hub.audioSink.muted && step > 0) hub.audioSink.muted = false;
        hub.audioSink.volume = Math.max(0, Math.min(1, (hub.audioSink.volume ?? 0) + step));
    }

    // =========================================================================
    // 1. FULL-BLEED EDITORIAL ARTWORK STAGE (Crisp Art + Floating Glass Pills)
    // =========================================================================
    Rectangle {
        id: coverStage
        width: parent.width
        height: hub.hasPlayer ? 186 : 122
        radius: hub.style.cardRadius + 2
        clip: true
        color: hub.style.cardFill
        border.width: hub.style.cardBorderWidth
        border.color: hub.isPlaying ? Qt.alpha(hub.style.primary, 0.36) : hub.style.cardBorder
        Behavior on height { enabled: !hub.style.reduceMotion; NumberAnimation { duration: 220; easing.type: Easing.OutExpo } }

        // Vivid full-bleed cover art or YouTube thumbnail
        Image {
            id: coverImg
            anchors.fill: parent
            visible: hub.artUrl.length > 0
            source: hub.artUrl
            sourceSize.width: 480
            sourceSize.height: 360
            fillMode: Image.PreserveAspectCrop
            asynchronous: true
            smooth: true
        }

        // Architectural Standby Canvas when no artwork is available (0% idle CPU)
        Canvas {
            id: standbyArt
            anchors.fill: parent
            visible: hub.artUrl.length === 0 || coverImg.status === Image.Error
            property color colPri: hub.style.primary
            property color colTer: hub.style.tertiary
            property color colLine: hub.style.wash(0.14)
            onColPriChanged: requestPaint()
            onVisibleChanged: if (visible) requestPaint()
            onPaint: {
                const ctx = getContext("2d");
                ctx.clearRect(0, 0, width, height);
                const cx = width * 0.78;
                const cy = height * 0.44;
                for (let i = 1; i <= 4; i++) {
                    ctx.strokeStyle = (i === 2) ? Qt.alpha(colPri, 0.32) : colLine;
                    ctx.lineWidth = (i === 2) ? 1.5 : 1.0;
                    ctx.beginPath();
                    ctx.arc(cx, cy, i * 22, 0, Math.PI * 2);
                    ctx.stroke();
                }
                ctx.strokeStyle = Qt.alpha(colTer, 0.24);
                ctx.lineWidth = 1;
                ctx.beginPath();
                ctx.moveTo(cx - 96, cy); ctx.lineTo(cx + 96, cy);
                ctx.moveTo(cx, cy - 96); ctx.lineTo(cx, cy + 96);
                ctx.stroke();
            }
        }

        // Crisp directional bottom scrim: vivid art above, ultra-legible text below
        Rectangle {
            anchors.fill: parent
            gradient: Gradient {
                orientation: Gradient.Vertical
                GradientStop { position: 0.00; color: Qt.alpha(hub.style.surface, hub.artUrl.length > 0 ? 0.28 : 0.04) }
                GradientStop { position: 0.38; color: Qt.alpha(hub.style.surface, hub.artUrl.length > 0 ? 0.14 : 0.12) }
                GradientStop { position: 0.72; color: Qt.alpha(hub.style.surface, hub.style.isLight ? 0.78 : 0.74) }
                GradientStop { position: 1.00; color: Qt.alpha(hub.style.surface, hub.style.isLight ? 0.96 : 0.94) }
            }
        }

        // Click anywhere on the cover stage to play/pause
        MouseArea {
            id: stageArea
            anchors.fill: parent
            hoverEnabled: true
            cursorShape: hub.hasPlayer ? Qt.PointingHandCursor : Qt.ArrowCursor
            onClicked: if (hub.hasPlayer) hub.togglePlay()
        }

        // Top Floating Glass Bar: Multi-Source Switcher Pills + Status Badge
        Item {
            anchors { top: parent.top; left: parent.left; right: parent.right; margins: 10 }
            height: 24
            z: 2

            Flickable {
                anchors { left: parent.left; right: statePill.left; rightMargin: 8; top: parent.top; bottom: parent.bottom }
                contentWidth: srcRow.implicitWidth
                clip: true
                flickableDirection: Flickable.HorizontalFlick

                Row {
                    id: srcRow
                    spacing: 6
                    height: parent.height

                    Rectangle {
                        visible: hub.players.length === 0
                        height: 22; width: stbyLbl.implicitWidth + 16; radius: 11
                        color: Qt.alpha(hub.style.surface, 0.76)
                        border.width: 1; border.color: hub.style.frameBorder
                        Text {
                            id: stbyLbl; anchors.centerIn: parent
                            text: "SOUND DECK"
                            color: hub.style.primary
                            font { family: hub.style.fontMono; pixelSize: 9; weight: Font.Bold; letterSpacing: 0.8 }
                        }
                    }

                    Repeater {
                        model: hub.players.length
                        Rectangle {
                            id: sp
                            required property int index
                            readonly property var pl: hub.players[index]
                            readonly property bool chosen: index === hub.safeIndex
                            readonly property bool plPlaying: Boolean(pl && (pl.isPlaying || pl.playbackState === MprisPlaybackState.Playing))
                            height: 22; width: spIn.implicitWidth + 16; radius: 11
                            color: chosen ? Qt.alpha(hub.style.surface, 0.88) : Qt.alpha(hub.style.surface, 0.62)
                            border.width: 1
                            border.color: chosen ? hub.style.primary : hub.style.frameBorder
                            Behavior on border.color { enabled: !hub.style.reduceMotion; ColorAnimation { duration: 140 } }

                            Row {
                                id: spIn; anchors.centerIn: parent; spacing: 5
                                Rectangle {
                                    width: 6; height: 6; radius: 3
                                    anchors.verticalCenter: parent.verticalCenter
                                    color: sp.plPlaying ? hub.style.tertiary : hub.style.fgMuted
                                }
                                Text {
                                    anchors.verticalCenter: parent.verticalCenter
                                    text: String(sp.pl?.identity || "Player")
                                    color: sp.chosen ? hub.style.fg : hub.style.fgMuted
                                    font { family: hub.style.fontSans; pixelSize: 10; weight: sp.chosen ? Font.Bold : Font.Medium }
                                }
                            }
                            MouseArea {
                                anchors.fill: parent; cursorShape: Qt.PointingHandCursor
                                onClicked: hub.selectedIndex = sp.index
                            }
                        }
                    }
                }
            }

            // Right Status Badge
            Rectangle {
                id: statePill
                anchors { right: parent.right; verticalCenter: parent.verticalCenter }
                height: 22
                width: stateRow.implicitWidth + 14
                radius: 11
                color: Qt.alpha(hub.style.surface, 0.78)
                border.width: 1
                border.color: hub.isPlaying ? Qt.alpha(hub.style.tertiary, 0.65) : hub.style.frameBorder

                Row {
                    id: stateRow
                    anchors.centerIn: parent
                    spacing: 5
                    Rectangle {
                        width: 6; height: 6; radius: 3
                        anchors.verticalCenter: parent.verticalCenter
                        color: hub.isPlaying ? hub.style.tertiary : hub.style.fgMuted
                    }
                    Text {
                        anchors.verticalCenter: parent.verticalCenter
                        text: hub.isPlaying ? "PLAYING" : (hub.hasPlayer ? "PAUSED" : "STANDBY")
                        color: hub.isPlaying ? hub.style.tertiary : hub.style.fgMuted
                        font { family: hub.style.fontMono; pixelSize: 9; weight: Font.Bold; letterSpacing: 0.7 }
                    }
                }
            }
        }

        // Bottom Editorial Track Typography over Scrim
        Column {
            anchors { left: parent.left; right: parent.right; bottom: parent.bottom; leftMargin: 14; rightMargin: 14; bottomMargin: 12 }
            spacing: 2
            z: 2

            Text {
                visible: hub.hasPlayer && hub.trackAlbum.length > 0 && hub.trackAlbum !== hub.trackTitle
                width: parent.width; elide: Text.ElideRight
                text: hub.trackAlbum.toUpperCase()
                color: hub.style.primary
                font { family: hub.style.fontMono; pixelSize: 9; weight: Font.Bold; letterSpacing: 0.8 }
            }

            Text {
                width: parent.width
                text: hub.trackTitle
                elide: Text.ElideRight
                maximumLineCount: 2
                wrapMode: Text.WordWrap
                color: hub.style.fg
                font { family: hub.style.fontDisplay; pixelSize: 22; weight: Font.Bold; letterSpacing: 0.3 }
            }

            Text {
                width: parent.width
                text: hub.trackArtist
                elide: Text.ElideRight
                color: hub.hasPlayer ? Qt.alpha(hub.style.fg, 0.80) : hub.style.fgMuted
                font { family: hub.style.fontSans; pixelSize: 12; weight: Font.Medium }
            }
        }
    }

    // =========================================================================
    // 2. CALIBRATED WAVEFORM SCRUBBER + STUDIO TRANSPORT DOCK
    // =========================================================================
    Rectangle {
        visible: hub.hasPlayer
        width: parent.width
        implicitHeight: deckCol.implicitHeight + 24
        radius: hub.style.cardRadius
        color: hub.style.cardFill
        border.width: hub.style.cardBorderWidth
        border.color: hub.style.cardBorder

        Column {
            id: deckCol
            anchors { left: parent.left; right: parent.right; top: parent.top; margins: 12 }
            spacing: 10

            // 36-Bar Acoustic Waveform Scrubber (or Live Stream badge when no duration)
            Column {
                visible: hub.hasTimeline
                width: parent.width
                spacing: 5

                Item {
                    id: waveWrap
                    width: parent.width
                    height: 36
                    property real hoverRatio: -1
                    readonly property real activeRatio: waveArea.pressed ? Math.max(0, Math.min(1, waveArea.mouseX / Math.max(1, width))) : hub.progressRatio

                    Canvas {
                        id: waveCanvas
                        anchors.fill: parent
                        property real prog: waveWrap.activeRatio
                        property real hov: waveWrap.hoverRatio
                        property var prof: hub.waveProfile
                        property color colPri: hub.style.primary
                        property color colTer: hub.style.tertiary
                        property color colIdle: hub.style.wash(0.20)
                        property color colHov: hub.style.wash(0.42)

                        onProgChanged: requestPaint()
                        onHovChanged: requestPaint()
                        onProfChanged: requestPaint()
                        onColPriChanged: requestPaint()
                        onWidthChanged: requestPaint()

                        onPaint: {
                            const ctx = getContext("2d");
                            ctx.clearRect(0, 0, width, height);
                            const bars = prof || [];
                            const n = bars.length;
                            if (n === 0 || width <= 0) return;

                            const step = width / n;
                            const bw = Math.max(2.5, Math.min(5.0, step - 3.0));
                            const midY = height / 2;

                            for (let i = 0; i < n; i++) {
                                const frac = (i + 0.5) / n;
                                const h = Math.max(4, bars[i] * (height - 6));
                                const x = i * step + (step - bw) / 2;
                                const y = midY - h / 2;

                                if (frac <= prog) {
                                    ctx.fillStyle = colPri;
                                } else if (hov >= 0 && frac <= hov) {
                                    ctx.fillStyle = colHov;
                                } else {
                                    ctx.fillStyle = colIdle;
                                }

                                const r = Math.min(bw / 2, h / 2);
                                ctx.beginPath();
                                if (ctx.roundedRect) ctx.roundedRect(x, y, bw, h, r, r);
                                else ctx.rect(x, y, bw, h);
                                ctx.fill();
                            }

                            // Crisp vertical hover/drag playhead needle
                            if (hov >= 0 && hub.canSeekNow) {
                                const nx = Math.max(1, Math.min(width - 1, hov * width));
                                ctx.fillStyle = colTer;
                                ctx.fillRect(nx - 1, 1, 2, height - 2);
                            }
                        }
                    }

                    MouseArea {
                        id: waveArea
                        anchors.fill: parent
                        hoverEnabled: true
                        cursorShape: hub.canSeekNow ? Qt.PointingHandCursor : Qt.ArrowCursor
                        onPressed: event => {
                            hub.interactingChanged(true);
                            if (hub.canSeekNow) {
                                const r = Math.max(0, Math.min(1, event.x / Math.max(1, width)));
                                waveWrap.hoverRatio = r;
                                hub.activePlayer.position = r * hub.trackLength;
                                hub.clockTick += 1;
                            }
                        }
                        onPositionChanged: event => {
                            const r = Math.max(0, Math.min(1, event.x / Math.max(1, width)));
                            waveWrap.hoverRatio = r;
                            if (waveArea.pressed && hub.canSeekNow) {
                                hub.activePlayer.position = r * hub.trackLength;
                                hub.clockTick += 1;
                            }
                        }
                        onReleased: hub.interactingChanged(false)
                        onExited: if (!waveArea.pressed) waveWrap.hoverRatio = -1
                    }
                }

                // Timestamps row (Elapsed · Hover Preview · Clickable Remaining/Total)
                Item {
                    width: parent.width
                    height: 14

                    Text {
                        anchors.left: parent.left
                        text: hub.fmtTime(hub.trackPosition)
                        color: hub.style.fg
                        font { family: hub.style.fontMono; pixelSize: 10; weight: Font.Bold }
                    }

                    Text {
                        visible: waveWrap.hoverRatio >= 0 && hub.canSeekNow
                        anchors.horizontalCenter: parent.horizontalCenter
                        text: "SEEK " + hub.fmtTime(waveWrap.hoverRatio * hub.trackLength)
                        color: hub.style.tertiary
                        font { family: hub.style.fontMono; pixelSize: 9; weight: Font.Black; letterSpacing: 0.6 }
                    }

                    Text {
                        anchors.right: parent.right
                        text: hub.showRemaining
                            ? ("-" + hub.fmtTime(Math.max(0, hub.trackLength - hub.trackPosition)))
                            : hub.fmtTime(hub.trackLength)
                        color: remHov.containsMouse ? hub.style.primary : hub.style.fgMuted
                        font { family: hub.style.fontMono; pixelSize: 10; weight: Font.Medium }
                        MouseArea {
                            id: remHov
                            anchors.fill: parent; anchors.margins: -4
                            hoverEnabled: true; cursorShape: Qt.PointingHandCursor
                            onClicked: hub.showRemaining = !hub.showRemaining
                        }
                    }
                }
            }

            // Live Stream Indicator when track has no duration
            Rectangle {
                visible: !hub.hasTimeline
                width: parent.width; height: 26; radius: 8
                color: Qt.alpha(hub.style.surface, 0.50)
                Row {
                    anchors.centerIn: parent; spacing: 6
                    Rectangle { width: 6; height: 6; radius: 3; anchors.verticalCenter: parent.verticalCenter; color: hub.isPlaying ? hub.style.tertiary : hub.style.fgMuted }
                    Text { anchors.verticalCenter: parent.verticalCenter; text: hub.isPlaying ? "LIVE AUDIO STREAM" : "READY"; color: hub.style.fgMuted; font { family: hub.style.fontMono; pixelSize: 9; weight: Font.Bold; letterSpacing: 0.8 } }
                }
            }

            // Balanced Studio Transport Bar (zero dead controls)
            Item {
                width: parent.width
                height: 44

                // Left Shuffle toggle (only if supported)
                Rectangle {
                    id: shufBtn
                    visible: Boolean(hub.activePlayer?.shuffleSupported)
                    readonly property bool isOn: Boolean(hub.activePlayer?.shuffle)
                    anchors { left: parent.left; verticalCenter: parent.verticalCenter }
                    width: 30; height: 30; radius: 15
                    color: isOn ? hub.style.accentWash(0.24) : (shufHov.containsMouse ? hub.style.hoverFill : "transparent")
                    scale: shufHov.pressed ? 0.90 : 1.0
                    Behavior on scale { enabled: !hub.style.reduceMotion; NumberAnimation { duration: 90 } }
                    StrataIcon { anchors.centerIn: parent; width: 13; height: 13; name: "shuffle"; tint: shufBtn.isOn ? hub.style.primary : hub.style.fgMuted }
                    MouseArea { id: shufHov; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor; onClicked: if (hub.activePlayer) hub.activePlayer.shuffle = !hub.activePlayer.shuffle }
                }

                // Centered Core Transport Cluster
                Row {
                    anchors.centerIn: parent
                    spacing: 8

                    Rectangle {
                        visible: Boolean(hub.activePlayer?.canGoPrevious)
                        width: 34; height: 34; radius: 17
                        anchors.verticalCenter: parent.verticalCenter
                        color: prevHov.containsMouse ? hub.style.hoverFill : "transparent"
                        scale: prevHov.pressed ? 0.88 : (prevHov.containsMouse ? 1.08 : 1.0)
                        Behavior on scale { enabled: !hub.style.reduceMotion; NumberAnimation { duration: 120; easing.type: Easing.OutCubic } }
                        StrataIcon { anchors.centerIn: parent; width: 14; height: 14; name: "prev"; tint: hub.style.fg }
                        MouseArea { id: prevHov; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor; onClicked: if (hub.activePlayer) hub.activePlayer.previous() }
                    }

                    Rectangle {
                        visible: hub.canSeekNow
                        width: 34; height: 28; radius: 14
                        anchors.verticalCenter: parent.verticalCenter
                        color: rwHov.containsMouse ? hub.style.hoverFill : Qt.alpha(hub.style.surface, 0.45)
                        scale: rwHov.pressed ? 0.90 : 1.0
                        Behavior on scale { enabled: !hub.style.reduceMotion; NumberAnimation { duration: 90 } }
                        Text { anchors.centerIn: parent; text: "-10"; color: hub.style.fgMuted; font { family: hub.style.fontMono; pixelSize: 9; weight: Font.Bold } }
                        MouseArea { id: rwHov; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor; onClicked: hub.jumpBy(-10) }
                    }

                    // Hero Pill Play / Pause
                    Rectangle {
                        width: 54; height: 40; radius: hub.style.styleName === "lithic" ? 6 : 20
                        anchors.verticalCenter: parent.verticalCenter
                        color: hub.style.primary
                        scale: playHov.pressed ? 0.90 : (playHov.containsMouse ? 1.06 : 1.0)
                        Behavior on scale { enabled: !hub.style.reduceMotion; NumberAnimation { duration: 130; easing.type: Easing.OutBack } }
                        StrataIcon { anchors.centerIn: parent; width: 16; height: 16; name: hub.isPlaying ? "pause" : "play"; tint: hub.style.accentFg }
                        MouseArea { id: playHov; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor; onClicked: hub.togglePlay() }
                    }

                    Rectangle {
                        visible: hub.canSeekNow
                        width: 34; height: 28; radius: 14
                        anchors.verticalCenter: parent.verticalCenter
                        color: ffHov.containsMouse ? hub.style.hoverFill : Qt.alpha(hub.style.surface, 0.45)
                        scale: ffHov.pressed ? 0.90 : 1.0
                        Behavior on scale { enabled: !hub.style.reduceMotion; NumberAnimation { duration: 90 } }
                        Text { anchors.centerIn: parent; text: "+10"; color: hub.style.fgMuted; font { family: hub.style.fontMono; pixelSize: 9; weight: Font.Bold } }
                        MouseArea { id: ffHov; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor; onClicked: hub.jumpBy(10) }
                    }

                    Rectangle {
                        visible: Boolean(hub.activePlayer?.canGoNext)
                        width: 34; height: 34; radius: 17
                        anchors.verticalCenter: parent.verticalCenter
                        color: nextHov.containsMouse ? hub.style.hoverFill : "transparent"
                        scale: nextHov.pressed ? 0.88 : (nextHov.containsMouse ? 1.08 : 1.0)
                        Behavior on scale { enabled: !hub.style.reduceMotion; NumberAnimation { duration: 120; easing.type: Easing.OutCubic } }
                        StrataIcon { anchors.centerIn: parent; width: 14; height: 14; name: "next"; tint: hub.style.fg }
                        MouseArea { id: nextHov; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor; onClicked: if (hub.activePlayer) hub.activePlayer.next() }
                    }
                }

                // Right Repeat toggle (only if supported)
                Rectangle {
                    id: loopBtn
                    visible: Boolean(hub.activePlayer?.loopSupported)
                    readonly property bool isOn: visible && hub.activePlayer.loopState !== MprisLoopState.None
                    readonly property bool isTrack: visible && hub.activePlayer.loopState === MprisLoopState.Track
                    anchors { right: parent.right; verticalCenter: parent.verticalCenter }
                    width: 30; height: 30; radius: 15
                    color: isOn ? hub.style.accentWash(0.24) : (loopHov.containsMouse ? hub.style.hoverFill : "transparent")
                    scale: loopHov.pressed ? 0.90 : 1.0
                    Behavior on scale { enabled: !hub.style.reduceMotion; NumberAnimation { duration: 90 } }
                    StrataIcon { anchors.centerIn: parent; width: 13; height: 13; name: loopBtn.isTrack ? "repeat-one" : "repeat"; tint: loopBtn.isOn ? hub.style.primary : hub.style.fgMuted }
                    MouseArea { id: loopHov; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor; onClicked: hub.cycleLoop() }
                }
            }
        }
    }

    // =========================================================================
    // 3. PRECISION AUDIO CONSOLE (Channel Strip Faders + Wheel Volume Support)
    // =========================================================================
    Rectangle {
        width: parent.width
        implicitHeight: mixCol.implicitHeight + 24
        radius: hub.style.cardRadius
        color: hub.style.cardFill
        border.width: hub.style.cardBorderWidth
        border.color: hub.style.cardBorder

        WheelHandler {
            acceptedDevices: PointerDevice.Mouse | PointerDevice.TouchPad
            onWheel: event => hub.stepMasterVolume(event.angleDelta.y)
        }

        Column {
            id: mixCol
            anchors { left: parent.left; right: parent.right; top: parent.top; margins: 12 }
            spacing: 12

            // Console Header
            Item {
                width: parent.width
                height: 15
                Text {
                    anchors.left: parent.left
                    text: "AUDIO CONSOLE"
                    color: hub.style.fgMuted
                    font { family: hub.style.fontMono; pixelSize: 9; weight: Font.Bold; letterSpacing: 0.9 }
                }
                Text {
                    anchors.right: parent.right
                    text: "SCROLL TO ADJUST"
                    color: Qt.alpha(hub.style.fgMuted, 0.70)
                    font { family: hub.style.fontMono; pixelSize: 8; weight: Font.Medium; letterSpacing: 0.6 }
                }
            }

            // OUT: Master Output Channel Strip
            Column {
                width: parent.width
                spacing: 6

                Item {
                    width: parent.width; height: 24
                    Row {
                        anchors { left: parent.left; right: oPct.left; rightMargin: 8; verticalCenter: parent.verticalCenter }
                        spacing: 8

                        Rectangle {
                            height: 22; width: 42; radius: 7
                            anchors.verticalCenter: parent.verticalCenter
                            color: hub.audioSink?.muted ? Qt.alpha(hub.style.error, 0.22) : hub.style.accentWash(0.20)
                            scale: spkArea.pressed ? 0.92 : 1.0
                            Behavior on scale { enabled: !hub.style.reduceMotion; NumberAnimation { duration: 90 } }
                            Row {
                                anchors.centerIn: parent; spacing: 3
                                StrataIcon { anchors.verticalCenter: parent.verticalCenter; width: 11; height: 11; name: hub.audioSink?.muted ? "muted" : "speaker"; tint: hub.audioSink?.muted ? hub.style.error : hub.style.primary }
                                Text { anchors.verticalCenter: parent.verticalCenter; text: "OUT"; color: hub.audioSink?.muted ? hub.style.error : hub.style.primary; font { family: hub.style.fontMono; pixelSize: 9; weight: Font.Black } }
                            }
                            MouseArea { id: spkArea; anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: if (hub.audioSink) hub.audioSink.muted = !hub.audioSink.muted }
                        }

                        Text {
                            width: parent.width - 50
                            anchors.verticalCenter: parent.verticalCenter
                            elide: Text.ElideRight
                            text: hub.audioSink?.muted ? (hub.sinkName + " · Muted") : hub.sinkName
                            color: hub.style.fg
                            font { family: hub.style.fontSans; pixelSize: 12; weight: Font.DemiBold }
                        }
                    }

                    Text {
                        id: oPct
                        anchors { right: parent.right; verticalCenter: parent.verticalCenter }
                        text: Math.round((hub.audioSink?.volume ?? 0) * 100) + "%"
                        color: hub.audioSink?.muted ? hub.style.error : hub.style.primary
                        font { family: hub.style.fontMono; pixelSize: 11; weight: Font.Bold }
                    }
                }

                StrataSlider {
                    style: hub.style
                    value: hub.audioSink?.volume ?? 0
                    muted: Boolean(hub.audioSink?.muted)
                    onDraggingChanged: hub.interactingChanged(dragging)
                    onMoved: v => {
                        if (!hub.audioSink) return;
                        if (hub.audioSink.muted) hub.audioSink.muted = false;
                        hub.audioSink.volume = v;
                    }
                }
            }

            // APP: Per-Player Channel Strip (only when supported)
            Column {
                visible: hub.hasPlayer && Boolean(hub.activePlayer?.volumeSupported)
                width: parent.width
                spacing: 6

                Item {
                    width: parent.width; height: 22
                    Row {
                        anchors { left: parent.left; right: aPct.left; rightMargin: 8; verticalCenter: parent.verticalCenter }
                        spacing: 8

                        Rectangle {
                            height: 20; width: 42; radius: 7
                            anchors.verticalCenter: parent.verticalCenter
                            color: Qt.alpha(hub.style.tertiary, 0.18)
                            Text { anchors.centerIn: parent; text: "APP"; color: hub.style.tertiary; font { family: hub.style.fontMono; pixelSize: 9; weight: Font.Black } }
                        }

                        Text {
                            width: parent.width - 50
                            anchors.verticalCenter: parent.verticalCenter
                            elide: Text.ElideRight
                            text: hub.playerIdentity
                            color: hub.style.fgMuted
                            font { family: hub.style.fontSans; pixelSize: 12; weight: Font.Medium }
                        }
                    }

                    Text {
                        id: aPct
                        anchors { right: parent.right; verticalCenter: parent.verticalCenter }
                        text: Math.round((hub.activePlayer?.volume ?? 1) * 100) + "%"
                        color: hub.style.tertiary
                        font { family: hub.style.fontMono; pixelSize: 11; weight: Font.Bold }
                    }
                }

                StrataSlider {
                    style: hub.style
                    value: hub.activePlayer?.volume ?? 1
                    fillColor: hub.style.tertiary
                    onDraggingChanged: hub.interactingChanged(dragging)
                    onMoved: v => { if (hub.activePlayer && hub.activePlayer.volumeSupported) hub.activePlayer.volume = v; }
                }
            }

            // MIC: Microphone Input Channel Strip (hidden if no input device)
            Column {
                visible: hub.audioSource !== null
                width: parent.width
                spacing: 6

                Item {
                    width: parent.width; height: 22
                    Row {
                        anchors { left: parent.left; right: mPct.left; rightMargin: 8; verticalCenter: parent.verticalCenter }
                        spacing: 8

                        Rectangle {
                            height: 20; width: 42; radius: 7
                            anchors.verticalCenter: parent.verticalCenter
                            color: hub.audioSource?.muted ? Qt.alpha(hub.style.error, 0.22) : hub.style.wash(0.10)
                            scale: micArea.pressed ? 0.92 : 1.0
                            Behavior on scale { enabled: !hub.style.reduceMotion; NumberAnimation { duration: 90 } }
                            Row {
                                anchors.centerIn: parent; spacing: 3
                                StrataIcon { anchors.verticalCenter: parent.verticalCenter; width: 10; height: 10; name: hub.audioSource?.muted ? "mic-muted" : "mic"; tint: hub.audioSource?.muted ? hub.style.error : hub.style.fg }
                                Text { anchors.verticalCenter: parent.verticalCenter; text: "MIC"; color: hub.audioSource?.muted ? hub.style.error : hub.style.fg; font { family: hub.style.fontMono; pixelSize: 9; weight: Font.Black } }
                            }
                            MouseArea { id: micArea; anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: if (hub.audioSource) hub.audioSource.muted = !hub.audioSource.muted }
                        }

                        Text {
                            width: parent.width - 50
                            anchors.verticalCenter: parent.verticalCenter
                            elide: Text.ElideRight
                            text: hub.audioSource?.muted ? (hub.sourceName + " · Muted") : hub.sourceName
                            color: hub.style.fgMuted
                            font { family: hub.style.fontSans; pixelSize: 12; weight: Font.Medium }
                        }
                    }

                    Text {
                        id: mPct
                        anchors { right: parent.right; verticalCenter: parent.verticalCenter }
                        text: Math.round((hub.audioSource?.volume ?? 0) * 100) + "%"
                        color: hub.audioSource?.muted ? hub.style.error : hub.style.fg
                        font { family: hub.style.fontMono; pixelSize: 11; weight: Font.Bold }
                    }
                }

                StrataSlider {
                    style: hub.style
                    value: hub.audioSource?.volume ?? 0
                    muted: Boolean(hub.audioSource?.muted)
                    fillColor: hub.style.fgMuted
                    onDraggingChanged: hub.interactingChanged(dragging)
                    onMoved: v => {
                        if (!hub.audioSource) return;
                        if (hub.audioSource.muted) hub.audioSource.muted = false;
                        hub.audioSource.volume = v;
                    }
                }
            }
        }
    }
}
