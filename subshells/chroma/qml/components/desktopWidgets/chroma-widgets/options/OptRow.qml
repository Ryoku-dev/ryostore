import QtQuick
import shell.barkit as Kit
import shell.services as Ryoku
import Ryoku.Ui.Singletons as Ui

// A row of the CHROMA widget options: a label, its current value, and a click
// that toggles or steps it. `on` fills the row for a switch that is on.
Item {
    id: row

    property string label: ""
    property string value: ""
    property bool on: false
    signal triggered()

    width: parent ? parent.width : 0
    implicitHeight: 34

    readonly property color ink: Ryoku.Theme.onSurface
    readonly property color face: row.on ? Ui.Tokens.inkOnBone
        : mouse.containsMouse ? row.ink : Ryoku.Theme.onSurfaceVariant

    scale: mouse.pressed ? 0.96 : 1
    Behavior on scale { NumberAnimation { duration: 160; easing.type: Easing.OutBack } }

    Kit.StyleRect {
        anchors.fill: parent
        radius: Ryoku.Theme.designRadius(6, Ryoku.Theme.cuts.small)
        color: row.on ? Ui.Tokens.bone
            : mouse.pressed ? Qt.rgba(row.ink.r, row.ink.g, row.ink.b, 0.16)
            : mouse.containsMouse ? Qt.rgba(row.ink.r, row.ink.g, row.ink.b, 0.10) : "transparent"
        border.width: 1
        border.color: row.on ? Ui.Tokens.bone : Qt.rgba(row.ink.r, row.ink.g, row.ink.b, mouse.containsMouse ? 0.42 : 0.16)
        Behavior on color { ColorAnimation { duration: 160 } }
    }

    Text {
        anchors {
            left: parent.left
            leftMargin: 9
            right: valueText.left
            rightMargin: 12
            verticalCenter: parent.verticalCenter
        }
        text: Ui.I18n.tr(row.label)
        color: row.face
        elide: Text.ElideRight
        maximumLineCount: 1
        font.family: Ryoku.Config.fontFamily
        font.pixelSize: 13
        font.weight: Font.DemiBold
    }

    Text {
        id: valueText
        anchors {
            right: parent.right
            rightMargin: 9
            verticalCenter: parent.verticalCenter
        }
        width: Math.min(implicitWidth, row.width * 0.42)
        horizontalAlignment: Text.AlignRight
        text: row.value
        color: row.face
        elide: Text.ElideRight
        maximumLineCount: 1
        font.family: Ryoku.Config.fontFamily
        font.pixelSize: 11
        font.weight: Font.Medium
    }

    MouseArea {
        id: mouse
        anchors.fill: parent
        hoverEnabled: true
        cursorShape: Qt.PointingHandCursor
        onClicked: row.triggered()
    }
}
