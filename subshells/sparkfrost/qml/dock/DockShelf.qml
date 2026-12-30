pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import "../common"
import "../services"
import "../launcher"

// The games, by their covers, the last played first: a click starts one, or
// goes to it, or stops it when Hikari started it. Arrows, Enter and typing a
// letter work too.
FocusScope {
    id: root

    property real most: 1200
    signal done

    readonly property var games: Apps.games
    readonly property real cell: 126
    readonly property int across: Math.max(1, Math.min(Math.max(4, root.games.length), Math.floor(Math.min(root.most, 1140) / root.cell)))
    property int at: 0
    onGamesChanged: root.at = Math.max(0, Math.min(root.at, root.games.length - 1))
    readonly property var picked: root.games[root.at] ?? null
    readonly property string playing: root.picked ? Hikari.stateOf(root.picked.game.key) : ""
    readonly property var hikari: Apps.apps.find(a => /^hikari(-ui)?$/i.test(a.id)) ?? null

    implicitWidth: root.across * root.cell
    implicitHeight: foot.y + foot.height
    width: implicitWidth
    height: implicitHeight
    focus: true

    function step(by) {
        if (root.games.length > 0)
            root.at = Math.max(0, Math.min(root.games.length - 1, root.at + by));
        list.show(root.at);
    }
    function play() {
        if (!root.picked)
            return;
        const it = root.picked;
        root.done();
        Apps.open(it, null);
    }
    Keys.onPressed: e => {
        if (e.key === Qt.Key_Left)
            root.step(-1);
        else if (e.key === Qt.Key_Right)
            root.step(1);
        else if (e.key === Qt.Key_Home)
            root.step(-1e6);
        else if (e.key === Qt.Key_End)
            root.step(1e6);
        else if (e.key === Qt.Key_Return || e.key === Qt.Key_Enter)
            root.play();
        else if (/^[\p{L}\p{N}]$/u.test(e.text)) {
            const n = root.games.length;
            for (let i = 1; i <= n; i++)
                if (root.games[(root.at + i) % n].title.toLowerCase().startsWith(e.text.toLowerCase())) {
                    root.step((root.at + i) % n - root.at);
                    break;
                }
        } else
            return;
        e.accepted = true;
    }

    PlateHead {
        width: parent.width
        height: 18
        text: I18n.t("dkGames")
    }
    StripBar {
        anchors.right: parent.right
        y: -4
        strip: list
    }
    GameStrip {
        id: list
        y: 30
        width: root.width
        height: 178
        games: root.games
        cell: root.cell
        at: root.at
        epoch: root.at
        badges: true
        onHovered: i => root.at = i
        onSettled: i => root.at = i
        onChosen: (i, button) => {
            root.at = i;
            if (button === Qt.LeftButton)
                root.play();
        }
    }
    Txt {
        visible: root.games.length === 0
        anchors.centerIn: list
        width: root.width - 40
        horizontalAlignment: Text.AlignHCenter
        wrapMode: Text.Wrap
        text: I18n.t("dkNoGames")
        color: Theme.text2
        font.pixelSize: 13
    }

    // The picked one in words, and what else can be done.
    Item {
        id: foot
        y: list.y + list.height + 10
        width: root.width
        height: 34

        Column {
            anchors.verticalCenter: parent.verticalCenter
            width: parent.width - side.width - 16
            Txt {
                width: parent.width
                text: root.picked?.title ?? ""
                font.pixelSize: 14
                weight: Font.DemiBold
                color: Theme.select
            }
            Txt {
                width: parent.width
                text: root.picked ? (root.picked.about !== root.picked.sub ? root.picked.sub + " · " + root.picked.about : root.picked.sub) : ""
                font.pixelSize: 11
                color: Theme.text2
            }
        }
        Row {
            id: side
            anchors.right: parent.right
            anchors.verticalCenter: parent.verticalCenter
            spacing: 8
            Btn {
                ends: false
                visible: root.playing !== ""
                text: I18n.t("hkStop")
                onClicked: Hikari.stop(root.picked.game)
            }
            Btn {
                visible: root.hikari !== null
                text: "Hikari"
                icon: "gamepad"
                onClicked: {
                    root.done();
                    Apps.open(root.hikari, null);
                }
            }
        }
    }
}
