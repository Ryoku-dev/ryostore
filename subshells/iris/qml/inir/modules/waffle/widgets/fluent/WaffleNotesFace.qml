pragma ComponentBehavior: Bound

import QtQuick
import inir.services
import inir.modules.waffle.looks

// The note on NiHiL's glass: its name and length at the head, the widget's own editor under it in NiHiL's inks, and an
// empty page that says what it is for.
WaffleWidgetFace {
    id: root
    // The editor keeps the widget's gutter, so the head lines up with the text.
    padding: root.widget.sizeGutter

    readonly property string note: String(root.widget.noteText ?? "")
    readonly property bool editing: root.widget.editing
    readonly property bool blank: root.note.length === 0 && !root.editing
    readonly property int words: root.note.trim().split(/\s+/).filter(word => word.length > 0).length

    Binding { target: root.widget; property: "faceTextTop"; value: root.padding + head.height + root.dp(8) }
    Binding { target: root.widget; property: "faceInk"; value: root.foreground }
    Binding { target: root.widget; property: "faceMark"; value: root.accent }
    Binding { target: root.widget; property: "faceDone"; value: true }

    Item {
        id: head
        anchors.left: parent.left
        anchors.right: parent.right
        anchors.top: parent.top
        height: root.dp(root.large ? 26 : 22)

        FaceIcon {
            id: glyph
            anchors.left: parent.left
            anchors.verticalCenter: parent.verticalCenter
            text: "page"
            size: root.dp(18)
            color: root.accent
        }
        FaceText {
            anchors.left: glyph.right
            anchors.leftMargin: root.dp(6)
            anchors.right: trailing.left
            anchors.rightMargin: root.dp(8)
            anchors.verticalCenter: parent.verticalCenter
            text: Translation.tr("Notes")
            elide: Text.ElideRight
            font.pixelSize: root.dp(root.large ? 15 : 13)
            font.weight: Font.DemiBold
            color: root.foreground
        }
        // While the keys are here the head lets go of them; at rest it says how long the note is.
        Item {
            id: trailing
            anchors.right: parent.right
            anchors.verticalCenter: parent.verticalCenter
            width: root.editing ? done.implicitWidth : count.visible ? count.implicitWidth : 0
            height: parent.height

            FaceText {
                id: count
                anchors.right: parent.right
                anchors.verticalCenter: parent.verticalCenter
                visible: !root.editing && !root.small && root.words > 0
                text: Translation.tr("%1 words").arg(root.words)
                figures: true
                font.pixelSize: root.dp(12)
                color: root.foregroundTertiary
            }
            FaceText {
                id: done
                anchors.right: parent.right
                anchors.verticalCenter: parent.verticalCenter
                visible: root.editing
                text: Translation.tr("Done")
                font.pixelSize: root.dp(12)
                font.weight: Font.DemiBold
                color: doneArea.containsMouse ? root.foreground : root.accent
                Behavior on color { ColorAnimation { duration: Looks.effectiveDuration(100) } }
                MouseArea {
                    id: doneArea
                    anchors.fill: parent
                    anchors.margins: -root.dp(6)
                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor
                    Accessible.role: Accessible.Button
                    Accessible.name: done.text
                    onClicked: root.widget._finishEditing()
                }
            }
        }
    }

    FaceBlank {
        face: root
        visible: root.blank
        anchors.centerIn: undefined
        anchors.horizontalCenter: parent.horizontalCenter
        // Large, it sits where the first lines would be; smaller, in the room under the head.
        y: root.large ? head.height + root.dp(28)
            : head.height + Math.max(0, (parent.height - head.height - height) / 2)
        glyph: "note"
        title: Translation.tr("Write something")
        detail: Translation.tr("Click anywhere on the page to start")
    }
}
