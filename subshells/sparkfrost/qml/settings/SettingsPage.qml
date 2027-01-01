import QtQuick
import "../common"
import "SettingsIndex.js" as Index

// A settings page: its name and what it controls, a live preview where one
// helps, then its sections.
Flickable {
    id: root

    property string title: ""
    property string kana: ""
    property string desc: ""
    property real baseDelay: 0
    property Component preview: null
    // Sections with a picture of their own: there the preview steps aside.
    property var ownPicture: []
    readonly property bool showing: root.preview !== null && !root.finding && !root.ownPicture.includes(root.part)
    readonly property bool settingsPage: true
    // On the search page (FindPage.qml): the keys to show, and nothing else.
    property var only: null
    property string pageKey: ""
    readonly property bool finding: root.only !== null
    readonly property real foundHeight: list.implicitHeight < 1 ? 0 : col.implicitHeight
    signal tagPicked(string tag)
    signal opened
    function tagsOf(key) {
        return Index.tagsOf(root.pageKey, key);
    }
    interactive: !root.finding
    default property alias sections: list.data

    // Its sections' names. From three on they are tabs, and one section shows
    // at a time: a page is then a few rows, not a long way down. The page
    // comes back to the one it was left on.
    property var parts: []
    readonly property bool tabbed: !root.finding && root.parts.length > 2
    property string part: ""
    property bool laid: false
    readonly property real tabsHeight: tabs.height
    function turn(key) {
        if (!root.parts.includes(key) || key === root.part)
            return;
        root.held = null;
        root.part = key;
        const m = Object.assign({}, ShellState.settingsPart);
        m[root.pageKey] = key;
        ShellState.settingsPart = m;
        root.contentY = 0;
    }

    readonly property real whole: col.implicitHeight + Theme.s8
    onWholeChanged: root.settle()
    Component.onCompleted: {
        Theme.still(root);
        root.parts = Array.from(list.children).filter(c => c.settingsSection === true).map(c => c.key);
        // Asked for by name, or where it was left.
        const at = ShellState.settingsAt, was = root.parts.includes(at) ? at : ShellState.settingsPart[root.pageKey] ?? "";
        root.part = root.parts.includes(was) ? was : (root.parts[0] ?? "");
        root.settle();
        root.laid = true;
    }

    // What you press stays where it is. A choice may show or hide rows above
    // it, some of them long; the page moves with them, so that the next click
    // finds the choices under the pointer and not another part of the page.
    property Item held: null
    property real heldAt: 0
    property bool moving_: false
    readonly property bool pressed: press.active
    function rowAt(x, y) {
        let it = root.contentItem, row = null;
        for (let n = 0; it && n < 40; n++) {
            const p = root.mapToItem(it, x, y);
            it = it.childAt(p.x, p.y);
            if (it && it.key !== undefined)
                row = it;
        }
        return row;
    }
    function hold(x, y) {
        root.held = root.rowAt(x, y);
        if (root.held)
            root.heldAt = root.held.mapToItem(root, 0, 0).y;
    }
    function settle() {
        const by = root.held && !root.finding ? root.held.mapToItem(root, 0, 0).y - root.heldAt : 0;
        const to = Math.max(0, root.contentY + by);
        root.moving_ = true;
        // Room under a page grown short, until it is scrolled back up.
        root.contentHeight = Math.max(root.whole, root.held ? to + root.height : 0);
        if (Math.abs(by) >= 0.5)
            root.contentY = to;
        else if (!root.held)
            root.returnToBounds();
        root.moving_ = false;
        if (root.held)
            root.heldAt = root.held.mapToItem(root, 0, 0).y;
    }
    onContentYChanged: {
        if (root.moving_ || !root.held)
            return;
        root.heldAt = root.held.mapToItem(root, 0, 0).y;
        root.contentHeight = Math.max(root.whole, root.contentY + root.height);
    }
    onMovementStarted: root.held = null
    // Over the page, where it sees each press before the choices do.
    Item {
        parent: root
        anchors.fill: parent
        z: 10
        PointHandler {
            id: press
            acceptedButtons: Qt.LeftButton
            enabled: !root.finding
            onActiveChanged: if (active)
                root.hold(point.position.x, point.position.y)
        }
    }
    // The tabs, which stay in sight when the section is longer than the page.
    Rectangle {
        parent: root
        z: 11
        visible: root.tabbed
        y: Math.max(0, strip.y - root.contentY)
        width: root.width
        height: tabs.height
        color: strip.y < root.contentY ? Qt.rgba(Theme.panel.r, Theme.panel.g, Theme.panel.b, 1) : "transparent"

        MouseArea {
            anchors.fill: parent
        }
        Rectangle {
            anchors.bottom: parent.bottom
            width: parent.width
            height: 1
            color: Theme.hairline
        }
        Flow {
            id: tabs
            width: parent.width

            Repeater {
                model: root.tabbed ? root.parts : []

                Item {
                    id: tab
                    required property string modelData
                    readonly property bool on: root.part === tab.modelData
                    width: name.implicitWidth + 28
                    height: 42
                    activeFocusOnTab: true
                    Accessible.role: Accessible.PageTab
                    Accessible.name: name.text
                    Accessible.selected: tab.on
                    Accessible.onPressAction: root.turn(tab.modelData)
                    Keys.onReturnPressed: root.turn(tab.modelData)
                    Keys.onSpacePressed: root.turn(tab.modelData)

                    Rectangle {
                        anchors.fill: parent
                        anchors.bottomMargin: 1
                        color: tabMouse.containsMouse && !tab.on ? Theme.hover : "transparent"
                        border.width: tab.activeFocus ? 1 : 0
                        border.color: Theme.hoverEdge
                    }
                    Txt {
                        id: name
                        anchors.centerIn: parent
                        text: I18n.t(tab.modelData)
                        weight: Font.Medium
                        color: tab.on ? Theme.select : (tabMouse.containsMouse ? Theme.text1 : Theme.text2)
                    }
                    Rectangle {
                        anchors.bottom: parent.bottom
                        anchors.horizontalCenter: parent.horizontalCenter
                        width: tab.on ? parent.width - 12 : 0
                        height: 2
                        color: Theme.accent

                        Behavior on width {
                            NumberAnimation {
                                duration: Theme.t300
                                easing.type: Easing.OutCubic
                            }
                        }
                    }
                    MouseArea {
                        id: tabMouse
                        anchors.fill: parent
                        hoverEnabled: true
                        cursorShape: Qt.PointingHandCursor
                        onClicked: root.turn(tab.modelData)
                    }
                }
            }
        }
    }
    clip: true
    boundsBehavior: Flickable.StopAtBounds

    Column {
        id: col
        width: root.width
        spacing: Theme.s5

        // Which page these were found on; a click goes there.
        Item {
            visible: root.finding
            width: parent.width
            height: 24

            Row {
                anchors.verticalCenter: parent.verticalCenter
                spacing: 10

                DiamondMark {
                    anchors.verticalCenter: parent.verticalCenter
                    size: 7
                }
                Txt {
                    anchors.verticalCenter: parent.verticalCenter
                    text: root.title
                    font.pixelSize: Theme.fsTitle
                    weight: Font.DemiBold
                    color: there.containsMouse ? Theme.select : Theme.text1
                }
                Icon {
                    anchors.verticalCenter: parent.verticalCenter
                    name: "chevronRight"
                    size: 12
                    color: Theme.text3
                }
            }
            MouseArea {
                id: there
                anchors.fill: parent
                hoverEnabled: true
                cursorShape: Qt.PointingHandCursor
                onClicked: root.opened()
            }
        }
        Item {
            visible: !root.finding
            width: parent.width
            height: words.implicitHeight

            Column {
                id: words
                width: parent.width - (sign.visible ? sign.implicitWidth + Theme.s6 : 0)
                spacing: 4

                Txt {
                    text: root.title
                    font.pixelSize: 32
                    weight: Font.DemiBold
                }
                Txt {
                    width: parent.width
                    text: root.desc
                    color: Theme.text2
                    wrapMode: Text.Wrap
                }
            }
            // The only sign on the page.
            Txt {
                id: sign
                visible: root.kana !== "" && Theme.cjk && I18n.lang !== "ja"
                anchors.right: parent.right
                anchors.verticalCenter: words.verticalCenter
                text: root.kana
                font.pixelSize: 52
                color: Theme.ryoku ? Theme.accent : Theme.alpha(Theme.gold, 0.55)
            }
        }

        Rectangle {
            visible: root.showing
            width: parent.width
            height: visible ? previewLoader.implicitHeight + 2 * Theme.s4 : 0
            color: Theme.alpha(Theme.deepest, 0.5)

            OnPage {
                id: previewEye
            }
            Loader {
                id: previewLoader
                visible: previewEye.seen
                x: Theme.s4
                y: Theme.s4
                width: parent.width - 2 * Theme.s4
                sourceComponent: root.showing ? root.preview : null
            }
        }

        Item {
            id: strip
            visible: root.tabbed
            width: parent.width
            height: tabs.height
        }

        Column {
            id: list
            width: parent.width
            spacing: Theme.s4
        }
    }
}
