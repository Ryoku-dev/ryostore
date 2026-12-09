import QtQuick
import QtQuick.Shapes
import "lib/shapes.js" as Shapes

// The record sleeve in the style's cut: square, chamfered or an ink blot. With no
// picture a single character stands in for it.
Item {
    id: cover

    required property var look
    property string url: ""
    property real side: 44
    property real cut: 10
    property int seed: 41

    width: cover.side
    height: cover.side

    readonly property string outline: {
        const s = cover.side;
        if (cover.look.ink)
            return Shapes.blob(s / 2, s / 2, s / 2.08, s / 2.08, cover.seed, 0.84, 0.30);
        return Shapes.path(Shapes.chamfer(s, s, cover.look.chamfered ? cover.cut : 0, cover.look.diagonal));
    }
    readonly property bool ready: art.status === Image.Ready

    // the picture, drawn only as the fill of the outline below. The layer keeps
    // its default size, which follows the screen's scale.
    Item {
        id: picture
        width: cover.side
        height: cover.side
        visible: false
        layer.enabled: cover.ready
        layer.smooth: true
        Image {
            id: art
            anchors.fill: parent
            source: cover.url
            fillMode: Image.PreserveAspectCrop
            sourceSize.width: Math.round(cover.side) * 2
            sourceSize.height: Math.round(cover.side) * 2
            clip: true
            asynchronous: true
            smooth: true
        }
    }

    Shape {
        anchors.fill: parent
        preferredRendererType: Shape.CurveRenderer
        ShapePath {
            fillColor: cover.look.alpha(cover.look.ink ? cover.look.secondary : cover.look.accent,
                cover.ready ? 1 : 0.18)
            fillItem: cover.ready ? picture : null
            strokeColor: "transparent"
            PathSvg { path: cover.outline }
        }
    }

    // Qt's software renderer ignores image fills: show it square.
    Image {
        visible: GraphicsInfo.api === GraphicsInfo.Software
        anchors.fill: parent
        source: visible ? cover.url : ""
        fillMode: Image.PreserveAspectCrop
        sourceSize: art.sourceSize
        asynchronous: true
        clip: true
    }

    Text {
        visible: !cover.ready
        anchors.centerIn: parent
        text: cover.look.has("runes") ? "ᛋ" : "音"
        font.family: cover.look.has("runes") ? cover.look.runeFamily
            : cover.look.ink ? cover.look.cjkSerif : cover.look.cjkSans
        font.pixelSize: Math.max(8, Math.round(cover.side * 0.46))
        font.weight: cover.look.cut ? Font.Bold : Font.Normal
        color: cover.look.cut ? cover.look.accent : cover.look.alpha(cover.look.text, 0.72)
    }
}
