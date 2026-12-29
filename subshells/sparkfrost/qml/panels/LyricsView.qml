pragma ComponentBehavior: Bound

import QtQuick
import "../common"
import "../services"

// The words of the song: the line sung now stands in the middle, larger, on
// a wash of frost, or of ink, that runs along it until the next one. The
// others fade with their distance. A click on a line goes there; scrolling
// by hand holds the page for a few seconds.
Item {
    id: root

    // Over a picture, in a height of its own: the words alone, a size
    // smaller, and nothing while there are none.
    property bool bare: false
    readonly property bool watching: root.visible && Lyrics.on && ShellState.panelOpen
    onWatchingChanged: {
        Lyrics.hold(root, root.watching);
        root.sweep();
    }
    Component.onCompleted: Lyrics.hold(root, root.watching)
    Component.onDestruction: Lyrics.hold(root, false)

    readonly property bool busy: Lyrics.state === "search" || Lyrics.state === "none" && Lyrics.reading
    readonly property bool synced: Lyrics.state === "synced"
    readonly property bool wordy: root.synced || Lyrics.state === "plain"
    readonly property string word: ({
            search: "lySearch",
            none: Lyrics.reading ? "lyReading" : "lyNone",
            instrumental: "lyInstrumental",
            offline: "lyOffline",
            browser: "lyBrowser"
        })[Lyrics.state] ?? ""

    implicitHeight: root.wordy ? 232 : 74
    clip: true
    Behavior on implicitHeight {
        enabled: Theme.k > 0
        NumberAnimation {
            duration: Theme.t300
            easing.type: Easing.OutCubic
        }
    }

    // How far along the line of now is, 0..1, word by word: each moves it in
    // its own time, and it waits where the voice does.
    property real run: 0
    // Letters begun, when the times of the words are known; else -1.
    property int sung: -1
    NumberAnimation {
        id: running
        target: root
        property: "run"
        onFinished: root.sweep()
    }
    Timer {
        id: rest
        onTriggered: root.sweep()
    }
    function sweep() {
        running.stop();
        rest.stop();
        const line = root.synced ? Lyrics.lines[Lyrics.index] : null;
        if (!line || line[1] === "") {
            root.run = 0;
            root.sung = -1;
            return;
        }
        const marks = Lyrics.marks(Lyrics.index), all = line[1].length, ms = Lyrics.now() - line[0];
        let i = 0;
        while (i < marks.length && marks[i][1] <= ms + 12)
            i++;
        const known = marks.length > 1, before = i > 0 ? marks[i - 1][2] : 0;
        if (i === marks.length) {
            root.run = 1;
            root.sung = known ? all : -1;
            return;
        }
        const m = marks[i], waits = m[0] - ms;
        root.sung = known ? (waits > 12 ? before : m[2]) : -1;
        const part = Math.max(0, Math.min(1, -waits / Math.max(1, m[1] - m[0])));
        const here = (before + (m[2] - before) * part) / all;
        // Small steps back are not seen; a seek is.
        root.run = root.run > here && root.run - here < 0.06 ? root.run : here;
        if (!root.watching || !Media.playing)
            return;
        if (waits > 12) {
            rest.interval = waits;
            rest.start();
            return;
        }
        if (Theme.k <= 0)
            root.run = m[2] / all;
        running.from = root.run;
        running.to = m[2] / all;
        running.duration = Math.max(16, m[1] - ms);
        running.start();
    }
    Connections {
        target: Lyrics
        function onJumped() {
            root.sweep();
        }
        function onIndexChanged() {
            root.run = 0;
            root.sweep();
            view.follow();
        }
        function onLinesChanged() {
            view.hand = false;
            view.contentY = 0;
            Qt.callLater(view.follow);
        }
    }
    Connections {
        target: Media
        function onPlayingChanged() {
            root.sweep();
        }
    }

    Rectangle {
        visible: !root.bare
        anchors.fill: parent
        color: Theme.alpha(Theme.deepest, 0.42)
        border.width: 1
        border.color: Theme.hairline
    }

    // ── Nothing to sing
    Row {
        visible: !root.bare && !root.wordy && root.word !== ""
        anchors.centerIn: parent
        spacing: 14
        Star {
            id: waiting
            anchors.verticalCenter: parent.verticalCenter
            size: 16
            color: Theme.gold
            glow: 0.5
            rotation: root.busy ? pulse.t * 90 % 360 : 0
        }
        Txt {
            anchors.verticalCenter: parent.verticalCenter
            text: root.word !== "" ? I18n.t(root.word) : ""
            font.pixelSize: 13
            color: Theme.text2
        }
        Btn {
            visible: Lyrics.state === "offline" || Lyrics.state === "browser"
            anchors.verticalCenter: parent.verticalCenter
            ends: false
            text: I18n.t(Lyrics.state === "browser" ? "lyBrowserOn" : "lyRetry")
            onClicked: {
                if (Lyrics.state === "browser")
                    Settings.o.lyricsWeb = true;
                else
                    Lyrics.retry();
            }
        }
    }
    Pulse {
        id: pulse
        want: !root.bare && root.watching && root.busy
    }

    // ── The words
    Flickable {
        id: view
        anchors.fill: parent
        anchors.margins: 1
        anchors.bottomMargin: note.parent.visible ? 30 : 1
        clip: true
        visible: root.wordy
        contentHeight: list.height
        boundsBehavior: Flickable.StopAtBounds
        // Moved by hand a moment ago.
        property bool hand: false
        onMovementStarted: {
            glide.stop();
            view.hand = true;
            back.restart();
        }
        onMovementEnded: back.restart()
        Timer {
            id: back
            interval: 3500
            onTriggered: {
                if (view.moving)
                    return back.restart();
                view.hand = false;
                view.follow();
            }
        }
        function follow() {
            if (view.hand || !root.synced)
                return;
            const it = rows.itemAt(Math.max(0, Lyrics.index));
            if (!it)
                return;
            const to = Math.max(0, Math.min(view.contentHeight - view.height, list.y + it.y + it.height / 2 - view.height / 2));
            glide.stop();
            if (Theme.k <= 0 || Math.abs(to - view.contentY) > 900) {
                view.contentY = to;
                return;
            }
            glide.from = view.contentY;
            glide.to = to;
            glide.start();
        }
        NumberAnimation {
            id: glide
            target: view
            property: "contentY"
            duration: Math.max(1, Math.round(360 * Theme.k))
            easing.type: Easing.OutCubic
        }

        Column {
            id: list
            width: view.width
            // Room for the first and the last line to stand in the middle.
            topPadding: root.synced ? view.height / 2 - 20 : 16
            bottomPadding: topPadding
            onHeightChanged: Qt.callLater(view.follow)

            Repeater {
                id: rows
                model: root.wordy ? Lyrics.lines : []

                delegate: Item {
                    id: row
                    required property var modelData
                    required property int index
                    readonly property bool now: root.synced && row.index === Lyrics.index
                    readonly property int away: root.synced ? Math.abs(row.index - Math.max(0, Lyrics.index)) : 0
                    width: list.width
                    height: words.implicitHeight + (root.synced ? 14 : 6)
                    opacity: !root.synced ? 0.9 : row.now ? 1 : view.hand ? 0.75 : Math.max(0.12, 0.68 - 0.15 * row.away)
                    Behavior on opacity {
                        enabled: Theme.k > 0 && row.away < 6
                        NumberAnimation {
                            duration: Theme.t300
                            easing.type: Easing.OutCubic
                        }
                    }

                    // The wash, and its lip: on the very letter, when the line
                    // is not broken in two.
                    Item {
                        id: wash
                        readonly property real lip: words.lineCount > 1 ? width * root.run : (width - words.contentWidth) / 2 + words.contentWidth * root.run
                        visible: row.now && words.said !== ""
                        anchors.fill: parent
                        anchors.leftMargin: root.bare ? 0 : 20
                        anchors.rightMargin: root.bare ? 0 : 20
                        Rectangle {
                            width: wash.lip
                            height: parent.height
                            gradient: Gradient {
                                orientation: Gradient.Horizontal
                                GradientStop {
                                    position: 0
                                    color: Theme.alpha(Theme.accent, 0)
                                }
                                GradientStop {
                                    position: 1
                                    color: Theme.alpha(Theme.accent, Theme.ryoku ? 0.34 : 0.24)
                                }
                            }
                            Rectangle {
                                anchors.right: parent.right
                                width: 1.5
                                height: parent.height
                                color: Theme.accent
                                opacity: 0.8 * Math.min(1, 12 * root.run * (1 - root.run))
                            }
                        }
                        Star {
                            x: wash.lip - width / 2
                            y: parent.height - height / 2
                            size: 11
                            color: Theme.select
                            glow: 0.7
                            opacity: Math.min(1, 12 * root.run * (1 - root.run))
                        }
                    }
                    Txt {
                        id: words
                        anchors.centerIn: parent
                        width: parent.width - (root.bare ? 16 : 56)
                        horizontalAlignment: Text.AlignHCenter
                        wrapMode: Text.Wrap
                        elide: Text.ElideNone
                        // Not broken at a hyphen; dots for a pause in the singing.
                        readonly property string said: row.modelData[1].replace(/(\S)-(?=\S)/g, "$1\u2011")
                        // The words begun are lit, the others wait.
                        readonly property bool split: row.now && root.sung >= 0
                        function plain(t) {
                            return t.replace(/&/g, "&amp;").replace(/</g, "&lt;");
                        }
                        textFormat: words.split ? Text.StyledText : Text.PlainText
                        text: words.said === "" ? (root.synced ? "· · ·" : " ") : !words.split ? words.said : words.plain(words.said.slice(0, root.sung)) + "<font color=\"" + Theme.text2 + "\">" + words.plain(words.said.slice(root.sung)) + "</font>"
                        font.pixelSize: root.synced ? (root.bare ? 14 : 18) : (root.bare ? 12 : 14)
                        // The same for all: a line that grew bold could break in two.
                        weight: root.synced ? Font.DemiBold : Font.Normal
                        color: row.now ? Theme.select : Theme.text1
                        scale: !root.synced || row.now ? 1 : 0.86
                        Behavior on scale {
                            enabled: Theme.k > 0 && row.away < 4
                            NumberAnimation {
                                duration: Theme.t300
                                easing.type: Easing.OutCubic
                            }
                        }
                    }
                    MouseArea {
                        anchors.fill: parent
                        enabled: root.synced && Media.canSeek
                        cursorShape: enabled ? Qt.PointingHandCursor : Qt.ArrowCursor
                        onClicked: {
                            view.hand = false;
                            Lyrics.seekTo(row.index);
                        }
                    }
                }
            }
        }
    }
    // Words without times say so.
    Rectangle {
        visible: Lyrics.state === "plain" || (root.synced && (Lyrics.heard || Lyrics.seen) && !root.bare)
        anchors.horizontalCenter: parent.horizontalCenter
        anchors.bottom: parent.bottom
        anchors.margins: 6
        width: note.implicitWidth + 16
        height: 20
        radius: 10
        color: Theme.alpha(Theme.card, 0.94)
        border.width: 1
        border.color: Theme.hairline
        Txt {
            id: note
            anchors.centerIn: parent
            text: I18n.t(Lyrics.reading ? "lyReading" : Lyrics.state === "plain" ? "lyPlain" : Lyrics.seen ? "lySeen" : "lyHeard")
            font.pixelSize: 11
            color: Theme.text3
        }
    }
}
