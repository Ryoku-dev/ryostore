import QtQuick
import Ryoku.Ui.Singletons
import "lib/strings.js" as Strings
import "styles/i18n.js" as Translate

// The still Ryoku Settings shows for this launcher: 720 x 250, Ryoku tokens.
Item {
    id: root

    property var settings: ({})
    signal editRequested(string key, var value)
    function t(text) { return Translate.tr(Strings.CATALOG, I18n.lang, text); }

    implicitWidth: 720
    implicitHeight: 250

    Rectangle {
        anchors.fill: parent
        color: Tokens.paper
    }

    Row {
        anchors.centerIn: parent

        Rectangle {
            width: 130; height: 200
            color: Tokens.paperLift
            border.width: Tokens.border
            border.color: Tokens.lineStrong
            Column {
                anchors { left: parent.left; bottom: parent.bottom; margins: 12 }
                spacing: 4
                Text { text: "21:40"; color: Tokens.ink; font.family: Tokens.ui; font.pixelSize: 24; font.weight: Font.Bold }
                Rectangle { width: 90; height: 2; color: Tokens.sun }
            }
        }
        Rectangle {
            width: 300; height: 200
            color: Tokens.paper
            border.width: Tokens.border
            border.color: Tokens.lineStrong
            Column {
                anchors { fill: parent; margins: 14 }
                spacing: 6
                Text { text: root.t("APPS"); color: Tokens.ink; font.family: Tokens.ui; font.pixelSize: 22; font.weight: Font.Black }
                Rectangle { width: parent.width; height: 28; color: Tokens.paperLift }
                Repeater {
                    model: ["Firefox", "Terminal", root.t("Files"), "Editor"]
                    delegate: Rectangle {
                        id: row
                        required property string modelData
                        required property int index
                        width: parent.width
                        height: 26
                        color: row.index === 0 ? Tokens.sun : "transparent"
                        Text {
                            anchors { left: parent.left; leftMargin: 8; verticalCenter: parent.verticalCenter }
                            text: row.modelData
                            color: row.index === 0 ? Tokens.paper : Tokens.ink
                            font.family: Tokens.ui
                            font.pixelSize: Tokens.fSmall
                        }
                    }
                }
            }
        }
    }
}
