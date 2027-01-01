import QtQuick
import "../common"
import "../services"

// Now playing, volume, network, notifications and the control center, as
// bare line icons. Unread notifications show a red diamond on the bell.
// When the bar is short of room (see BarFit) the song's title gets shorter
// (levels 1 and 5) and then only its marker stays (7).
Row {
    id: root

    property var screen: null
    property int squeeze: 0
    readonly property real k: Math.max(0.6, Math.min(1.3, Settings.o.statusSize / 100))

    function titleCap(level) {
        return root.k * (level >= 7 ? 0 : (level >= 5 ? 60 : (level >= 1 ? 120 : 170)));
    }
    // The width the row would take at a squeeze level: every item at its
    // own width, the song's title cut to that level's length.
    function widthAt(level) {
        const items = [seal, bat, ai, vol, tray, net, bell, cc].filter(i => i.visible);
        let w = 0;
        for (let i = 0; i < items.length; i++)
            w += items[i].implicitWidth + (i > 0 ? root.spacing : 0);
        if (media.visible) {
            const cap = root.titleCap(level);
            w += root.spacing + 12 * root.k + marker.implicitWidth + (cap > 0 ? 6 * root.k + Math.min(title.implicitWidth, cap) : 0);
        }
        return w;
    }

    spacing: 4

    function isOpen(panel) {
        return ShellState.openPanel === panel && ShellState.panelScreen === root.screen;
    }

    BarItem {
        id: media
        k: root.k
        visible: Media.present && Media.title !== ""
        anchors.verticalCenter: parent.verticalCenter
        active: root.isOpen("media")
        label: I18n.t("nowPlaying") + ": " + Media.title
        opens: "media"
        on: root.screen
        onClicked: x => ShellState.toggle("media", root.screen, x)

        Marker {
            id: marker
            anchors.verticalCenter: parent.verticalCenter
            color: Media.playing ? Theme.khaki : Theme.text3
            live: Media.playing
        }
        Txt {
            id: title
            visible: root.titleCap(root.squeeze) > 0
            anchors.verticalCenter: parent.verticalCenter
            width: Math.min(implicitWidth, root.titleCap(root.squeeze))
            elide: Text.ElideRight
            text: Media.title
            font.pixelSize: Math.round(13 * root.k)
            color: Theme.text1
        }
    }

    // Streaming mode is on: what is personal is covered. A click ends it.
    BarItem {
        id: seal
        k: root.k
        visible: Privacy.on
        anchors.verticalCenter: parent.verticalCenter
        label: I18n.t("streamOn")
        onClicked: {
            // On because the screen is shared: Settings says why.
            if (Settings.o.streaming)
                Privacy.set(false);
            else
                ShellState.openSettings("system");
        }

        Icon {
            anchors.verticalCenter: parent.verticalCenter
            name: "eyeOff"
            size: 16 * root.k
            color: Theme.gold
        }
    }

    // A laptop's battery, where there is one.
    BarItem {
        id: bat
        k: root.k
        visible: Battery.present && Settings.o.statBattery
        anchors.verticalCenter: parent.verticalCenter
        active: root.isOpen("battery")
        label: I18n.t("battery") + " " + Battery.percent + "%"
        opens: "battery"
        on: root.screen
        onClicked: x => ShellState.toggle("battery", root.screen, x)

        Icon {
            visible: !Settings.o.statDials
            anchors.verticalCenter: parent.verticalCenter
            name: Battery.charging ? "bolt" : "battery"
            size: 16 * root.k
            color: Battery.level > 0 ? Theme.severityColor(Battery.level) : Theme.text2
        }
        Dial {
            visible: Settings.o.statDials
            anchors.verticalCenter: parent.verticalCenter
            size: 2 * Math.round(13 * root.k)
            icon: Battery.charging ? "bolt" : "battery"
            ratio: Battery.share
            color: Battery.level > 0 ? Theme.severityColor(Battery.level) : Theme.gold
        }
        Txt {
            anchors.verticalCenter: parent.verticalCenter
            text: Battery.percent
            weight: Font.Medium
            font.pixelSize: Math.round(13 * root.k)
            color: Battery.level > 0 ? Theme.severityColor(Battery.level) : Theme.text1
        }
    }

    // The AI in use: its mark and how much of its limit is spent. A gold
    // diamond while one waits for your answer; its ring turns while it works.
    BarItem {
        id: ai
        k: root.k
        visible: Ai.shown
        anchors.verticalCenter: parent.verticalCenter
        active: root.isOpen("ai")
        readonly property var limits: Ai.limits[Ai.current?.limits ?? ""] ?? null
        readonly property var window: ai.limits && !ai.limits.old ? Ai.worst(ai.limits) : null
        readonly property int pct: ai.window?.pct ?? -1
        readonly property int level: ai.pct >= 95 ? 2 : ai.pct >= 80 ? 1 : 0
        label: "AI" + (Ai.current ? " · " + Ai.current.name : "") + (ai.pct >= 0 ? " · " + ai.pct + "%" : "") + (Ai.asks.length > 0 ? " · " + I18n.t("aiWaits") : "")
        opens: "ai"
        on: root.screen
        onClicked: x => ShellState.toggle("ai", root.screen, x)
        onMiddleClicked: Ai.open(Ai.current, null)

        Item {
            anchors.verticalCenter: parent.verticalCenter
            width: 20 * root.k
            height: 20 * root.k

            AiMark {
                anchors.centerIn: parent
                size: 16 * root.k
                mark: Ai.current?.mark ?? ""
                icon: Ai.current?.icon ?? ""
                name: Ai.current?.name ?? ""
                color: root.isOpen("ai") ? Theme.select : Ai.running.length > 0 ? Theme.text1 : Theme.text2
            }
            // At work: two sparks go round it.
            Item {
                anchors.centerIn: parent
                width: 24 * root.k
                height: width
                visible: Ai.working
                rotation: atWork.t * 110 % 360
                Repeater {
                    model: 2
                    Rectangle {
                        required property int index
                        x: index === 0 ? 0 : parent.width - width
                        anchors.verticalCenter: parent.verticalCenter
                        width: 3
                        height: 3
                        radius: 1.5
                        color: Theme.gold
                    }
                }
                Pulse {
                    id: atWork
                    anchors.fill: parent
                    want: Ai.working
                }
            }
            Rectangle {
                visible: Ai.asks.length > 0
                x: 15 * root.k
                y: -1
                width: 6
                height: 6
                rotation: 45
                antialiasing: true
                color: Theme.gold
            }
        }
        Txt {
            anchors.verticalCenter: parent.verticalCenter
            visible: Settings.o.barAiPct && ai.pct >= 0
            text: ai.pct + "%"
            font.pixelSize: Math.round(13 * root.k)
            color: ai.level > 0 ? Theme.severityColor(ai.level) : Theme.text2
        }
    }

    BarItem {
        id: vol
        k: root.k
        anchors.verticalCenter: parent.verticalCenter
        label: I18n.t("volume") + " " + Math.round(Audio.volume * 100) + "%"
        opens: "cc"
        on: root.screen
        onClicked: x => ShellState.toggle("cc", root.screen, x)
        onRightClicked: x => {
            if (ShellState.openPanel === "media" && ShellState.soundTab === "mix" && ShellState.panelScreen === root.screen)
                ShellState.close();
            else
                ShellState.openSound("mix", root.screen, x);
        }
        onMiddleClicked: Audio.toggleMute()
        onScrolled: d => Audio.setVolume(Audio.volume + d * 0.05)

        Icon {
            visible: !Settings.o.statDials
            anchors.verticalCenter: parent.verticalCenter
            name: Audio.muted ? "volumeMute" : "volume"
            size: 16 * root.k
            color: Audio.muted ? Theme.badge : Theme.text2
        }
        Dial {
            visible: Settings.o.statDials
            anchors.verticalCenter: parent.verticalCenter
            size: 2 * Math.round(13 * root.k)
            icon: Audio.muted ? "volumeMute" : "volume"
            ratio: Audio.muted ? 0 : Audio.volume
            color: Audio.muted ? Theme.badge : Theme.gold
        }
        Txt {
            anchors.verticalCenter: parent.verticalCenter
            text: Math.round(Audio.volume * 100)
            weight: Font.Medium
            font.pixelSize: Math.round(13 * root.k)
            color: Theme.text1
        }
    }

    // The programs running in the background (the tray), in a small panel.
    // Always there, so its place is known before a program needs it.
    // A gold diamond while one of them asks for attention.
    BarItem {
        id: tray
        k: root.k
        visible: Settings.o.trayButton
        anchors.verticalCenter: parent.verticalCenter
        active: root.isOpen("tray")
        label: I18n.t("tray") + (Tray.count > 0 ? " · " + Tray.count : "")
        opens: "tray"
        on: root.screen
        onClicked: x => ShellState.toggle("tray", root.screen, x)

        Item {
            anchors.verticalCenter: parent.verticalCenter
            width: 18 * root.k
            height: 18 * root.k

            Icon {
                anchors.centerIn: parent
                name: "tray"
                size: 16 * root.k
                color: root.isOpen("tray") ? Theme.select : Theme.text2
            }
            Rectangle {
                visible: Tray.attention
                x: 13 * root.k
                y: -1
                width: 6
                height: 6
                rotation: 45
                antialiasing: true
                color: Theme.gold
            }
        }
    }

    BarItem {
        id: net
        k: root.k
        anchors.verticalCenter: parent.verticalCenter
        active: root.isOpen("network")
        label: I18n.t("network")
        opens: "network"
        on: root.screen
        onClicked: x => ShellState.toggle("network", root.screen, x)

        Icon {
            anchors.verticalCenter: parent.verticalCenter
            name: !Net.connected ? "netOff" : (Net.type === "wifi" ? "wifi" : "ethernet")
            size: 16 * root.k
            color: Net.connected ? Theme.text2 : Theme.text3
        }
    }

    BarItem {
        id: bell
        k: root.k
        property int before: Notifs.count
        anchors.verticalCenter: parent.verticalCenter
        label: I18n.t("notifications")
        opens: "cc"
        on: root.screen
        onClicked: x => ShellState.toggle("cc", root.screen, x)

        Item {
            anchors.verticalCenter: parent.verticalCenter
            width: 18 * root.k
            height: 18 * root.k

            Icon {
                id: bellIcon
                anchors.centerIn: parent
                name: Notifs.dnd ? "bellOff" : "bell"
                size: 16 * root.k
                color: Theme.text2
                transformOrigin: Item.Top
            }
            Sparks {
                id: bellSpark
                x: 9 * root.k
                y: 4 * root.k
                spread: 13
                spark: 4
                flareSize: 12
            }
            // A new one: the bell swings and throws a few sparks.
            Connections {
                target: Notifs
                function onCountChanged() {
                    if (Notifs.count > bell.before && Theme.live) {
                        ring.restart();
                        bellSpark.burst();
                    }
                    bell.before = Notifs.count;
                }
            }
            SequentialAnimation {
                id: ring
                NumberAnimation {
                    target: bellIcon
                    property: "rotation"
                    to: 20
                    duration: Math.max(1, Math.round(90 * Theme.k))
                    easing.type: Easing.InOutSine
                }
                NumberAnimation {
                    target: bellIcon
                    property: "rotation"
                    to: -16
                    duration: Math.max(1, Math.round(150 * Theme.k))
                    easing.type: Easing.InOutSine
                }
                NumberAnimation {
                    target: bellIcon
                    property: "rotation"
                    to: 11
                    duration: Math.max(1, Math.round(140 * Theme.k))
                    easing.type: Easing.InOutSine
                }
                NumberAnimation {
                    target: bellIcon
                    property: "rotation"
                    to: -6
                    duration: Math.max(1, Math.round(130 * Theme.k))
                    easing.type: Easing.InOutSine
                }
                NumberAnimation {
                    target: bellIcon
                    property: "rotation"
                    to: 0
                    duration: Math.max(1, Math.round(140 * Theme.k))
                    easing.type: Easing.InOutSine
                }
            }
            Badge {
                visible: Notifs.count > 0
                x: 9 * root.k
                y: -7
                size: Math.round(14 * Math.max(0.85, root.k))
                label: Notifs.count > 9 ? "9+" : String(Notifs.count)
            }
        }
    }

    BarItem {
        id: cc
        k: root.k
        anchors.verticalCenter: parent.verticalCenter
        active: root.isOpen("cc")
        label: I18n.t("controlCenter")
        opens: "cc"
        on: root.screen
        onClicked: x => ShellState.toggle("cc", root.screen, x)

        Icon {
            anchors.verticalCenter: parent.verticalCenter
            name: "sliders"
            size: 16 * root.k
            color: root.isOpen("cc") ? Theme.select : Theme.text2
        }
    }
}
