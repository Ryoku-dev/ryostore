pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import "../common"
import "../services"

// A background program's own menu (from the tray), drawn in the panel's
// style under its row. A submenu opens in place, with a way back.
Item {
    id: root

    property var item: null
    // The entries that led to the submenu on show; empty at the top level.
    property var path: []
    // Ryoku hands the whole menu over as a tree; Quickshell opens it level
    // by level.
    readonly property bool tree: Tray.ryoku
    readonly property var handle: root.tree ? null : (root.path.length > 0 ? root.path[root.path.length - 1] : (root.item?.menu ?? null))
    readonly property var lines: {
        if (!root.tree)
            return [];
        let at = root.item?.tree;
        // By number, so a menu that changes while open stays where it was.
        for (const step of root.path)
            at = at?.children?.find(c => c.id === step.id);
        return (at?.children ?? []).filter(c => c.visible !== false).map(c => ({
                    id: c.id,
                    text: c.label ?? "",
                    isSeparator: c.type === "separator",
                    icon: c.iconName ? Quickshell.iconPath(c.iconName, true) : "",
                    enabled: c.enabled !== false,
                    buttonType: c.toggleType === "checkmark" ? QsMenuButtonType.CheckBox : (c.toggleType === "radio" ? QsMenuButtonType.RadioButton : QsMenuButtonType.None),
                    checkState: c.toggleState === 1 ? Qt.Checked : Qt.Unchecked,
                    hasChildren: (c.children?.length ?? 0) > 0
                }));
    }
    Component.onCompleted: if (root.tree)
        root.item?.fillMenu()

    // The program took back an entry that led here: up to the last that lives.
    property int dead: -1
    function trim() {
        if (root.dead >= 0 && root.dead < root.path.length)
            root.path = root.path.slice(0, root.dead);
        root.dead = -1;
    }
    Instantiator {
        model: root.tree ? [] : root.path
        delegate: QtObject {
            required property var modelData
            required property int index
            property QtObject entry: modelData
            onEntryChanged: if (!entry) {
                root.dead = root.dead < 0 ? index : Math.min(root.dead, index);
                Qt.callLater(root.trim);
            }
        }
    }

    // An entry was picked: the panel closes, as a menu does.
    signal done

    implicitHeight: list.implicitHeight + 2 * Theme.s2

    QsMenuOpener {
        id: opener
        menu: root.handle
    }

    // The thread that ties the menu to its program's row.
    Rectangle {
        x: 6
        y: Theme.s1
        width: 1
        height: parent.height - 2 * Theme.s1
        color: Theme.alpha(Theme.khaki, 0.45)
    }

    Column {
        id: list
        x: 18
        y: Theme.s2
        width: parent.width - 18

        Line {
            visible: root.path.length > 0
            width: parent.width
            text: "‹  " + I18n.t("trayBack") + ": " + Tray.label(root.path.length > 0 ? root.path[root.path.length - 1]?.text ?? "" : "")
            dim: true
            onPicked: root.path = root.path.slice(0, -1)
        }

        Repeater {
            model: root.tree ? root.lines : opener.children

            delegate: Item {
                id: entry

                required property var modelData

                width: list.width
                height: entry.modelData.isSeparator ? 9 : line.height

                Rectangle {
                    visible: entry.modelData.isSeparator
                    anchors.verticalCenter: parent.verticalCenter
                    width: parent.width
                    height: 1
                    color: Theme.hairline
                }

                Line {
                    id: line
                    visible: !entry.modelData.isSeparator
                    width: parent.width
                    text: Tray.label(entry.modelData.text)
                    icon: entry.modelData.icon
                    usable: entry.modelData.enabled
                    check: entry.modelData.buttonType === QsMenuButtonType.CheckBox ? "box" : (entry.modelData.buttonType === QsMenuButtonType.RadioButton ? "radio" : "")
                    checked: entry.modelData.checkState === Qt.Checked
                    more: entry.modelData.hasChildren
                    onPicked: {
                        if (entry.modelData.hasChildren) {
                            root.path = [...root.path, entry.modelData];
                            return;
                        }
                        if (root.tree)
                            root.item.pick(entry.modelData.id);
                        else
                            entry.modelData.triggered();
                        root.done();
                    }
                }
            }
        }
    }

    // One line of the menu: an optional check or radio mark, the entry's
    // icon, its text, and a chevron when it opens a submenu.
    component Line: Item {
        id: line

        property string text: ""
        property string icon: ""
        property bool usable: true
        property bool dim: false
        property string check: ""
        property bool checked: false
        property bool more: false

        signal picked

        height: 32

        Rectangle {
            anchors.fill: parent
            color: Theme.alpha(Theme.lift, 0.9)
            opacity: hover.hovered && line.usable ? 1 : 0

            Behavior on opacity {
                NumberAnimation {
                    duration: Theme.t100
                }
            }
        }

        Row {
            anchors.left: parent.left
            anchors.leftMargin: 8
            anchors.right: chevron.left
            anchors.verticalCenter: parent.verticalCenter
            spacing: Theme.s2
            opacity: line.usable ? 1 : 0.4

            // Check box: a square; radio: a diamond. Filled when on.
            Rectangle {
                visible: line.check !== ""
                anchors.verticalCenter: parent.verticalCenter
                width: 9
                height: 9
                rotation: line.check === "radio" ? 45 : 0
                antialiasing: true
                color: line.checked ? Theme.khaki : "transparent"
                border.width: 1
                border.color: line.checked ? Theme.khaki : Theme.text3
            }
            Image {
                visible: line.icon !== "" && status === Image.Ready
                anchors.verticalCenter: parent.verticalCenter
                width: 16
                height: 16
                source: line.icon
                sourceSize.width: 32
                sourceSize.height: 32
                asynchronous: true
                smooth: true
            }
            Txt {
                anchors.verticalCenter: parent.verticalCenter
                width: Math.min(implicitWidth, line.width - 60)
                elide: Text.ElideRight
                text: line.text
                font.pixelSize: Theme.fsBody
                color: line.dim ? Theme.text3 : (hover.hovered && line.usable ? Theme.select : Theme.text1)
            }
        }

        Icon {
            id: chevron
            visible: line.more
            anchors.right: parent.right
            anchors.rightMargin: 6
            anchors.verticalCenter: parent.verticalCenter
            name: "chevronRight"
            size: 14
            color: Theme.text3
        }

        HoverHandler {
            id: hover
        }
        MouseArea {
            anchors.fill: parent
            enabled: line.usable
            cursorShape: Qt.PointingHandCursor
            onClicked: line.picked()
        }
    }
}
