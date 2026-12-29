pragma ComponentBehavior: Bound

import QtQuick
import "../common"
import "SettingsIndex.js" as Index

// What the search field finds: a tag for every kind of setting, and under
// them the settings themselves, page by page, working as on their own page.
Flickable {
    id: root

    property string asked: ""
    property string tag: ""
    // page → its component, and the page open before (its rows come first).
    property var pages: ({})
    property string first: ""

    signal tagPicked(string tag)
    signal opened(string page)

    readonly property var found: Index.find(I18n.strings, root.asked, root.tag)
    readonly property bool blank: root.found === null
    onFoundChanged: root.contentY = 0

    contentHeight: col.implicitHeight + Theme.s8
    Component.onCompleted: Theme.still(root)
    clip: true
    boundsBehavior: Flickable.StopAtBounds

    Column {
        id: col
        width: root.width
        spacing: Theme.s5

        Row {
            spacing: 12

            Txt {
                id: head
                text: I18n.t("findTitle")
                font.pixelSize: Theme.fsPage
                weight: Font.DemiBold
            }
            Txt {
                anchors.baseline: head.baseline
                text: Theme.cjk ? "検索" : ""
                font.pixelSize: 18
                color: Theme.gold
            }
        }

        Flow {
            width: parent.width
            spacing: 8

            Repeater {
                model: Index.tags

                delegate: Rectangle {
                    id: chip
                    required property string modelData
                    readonly property bool on: root.tag === chip.modelData
                    width: chipRow.implicitWidth + 24
                    height: 32
                    radius: 16
                    color: chip.on ? Theme.lift : (mouse.containsMouse ? Theme.hover : Theme.alpha(Theme.deepest, 0.5))
                    border.width: chip.on ? 2 : 1
                    border.color: chip.on ? Theme.khaki : (mouse.containsMouse || chip.activeFocus ? Theme.hoverEdge : Theme.hairline)
                    activeFocusOnTab: true
                    Accessible.role: Accessible.CheckBox
                    Accessible.name: I18n.t("tag_" + chip.modelData)
                    Accessible.checked: chip.on
                    function pick() {
                        root.tagPicked(chip.on ? "" : chip.modelData);
                    }
                    Keys.onReturnPressed: chip.pick()
                    Keys.onSpacePressed: chip.pick()

                    Row {
                        id: chipRow
                        anchors.centerIn: parent
                        spacing: 8

                        Icon {
                            anchors.verticalCenter: parent.verticalCenter
                            name: Index.icons[chip.modelData]
                            size: 14
                            color: chip.on ? Theme.select : Theme.gold
                        }
                        Txt {
                            anchors.verticalCenter: parent.verticalCenter
                            text: I18n.t("tag_" + chip.modelData)
                            font.pixelSize: 13
                            color: chip.on ? Theme.select : Theme.text1
                        }
                    }
                    MouseArea {
                        id: mouse
                        anchors.fill: parent
                        hoverEnabled: true
                        cursorShape: Qt.PointingHandCursor
                        onClicked: chip.pick()
                    }
                }
            }
        }

        Txt {
            width: parent.width
            visible: root.blank || (results.settled && results.implicitHeight < 1)
            text: root.blank ? I18n.t("findHint") : (Object.keys(root.found).length > 0 ? I18n.t("findHidden") : I18n.t("findNone"))
            color: Theme.text2
            wrapMode: Text.Wrap
        }

        Column {
            id: results
            width: parent.width
            spacing: Theme.s6
            readonly property bool settled: {
                for (let i = 0; i < rep.count; i++) {
                    const l = rep.itemAt(i) as Loader;
                    if (l?.active && l.status !== Loader.Ready)
                        return false;
                }
                return true;
            }

            Repeater {
                id: rep
                model: Index.pages.map(p => p.page).sort((a, b) => (b === root.first) - (a === root.first))

                // A page is made when something on it is first found, and
                // then kept while the search goes on.
                delegate: Loader {
                    id: part
                    required property string modelData
                    readonly property var keys: root.found?.[part.modelData] ?? null
                    property bool made: false
                    onKeysChanged: if (part.keys)
                        part.made = true
                    Component.onCompleted: if (part.keys)
                        part.made = true
                    active: part.made
                    asynchronous: true
                    width: results.width
                    height: part.item?.foundHeight ?? 0
                    clip: true
                    sourceComponent: root.pages[part.modelData] ?? null
                    onLoaded: {
                        part.item.pageKey = part.modelData;
                        part.item.only = Qt.binding(() => part.keys ?? ({}));
                    }
                    Connections {
                        target: part.item
                        function onTagPicked(tag) {
                            root.tagPicked(tag);
                        }
                        function onOpened() {
                            root.opened(part.modelData);
                        }
                    }
                }
            }
        }
    }
}
