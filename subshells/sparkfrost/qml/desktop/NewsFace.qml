import QtQuick
import "../common"
import "../services"

// The news on the desktop: one at a time, large enough to read from the
// chair, the next every few seconds; the whole list in the drawer. A press on
// one opens its page.
WidgetCard {
    id: root

    head: 196
    seed: 0.83
    Component.onCompleted: News.hold(root, true)
    Component.onDestruction: News.hold(root, false)

    readonly property int most: Math.min(6, News.items.length)
    // Which one shows, kept where a drag's copy finds it.
    readonly property int at: News.at
    readonly property var one: News.items[Math.min(root.at, Math.max(0, root.most - 1))] ?? null
    function sub(i) {
        return i.from + (i.when > 0 ? "   " + GitHub.ago(new Date(i.when).toISOString()) : "");
    }
    heading: root.page === "" ? "" : I18n.t("nwAll")
    blank: I18n.t(News.asked.length === 0 && !News.withGit ? "nwNoFeeds" : News.busy ? "nwReading" : News.missed.length > 0 || News.asked.length > 0 ? "nwNone" : "ghNone_news")
    rows: root.page === "" ? [] : News.items.map(i => ({
                icon: i.from === "GitHub" ? "bell" : "news",
                title: i.title,
                sub: i.about,
                meta: root.sub(i),
                mark: i.when > root.seenBefore,
                url: i.url
            }))
    // What was new when the drawer came out keeps its mark until it goes.
    property double seenBefore: 0
    onPageChanged: if (root.page !== "") {
        root.seenBefore = News.seenAt;
        News.seen();
    }
    onPicked: row => News.open(row.url)

    // ── One after another
    function step(by) {
        if (root.most < 2)
            return;
        // Pressed again before the stroke has turned the page: one further.
        const from = turn.running ? root.to : root.at;
        if (by === 0)
            return;
        root.to = (from + by + root.most) % root.most;
        if (Theme.k > 0)
            turn.restart();
        else
            News.at = root.to;
        wait.restart();
    }
    property int to: 0
    onMostChanged: if (root.at >= root.most)
        News.at = 0
    Timer {
        id: wait
        interval: 14000
        repeat: true
        running: root.most > 1 && root.page === "" && !hover.hovered && Theme.live && !ShellState.covered
        onTriggered: root.step(1)
    }
    HoverHandler {
        id: hover
    }
    SequentialAnimation {
        id: turn
        // One stroke wipes it out and leaves the next behind it.
        NumberAnimation {
            target: lead
            property: "wipe"
            from: 0
            to: 1
            duration: Math.max(1, Math.round(260 * Theme.k))
            easing.type: Easing.InCubic
        }
        ScriptAction {
            script: News.at = root.to
        }
        NumberAnimation {
            target: lead
            property: "wipe"
            from: 1
            to: 2
            duration: Math.max(1, Math.round(420 * Theme.k))
            easing.type: Easing.OutCubic
        }
    }

    Item {
        width: parent.width
        height: 24
        Loader {
            width: 22
            height: 22
            anchors.verticalCenter: parent.verticalCenter
            sourceComponent: Theme.ryoku ? seal : star
        }
        Component {
            id: seal
            RyokuMark {
                size: 20
                tip: Theme.accent
            }
        }
        Component {
            id: star
            Item {
                Star {
                    anchors.centerIn: parent
                    size: 20
                    color: Theme.select
                    glow: 0.5
                }
            }
        }
        Txt {
            x: 32
            anchors.verticalCenter: parent.verticalCenter
            text: I18n.t("nwTitle")
            font.pixelSize: 16
            weight: Font.DemiBold
        }
        Txt {
            anchors.right: parent.right
            anchors.verticalCenter: parent.verticalCenter
            visible: root.one !== null
            text: root.one ? root.sub(root.one) : ""
            font.pixelSize: 13
            color: Theme.text2
        }
    }

    Item {
        id: lead
        y: 34
        width: parent.width
        height: 86
        // 0..1 the stroke goes over it, 1..2 it goes on and leaves the next.
        property real wipe: 2
        clip: true

        Item {
            x: lead.wipe < 1 ? lead.wipe * lead.width : 0
            width: lead.wipe < 1 ? lead.width - x : (lead.wipe - 1) * lead.width
            height: parent.height
            clip: true
            Item {
                x: -parent.x
                width: lead.width
                height: lead.height
                visible: root.one !== null
                Txt {
                    id: big
                    width: parent.width
                    text: root.one?.title ?? ""
                    font.pixelSize: 18
                    lineHeight: 1.08
                    weight: Font.DemiBold
                    wrapMode: Text.WordWrap
                    maximumLineCount: 2
                    verticalAlignment: Text.AlignTop
                    color: press.containsMouse ? Theme.select : Theme.text1
                }
                Txt {
                    y: big.height + 6
                    width: parent.width
                    height: lead.height - y
                    text: root.one?.about ?? ""
                    font.pixelSize: 13
                    wrapMode: Text.WordWrap
                    maximumLineCount: big.lineCount > 1 ? 1 : 2
                    verticalAlignment: Text.AlignTop
                    color: Theme.text2
                }
            }
        }
        Rectangle {
            visible: lead.wipe > 0 && lead.wipe < 2
            x: (lead.wipe < 1 ? lead.wipe : lead.wipe - 1) * lead.width - width
            width: Theme.ryoku ? 5 : 60
            height: parent.height
            gradient: Gradient {
                orientation: Gradient.Horizontal
                GradientStop {
                    position: 0
                    color: Theme.ryoku ? Theme.accent : "transparent"
                }
                GradientStop {
                    position: 0.8
                    color: Theme.ryoku ? Theme.accent : Theme.alpha(Theme.text1, 0.28)
                }
                GradientStop {
                    position: 1
                    color: Theme.ryoku ? Theme.accent : "transparent"
                }
            }
        }
        Txt {
            visible: root.one === null
            anchors.fill: parent
            horizontalAlignment: Text.AlignHCenter
            wrapMode: Text.WordWrap
            text: root.blank
            color: Theme.text2
        }
        MouseArea {
            id: press
            anchors.fill: parent
            enabled: root.one !== null
            hoverEnabled: true
            cursorShape: Qt.PointingHandCursor
            onClicked: News.open(root.one?.url)
        }
    }

    // ── The foot: which one, and all of them
    Item {
        anchors.bottom: parent.bottom
        width: parent.width
        height: 30
        Row {
            anchors.verticalCenter: parent.verticalCenter
            visible: root.most > 1
            spacing: 2
            GlyphBtn {
                anchors.verticalCenter: parent.verticalCenter
                icon: "chevronLeft"
                iconSize: 15
                label: I18n.t("previous")
                onClicked: root.step(-1)
            }
            Repeater {
                model: root.most
                delegate: Item {
                    id: dot_
                    required property int index
                    readonly property bool on: dot_.index === root.at
                    anchors.verticalCenter: parent.verticalCenter
                    width: 14
                    height: 24
                    Rectangle {
                        anchors.centerIn: parent
                        width: dot_.on ? 8 : 5
                        height: width
                        rotation: Theme.ryoku ? 0 : 45
                        radius: Theme.ryoku ? width / 2 : 0
                        antialiasing: true
                        color: dot_.on ? Theme.accent : Theme.alpha(Theme.text1, 0.35)
                        Behavior on width {
                            NumberAnimation {
                                duration: Theme.t200
                            }
                        }
                    }
                    MouseArea {
                        anchors.fill: parent
                        cursorShape: Qt.PointingHandCursor
                        onClicked: root.step(dot_.index - (turn.running ? root.to : root.at))
                    }
                }
            }
            GlyphBtn {
                anchors.verticalCenter: parent.verticalCenter
                icon: "chevronRight"
                iconSize: 15
                label: I18n.t("next")
                onClicked: root.step(1)
            }
        }
        Row {
            anchors.right: parent.right
            spacing: 8
            WidgetTab {
                visible: News.asked.length === 0 && !News.withGit
                icon: "gear"
                label: I18n.t("nwPick")
                onClicked: ShellState.openSettings("desk", "secNews")
            }
            WidgetTab {
                visible: root.one !== null
                icon: "news"
                label: I18n.t("nwAll")
                count: News.fresh
                mark: News.fresh > 0
                on: root.page === "all"
                onClicked: root.pull("all")
            }
        }
    }
}
