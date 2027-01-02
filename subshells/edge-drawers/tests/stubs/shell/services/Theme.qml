pragma Singleton
import QtQuick
QtObject {
    readonly property color primary: "#f0a870"
    readonly property color error: "#e2342a"
    property color onSurface
    property color onSurfaceVariant
    Component.onCompleted: { onSurface = "#eeeeee"; onSurfaceVariant = "#999999"; }
    readonly property color surface: "#1e1a17"
    readonly property color outlineVariant: "#444444"
    readonly property color surfaceContainer: "#292421"
    readonly property string fontPrimary: "Space Grotesk"
    readonly property var cuts: ({ small: 8 })
    function designRadius(authored, shared) { return authored; }
}
