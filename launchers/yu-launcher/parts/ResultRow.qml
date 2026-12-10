import QtQuick
import "../lib/search.js" as Search

// One line of results: an app, a file or the web search.
Item {
    id: root

    property var look
    property var app: null
    property var extra: null
    property string query: ""
    property bool selected: false
    property int number: 0
    // a filled row even when not selected (file rows on the brutal fullscreen)
    property bool plate: false
    property real iconScale: 1

    signal chosen()
    signal pointed()

    readonly property string title: root.app ? root.app.name : root.extra ? root.extra.title : ""
    readonly property string subtitle: root.app
        ? (root.app.generic || root.app.comment) : root.extra ? root.extra.subtitle : ""
    readonly property color ink: root.selected ? root.look.selectedText : root.look.text
    readonly property real pad: root.look.brutal ? 10 : 16
    readonly property real iconSize: Math.round((root.look.ink ? 48 : root.look.galdr ? 42 : 40) * root.iconScale)

    // 0 to 1 as the row is chosen: Galdr's edge grows out from the middle,
    // Shizuka's wash spreads from the icon
    property real chose: root.selected ? 1 : 0
    Behavior on chose {
        enabled: root.look.lively
        NumberAnimation { duration: root.look.moveMs; easing.type: root.look.ease }
    }

    Blot {
        visible: root.look.ink && root.chose > 0
        x: -20; y: -10
        width: parent.width * (0.4 + 0.28 * root.chose); height: parent.height + 20
        opacity: root.chose
        tone: root.look.text
        strength: 0.16
    }

    Surface {
        anchors.fill: parent
        radius: root.look.ink ? 24 : root.look.style.radius
        fill: root.selected ? root.look.selectedFill : root.plate ? root.look.raised : "transparent"
        Behavior on fill { ColorAnimation { duration: root.look.hoverMs } }
    }

    Rectangle {
        visible: root.look.galdr && root.chose > 0
        width: 3; height: Math.round(parent.height * root.chose)
        anchors.verticalCenter: parent.verticalCenter
        color: root.look.accent
    }
    Poly {
        visible: root.look.galdr && root.chose > 0
        anchors { right: parent.right; bottom: parent.bottom }
        width: 16; height: 16
        scale: root.chose
        transformOrigin: Item.BottomRight
        d: "M16 0 L16 16 L0 16 Z"
        fill: root.look.accent
    }
    Rectangle {
        visible: root.look.galdr && !root.selected
        x: icon.x + icon.width + 16; y: parent.height - 1
        width: parent.width - x; height: 1
        color: root.look.line
    }

    AppIcon {
        id: icon
        x: root.pad
        anchors.verticalCenter: parent.verticalCenter
        look: root.look
        app: root.app
        badge: root.extra ? root.extra.badge : ""
        selected: root.selected
        invert: true
        size: root.iconSize
    }

    Column {
        anchors { left: icon.right; leftMargin: 16; right: mark.left; rightMargin: 12; verticalCenter: parent.verticalCenter }
        spacing: root.look.galdr ? 1 : 3

        Text {
            width: parent.width
            elide: Text.ElideRight
            textFormat: Text.StyledText
            // underline on a solid plate and on paper, accent elsewhere
            text: Search.highlight(root.look.galdr ? root.title.toUpperCase() : root.title, root.query,
                root.look.ink || (root.look.brutal && root.selected) ? "" : String(root.look.accentText))
            color: root.ink
            font.family: root.look.galdr ? root.look.display : root.look.family
            font.weight: root.look.galdr ? Font.DemiBold : root.selected ? Font.Medium : root.look.strongWeight
            font.pixelSize: root.look.galdr ? 21 : root.look.ink ? 18 : 17
            font.letterSpacing: root.look.galdr ? 1 : 0
        }
        Meta {
            visible: text.length > 0
            width: parent.width
            elide: Text.ElideRight
            look: root.look
            text: root.look.caps(root.subtitle)
            textFormat: Text.PlainText
            font.pixelSize: root.look.ink ? 10 : 11
            color: root.selected && root.look.brutal ? root.look.alpha(root.look.accentInk, 0.75) : root.look.muted
        }
    }

    Meta {
        id: mark
        anchors { right: parent.right; rightMargin: 18; verticalCenter: parent.verticalCenter }
        look: root.look
        text: root.selected ? "↵" : root.look.ink ? ""
            : (root.look.galdr ? "C-" : "") + String(root.number).padStart(2, "0")
        font.pixelSize: root.selected ? 15 : 11
        color: root.selected ? (root.look.galdr ? root.look.accent : root.look.selectedText) : root.look.muted
    }

    MouseArea {
        anchors.fill: parent
        hoverEnabled: true
        cursorShape: Qt.PointingHandCursor
        onPositionChanged: root.pointed()
        onClicked: root.chosen()
    }
}
