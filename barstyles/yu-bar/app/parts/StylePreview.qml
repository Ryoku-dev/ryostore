import QtQuick
import Quickshell
import Quickshell.Io

// A small drawing of one style in that style's own palette, read from its
// colour scheme file (colorschemes/). Drawn at 250 x 151 and scaled to fit.
Item {
    id: root

    property var look             // the window's look: fonts only
    property var subject          // the style shown (styles/<id>/Style.qml)

    readonly property bool cut: root.subject.shape === "chamfer"
    readonly property bool ink: root.subject.indicator === "ink"
    readonly property string folder: "Yu " + root.subject.name
    readonly property var palette: {
        try {
            return JSON.parse(scheme.text()).dark || ({});
        } catch (e) {
            return ({});
        }
    }
    // A role of that palette; the window's own colour if the file is unreadable.
    function role(name, fallback) {
        const v = root.palette[name];
        return typeof v === "string" ? v : fallback;
    }
    readonly property color ground: root.role("mSurface", root.look.surface)
    readonly property color raised: root.role("mSurfaceVariant", root.look.raised)
    readonly property color text: root.role("mOnSurface", root.look.text)
    readonly property color primary: root.role("mPrimary", root.look.accent)
    readonly property color outline: root.role("mOutline", root.look.lineStrong)

    implicitHeight: width * 151 / 250

    FileView {
        id: scheme
        path: Quickshell.shellPath("colorschemes/" + root.folder + "/" + root.folder + ".json")
        blockLoading: true
        printErrors: false
    }

    component Shape: Surface {
        property real corner: 4
        radius: root.cut ? 0 : Math.min(root.ink ? corner : root.subject.radius, height / 2)
        chamfer: root.cut ? 8 : 0
    }

    Item {
        width: 250
        height: 151
        scale: root.width / 250
        transformOrigin: Item.TopLeft

        Shape {
            anchors.fill: parent
            corner: 20
            chamfer: root.cut ? 13 : 0
            fill: root.ground
            stroke: Qt.alpha(root.outline, 0.5)
            line: 1
        }
        Shape {
            x: 16; y: 18
            width: 92; height: 114
            corner: 12
            fill: root.raised
            Text {
                anchors.centerIn: parent
                text: String(root.subject.decorGlyphs).charAt(0)
                color: root.primary
                font.family: root.cut ? root.look.runes : root.look.serif
                font.weight: root.cut ? Font.Normal : Font.Bold
                font.pixelSize: 44
            }
        }
        Text {
            x: 122; y: 19
            height: 24
            verticalAlignment: Text.AlignVCenter
            text: root.cut ? root.look.t("LAUNCHER") : root.ink ? "静かに" : root.look.t("APPS")
            color: root.text
            renderType: root.cut ? Text.NativeRendering : Text.QtRendering
            font.family: root.ink ? root.look.serif
                : root.look.pickFamily([root.subject.displayFamily], root.look.family)
            font.weight: root.cut ? Font.Bold : Font.Normal
            font.pixelSize: 18
        }
        Repeater {
            model: 3
            Shape {
                required property int index
                readonly property bool chosen: index === 0 && !root.ink
                x: 122
                y: 52 + index * 26
                width: 112; height: 20
                corner: 10
                chamfer: root.cut ? 5 : 0
                fill: chosen && !root.cut ? root.primary : chosen ? root.ground : root.raised
                stroke: root.primary
                line: chosen && root.cut ? 1 : 0
            }
        }
        Repeater {
            model: [root.ground, root.raised, root.text, root.primary]
            Rectangle {
                required property color modelData
                required property int index
                x: 124 + index * 18
                y: 130
                width: 12; height: 12; radius: 6
                color: modelData
                border.width: 1
                border.color: index < 2 ? root.outline : modelData
            }
        }
    }
}
