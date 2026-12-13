import QtQuick
import shell.services as Ryoku
import Ryoku.Ui.Singletons as Ui

// A section of the CHROMA widget options. Ryoku's widget inspector makes one
// tab per child that says `ryoSection: true` and has a label.
Item {
    id: section

    readonly property bool ryoSection: true
    property string label: ""
    property string gloss: ""

    width: parent ? parent.width : 0
    implicitHeight: 26

    readonly property color ink: Ryoku.Theme.onSurface
    readonly property bool glossShown: Ui.UiPreferences.showJapaneseGloss && section.gloss.length > 0

    Row {
        id: caption
        anchors.verticalCenter: parent.verticalCenter
        spacing: 7

        Rectangle {
            anchors.verticalCenter: parent.verticalCenter
            width: 2
            height: 8
            color: section.ink
        }

        Text {
            visible: section.glossShown
            anchors.verticalCenter: parent.verticalCenter
            text: section.gloss
            color: Qt.rgba(section.ink.r, section.ink.g, section.ink.b, 0.42)
            font.family: "Noto Sans CJK JP"
            font.pixelSize: 9
        }

        Text {
            anchors.verticalCenter: parent.verticalCenter
            text: Ui.I18n.tr(section.label).toUpperCase()
            color: Qt.rgba(section.ink.r, section.ink.g, section.ink.b, 0.78)
            font.family: Ryoku.Config.fontFamily
            font.pixelSize: 9
            font.weight: Font.DemiBold
            font.letterSpacing: 1.6
        }
    }

    Rectangle {
        x: caption.width + 7
        width: Math.max(0, section.width - x)
        anchors.verticalCenter: parent.verticalCenter
        height: 1
        color: Qt.rgba(section.ink.r, section.ink.g, section.ink.b, 0.4)
    }
}
