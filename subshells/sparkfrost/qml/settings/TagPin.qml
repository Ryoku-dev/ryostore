import QtQuick
import "../common"
import "../services"

// The tag as it will be, small, at the top of the page while the large one is
// out of sight: with the others shown beside it and the ribbon, so that every
// choice further down is seen as it is made.
Item {
    id: root

    property Item page: null
    // Shown once most of `after` has gone by, until `within` has too.
    property Item after: null
    property Item within: null
    property bool here: false

    parent: root.page
    z: 10
    x: 0
    // Under the page's own tabs.
    readonly property real under: root.page?.tabbed ? root.page.tabsHeight + 6 : 0
    y: root.here ? root.under : -height - 4
    width: root.page?.width ?? 0
    height: 78
    visible: root.y > -height
    Behavior on y {
        NumberAnimation {
            duration: Theme.t200
            easing.type: Easing.OutCubic
        }
    }

    function look() {
        const p = root.page;
        if (!p || !root.after || !root.within || p.finding || !root.after.visible) {
            root.here = false;
            return;
        }
        root.here = root.after.mapToItem(p, 0, root.after.height * 0.62).y < root.under + 24 && root.within.mapToItem(p, 0, root.within.height).y > root.under + root.height + 60;
    }
    Connections {
        target: root.page
        function onContentYChanged() {
            Qt.callLater(root.look);
        }
        function onContentHeightChanged() {
            Qt.callLater(root.look);
        }
        function onFindingChanged() {
            Qt.callLater(root.look);
        }
    }

    Rectangle {
        anchors.fill: parent
        anchors.bottomMargin: 4
        radius: Theme.rCard
        color: Theme.deepest
        border.width: 1
        border.color: Theme.hairlineStrong
    }
    // What lies under it is not pressed through it.
    MouseArea {
        anchors.fill: parent
        hoverEnabled: true
    }
    Row {
        id: line
        readonly property real room: root.width - 2 * Theme.s5
        anchors.centerIn: parent
        anchors.verticalCenterOffset: 1
        spacing: 18
        scale: Math.min(1, line.room / Math.max(1, line.implicitWidth))

        Item {
            anchors.verticalCenter: parent.verticalCenter
            width: worn.implicitWidth * worn.scale
            height: worn.implicitHeight * worn.scale
            TitleTag {
                id: worn
                room: line.room / 1.25
                design: Tags.current
                text: Profile.titleTag
                scale: 1.25
                transformOrigin: Item.TopLeft
                animate: root.here
            }
        }
        Repeater {
            model: Tags.extras.length
            TitleTag {
                required property int index
                anchors.verticalCenter: parent.verticalCenter
                room: line.room
                design: Tags.extras[index] ?? null
                text: Profile.titleTag
                animate: root.here
            }
        }
        Rectangle {
            visible: rib.visible
            anchors.verticalCenter: parent.verticalCenter
            width: 1
            height: 34
            color: Theme.hairlineStrong
        }
        TitleTag {
            id: rib
            visible: Tags.ribbon !== null
            anchors.verticalCenter: parent.verticalCenter
            room: line.room
            design: Tags.ribbon
            text: Profile.ribbon
            animate: root.here
        }
    }
}
