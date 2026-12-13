import QtQuick
import "../../../chroma" as C

// Ryoku control menu (Super+Escape, route sidebar-left) as CHROMA's control
// centre. Upstream opened ControlCentre on the bar's monitor in its own window,
// right-aligned under (or above) the bar; Ryoku's host draws this content in
// its own layer on the focused output, top-right, and keeps the click-away
// surface and Escape. The panel and its own ChromaShell (palette, style,
// settings) are built only while the menu shows and while Ryoku's host fades
// it out, then unloaded. The × and a confirmed session action close the menu
// through closeRequested().
Item {
    id: root

    property var screen: null
    property real us: 1
    property bool active: false
    property real availableWidth: 0
    property real availableHeight: 0
    // Upstream right-aligned the panel against the bar's edge.
    readonly property string placement: "top-right"

    signal closeRequested()

    // Upstream's panel is 430x474; it shrinks to fit a small output.
    readonly property real fit: Math.max(0.01, Math.min(root.us,
        root.availableWidth > 0 ? root.availableWidth / 430 : root.us,
        root.availableHeight > 0 ? root.availableHeight / 474 : root.us))
    property bool lingering: false

    implicitWidth: Math.ceil(430 * root.fit)
    implicitHeight: Math.ceil(474 * root.fit)

    onActiveChanged: {
        if (root.active) {
            linger.stop()
            root.lingering = false
        } else {
            root.lingering = true
            linger.restart()
        }
    }

    // Keeps the panel built while Ryoku's host fades the menu out; runs only after a close.
    Timer {
        id: linger
        interval: 400
        onTriggered: root.lingering = false
    }

    Loader {
        active: root.active || root.lingering
        sourceComponent: Item {
            C.ChromaShell {
                id: chroma
                monitor: root.screen ? root.screen.name : ""
            }

            C.ControlCentre {
                shell: chroma
                scale: root.fit
                transformOrigin: Item.TopLeft
                onCloseRequested: root.closeRequested()
            }
        }
    }
}
