import QtQuick
import "../common"

// Label and description on the left, the control on the right, a hairline
// under every row but the last. Rows rise in one after another.
Item {
    id: root

    // Its name among the texts and in SettingsIndex.js.
    property string key: ""
    property string label: root.key !== "" ? I18n.t(root.key) : ""
    property string desc: ""
    property int index: 0
    property bool last: false
    property real baseDelay: 0
    default property alias control: slot.data

    width: parent ? parent.width : 400
    // On the search page, a row that was not found takes no room.
    property Item page: null
    readonly property bool finding: (root.page?.only ?? null) !== null && root.key !== ""
    readonly property bool hit: !root.finding || root.page.only[root.key] === true
    height: root.hit ? root.implicitHeight : 0
    clip: !root.hit
    // Not for now, but in its place.
    property bool off: false
    enabled: root.hit && !root.off
    implicitHeight: Math.max(64, texts.implicitHeight + 2 * Theme.s3, slot.childrenRect.height + 2 * Theme.s3)
    transform: Translate {
        id: shift
    }

    Component.onCompleted: {
        let p = root.parent;
        while (p && p.settingsPage !== true)
            p = p.parent;
        root.page = p;
        // Set once, not bound: another speed of motion would hide it again.
        if (Theme.k > 0) {
            root.opacity = 0;
            shift.y = 8;
            enter.start();
        }
    }

    SequentialAnimation {
        id: enter
        PauseAnimation {
            duration: root.baseDelay * 0.5 + Theme.entrance(Math.min(6, root.index)) * 0.6
        }
        ParallelAnimation {
            NumberAnimation {
                target: root
                property: "opacity"
                to: 1
                duration: Theme.enter
                easing.type: Easing.BezierSpline
                easing.bezierCurve: Theme.curve
            }
            NumberAnimation {
                target: shift
                property: "y"
                to: 0
                duration: Theme.enter
                easing.type: Easing.BezierSpline
                easing.bezierCurve: Theme.curve
            }
        }
    }

    OnPage {
        id: eye
    }
    Column {
        id: texts
        opacity: root.off ? 0.4 : 1
        visible: eye.seen
        anchors.left: parent.left
        anchors.leftMargin: Theme.s5
        anchors.right: slot.left
        anchors.rightMargin: Theme.s6
        anchors.verticalCenter: parent.verticalCenter
        spacing: 2

        Txt {
            width: parent.width
            text: root.label
            weight: Font.Medium
        }
        Txt {
            visible: root.desc !== ""
            width: parent.width
            text: root.desc
            font.pixelSize: Theme.fsMeta
            color: Theme.text3
            wrapMode: Text.Wrap
        }
        Loader {
            active: root.finding && root.hit
            visible: active
            sourceComponent: Row {
                topPadding: 4
                spacing: 6

                Repeater {
                    model: root.page.tagsOf(root.key)

                    delegate: Rectangle {
                        id: chip
                        required property string modelData
                        width: chipText.implicitWidth + 12
                        height: 18
                        radius: 9
                        color: chipMouse.containsMouse ? Theme.hover : "transparent"
                        border.width: 1
                        border.color: chipMouse.containsMouse ? Theme.hoverEdge : Theme.hairline

                        Txt {
                            id: chipText
                            anchors.centerIn: parent
                            text: I18n.t("tag_" + chip.modelData)
                            font.pixelSize: 10
                            color: Theme.gold
                        }
                        MouseArea {
                            id: chipMouse
                            anchors.fill: parent
                            hoverEnabled: true
                            cursorShape: Qt.PointingHandCursor
                            onClicked: root.page.tagPicked(chip.modelData)
                        }
                    }
                }
            }
        }
    }

    Item {
        id: slot
        opacity: root.off ? 0.4 : 1
        visible: eye.seen
        anchors.right: parent.right
        anchors.rightMargin: Theme.s5
        anchors.verticalCenter: parent.verticalCenter
        width: childrenRect.width
        height: childrenRect.height
    }

    Rectangle {
        visible: !root.last && eye.seen
        anchors.left: parent.left
        anchors.right: parent.right
        anchors.bottom: parent.bottom
        height: 1
        color: Theme.hairline
    }
}
