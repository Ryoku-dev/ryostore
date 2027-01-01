pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import "../common"
import "../services"

// One program playing sound. When a media player stands behind it (a
// YouTube tab in the browser, Spotify, mpv …), the row shows what it plays:
// the video's thumbnail or the album's cover with the program's icon in the
// corner, the title, the channel or artist and the site, LIVE for a
// broadcast, and that player's own previous, play/pause, next and "bring to
// front". Then its own volume with a live meter of its sound, mute, and the
// device it plays on: choosing one moves only this program; "Default" lets it
// follow the system's output again. Compact (control center): one line.
Item {
    id: root

    property var stream: null
    property bool compact: false
    property bool expanded: false

    readonly property real volume: root.stream?.audio?.volume ?? 0
    readonly property bool muted: root.stream?.audio?.muted ?? false
    readonly property var route: Mixer.routeOf(root.stream)
    readonly property real peak: {
        taps.count;
        taps.turns;
        let most = -1;
        for (let i = 0; i < taps.count; i++)
            most = Math.max(most, taps.itemAt(i)?.item?.peak ?? -1);
        return most;
    }

    // The player behind this sound, and what it says about its track.
    readonly property var player: Media.playerFor(root.stream)
    readonly property var picture: Media.pictureFor(root.player)
    readonly property string playerArt: root.picture.url
    // A game: its cover, from the launcher that started it.
    readonly property var game: root.player ? null : Games.gameFor(root.stream)
    readonly property var gameArt: Games.artOf(root.game)
    // The player's picture, else the one you chose for this program, else
    // the game's.
    readonly property string chosenArt: root.playerArt === "" ? Mixer.customArt(root.stream) : ""
    readonly property string art: root.playerArt || root.chosenArt || root.gameArt.url
    readonly property string spare: root.playerArt !== "" ? root.picture.fallback : (root.chosenArt !== "" ? "" : root.gameArt.fallback)
    readonly property string name: I18n.cap(root.player && !Media.isBrowser(root.player) ? root.player.identity : (Games.infoOf(root.game).name || root.game?.name || Mixer.appName(root.stream)))
    readonly property string title: (Media.hidden ? "" : root.player?.trackTitle) || (root.game ? "" : Mixer.mediaName(root.stream)) || root.name
    readonly property string subtitle: {
        if (root.game)
            return root.game.run?.store ?? (root.game.appid > 0 ? "Steam" : "");
        if (!root.player)
            return root.title === root.name ? "" : root.name;
        if (Media.hidden)
            return "";
        const where = Media.siteFor(root.player) || root.player.identity || root.name;
        return [root.player.trackArtist ?? "", where].filter(x => x !== "").join(" · ");
    }
    readonly property bool live: Media.isLive(root.player)

    implicitHeight: root.compact ? 30 : plate.implicitHeight

    // The meter: PwNodePeakMonitor, loaded on demand.
    // One for each of its sounds: the loudest shows.
    Repeater {
        id: taps
        property int turns: 0
        model: ScriptModel {
            values: root.stream !== null && root.visible && Mixer.metersOn ? Mixer.groupOf(root.stream) : []
        }
        onItemAdded: taps.turns++
        onItemRemoved: taps.turns++

        delegate: Loader {
            id: tap
            required property var modelData
            source: Mixer.peakUrl
            onLoaded: item.node = Qt.binding(() => tap.modelData)
        }
    }

    // ── Compact
    Item {
        visible: root.compact
        anchors.fill: parent

        MediaThumb {
            id: cIcon
            anchors.verticalCenter: parent.verticalCenter
            source: root.art
            spare: root.spare
            node: root.stream
            size: 20
            badge: false
        }
        Txt {
            id: cName
            x: cIcon.width + 8
            anchors.verticalCenter: parent.verticalCenter
            width: 112 - cIcon.width
            text: root.name
            font.pixelSize: 12
            weight: Font.Medium
            color: root.muted ? Theme.text3 : Theme.text1
        }
        Slider {
            x: cName.x + cName.width + 10
            anchors.verticalCenter: parent.verticalCenter
            width: parent.width - x - 40
            from: 0
            to: 100
            wheelStep: 5
            unit: "%"
            label: Mixer.appName(root.stream)
            value: Math.round(Math.min(1, root.volume) * 100)
            level: root.peak
            muted: root.muted
            onMoved: v => Mixer.setVolume(root.stream, v / 100)
        }
        Txt {
            anchors.right: parent.right
            anchors.verticalCenter: parent.verticalCenter
            text: root.muted ? "—" : Math.round(root.volume * 100)
            mono: true
            font.pixelSize: 12
            color: Theme.text2
        }
    }

    // ── Full
    ListRow {
        id: plate
        visible: !root.compact
        width: root.width
        implicitHeight: col.implicitHeight + 22
        hoverSelects: true
        pressable: false

        Column {
            id: col
            y: 11
            width: parent.width
            spacing: 6

            Item {
                width: parent.width
                height: 44

                MediaThumb {
                    id: icon
                    anchors.verticalCenter: parent.verticalCenter
                    source: root.art
            spare: root.spare
                    node: root.stream
                    size: 40
                    live: root.live
                    hovered: plate.lit
                }
                // A program that sends no picture gets yours: a click picks
                // a picture or GIF, a right click forgets it.
                Rectangle {
                    anchors.fill: icon
                    visible: pick.enabled && pick.containsMouse
                    color: Theme.alpha(Theme.deepest, 0.62)
                    border.width: 1
                    border.color: Theme.khaki

                    Icon {
                        anchors.centerIn: parent
                        name: "image"
                        size: 16
                        color: Theme.select
                    }
                }
                MouseArea {
                    id: pick
                    anchors.fill: icon
                    enabled: root.playerArt === ""
                    hoverEnabled: true
                    acceptedButtons: Qt.LeftButton | Qt.RightButton
                    cursorShape: enabled ? Qt.PointingHandCursor : Qt.ArrowCursor
                    Accessible.role: Accessible.Button
                    Accessible.name: I18n.t("pickArt")
                    onClicked: m => {
                        if (m.button === Qt.RightButton) {
                            Mixer.setCustomArt(root.stream, "");
                            return;
                        }
                        picker.run(["sh", "-c", "if command -v zenity >/dev/null; then zenity --file-selection --file-filter='*.png *.jpg *.jpeg *.webp *.gif'; elif command -v kdialog >/dev/null; then kdialog --getopenfilename \"$HOME\" 'image/png image/jpeg image/webp image/gif'; fi"], out => {
                            const path = String(out).trim();
                            if (path !== "")
                                Mixer.setCustomArt(root.stream, path);
                        });
                    }
                }
                Cmd {
                    id: picker
                }
                Column {
                    x: icon.width + 12
                    width: parent.width - x - mute.width - pct.width - 16
                    anchors.verticalCenter: parent.verticalCenter
                    spacing: 2

                    Txt {
                        width: parent.width
                        text: root.title
                        font.pixelSize: 14
                        weight: Font.DemiBold
                        color: plate.lit ? Theme.select : Theme.text1
                    }
                    Txt {
                        visible: text !== ""
                        width: parent.width
                        text: root.subtitle
                        font.pixelSize: 11
                        color: Theme.text3
                    }
                }
                Txt {
                    id: pct
                    anchors.right: mute.left
                    anchors.rightMargin: 6
                    anchors.verticalCenter: parent.verticalCenter
                    width: 34
                    horizontalAlignment: Text.AlignRight
                    text: Math.round(root.volume * 100)
                    font.pixelSize: 14
                    weight: Font.Medium
                    color: root.muted ? Theme.text3 : Theme.text1
                }
                GlyphBtn {
                    id: mute
                    anchors.right: parent.right
                    anchors.verticalCenter: parent.verticalCenter
                    icon: root.muted ? "volumeMute" : "volume"
                    iconSize: 16
                    alert: root.muted
                    label: I18n.t("mute")
                    onClicked: Mixer.toggleMute(root.stream)
                }
            }

            Slider {
                width: parent.width
                from: 0
                to: 100
                wheelStep: 5
                unit: "%"
                label: Mixer.appName(root.stream)
                value: Math.round(Math.min(1, root.volume) * 100)
                level: root.peak
                muted: root.muted
                onMoved: v => Mixer.setVolume(root.stream, v / 100)
            }

            // Where it plays; a press opens the devices.
            Item {
                width: parent.width
                height: 24

                Row {
                    visible: root.player !== null && (root.player?.canControl ?? false)
                    anchors.right: parent.right
                    anchors.verticalCenter: parent.verticalCenter
                    spacing: 0

                    GlyphBtn {
                        icon: "prev"
                        iconSize: 12
                        label: I18n.t("previous")
                        opacity: root.player?.canGoPrevious ? 1 : 0.35
                        onClicked: Media.previousFor(root.player)
                    }
                    GlyphBtn {
                        icon: root.player?.isPlaying ? "pause" : "play"
                        iconSize: 13
                        label: root.player?.isPlaying ? I18n.t("pause") : I18n.t("play")
                        onClicked: Media.toggleFor(root.player)
                    }
                    GlyphBtn {
                        icon: "next"
                        iconSize: 12
                        label: I18n.t("next")
                        opacity: root.player?.canGoNext ? 1 : 0.35
                        onClicked: Media.nextFor(root.player)
                    }
                    GlyphBtn {
                        visible: root.player?.canRaise ?? false
                        icon: "arrowUpRight"
                        iconSize: 13
                        label: I18n.t("bringToFront")
                        onClicked: Media.raise(root.player)
                    }
                }

                Row {
                    anchors.verticalCenter: parent.verticalCenter
                    spacing: 6

                    Txt {
                        anchors.verticalCenter: parent.verticalCenter
                        text: I18n.t("playsOn")
                        font.pixelSize: 12
                        color: Theme.gold
                    }
                    Pill {
                        anchors.verticalCenter: parent.verticalCenter
                        implicitHeight: 22
                        icon: root.route ? Mixer.kindIcon(root.route) : "speaker"
                        value: root.route ? Mixer.shortName(root.route) : I18n.t("followDefault")
                        active: root.expanded
                        pad: 9
                        label: I18n.t("playsOn") + " " + value
                        onClicked: root.expanded = !root.expanded

                        Icon {
                            anchors.verticalCenter: parent.verticalCenter
                            name: "chevronDown"
                            size: 12
                            color: Theme.text2
                            rotation: root.expanded ? 180 : 0

                            Behavior on rotation {
                                NumberAnimation {
                                    duration: Theme.t300
                                    easing.type: Easing.OutCubic
                                }
                            }
                        }
                    }
                }
            }

            DevicePicker {
                width: parent.width
                shown: root.expanded
                devices: Mixer.sinks
                current: root.route
                defaultChoice: true
                onPicked: device => {
                    Mixer.move(root.stream, device);
                    root.expanded = false;
                }
            }
        }
    }
}
