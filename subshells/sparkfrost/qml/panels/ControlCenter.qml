pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import "../common"
import "../services"

// The control center in the language of the game's menus: who and how long,
// now playing, quick toggles, sound (the general volume with the speakers'
// live level, the output device and the programs playing, each with its own
// volume), notifications and a quiet line of system figures. Each part
// arrives a stagger step after the one above it.
Column {
    id: root

    property bool devicesOpen: false
    readonly property int fresh: Math.max(0, Notifs.count - ShellState.notifSeen)
    // The programs are listed only while this panel is open.
    readonly property bool live: ShellState.openPanel === "cc"

    spacing: 12

    onLiveChanged: {
        Mixer.use(root.live);
        if (root.live)
            Updates.recount();
    }
    Component.onCompleted: {
        if (root.live) {
            Mixer.use(true);
            Updates.recount();
        }
    }
    Component.onDestruction: {
        if (root.live)
            Mixer.use(false);
    }

    // ── Title
    PanelTitle {
        width: root.width
        title: news.hovered ? Updates.sum : I18n.t("controlCenter")

        GlyphBtn {
            id: news
            visible: Updates.shown
            icon: "update"
            iconSize: 16
            count: Updates.waiting
            label: I18n.t("updates") + ": " + Updates.sum
            onClicked: Updates.open()
        }
        GlyphBtn {
            id: gear
            icon: "gear"
            onHoveredChanged: ShellState.expect("settings", null, gear.hovered)
            iconSize: 16
            label: I18n.t("settings")
            onClicked: ShellState.openSettings()
        }
        GlyphBtn {
            icon: Privacy.on ? "eyeOff" : "eye"
            iconSize: 16
            label: I18n.t("streaming")
            active: Privacy.on
            onClicked: Privacy.toggle()
        }
        GlyphBtn {
            icon: "lock"
            iconSize: 16
            label: I18n.t("lock")
            onClicked: {
                ShellState.close();
                Session.run("lock");
            }
        }
        GlyphBtn {
            icon: "power"
            iconSize: 16
            label: I18n.t("power")
            onClicked: Session.ask(ShellState.panelScreen?.name ?? "")
        }
    }

    // ── Your tags, from the workshop
    Reveal {
        visible: Settings.o.tagCentre && Tags.own
        width: root.width
        order: 0

        Flow {
            id: tagRow
            width: root.width
            spacing: 8

            TitleTag {
                room: tagRow.width
                text: Profile.titleTag
                design: Tags.current
            }
            Repeater {
                model: Tags.extras
                TitleTag {
                    room: tagRow.width
                    required property var modelData
                    text: Profile.titleTag
                    design: modelData
                }
            }
        }
    }

    Reveal {
        width: root.width
        order: 0

        Row {
            spacing: 8

            Txt {
                text: Privacy.on ? I18n.t("streamOn") : Sys.user + "@" + Sys.hostname
                font.pixelSize: 13
                weight: Font.Medium
            }
            Txt {
                text: "·"
                font.pixelSize: 13
                color: Theme.text3
            }
            Txt {
                text: I18n.cap(I18n.t("upFor"))
                font.pixelSize: 12
                color: Theme.gold
            }
            Txt {
                text: Sys.formatUptime(Sys.uptime)
                font.pixelSize: 12
            }
        }
    }

    // ── Straight to a page of the sound panel
    Reveal {
        width: root.width
        order: 0

        Row {
            width: root.width
            spacing: 8

            Repeater {
                model: [["play", "playback"], ["mix", "mixer"], ["eq", "equalizer"]]

                delegate: JumpCard {
                    required property var modelData
                    width: (root.width - 16) / 3
                    page: modelData[0]
                    text: I18n.t(modelData[1])
                    onClicked: ShellState.openSound(modelData[0], ShellState.panelScreen, -1)
                }
            }
        }
    }

    // ── Now playing
    Reveal {
        visible: Media.present
        width: root.width
        order: 1

        MusicCard {
            width: root.width
        }
    }

    // ── Quick toggles
    SectionLabel {
        width: root.width
        text: I18n.t("toggles")
        order: 2
    }
    Reveal {
        width: root.width
        order: 3

        Grid {
            width: root.width
            columns: 3
            spacing: 8

            // Wi-Fi where there is a card; on a cable only, the connection
            // itself, which opens the network panel.
            QuickToggle {
                width: (root.width - 16) / 3
                icon: Net.hasWifi ? (Net.wifiEnabled ? "wifi" : "wifiOff") : (Net.connected ? "ethernet" : "netOff")
                text: Net.hasWifi ? I18n.t("wifi") : I18n.t("cable")
                on: Net.hasWifi ? Net.wifiEnabled : Net.connected
                onClicked: {
                    if (Net.hasWifi)
                        Net.setWifi(!Net.wifiEnabled);
                    else
                        ShellState.toggle("network", ShellState.panelScreen, ShellState.anchorX);
                }
            }
            QuickToggle {
                id: bt
                readonly property var adapter: btSource.item?.adapter ?? null
                Loader {
                    id: btSource
                    source: Qt.resolvedUrl("../services/BtAdapter.qml")
                }
                width: (root.width - 16) / 3
                icon: "bluetooth"
                text: I18n.t("bluetooth")
                on: bt.adapter?.enabled ?? false
                usable: bt.adapter !== null
                onClicked: if (bt.adapter)
                    bt.adapter.enabled = !bt.adapter.enabled
            }
            QuickToggle {
                width: (root.width - 16) / 3
                icon: Notifs.dnd ? "bellOff" : "bell"
                text: I18n.t("dnd")
                on: Notifs.dnd
                onClicked: Notifs.toggleDnd()
            }
            QuickToggle {
                width: (root.width - 16) / 3
                icon: "sunset"
                text: I18n.t("nightLight")
                on: NightLight.active
                usable: NightLight.available
                onClicked: NightLight.toggle()
            }
            QuickToggle {
                width: (root.width - 16) / 3
                icon: "gamepad"
                text: I18n.t("gameMode")
                on: GameMode.active
                onClicked: GameMode.toggle()
            }
            QuickToggle {
                width: (root.width - 16) / 3
                icon: Audio.micMuted ? "micOff" : "mic"
                text: I18n.t("microphone")
                on: !Audio.micMuted
                onClicked: Audio.toggleMic()
            }
        }
    }

    // ── Sound
    SectionLabel {
        width: root.width
        text: I18n.t("sound")
        action: I18n.t("mixer")
        order: 4
        onActionClicked: ShellState.openSound("mix", ShellState.panelScreen, -1)
    }
    Reveal {
        width: root.width
        order: 5

        Item {
            width: root.width
            height: 30

            Loader {
                id: masterTap
                active: Audio.sink !== null && Mixer.metersOn
                source: Mixer.peakUrl
                onLoaded: item.node = Qt.binding(() => Audio.sink)
            }

            GlyphBtn {
                id: muteBtn
                anchors.verticalCenter: parent.verticalCenter
                icon: Audio.muted ? "volumeMute" : "volume"
                iconSize: 18
                alert: Audio.muted
                label: I18n.t("mute")
                onClicked: Audio.toggleMute()
            }
            Slider {
                x: muteBtn.width + 6
                anchors.verticalCenter: parent.verticalCenter
                width: parent.width - x - 40
                from: 0
                to: 100
                wheelStep: 5
                unit: "%"
                label: I18n.t("volume")
                value: Math.round(Math.min(1, Audio.volume) * 100)
                level: masterTap.item?.peak ?? -1
                muted: Audio.muted
                onMoved: v => Audio.setVolume(v / 100)
            }
            Txt {
                anchors.right: parent.right
                anchors.verticalCenter: parent.verticalCenter
                text: Math.round(Audio.volume * 100)
                font.pixelSize: 14
                weight: Font.Medium
                color: Audio.muted ? Theme.text3 : Theme.text1
            }
        }
    }
    // The week's sound dose past 100% (Hearing.qml): say so, and offer a
    // step down.
    Item {
        visible: Hearing.over
        width: root.width
        height: visible ? 26 : 0

        Txt {
            anchors.left: parent.left
            anchors.verticalCenter: parent.verticalCenter
            width: parent.width - lowerBtn.width - 8
            text: I18n.t("hearOverCc").replace("%1", Math.round(Hearing.percent))
            font.pixelSize: 12
            color: Theme.badge
            elide: Text.ElideRight
        }
        Pill {
            id: lowerBtn
            anchors.right: parent.right
            anchors.verticalCenter: parent.verticalCenter
            implicitHeight: 22
            pad: 9
            value: I18n.t("hearLower")
            onClicked: Hearing.lower()
        }
    }
    Reveal {
        width: root.width
        order: 6

        Column {
            width: root.width
            spacing: 4

            Row {
                spacing: 8

                Txt {
                    anchors.verticalCenter: parent.verticalCenter
                    text: I18n.t("playsOn")
                    font.pixelSize: 12
                    color: Theme.gold
                }
                Pill {
                    anchors.verticalCenter: parent.verticalCenter
                    implicitHeight: 22
                    pad: 9
                    icon: Mixer.kindIcon(Audio.sink)
                    value: Mixer.shortName(Audio.sink)
                    active: root.devicesOpen
                    label: I18n.t("output") + " " + value
                    onClicked: root.devicesOpen = !root.devicesOpen

                    Icon {
                        anchors.verticalCenter: parent.verticalCenter
                        name: "chevronDown"
                        size: 12
                        color: Theme.text2
                        rotation: root.devicesOpen ? 180 : 0

                        Behavior on rotation {
                            NumberAnimation {
                                duration: Theme.t300
                                easing.type: Easing.OutCubic
                            }
                        }
                    }
                }
            }
            DevicePicker {
                width: root.width
                shown: root.devicesOpen
                devices: Mixer.sinks
                current: Audio.sink
                onPicked: device => {
                    Mixer.setDefaultSink(device);
                    root.devicesOpen = false;
                }
            }
        }
    }
    Repeater {
        model: Mixer.streams.slice(0, 3)

        delegate: Reveal {
            id: appItem
            required property var modelData
            required property int index
            width: root.width
            order: 7 + appItem.index

            StreamRow {
                width: root.width
                stream: appItem.modelData
                compact: true
            }
        }
    }
    Reveal {
        visible: Mixer.streams.length > 3
        width: root.width
        order: 10

        Txt {
            text: "+" + (Mixer.streams.length - 3) + " · " + I18n.t("mixer")
            font.pixelSize: 12
            color: moreMouse.containsMouse ? Theme.select : Theme.gold

            MouseArea {
                id: moreMouse
                anchors.fill: parent
                hoverEnabled: true
                cursorShape: Qt.PointingHandCursor
                onClicked: ShellState.openSound("mix", ShellState.panelScreen, -1)
            }
        }
    }
    Reveal {
        visible: Brightness.available
        width: root.width
        order: 10

        Item {
            width: root.width
            height: 30

            Icon {
                id: sunIcon
                x: 7
                anchors.verticalCenter: parent.verticalCenter
                name: "sun"
                size: 18
                color: Theme.text2
            }
            Slider {
                x: 38
                anchors.verticalCenter: parent.verticalCenter
                width: parent.width - x - 40
                from: 1
                to: 100
                wheelStep: 5
                unit: "%"
                label: I18n.t("brightness")
                value: Math.round(Brightness.value * 100)
                onMoved: v => Brightness.set(v / 100)
            }
            Txt {
                anchors.right: parent.right
                anchors.verticalCenter: parent.verticalCenter
                text: Math.round(Brightness.value * 100)
                font.pixelSize: 14
                weight: Font.Medium
            }
        }
    }

    // ── Notifications
    SectionLabel {
        visible: Notifs.count > 0
        width: root.width
        text: I18n.t("notifications") + " · " + Notifs.count
        action: I18n.t("clearAll")
        order: 11
        onActionClicked: Notifs.clearAll()
    }
    Repeater {
        model: Notifs.all.slice(-4).reverse()

        delegate: Reveal {
            id: notifItem
            required property var modelData
            required property int index
            width: root.width
            order: 12 + notifItem.index

            NotifItem {
                width: root.width
                notification: notifItem.modelData
                fresh: notifItem.index < root.fresh
            }
        }
    }

    // ── Figures
    Reveal {
        width: root.width
        order: 16

        Txt {
            text: I18n.t("cpu") + " " + Math.round(Sys.cpu * 100) + "%    " + I18n.t("ram") + " " + Sys.formatBytes(Sys.memUsed, true) + " / " + Sys.formatBytes(Sys.memTotal, true) + (Thermals.cpu > 0 ? "    " + Math.round(Thermals.cpu) + " °C" : "")
            mono: true
            font.pixelSize: 10
            color: Theme.alpha(Theme.text2, 0.7)
        }
    }
}
