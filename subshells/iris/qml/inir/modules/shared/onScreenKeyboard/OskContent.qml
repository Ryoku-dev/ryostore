import inir.modules.common
import "layouts.js" as Layouts
import QtQuick
import QtQuick.Layouts
import Quickshell

Item {
    id: root
    property var layouts: Layouts.byName
    readonly property string requestedLayout: Config.options?.osk?.layout ?? ""
    // Ryoku: the hand-made layouts only (layouts.js). iNiR labels any other xkb layout's keys by running its
    // `accel-run osk-layout-labels` helper (xkbcommon), which Ryoku doesn't ship, and Ryoku's keyboard-layout seam
    // (Wm.keyboardLayout) names the layout but carries no key labels; a layout without a hand-made board gets the
    // default one.
    readonly property bool handMade: layouts.hasOwnProperty(requestedLayout)
    property var currentLayout: handMade ? layouts[requestedLayout] : layouts[Layouts.defaultLayout]
    // A family draws the keys its own way: it hands over a component with `required property var modelData`.
    property Component keyComponent: defaultKey
    property real keySpacing: 5

    Component {
        id: defaultKey
        OskKey {
            required property var modelData
            keyData: modelData
        }
    }

    implicitWidth: keyRows.implicitWidth
    implicitHeight: keyRows.implicitHeight

    ColumnLayout {
        id: keyRows
        anchors.fill: parent
        spacing: root.keySpacing

        Repeater {
            model: root.currentLayout.keys

            delegate: RowLayout {
                id: keyRow
                required property var modelData
                spacing: root.keySpacing

                Repeater {
                    model: modelData
                    // A normal key looks like this: {label: "a", labelShift: "A", shape: "normal", keycode: 30, type: "normal"}
                    delegate: root.keyComponent
                }
            }
        }
    }
}
