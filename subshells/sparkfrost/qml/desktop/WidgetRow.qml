import QtQuick
import "../common"

// One line of a drawer: what it is, where it is from, when; a press opens it.
// Under the pointer it shows its own small buttons, if it has any (deeds:
// [{ icon, label, count, url | copy }]).
Item {
    id: root

    property var row: ({})
    signal clicked
    signal done(var deed)

    readonly property var deeds: root.row.deeds ?? []
    readonly property bool hot: over.hovered
    property string told: ""
    // The word for "copied", for a moment.
    property bool copied: false
    HoverHandler {
        id: over
        onHoveredChanged: if (over.hovered)
            title.read()
    }
    Timer {
        id: rested
        interval: 1400
        onTriggered: root.copied = false
    }

    implicitHeight: 52
    Accessible.role: Accessible.Link
    Accessible.name: root.row.title ?? ""

    MouseArea {
        id: mouse
        anchors.fill: parent
        cursorShape: Qt.PointingHandCursor
        onClicked: root.clicked()
    }
    Rectangle {
        anchors.fill: parent
        anchors.margins: 2
        color: mouse.pressed ? Theme.pressed : Theme.hover
        opacity: root.hot ? 1 : 0
        Behavior on opacity {
            NumberAnimation {
                duration: Theme.t200
            }
        }
    }
    Rectangle {
        x: 2
        anchors.verticalCenter: parent.verticalCenter
        width: 2
        height: root.hot ? 30 : 0
        color: Theme.accent
        Behavior on height {
            NumberAnimation {
                duration: Theme.t200
                easing.type: Easing.OutCubic
            }
        }
    }
    // Its picture, where it has one; its sign until that is here, or never is.
    readonly property string pic: root.row.pic ?? ""
    readonly property bool pictured: shot.status === Image.Ready
    readonly property real indent: root.pic !== "" && shot.status !== Image.Error ? 76 : 46
    Rectangle {
        visible: root.indent > 46
        x: 10
        anchors.verticalCenter: parent.verticalCenter
        width: 56
        height: 38
        color: Theme.deepest
        border.width: root.hot ? 1 : 0
        border.color: Theme.select
        clip: true
        Image {
            id: shot
            anchors.fill: parent
            anchors.margins: root.hot ? 1 : 0
            source: root.pic
            sourceSize.width: 168
            fillMode: Image.PreserveAspectCrop
            asynchronous: true
            smooth: true
            mipmap: true
            opacity: root.pictured ? 1 : 0
            Behavior on opacity {
                NumberAnimation {
                    duration: Theme.t300
                }
            }
        }
    }
    // New, over the picture's corner.
    Rectangle {
        visible: root.indent > 46 && root.pictured && (root.row.mark ?? false)
        x: 62
        y: 4
        width: 7
        height: 7
        rotation: 45
        antialiasing: true
        color: Theme.accent
    }
    Icon {
        id: sign
        visible: root.indent === 46 || !root.pictured
        x: root.indent > 46 ? 29 : 14
        anchors.verticalCenter: parent.verticalCenter
        name: root.row.icon ?? "folder"
        size: 18
        color: root.row.mark ? Theme.accent : Theme.gold
    }
    ReadOn {
        id: title
        x: root.indent
        y: 8
        width: Math.min(implicitWidth, root.width - root.indent - side.width - 24)
        text: root.row.title ?? ""
        font.pixelSize: 14
        weight: Font.Medium
        color: root.hot ? Theme.select : Theme.text1
    }
    Row {
        x: root.indent
        y: 28
        spacing: 6
        Rectangle {
            visible: (root.row.tint ?? "") !== "" && root.told === ""
            anchors.verticalCenter: parent.verticalCenter
            width: 8
            height: 8
            radius: 4
            color: root.row.tint || "transparent"
        }
        Txt {
            width: Math.min(implicitWidth, root.width - root.indent - side.width - 40)
            text: root.copied ? I18n.t("ghCopied") : root.told !== "" ? root.told : root.row.sub ?? ""
            font.pixelSize: 12
            color: root.copied || root.told !== "" ? Theme.select : Theme.text2
        }
    }
    Row {
        id: side
        anchors.right: parent.right
        anchors.rightMargin: 14
        anchors.verticalCenter: parent.verticalCenter
        spacing: root.hot && root.deeds.length > 0 ? 2 : 8
        Txt {
            visible: !root.hot || root.deeds.length === 0
            anchors.verticalCenter: parent.verticalCenter
            text: root.row.meta ?? ""
            font.pixelSize: 12
            color: Theme.text2
        }
        // How its checks ended.
        Icon {
            visible: (root.row.state ?? "") !== "" && (!root.hot || root.deeds.length === 0)
            anchors.verticalCenter: parent.verticalCenter
            name: root.row.state === "good" ? "check" : "x"
            size: 14
            color: root.row.state === "good" ? Theme.good : Theme.critical
        }
        Repeater {
            model: root.hot ? root.deeds : []
            delegate: GlyphBtn {
                id: deed
                required property var modelData
                anchors.verticalCenter: parent.verticalCenter
                icon: deed.modelData.icon
                iconSize: 17
                label: deed.modelData.label
                count: deed.modelData.count ?? 0
                alert: deed.modelData.alert ?? false
                onHoveredChanged: {
                    if (deed.hovered)
                        root.told = deed.label;
                    else if (root.told === deed.label)
                        root.told = "";
                }
                Component.onDestruction: if (root.told === deed.label)
                    root.told = ""
                onClicked: {
                    root.done(deed.modelData);
                    if (deed.modelData.copy) {
                        root.copied = true;
                        rested.restart();
                    }
                }
            }
        }
        Icon {
            visible: !root.hot || root.deeds.length === 0
            anchors.verticalCenter: parent.verticalCenter
            name: "arrowUpRight"
            size: 14
            color: root.hot ? Theme.accent : Theme.text3
        }
    }
}
