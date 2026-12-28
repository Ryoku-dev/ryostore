pragma ComponentBehavior: Bound

import QtQuick
import inir.services
import inir.modules.iris.prism.core

// A widget's sizes side by side, each drawn as the room it takes on the grid: one tap to the size wanted. The one it has
// is the solid one.
Rectangle {
    id: root

    property var widget: null
    readonly property var sizes: root.widget?.sizeChoices ?? []
    readonly property string size: root.widget?.sizeClass ?? ""
    visible: root.sizes.length > 1 && !(root.widget?.locked ?? false)
    implicitWidth: row.implicitWidth + PrismTheme.dp(6)
    implicitHeight: PrismTheme.dp(34)
    radius: height / 2
    color: PrismTheme.fill

    Row {
        id: row
        anchors.centerIn: parent
        Repeater {
            model: root.sizes
            delegate: Item {
                id: key
                required property string modelData
                readonly property bool chosen: root.size === key.modelData
                readonly property real cell: PrismTheme.dp(5)
                width: PrismTheme.dp(34)
                height: PrismTheme.dp(28)
                activeFocusOnTab: true
                Keys.onReturnPressed: root.widget.commitSize(key.modelData)
                Keys.onSpacePressed: root.widget.commitSize(key.modelData)
                Rectangle {
                    anchors.fill: parent
                    radius: height / 2
                    color: key.chosen ? PrismTheme.solid : area.containsMouse ? PrismTheme.fillHover : "transparent"
                    border.width: key.activeFocus ? 2 : 0
                    border.color: PrismTheme.accent
                    Behavior on color { enabled: !Recolour.moving; ColorAnimation { duration: PrismTheme.ms(140); easing.type: Easing.OutCubic } }
                }
                Grid {
                    anchors.centerIn: parent
                    columns: 2
                    spacing: PrismTheme.dp(2)
                    Repeater {
                        model: key.modelData === "large" ? 4 : 2
                        delegate: Rectangle {
                            required property int index
                            readonly property bool taken: key.modelData !== "small" || index === 0
                            width: key.cell
                            height: key.cell
                            radius: PrismTheme.dp(1)
                            color: key.chosen ? PrismTheme.inkSolid : PrismTheme.ink
                            opacity: taken ? 1 : 0.25
                        }
                    }
                }
                MouseArea {
                    id: area
                    anchors.fill: parent
                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor
                    onClicked: if (!key.chosen) root.widget.commitSize(key.modelData)
                }
                Accessible.role: Accessible.RadioButton
                Accessible.name: Translation.tr("Size: %1").arg(root.widget?.sizeLabels?.[key.modelData] ?? key.modelData)
                Accessible.checked: key.chosen
            }
        }
    }
}
