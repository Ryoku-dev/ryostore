import QtQuick
import "../common"
import "../services"

// Your GitHub on the desktop. In the middle, over the edge, your portrait in
// a frame that goes round the whole card; under it the year in squares; at the
// foot the buttons, on one thread, that pull a drawer out: what waits for you,
// projects, requests, issues, what is new. Not linked yet, it says how, and
// does it (GitHubLink).
WidgetCard {
    id: root

    readonly property real face: 46
    rim: 24
    crown: root.face + 22
    foot: 22
    head: root.crown + 216 + root.foot
    implicitWidth: 520 + 2 * root.rim
    seed: 0.44
    Component.onCompleted: GitHub.hold(root, true)
    Component.onDestruction: GitHub.hold(root, false)

    // The place of the year, for linking an account instead.
    readonly property bool linking: GitHub.link !== "" || GitHub.way === "none"
    readonly property bool full: GitHub.way === "gh"
    onLinkingChanged: if (root.linking)
        root.page = ""

    readonly property var design: Frames.forCard(Settings.o.ghFrame)

    readonly property GitRows lines: GitRows {
        page: root.page
    }
    heading: root.page === "" ? "" : I18n.t("gh_" + root.page)
    blank: root.lines.blank
    rows: root.lines.rows
    onPicked: row => root.lines.pick(row)
    onDone: deed => root.lines.done(deed)

    component Quick: Item {
        id: quick
        property string icon: ""
        property string label: ""
        signal clicked
        width: words.width
        height: 20
        Accessible.role: Accessible.Button
        Accessible.name: quick.label
        Row {
            id: words
            spacing: 5
            anchors.verticalCenter: parent.verticalCenter
            Icon {
                anchors.verticalCenter: parent.verticalCenter
                name: quick.icon
                size: 13
                color: spot.containsMouse ? Theme.select : Theme.gold
            }
            Txt {
                anchors.verticalCenter: parent.verticalCenter
                text: quick.label
                font.pixelSize: 13
                color: spot.containsMouse ? Theme.select : Theme.text2
            }
        }
        MouseArea {
            id: spot
            anchors.fill: parent
            anchors.margins: -4
            hoverEnabled: true
            cursorShape: Qt.PointingHandCursor
            onClicked: quick.clicked()
        }
    }

    dress: [
        CardPortrait {
            x: parent.width / 2 - root.face
            y: -root.face
            width: 2 * root.face
            height: 2 * root.face
            design: root.design
            name: GitHub.ready && !Privacy.on ? GitHub.login : "GitHub"
            source: Privacy.on ? "" : Settings.o.ghPic !== "" ? Profile.expand(Settings.o.ghPic) : GitHub.face
            onClicked: GitHub.ready ? GitHub.open(GitHub.home) : ShellState.openSettings("desk", "secGit")
        },
        CardFrame {
            x: -room
            y: -room
            card: Qt.size(parent.width, parent.height)
            radius: root.face
            design: root.design
        }
    ]

    // Beside the portrait: who, and two ways out; how much, and how long.
    readonly property real side: 480 / 2 - root.face - 24
    ReadOn {
        id: whose
        width: Math.min(implicitWidth, root.side)
        text: GitHub.ready ? GitHub.login : "GitHub"
        font.pixelSize: 17
        weight: Font.DemiBold
        HoverHandler {
            onHoveredChanged: if (hovered)
                whose.read()
        }
    }
    Row {
        y: 26
        spacing: 16
        visible: GitHub.way !== "" && !root.linking
        Quick {
            visible: root.full
            icon: "plus"
            label: I18n.t("ghNew")
            onClicked: GitHub.open("https://github.com/new")
        }
        Quick {
            visible: root.full
            icon: "star"
            label: I18n.t("ghStars")
            onClicked: GitHub.open(GitHub.home + "?tab=stars")
        }
        Quick {
            visible: !root.full
            icon: "bolt"
            label: I18n.t("ghConnect")
            onClicked: GitHub.connect()
        }
    }
    Row {
        id: sum
        anchors.right: parent.right
        visible: GitHub.ready
        spacing: 6
        Txt {
            text: GitHub.total.toLocaleString(I18n.locale, "f", 0)
            font.pixelSize: 17
            weight: Font.DemiBold
            color: Theme.select
        }
        Txt {
            anchors.baseline: sum.children[0].baseline
            text: I18n.many("ghMany", GitHub.total, "").trim()
            font.pixelSize: 13
            color: Theme.text2
        }
    }
    // Under the pointer: that day.
    Txt {
        y: 26
        anchors.right: parent.right
        visible: GitHub.ready && year.over !== null
        text: !year.over ? "" : I18n.shortDate(year.dateOf(year.over)) + ":  " + (year.over.count < 0 ? "?" : year.over.count === 0 ? I18n.t("ghNothing") : year.over.count === 1 ? I18n.t("ghOne") : I18n.many("ghMany", year.over.count))
        font.pixelSize: 13
        color: Theme.select
    }
    Row {
        y: 26
        anchors.right: parent.right
        visible: GitHub.ready && year.over === null && GitHub.streak > 1
        spacing: 5
        Icon {
            anchors.verticalCenter: parent.verticalCenter
            name: "flame"
            size: 14
            color: Theme.accent
        }
        Txt {
            text: I18n.many("ghStreak", GitHub.streak)
            font.pixelSize: 13
            color: Theme.text2
        }
    }

    YearSquares {
        id: year
        y: 52
        width: parent.width
        visible: !root.linking
        days: GitHub.days
        come: 0
        onDaysChanged: if (year.days.length > 0 && year.come === 0) {
            if (Theme.k > 0)
                laying.start();
            else
                year.come = 1;
        }
        // Already there on another screen: it is not laid again.
        Connections {
            target: root
            function onLaidChanged() {
                laying.stop();
                year.come = 1;
            }
        }
        enabled: GitHub.ready
        onClicked: root.pull("projects")
        NumberAnimation {
            id: laying
            target: year
            property: "come"
            to: 1
            duration: Math.max(1, Math.round(1300 * Theme.k))
            easing.type: Easing.InOutSine
        }
    }
    // Nothing to show yet: why.
    Txt {
        visible: !GitHub.ready && !root.linking
        y: 62
        width: parent.width
        height: 90
        horizontalAlignment: Text.AlignHCenter
        verticalAlignment: Text.AlignVCenter
        wrapMode: Text.WordWrap
        color: Theme.text2
        text: I18n.t(GitHub.error !== "" ? "ghOffline" : "ghReading")
    }
    Loader {
        active: root.linking
        y: 54 + (128 - height) / 2
        width: parent.width - 40
        anchors.horizontalCenter: parent.horizontalCenter
        sourceComponent: GitHubLink {}
    }
    CardTabs {
        anchors.bottom: parent.bottom
        anchors.bottomMargin: -4
        width: parent.width
        visible: GitHub.ready && !root.linking
        open: root.page
        onPicked: key => root.pull(key)
        tabs: root.lines.pages
    }
}
