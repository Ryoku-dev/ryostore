import QtQuick
import "../common"

// A numbered section, as in Ryoku's QS Bar Settings: "01 SUPRAFAȚĂ 表面" in
// a header with a chevron that folds it away, the rows below it.
Item {
    id: root

    property string number: "01"
    property string key: ""
    property string title: root.key !== "" ? I18n.t(root.key) : ""
    property string kana: ""
    property bool folded: false
    default property alias rows: list.data

    width: parent ? parent.width : 400
    implicitHeight: root.finding && list.implicitHeight < 1 ? 0 : header.height + (root.folded ? 0 : list.implicitHeight)
    // On the search page: a section with nothing found takes no room, and
    // its own part (a workshop, cards) shows only when its name was found.
    property Item page: null
    readonly property bool finding: (root.page?.only ?? null) !== null
    readonly property bool whole: !root.finding || root.page.only[root.key] === true
    onWholeChanged: root.sift()
    function sift() {
        for (const c of list.children)
            if (c.key === undefined && c.count === undefined)
                c.visible = root.whole;
    }
    Component.onCompleted: {
        let p = root.parent;
        while (p && p.settingsPage !== true)
            p = p.parent;
        root.page = p;
    }
    // Asked for from outside (your tag in the Terminal, a command): the page
    // goes there once it is laid out.
    readonly property bool wanted: root.key !== "" && ShellState.settingsOpen && ShellState.settingsAt === root.key && !!root.page && !root.finding
    Timer {
        running: root.wanted
        interval: 160
        onTriggered: {
            ShellState.settingsAt = "";
            root.folded = false;
            const p = root.page;
            p.contentY = Math.max(0, Math.min(p.contentHeight - p.height, root.mapToItem(p.contentItem, 0, 0).y));
        }
    }
    clip: true

    Rectangle {
        anchors.fill: parent
        color: Theme.alpha(Theme.card, 0.55)
        border.width: 1
        border.color: Theme.hairline
    }

    Item {
        id: header
        width: parent.width
        height: 46

        Row {
            x: 18
            anchors.verticalCenter: parent.verticalCenter
            spacing: 10

            Txt {
                anchors.verticalCenter: parent.verticalCenter
                text: root.number
                mono: true
                font.pixelSize: 12
                font.letterSpacing: 1.5
                color: Theme.gold
            }
            Txt {
                anchors.verticalCenter: parent.verticalCenter
                text: root.title.toUpperCase()
                weight: Font.DemiBold
                font.pixelSize: 13
                font.letterSpacing: 2.2
                color: Theme.text1
            }
            Txt {
                anchors.verticalCenter: parent.verticalCenter
                text: Theme.cjk ? root.kana : ""
                font.pixelSize: 12
                color: Theme.text3
            }
        }
        Icon {
            anchors.right: parent.right
            anchors.rightMargin: 16
            anchors.verticalCenter: parent.verticalCenter
            name: "chevronRight"
            size: 14
            color: Theme.text3
            rotation: root.folded ? 0 : 90

            Behavior on rotation {
                NumberAnimation {
                    duration: Theme.t200
                    easing.type: Easing.OutCubic
                }
            }
        }
        Rectangle {
            visible: !root.folded
            anchors.bottom: parent.bottom
            x: 14
            width: parent.width - 28
            height: 1
            color: Theme.hairline
        }
        MouseArea {
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: root.folded = !root.folded
        }
    }

    Column {
        id: list
        y: header.height
        width: parent.width
        visible: !root.folded
    }
}
