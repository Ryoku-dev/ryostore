import QtQuick
import QtQuick.Window
import QtQuick.Shapes
import Quickshell
import inir.modules.common.widgets
import "Glyphs.js" as Glyphs

Item {
    id: root

    property string text: ""
    property real size: NihilStyle.s(20)
    property color color: NihilStyle.text
    property real weight: 1.9

    readonly property real _ratio: root.QsWindow.window?.devicePixelRatio ?? (Screen.devicePixelRatio > 0 ? Screen.devicePixelRatio : 1)
    readonly property int _px: Math.max(1, Math.round(root.size * root._ratio))
    readonly property real _side: root._px / root._ratio

    implicitWidth: root._side
    implicitHeight: root._side
    width: root._side
    height: root._side
    opacity: root.text.length > 0 ? root.color.a : 0
    readonly property bool supported: !Glyphs.resolve(root.text).missing

    Loader {
        anchors.centerIn: parent
        width: root._side
        height: root._side
        active: root.supported && root.text.length > 0 && root.size >= 1 // strokes first built at size 0 never draw
        sourceComponent: Item {
            id: vectors
            readonly property var geometry: Glyphs.paths(root.text)
            Shape {
                width: 24
                height: 24
                transformOrigin: Item.TopLeft
                scale: root._side / 24
                preferredRendererType: Shape.CurveRenderer
                ShapePath {
                    strokeColor: Qt.rgba(root.color.r, root.color.g, root.color.b, 1)
                    strokeWidth: Math.min(2.25, Math.max(1.15 * 24 / root._px, root.weight))
                    capStyle: ShapePath.RoundCap
                    joinStyle: ShapePath.RoundJoin
                    fillColor: "transparent"
                    PathSvg { path: vectors.geometry.outline }
                }
                ShapePath {
                    strokeWidth: -1
                    fillColor: Qt.rgba(root.color.r, root.color.g, root.color.b, 1)
                    fillRule: ShapePath.WindingFill
                    PathSvg { path: vectors.geometry.filled }
                }
            }
        }
    }
    Loader {
        anchors.centerIn: parent
        active: !root.supported && root.text.length > 0
        sourceComponent: MaterialSymbol {
            nativeFamilyGlyph: false
            iconSize: root._side
            text: root.text
            color: Qt.rgba(root.color.r, root.color.g, root.color.b, 1)
        }
    }
}
