import QtQuick
import inir.services
import inir.modules.common.functions
import inir.modules.common.widgets
import inir.modules.iris.style
import inir.modules.iris.control
import inir.modules.iris.album.kit

// One control of the Control Center (`controlTile`), of its library and of its widget: its key and its name on the page
// itself, no card under them. On, the key is the page's solid; off, a step of the ladder.
Item {
    id: root
    property Item host: null
    readonly property var data_: root.host?.skinData ?? ({})
    readonly property var control: root.data_.control ?? ({})
    readonly property bool wide: root.data_.shape === "wide"
    readonly property bool disc: root.data_.shape === "disc"
    readonly property bool lit: root.control.lit ?? false
    readonly property bool ready: root.control.ready ?? true
    readonly property bool hovered: root.ready && (root.host?.buttonHovered ?? root.host?.hovered ?? false)
    readonly property bool down: root.ready && (root.host?.down ?? false)
    // On the desktop's widget a key keeps its colour; in the panel it is ink, as every control of Album's pages.
    readonly property bool panel: !root.disc || (root.data_.panel ?? false)
    readonly property color tint: root.panel ? IrisTone.solid : root.control.tint ?? IrisTone.voice
    readonly property color tintInk: root.panel ? IrisTone.solidInk : IrisStyle.onTintFor(root.tint)
    function keyRadius(side: real): real { return IrisControlOptions.roundControls ? side / 2 : Math.round(side * 0.28) } // iris-literal: a key's corner, a share of its side
    readonly property real d: IrisStyle.density
    readonly property real corner: root.host?.buttonRadius ?? root.host?.radius ?? IrisStyle.iconRadius(root.width)
    readonly property bool named: !root.wide && !root.disc && !(root.data_.bare ?? false) && (root.data_.named ?? false)

    component Drop: Rectangle {
        property color rest: IrisTone.key
        readonly property color over: root.lit ? root.tint : root.hovered ? IrisTone.hover : rest
        color: root.lit && root.hovered ? ColorUtils.mix(root.tint, root.tintInk, 0.88) : over // iris-literal: a lit key under the pointer
        Behavior on color { enabled: !Recolour.moving; ColorAnimation { duration: IrisStyle.duration(140); easing.type: IrisStyle.feedbackEasing } }
    }
    component Glyph: MaterialSymbol {
        property bool lit: root.lit
        text: root.control.glyph ?? ""
        fill: lit ? 1 : 0
        color: !root.ready ? IrisTone.ink3 : lit ? root.tintInk : IrisTone.ink
        scale: root.down ? 0.88 : 1
        Behavior on scale { NumberAnimation { duration: IrisStyle.duration(160); easing.type: Easing.OutBack } }
    }

    Rectangle {
        anchors.fill: parent
        anchors.margins: -Math.round(3 * root.d)
        visible: root.host?.visualFocus ?? false
        radius: root.corner + Math.round(3 * root.d)
        color: "transparent"
        border.width: 2
        border.color: IrisTone.ink
    }

    // A disc: the whole of it is the drop.
    Drop {
        anchors.fill: parent
        visible: root.disc
        rest: root.panel ? IrisTone.key : root.data_.loose ? IrisTone.card : Qt.alpha(IrisTone.ink, 0.1) // iris-literal: a key at rest on a cover
        radius: root.panel ? root.keyRadius(height) : Math.min(root.corner, Math.min(width, height) / 2)
        Glyph { anchors.centerIn: parent; iconSize: Math.round(parent.height * 0.48) }
    }
    // A small one: its key and its name under it.
    Item {
        id: tile
        anchors.fill: parent
        visible: !root.wide && !root.disc
        Column {
            anchors.verticalCenter: parent.verticalCenter
            x: root.data_.bare ? Math.round((parent.width - width) / 2) : 0
            spacing: Math.round(4 * root.d)
            Drop {
                width: Math.round(Math.min(36 * root.d, tile.height - (root.named ? 20 : 12) * root.d))
                height: width
                radius: root.keyRadius(width)
                Glyph { anchors.centerIn: parent; iconSize: Math.round(parent.height * 0.5) }
            }
            AlbumWords {
                visible: root.named
                width: Math.min(implicitWidth, tile.width)
                voice: "small"
                text: root.control.label ?? ""
                fontSizeMode: Text.HorizontalFit
                minimumPixelSize: IrisStyle.typeCaption
                color: !root.ready ? IrisTone.ink3 : root.lit ? IrisTone.ink : IrisTone.ink2
            }
        }
    }

    // A wide one: its key and its words, in a line.
    Item {
        anchors.fill: parent
        visible: root.wide
        Drop {
            id: key
            y: Math.round((parent.height - height) / 2)
            width: root.data_.key || Math.round(34 * root.d)
            height: width
            radius: root.keyRadius(width)
            Glyph { anchors.centerIn: parent; iconSize: Math.round(key.height * 0.52) }
        }
        Column {
            anchors.verticalCenter: parent.verticalCenter
            x: key.x + key.width + Math.round(10 * root.d)
            width: parent.width - x - (chevron.visible ? Math.round(28 * root.d) : Math.round(12 * root.d))
            AlbumWords {
                width: parent.width
                text: root.control.label ?? ""
                font.pixelSize: IrisStyle.typeLabel
                fontSizeMode: Text.HorizontalFit
                minimumPixelSize: IrisStyle.typeFootnote
                color: root.ready ? IrisTone.ink : IrisTone.ink3
            }
            AlbumWords {
                width: parent.width
                visible: text.length > 0
                voice: "small"
                level: 2
                text: root.ready ? root.control.detail ?? "" : Translation.tr("Unavailable")
            }
        }
        MaterialSymbol {
            id: chevron
            visible: root.data_.chevron ?? false
            anchors.verticalCenter: parent.verticalCenter
            anchors.right: parent.right
            text: "chevron_right"
            rotation: root.data_.open ? 90 : 0
            iconSize: Math.round(16 * root.d)
            color: root.data_.open ? IrisTone.ink : IrisTone.ink3
            Behavior on rotation { NumberAnimation { duration: IrisStyle.duration(200); easing.type: Easing.OutCubic } }
        }
    }
}
