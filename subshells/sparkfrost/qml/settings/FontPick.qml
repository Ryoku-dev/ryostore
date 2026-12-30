pragma ComponentBehavior: Bound

import QtQuick
import "../common"
import "../services"

// The face of the words: the shell's own, the nine that come with it, and,
// unfolded, every one installed, each name written in itself. The installed
// ones are looked for only once asked for, some at a time.
Column {
    id: root

    property int index: 0
    property real baseDelay: 0
    property string value: ""
    property string words: ""
    signal picked(string font)

    property bool open: false
    property int most: 24
    readonly property bool other: root.value !== "" && root.value.charAt(0) !== "@"
    readonly property var all: root.open ? TagFonts.installed() : []
    readonly property var found: {
        const w = find.text.trim().toLowerCase();
        return w === "" ? root.all : root.all.filter(f => f.toLowerCase().includes(w));
    }

    x: Theme.s5
    width: parent.width - 2 * Theme.s5
    topPadding: Theme.s3
    bottomPadding: Theme.s3
    spacing: Theme.s1

    Txt {
        text: I18n.t("tagFont")
        weight: Font.Medium
    }
    Txt {
        width: parent.width
        wrapMode: Text.WordWrap
        text: I18n.t("tagFontDesc")
        font.pixelSize: Theme.fsSmall
        color: Theme.text3
    }
    Flow {
        width: parent.width
        spacing: 8
        topPadding: 6

        Face {
            id: own
            font: ""
            name: I18n.t("tagFontOwn")
        }
        Repeater {
            model: TagFonts.ours
            Face {
                required property var modelData
                font: modelData.id
                name: modelData.name
            }
        }
        Face {
            visible: root.other
            font: root.value
            name: root.value
        }
    }
    Row {
        spacing: Theme.s3
        topPadding: 6

        Btn {
            ends: false
            anchors.verticalCenter: parent.verticalCenter
            text: root.open ? I18n.t("tagFontLess") : I18n.t("tagFontAll")
            onClicked: {
                root.open = !root.open;
                root.most = 24;
            }
        }
        Field {
            id: find
            visible: root.open
            anchors.verticalCenter: parent.verticalCenter
            width: 220
            placeholderText: I18n.t("tagFontFind")
            onTextEdited: root.most = 24
        }
        Txt {
            visible: root.open
            anchors.verticalCenter: parent.verticalCenter
            text: root.found.length
            color: Theme.text3
        }
    }
    Flow {
        visible: root.open
        width: parent.width
        spacing: 8
        topPadding: 6

        Repeater {
            model: root.found.slice(0, root.most)
            Face {
                required property string modelData
                font: modelData
                name: modelData
            }
        }
        Btn {
            ends: false
            visible: root.found.length > root.most
            height: 52
            text: I18n.t("tagFontMore")
            onClicked: root.most += 24
        }
    }

    // One face: your words in it, its name below.
    component Face: Rectangle {
        id: face
        // Kept under the pointer when pressed (SettingsPage.qml, rowAt).
        readonly property string key: ""
        property string font: ""
        property string name: ""
        readonly property bool chosen: root.value === face.font

        width: Math.max(104, Math.min(210, Math.max(look.implicitWidth, tag.implicitWidth) + 24))
        height: 52
        radius: Theme.rCtrl
        color: Theme.alpha(Theme.deepest, 0.45)
        border.width: face.chosen ? 2 : 1
        border.color: face.chosen ? Theme.khaki : (mouse.containsMouse || face.activeFocus ? Theme.hoverEdge : Theme.hairline)
        activeFocusOnTab: true
        Accessible.role: Accessible.RadioButton
        Accessible.name: face.name
        Accessible.checked: face.chosen
        Keys.onReturnPressed: root.picked(face.font)
        Keys.onSpacePressed: root.picked(face.font)

        OnPage {
            id: eye
            onSeenChanged: if (eye.seen)
                TagFonts.need(face.font)
        }
        Component.onCompleted: if (eye.seen)
            TagFonts.need(face.font)
        Txt {
            id: look
            visible: eye.seen
            x: 12
            y: 5
            width: parent.width - 24
            height: 26
            horizontalAlignment: Text.AlignHCenter
            text: root.words
            color: face.chosen ? Theme.select : Theme.text1
            font.family: TagFonts.family(face.font)
            font.pixelSize: 16 * TagFonts.fit(face.font)
        }
        Txt {
            id: tag
            visible: eye.seen
            anchors.horizontalCenter: parent.horizontalCenter
            width: Math.min(implicitWidth, parent.width - 16)
            y: 33
            text: face.name
            font.pixelSize: 10
            color: Theme.text3
        }
        MouseArea {
            id: mouse
            anchors.fill: parent
            hoverEnabled: true
            cursorShape: Qt.PointingHandCursor
            onClicked: root.picked(face.font)
        }
    }
}
