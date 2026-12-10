import QtQuick

// The bar as the layout leaves it, in miniature. A click picks the bar itself.
Item {
    id: root

    property var look
    property var layout
    property bool islands: false
    property bool chosen: false

    signal picked()

    readonly property var samples: ({
        menu: root.look.glyphs.charAt(0), battery: "52%", workspaces: "1  2  3  4", window: "App", clock: "13:27",
        media: "♪ ……", stats: "CPU  RAM", tray: "▪ ▪ ▪", phone: "▯", bluetooth: "BT", network: "≋", volume: "◁ 67",
        notifications: "●", settings: "≡", power: "◎"
    })
    implicitHeight: 40

    Plate {
        anchors.fill: parent
        look: root.look
        corner: Math.min(8, root.look.cardRadius)
        facet: 8
        fill: root.islands ? "transparent" : root.look.card
        stroke: root.chosen ? (root.look.ink ? root.look.text : root.look.accent) : root.look.line
        line: root.chosen ? 2 : 1
    }
    component Group: Item {
        id: group
        property var ids: []
        height: 28
        width: words.width + (root.islands && words.width > 0 ? 20 : 0)
        Plate {
            anchors.fill: parent
            visible: root.islands && words.width > 0
            look: root.look
            corner: root.look.controlRadius(height)
            facet: 7
            fill: root.look.card
        }
        Row {
            id: words
            anchors.centerIn: parent
            spacing: 12
            Repeater {
                model: group.ids || []
                delegate: Label {
                    required property string modelData
                    objectName: "preview-" + modelData
                    look: root.look
                    text: root.samples[modelData] || ""
                    color: modelData === "menu" ? root.look.accentText : root.look.text
                    font.pixelSize: modelData === "clock" ? 14 : 11
                }
            }
        }
    }
    Group { x: 12; y: 6; ids: root.layout ? root.layout.left : [] }
    Group { x: Math.round((root.width - width) / 2); y: 6; ids: root.layout ? root.layout.middle : [] }
    Group { x: root.width - width - 12; y: 6; ids: root.layout ? root.layout.right : [] }
    MouseArea {
        objectName: "preview-bar"
        anchors.fill: parent
        cursorShape: Qt.PointingHandCursor
        onClicked: root.picked()
    }
}
