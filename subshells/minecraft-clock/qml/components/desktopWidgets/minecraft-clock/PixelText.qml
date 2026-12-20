import QtQuick
import "Glyphs.js" as Glyphs

// One line of blocky text with a hard shadow, on whole screen pixels.
Item {
    id: root

    property string text: ""
    property int pixel: 4
    property color ink: "white"
    property color shade: "#3f3f3f"
    // a pixel font already on this computer, nine pixels to the em; empty uses the widget's own letters
    property string family: ""

    implicitWidth: (root.family !== "" ? face.implicitWidth : Glyphs.columns(root.text) * root.pixel) + root.pixel
    implicitHeight: (root.family !== "" ? face.implicitHeight : 7 * root.pixel) + root.pixel

    component Line: Text {
        visible: root.family !== ""
        text: root.text
        font.family: root.family
        font.pixelSize: 9 * root.pixel
        renderType: Text.NativeRendering
        antialiasing: false
    }
    Line { x: root.pixel; y: root.pixel; color: root.shade }
    Line { id: face; color: root.ink }

    Canvas {
        id: canvas
        anchors.fill: parent
        visible: root.family === ""
        antialiasing: false
        readonly property string key: [root.text, root.pixel, root.ink, root.shade].join("|")
        onKeyChanged: requestPaint()
        onPaint: {
            const ctx = getContext("2d");
            ctx.reset();
            if (root.family !== "")
                return;
            const draw = (offset, colour) => {
                ctx.fillStyle = colour;
                let left = offset;
                for (const letter of root.text) {
                    const lines = Glyphs.rows[letter].split(" ");
                    for (let y = 0; y < 7; y++)
                        for (let x = 0; x < lines[y].length; x++)
                            if (lines[y][x] === "#")
                                ctx.fillRect(left + x * root.pixel, offset + y * root.pixel, root.pixel, root.pixel);
                    left += (lines[0].length + 1) * root.pixel;
                }
            };
            draw(root.pixel, root.shade);
            draw(0, root.ink);
        }
    }
}
