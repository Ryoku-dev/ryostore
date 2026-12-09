import QtQuick
import "../lib/search.js" as Search

// One app in the fullscreen grid.
Item {
    id: root

    property var look
    property var app
    property string query: ""
    property bool selected: false
    property int number: 0
    property real iconScale: 1
    // type shrinks about half as fast as the icons
    readonly property real textScale: Math.min(1, 0.5 + 0.5 * root.iconScale)
    // height of the Galdr name strip
    readonly property real strip: Math.round(64 * root.textScale)

    signal chosen()
    signal pointed()

    // 0 to 1 as the tile is chosen: the icon rises to meet the pointer, and
    // Shizuka's wash spreads under it
    property real chose: root.selected ? 1 : 0
    Behavior on chose {
        enabled: root.look.lively
        NumberAnimation { duration: root.look.moveMs; easing.type: root.look.ease }
    }

    // card with a centred icon: brutal
    Loader {
        anchors.fill: parent
        sourceComponent: root.look.galdr ? shard : root.look.ink ? seed : slab
    }

    Component {
        id: slab
        Item {
            Surface {
                anchors.fill: parent
                radius: root.look.style.radius
                fill: root.selected ? root.look.accent : root.look.raised
                Behavior on fill { ColorAnimation { duration: root.look.hoverMs } }
            }
            Column {
                anchors.centerIn: parent
                spacing: Math.round(20 * Math.min(1, root.iconScale))
                AppIcon {
                    anchors.horizontalCenter: parent.horizontalCenter
                    look: root.look; app: root.app; selected: true; size: Math.round(80 * root.iconScale)
                    transform: Translate { y: -4 * root.chose }
                }
                Text {
                    width: root.width - 24
                    horizontalAlignment: Text.AlignHCenter
                    elide: Text.ElideRight
                    textFormat: Text.StyledText
                    text: Search.highlight(root.app.name, root.query, root.selected ? "" : String(root.look.accentText))
                    color: root.selected ? root.look.accentInk : root.look.text
                    font.family: root.look.family
                    font.weight: Font.Medium
                    font.pixelSize: Math.round(16 * root.textScale)
                }
            }
        }
    }

    Component {
        id: shard
        Item {
            Surface {
                anchors.fill: parent
                chamfer: root.look.style.chamferSize
                fill: root.selected ? root.look.raised : root.look.mix(root.look.surface, root.look.raised, 0.5)
                line: root.selected ? 2 : 1
                stroke: root.selected ? root.look.accent : root.look.line
            }
            AppIcon {
                anchors.horizontalCenter: parent.horizontalCenter
                y: (parent.height - root.strip - size) / 2
                look: root.look; app: root.app; selected: root.selected; size: Math.round(92 * root.iconScale)
                transform: Translate { y: -5 * root.chose }
            }
            Rectangle {
                x: 2; y: parent.height - root.strip
                width: parent.width - 4; height: 1
                color: root.selected ? root.look.accent : root.look.line
            }
            Text {
                x: Math.round(16 * root.textScale); y: parent.height - root.strip + Math.round(8 * root.textScale)
                width: parent.width - 2 * x
                elide: Text.ElideRight
                textFormat: Text.StyledText
                text: Search.highlight(root.app.name.toUpperCase(), root.query, String(root.look.accentText))
                color: root.look.text
                font.family: root.look.display
                font.weight: Font.DemiBold
                font.pixelSize: Math.round(22 * root.textScale)
                font.letterSpacing: root.textScale
            }
            Meta {
                x: Math.round(16 * root.textScale); y: parent.height - Math.round(26 * root.textScale)
                look: root.look
                text: root.look.t("APP ID C-%1", [String(root.number).padStart(3, "0")])
                font.pixelSize: Math.round(10 * root.textScale)
            }
            Poly {
                x: parent.width - width
                y: parent.height - height - root.look.style.chamferSize
                width: root.selected ? 18 : 12; height: width
                d: root.selected ? "M18 0 L18 18 L0 18 Z" : "M12 0 L12 12 L0 12 Z"
                fill: root.selected ? root.look.accent : root.look.lineStrong
            }
        }
    }

    Component {
        id: seed
        Item {
            Blot {
                visible: root.chose > 0
                anchors.horizontalCenter: parent.horizontalCenter
                y: Math.round(-34 * root.iconScale)
                width: Math.round(200 * root.iconScale); height: Math.round(190 * root.iconScale)
                opacity: root.chose
                scale: 0.6 + 0.4 * root.chose
                tone: root.look.text
                strength: 0.3
            }
            AppIcon {
                id: dot
                anchors.horizontalCenter: parent.horizontalCenter
                look: root.look; app: root.app; selected: root.selected; invert: true; size: Math.round(104 * root.iconScale)
            }
            Meta {
                anchors { top: dot.bottom; topMargin: Math.round(22 * Math.min(1, root.iconScale)); horizontalCenter: parent.horizontalCenter }
                width: parent.width - Math.round(28 * root.textScale)
                horizontalAlignment: Text.AlignHCenter
                elide: Text.ElideRight
                look: root.look
                textFormat: Text.StyledText
                text: Search.highlight(root.app.name.toUpperCase(), root.query, "")
                color: root.selected ? root.look.text : root.look.muted
                font.weight: root.selected ? Font.Normal : Font.Light
                font.pixelSize: Math.round(13 * root.textScale)
                font.letterSpacing: root.look.track * root.textScale
            }
        }
    }

    MouseArea {
        anchors.fill: parent
        hoverEnabled: true
        cursorShape: Qt.PointingHandCursor
        onPositionChanged: root.pointed()
        onClicked: root.chosen()
    }
}
