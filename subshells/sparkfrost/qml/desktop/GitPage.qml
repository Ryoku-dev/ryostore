pragma ComponentBehavior: Bound

import QtQuick
import "../common"
import "../services"

// GitHub in the banner's drawer. At the top who you are there: GitHub's own
// picture, the name, what was done this year. Under it the pages: first the
// year in squares, the ways into GitHub and a search; then the lists, each
// with all the room. Not linked yet, the way to link it.
Item {
    id: root

    readonly property bool linking: GitHub.link !== "" || GitHub.way === "none"
    property string page: "go"

    GitRows {
        id: lines
        page: root.page
    }
    Loader {
        active: root.linking
        anchors.centerIn: parent
        width: parent.width - 60
        sourceComponent: GitHubLink {}
    }

    // ── Who
    Item {
        id: who
        visible: !root.linking
        width: parent.width
        height: 62

        CardPortrait {
            id: portrait
            width: 58
            height: 58
            name: GitHub.ready && !Privacy.on ? GitHub.login : "GitHub"
            source: Privacy.on ? "" : Settings.o.ghPic !== "" ? Profile.expand(Settings.o.ghPic) : GitHub.face
            onClicked: GitHub.open(GitHub.home)
        }
        Rectangle {
            anchors.fill: portrait
            anchors.margins: -3
            radius: width / 2
            color: "transparent"
            border.width: 1
            border.color: portrait.hot ? Theme.select : Theme.hairlineStrong
        }
        readonly property real room: width - 76 - sums.width - 18
        ReadOn {
            id: title
            x: 76
            y: 2
            width: Math.min(implicitWidth, who.room)
            text: GitHub.ready ? GitHub.name || GitHub.login : "GitHub"
            font.pixelSize: 17
            weight: Font.DemiBold
        }
        Txt {
            x: 76
            y: 25
            width: Math.min(implicitWidth, who.room)
            text: GitHub.ready ? (GitHub.name !== "" ? "@" + GitHub.login : "") + (GitHub.data_.followers > 0 ? (GitHub.name !== "" ? "   " : "") + I18n.many("ghFollowers", GitHub.data_.followers) : "") : ""
            font.pixelSize: 13
            color: Theme.text2
        }
        Txt {
            x: 76
            y: 43
            width: Math.min(implicitWidth, who.width - 76)
            text: GitHub.bio
            font.pixelSize: 13
            color: Theme.text2
        }
        component Sum: Column {
            id: sum
            property string icon: ""
            property int value: 0
            property string label: ""
            spacing: 0
            Row {
                anchors.right: parent.right
                spacing: 5
                Icon {
                    visible: sum.icon !== ""
                    anchors.verticalCenter: parent.verticalCenter
                    name: sum.icon
                    size: 14
                    color: Theme.accent
                }
                Txt {
                    text: lines.brief(sum.value)
                    font.pixelSize: 17
                    weight: Font.DemiBold
                    color: Theme.select
                }
            }
            Txt {
                anchors.right: parent.right
                text: sum.label
                font.pixelSize: 12
                color: Theme.text2
            }
        }
        Row {
            id: sums
            anchors.right: parent.right
            visible: GitHub.ready
            spacing: 18
            Sum {
                visible: GitHub.streak > 1
                icon: "flame"
                value: GitHub.streak
                label: I18n.t("ghStreakShort")
            }
            Sum {
                visible: GitHub.stars > 0
                icon: "star"
                value: GitHub.stars
                label: I18n.t("ghStarsGot")
            }
            Sum {
                value: GitHub.total
                label: I18n.t("ghYear")
            }
        }
    }
    PageChips {
        id: chips
        visible: !root.linking
        y: 68
        width: parent.width
        chosen: root.page
        chips: lines.pages.map(p => Object.assign({}, p, {
                    icon: ""
                }))
        onPicked: key => {
            root.page = key;
            list.top();
        }
    }

    // ── The year, the ways in, the search
    Item {
        id: hall
        visible: !root.linking && root.page === "go"
        y: 110
        width: parent.width
        height: parent.height - y

        YearSquares {
            id: year
            visible: GitHub.ready
            width: parent.width
            days: GitHub.days
            onClicked: GitHub.open(GitHub.home)
        }
        Txt {
            visible: !GitHub.ready
            width: parent.width
            height: 86
            horizontalAlignment: Text.AlignHCenter
            verticalAlignment: Text.AlignVCenter
            wrapMode: Text.WordWrap
            text: I18n.t(GitHub.error !== "" ? "ghOffline" : "ghReading")
            color: Theme.text2
        }
        Grid {
            id: doors
            y: 92
            width: parent.width
            columns: 5
            readonly property real cell: width / columns
            Repeater {
                model: GitHub.doors.length
                delegate: Item {
                    id: door
                    required property int index
                    readonly property var it: GitHub.doors[door.index]
                    readonly property bool hot: press.containsMouse || door.activeFocus
                    width: doors.cell
                    height: 62
                    activeFocusOnTab: true
                    Accessible.role: Accessible.Link
                    Accessible.name: door.it.label
                    Keys.onReturnPressed: GitHub.open(door.it.url)
                    Rectangle {
                        anchors.fill: parent
                        anchors.margins: 2
                        color: press.pressed ? Theme.pressed : Theme.hover
                        opacity: door.hot ? 1 : 0
                        Behavior on opacity {
                            NumberAnimation {
                                duration: Theme.t200
                            }
                        }
                    }
                    Icon {
                        anchors.horizontalCenter: parent.horizontalCenter
                        y: door.hot ? 7 : 9
                        name: door.it.icon
                        size: 19
                        color: door.hot ? Theme.select : Theme.gold
                        Behavior on y {
                            NumberAnimation {
                                duration: Theme.t200
                                easing.type: Easing.OutCubic
                            }
                        }
                    }
                    Txt {
                        anchors.horizontalCenter: parent.horizontalCenter
                        y: 32
                        width: Math.min(implicitWidth, parent.width - 8)
                        text: door.it.label
                        font.pixelSize: 12
                        color: door.hot ? Theme.select : Theme.text2
                    }
                    // How much of it waits.
                    Rectangle {
                        visible: door.it.icon === "bell" && GitHub.news.length > 0 && !Privacy.on
                        x: parent.width / 2 + 6
                        y: 6
                        width: 7
                        height: 7
                        rotation: 45
                        antialiasing: true
                        color: Theme.accent
                    }
                    MouseArea {
                        id: press
                        anchors.fill: parent
                        hoverEnabled: true
                        cursorShape: Qt.PointingHandCursor
                        onClicked: GitHub.open(door.it.url)
                    }
                }
            }
        }
        // Under the pointer: that day, in the search's place.
        Txt {
            visible: year.over !== null
            anchors.horizontalCenter: parent.horizontalCenter
            anchors.bottom: parent.bottom
            anchors.bottomMargin: 10
            text: !year.over ? "" : I18n.shortDate(year.dateOf(year.over)) + ":  " + (year.over.count < 0 ? "?" : year.over.count === 0 ? I18n.t("ghNothing") : year.over.count === 1 ? I18n.t("ghOne") : I18n.many("ghMany", year.over.count))
            color: Theme.select
        }
        Row {
            opacity: year.over === null ? 1 : 0
            anchors.bottom: parent.bottom
            anchors.horizontalCenter: parent.horizontalCenter
            spacing: 8
            Field {
                id: words
                width: 330
                placeholderText: I18n.t("ghSeek")
                onAccepted: find.clicked()
                HoverHandler {
                    onHoveredChanged: News.under = hovered
                }
                Component.onDestruction: News.under = false
            }
            Btn {
                id: find
                ends: false
                enabledState: words.text.trim() !== ""
                text: I18n.t("search")
                onClicked: if (GitHub.seek(words.text))
                    words.text = ""
            }
            GlyphBtn {
                anchors.verticalCenter: parent.verticalCenter
                icon: Settings.o.ntOn ? "bell" : "bellOff"
                alert: Settings.o.ntOn
                label: I18n.t("secHeed")
                onClicked: ShellState.openSettings("desk", "secHeed")
            }
        }
    }

    // ── The lists
    PageList {
        id: list
        visible: !root.linking && root.page !== "go"
        y: 110
        width: parent.width
        height: parent.height - y - (all.visible ? 42 : 0)
        blank: GitHub.ready ? lines.blank : I18n.t(GitHub.error !== "" ? "ghOffline" : "ghReading")
        rows: root.page === "go" ? [] : lines.rows
        onPicked: row => lines.pick(row)
        onDone: deed => lines.done(deed)
    }
    Btn {
        id: all
        visible: !root.linking && root.page === "news" && GitHub.news.length > 0
        anchors.bottom: parent.bottom
        anchors.horizontalCenter: parent.horizontalCenter
        ends: false
        icon: "check"
        text: I18n.t("ghReadAll")
        onClicked: GitHub.readAll()
    }
}
