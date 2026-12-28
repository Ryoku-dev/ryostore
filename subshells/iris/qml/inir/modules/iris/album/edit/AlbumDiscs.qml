pragma ComponentBehavior: Bound

import QtQuick
import Quickshell.Widgets
import inir.services
import inir.modules.common.widgets
import inir.modules.iris.style
import inir.modules.iris.components

// What the page may take its colour from, as the small discs they are: the wallpaper, the song that plays, the accent.
// The one it wears is the large one.
Row {
    id: root

    readonly property real d: IrisStyle.density
    readonly property real side: Math.round(30 * root.d)
    readonly property var names: ({ wallpaper: Translation.tr("Colour from the wallpaper"), song: Translation.tr("Colour from the song"),
        accent: Translation.tr("Colour from the accent") })
    height: root.side
    spacing: Math.round(2 * root.d)

    Repeater {
        model: IrisTone.sources
        delegate: MouseArea {
            id: disc
            required property string modelData
            readonly property bool chosen: IrisTone.source === disc.modelData
            width: root.side
            height: root.side
            hoverEnabled: true
            activeFocusOnTab: visible
            cursorShape: Qt.PointingHandCursor
            onClicked: IrisTone.pick(disc.modelData)
            Keys.onReturnPressed: IrisTone.pick(disc.modelData)
            Keys.onSpacePressed: IrisTone.pick(disc.modelData)
            Accessible.role: Accessible.RadioButton
            Accessible.name: root.names[disc.modelData]
            Accessible.checked: disc.chosen
            Accessible.onPressAction: IrisTone.pick(disc.modelData)
            Rectangle {
                anchors.fill: parent
                visible: disc.activeFocus
                radius: width / 2
                color: "transparent"
                border.width: 2
                border.color: IrisTone.ink
            }
            ClippingRectangle {
                readonly property real share: disc.chosen ? 0.8 : disc.containsMouse ? 0.6 : 0.46
                anchors.centerIn: parent
                width: Math.round(root.side * share / 2) * 2
                height: width
                radius: width / 2
                color: disc.modelData === "accent" ? IrisStyle.accent : IrisTone.key
                Behavior on width { NumberAnimation { duration: IrisStyle.duration(200); easing.type: IrisStyle.feedbackEasing } }
                IrisImage {
                    anchors.centerIn: parent
                    width: root.side
                    height: root.side
                    decodeWidth: root.side * 3
                    decodeHeight: 0
                    source: disc.modelData === "wallpaper" ? IrisTone.wallpaper : disc.modelData === "song" ? IrisTone.cover : ""
                }
                // A disc of the page's own tone still has its edge.
                Rectangle { anchors.fill: parent; radius: width / 2; color: "transparent"; border.width: 1; border.color: IrisTone.line }
            }
            StyledToolTip { text: root.names[disc.modelData]; position: "top"; extraVisibleCondition: disc.containsMouse }
        }
    }
}
