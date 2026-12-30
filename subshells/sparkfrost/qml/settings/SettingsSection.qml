import QtQuick
import "../common"
import "SettingsIndex.js" as Index

// A section: its name, which folds it away, and the rows below.
Item {
    id: root

    property string key: ""
    property string title: root.key !== "" ? I18n.t(root.key) : ""
    property bool folded: false
    readonly property bool shut: root.folded && !root.finding
    readonly property bool settingsSection: true
    // The rows seldom changed show when asked for, and then stay so until the
    // shell starts again.
    readonly property bool more: ShellState.settingsMore[root.key] === true
    property var fines: []
    readonly property bool hasMore: !root.finding && !root.shut && root.fines.some(r => r.visible)
    function remember(on) {
        const m = Object.assign({}, ShellState.settingsMore);
        m[root.key] = on;
        ShellState.settingsMore = m;
    }
    default property alias rows: list.data

    width: parent ? parent.width : 400
    implicitHeight: root.finding && list.implicitHeight < 1 ? 0 : header.height + (root.shut ? 0 : list.implicitHeight + (root.hasMore ? foot.height : 0))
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
        root.folded = Index.isQuiet(root.key) && !root.more;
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
    }

    Item {
        id: header
        width: parent.width
        height: 46

        Txt {
            x: Theme.s5
            anchors.verticalCenter: parent.verticalCenter
            anchors.verticalCenterOffset: 3
            text: root.title
            weight: Font.DemiBold
            font.pixelSize: 17
            color: headMouse.containsMouse ? Theme.select : Theme.text1
        }
        Icon {
            anchors.right: parent.right
            anchors.rightMargin: Theme.s5
            anchors.verticalCenter: parent.verticalCenter
            anchors.verticalCenterOffset: 3
            name: "chevronRight"
            size: 14
            color: Theme.text3
            rotation: root.shut ? 0 : 90

            Behavior on rotation {
                NumberAnimation {
                    duration: Theme.t200
                    easing.type: Easing.OutCubic
                }
            }
        }
        MouseArea {
            id: headMouse
            anchors.fill: parent
            hoverEnabled: true
            cursorShape: Qt.PointingHandCursor
            onClicked: {
                root.folded = !root.folded;
                if (Index.isQuiet(root.key))
                    root.remember(!root.folded);
            }
        }
    }

    Column {
        id: list
        y: header.height
        width: parent.width
        visible: !root.shut
    }

    // More, or fewer, of them.
    Item {
        id: foot
        visible: root.hasMore
        y: list.y + list.height
        width: parent.width
        height: 40
        activeFocusOnTab: visible
        Accessible.role: Accessible.Button
        Accessible.name: moreText.text
        Keys.onReturnPressed: root.remember(!root.more)
        Keys.onSpacePressed: root.remember(!root.more)

        Rectangle {
            anchors.fill: parent
            anchors.margins: 1
            color: footMouse.containsMouse ? Theme.hover : "transparent"
            border.width: foot.activeFocus ? 1 : 0
            border.color: Theme.hoverEdge
        }
        Row {
            x: Theme.s5
            anchors.verticalCenter: parent.verticalCenter
            spacing: 8
            Icon {
                anchors.verticalCenter: parent.verticalCenter
                name: "chevronRight"
                size: 12
                color: Theme.gold
                rotation: root.more ? -90 : 90
            }
            Txt {
                id: moreText
                anchors.verticalCenter: parent.verticalCenter
                text: I18n.t(root.more ? "lessRows" : "moreRows")
                font.pixelSize: 13
                color: footMouse.containsMouse ? Theme.select : Theme.text2
            }
        }
        MouseArea {
            id: footMouse
            anchors.fill: parent
            hoverEnabled: true
            cursorShape: Qt.PointingHandCursor
            onClicked: root.remember(!root.more)
        }
    }
}
