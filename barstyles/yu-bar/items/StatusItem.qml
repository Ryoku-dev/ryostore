import QtQuick
import "../parts"

// A status icon, with an optional number and a badge.
BarItem {
    id: root

    property string icon: ""
    property string value: ""
    property bool badge: false
    property color tone: root.look.text


    Row {
        spacing: root.look.px(5)
        height: root.look.px(22)

        Item {
            anchors.verticalCenter: parent.verticalCenter
            width: root.look.px(20)
            height: root.look.px(20)
            Icon {
                anchors.fill: parent
                visible: root.icon !== "settings"
                name: root.icon
                size: parent.width
                tone: root.tone
            }
            // the settings mark is drawn in the style's own language
            Loader {
                // drawn on a 20 box and scaled with the bar
                width: 20
                height: 20
                scale: parent.width / 20
                transformOrigin: Item.TopLeft
                active: root.icon === "settings"
                sourceComponent: root.look.brutal ? brutalSettings : root.look.galdr ? galdrSettings : inkSettings
            }
            Rectangle {
                id: badge
                // arriving: Brutalismo stamps it down, Galdr turns a facet into
                // place, Shizuka lets a drop bloom; it leaves at once, or fades
                // like ink
                property real pop: root.badge ? 1 : 0
                Behavior on pop {
                    enabled: root.visible && root.look.lively && (root.badge || root.look.ink)
                    NumberAnimation {
                        duration: root.look.brutal ? 160 : root.look.moveMs + 80
                        easing.type: root.look.brutal ? Easing.OutQuart : root.look.galdr ? Easing.OutBack : Easing.OutSine
                    }
                }
                visible: badge.pop > 0
                x: root.look.px(14)
                y: -1
                width: root.look.px(7)
                height: width
                radius: root.look.ink ? width / 2 : 0
                color: root.look.mark
                opacity: root.look.ink ? badge.pop : 1
                scale: root.look.brutal ? 2.2 - 1.2 * badge.pop : badge.pop
                rotation: root.look.galdr ? 45 * (1 - badge.pop) : 0
                antialiasing: root.look.galdr
            }
        }
        Text {
            anchors.verticalCenter: parent.verticalCenter
            visible: root.value !== ""
            text: root.value
            textFormat: Text.PlainText
            color: root.look.text
            font.family: root.look.mono
            font.pixelSize: root.look.type(10)
            renderType: root.look.barRender
        }
    }

    Component {
        id: brutalSettings
        Item {
            Icon { anchors.fill: parent; name: "sliders"; size: 20; tone: root.tone }
        }
    }
    Component {
        id: galdrSettings
        Item {
            Mark {
                d: "M10 1.5L18.5 10L10 18.5L1.5 10ZM10 1.5V5M18.5 10H15M10 18.5V15M1.5 10H5"
                stroke: root.tone
                line: 1.5
            }
            Mark { d: "M10 7L13 10L10 13L7 10Z"; fill: root.look.accent }
        }
    }
    Component {
        id: inkSettings
        Item {
            Mark { d: "M10 1.6a8.4 8.4 0 1 1-6.9 3.6"; stroke: root.tone; line: 1.8 }
            Mark { d: "M10 7a3 3 0 1 1-.1 0z"; fill: root.tone }
        }
    }
}
