pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Layouts
import Quickshell
import shell.services as R
import "../../../shared" as S
import "../../bar/arcane/Cards.js" as C

Item {
    id: root
    required property var colors
    required property string faceId
    property var screen
    property string sizeCfg: ""
    property var optionOverrides: ({})
    readonly property bool horizontal: sizeCfg==="horizontal"
    readonly property bool decorative: faceId.startsWith("decor-")
    readonly property string artBase: "../../bar/arcane/art/"
    function cardArt(id) { return Qt.resolvedUrl(artBase+id+(colors.night ? "-night.png" : ".png")) }
    Loader {
        anchors.fill: parent
        sourceComponent: root.decorative ? decoration : root.faceId==="quickdeck" ? quickdeck : root.faceId==="visualiser" ? visualiser : weather
    }
    Component {
        id: decoration
        Item {
            Rectangle { x: 4; y: 7; width: parent.width; height: parent.height; radius: 4; color: "#44000000" }
            Image { anchors.fill: parent; source: root.cardArt(root.faceId.slice(6)); fillMode: Image.PreserveAspectFit; asynchronous: true }
        }
    }
    Component {
        id: quickdeck
        Item {
            Grid {
                anchors.centerIn: parent
                columns: root.horizontal ? 9 : 1
                spacing: 4
                Repeater {
                    model: C.cards
                    delegate: Item {
                        id: tab
                        required property var modelData
                        width: 52
                        height: 48
                        Rectangle {
                            anchors.fill: parent
                            radius: 3
                            color: root.colors.paper
                            border.color: hover.hovered ? root.colors.red : root.colors.rule
                        }
                        Image {
                            anchors.left: parent.left; anchors.leftMargin: 4; anchors.verticalCenter: parent.verticalCenter
                            width: 23; height: 39
                            source: root.cardArt(tab.modelData.id)
                            fillMode: Image.PreserveAspectFit
                            asynchronous: true
                        }
                        Text { anchors.right: parent.right; anchors.rightMargin: 4; anchors.verticalCenter: parent.verticalCenter; text: tab.modelData.number; font.family: root.colors.serif; font.pixelSize: 10; color: root.colors.ink }
                        HoverHandler { id: hover; cursorShape: Qt.PointingHandCursor }
                        TapHandler { onTapped: if(root.screen) Quickshell.execDetached(["qs","-c","shell","ipc","call","arcane-"+root.screen.name,"openCard",tab.modelData.id]) }
                        Accessible.role: Accessible.Button
                        Accessible.name: tab.modelData.name+", "+tab.modelData.role
                    }
                }
            }
        }
    }
    Component {
        id: visualiser
        TarotVisualiser { colors: root.colors; options: root.optionOverrides }
    }
    Component {
        id: weather
        Item {
            Rectangle { anchors.centerIn: dial; width: 194; height: 194; rotation: 45; color: root.colors.paper; border.color: root.colors.rule; border.width: 2; radius: 3 }
            Rectangle { anchors.centerIn: dial; width: 184; height: 184; rotation: 45; color: "transparent"; border.color: root.colors.rule }
            Item {
                id: dial
                anchors.horizontalCenter: parent.horizontalCenter
                y: 12; width: 260; height: 260
                Rectangle { anchors.centerIn: parent; width: 194; height: width; radius: width/2; color: "transparent"; border.color: root.colors.rule }
                Rectangle { anchors.centerIn: parent; width: 180; height: width; radius: width/2; color: "transparent"; border.color: root.colors.rule; opacity: 0.45 }
                Repeater {
                    model: 24
                    delegate: Item {
                        required property int index
                        anchors.fill: parent
                        rotation: index*15
                        Rectangle { anchors.horizontalCenter: parent.horizontalCenter; y: 36; width: 1; height: index%3===0 ? 8 : 4; color: root.colors.rule }
                    }
                }
                Column {
                    anchors.centerIn: parent
                    spacing: 3
                    Text { anchors.horizontalCenter: parent.horizontalCenter; text: !R.Weather.available ? "◇" : R.Weather.current.code>=51 ? "☂" : R.Weather.current.code===0 ? (R.Weather.isDay ? "☉" : "☾") : "☁"; font.pixelSize: 43; color: root.colors.red; font.family: root.colors.serif }
                    Text { anchors.horizontalCenter: parent.horizontalCenter; text: R.Weather.available ? R.Weather.temp : "—"; font.pixelSize: 32; color: root.colors.ink; font.family: root.colors.serif }
                    Text { anchors.horizontalCenter: parent.horizontalCenter; text: R.Weather.available ? R.Weather.condition : "Weather unavailable"; color: root.colors.muted; font.pixelSize: 12; font.family: root.colors.serif }
                    Text { anchors.horizontalCenter: parent.horizontalCenter; text: R.Weather.city; color: root.colors.ink; font.pixelSize: 13; font.family: root.colors.serif }
                }
                Text { anchors.horizontalCenter: parent.horizontalCenter; y: 4; text: "N"; color: root.colors.rule; font.family: root.colors.serif }
                Text { anchors.horizontalCenter: parent.horizontalCenter; anchors.bottom: parent.bottom; text: "S"; color: root.colors.rule; font.family: root.colors.serif }
            }
            S.Paper {
                anchors.horizontalCenter: parent.horizontalCenter
                y: 278
                width: 284; height: 58
                colors: root.colors
                RowLayout {
                    anchors.fill: parent; anchors.margins: 8
                    Repeater {
                        model: R.Weather.daily.slice(0,3)
                        delegate: ColumnLayout {
                            required property var modelData
                            Layout.fillWidth: true
                            Text { Layout.alignment: Qt.AlignHCenter; text: modelData.day || ""; color: root.colors.muted; font.family: root.colors.serif; font.pixelSize: 11 }
                            Text { Layout.alignment: Qt.AlignHCenter; text: modelData.hi+"°  /  "+modelData.lo+"°"; color: root.colors.ink; font.family: root.colors.serif; font.pixelSize: 13 }
                        }
                    }
                }
            }
        }
    }
}
