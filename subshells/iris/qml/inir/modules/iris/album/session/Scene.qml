pragma ComponentBehavior: Bound

import QtQuick
import inir
import inir.services
import inir.modules.common
import inir.modules.common.widgets
import inir.modules.iris.style
import inir.modules.iris.components
import inir.modules.iris.album.kit

// Leaving, as a page of Album: the desktop's picture melts into the ground, the hour stands on it, and what can be done
// is a row of tiles under a line. The keys, the confirm and the actions are the session screen's (`host`).
Item {
    id: root
    property Item host: null
    property bool shown: false
    readonly property real d: IrisStyle.density
    readonly property real edge: Math.round(Math.max(40 * root.d, root.width * 0.07))
    readonly property var asked: root.host?.pendingAction ?? null

    opacity: root.shown ? 1 : 0
    Behavior on opacity { NumberAnimation { duration: IrisStyle.duration(220); easing.type: IrisStyle.feedbackEasing } }

    Rectangle { anchors.fill: parent; color: IrisTone.ground }
    IrisMelt {
        anchors.fill: parent
        art: IrisTone.wallpaper
        full: true
        least: IrisTone.glassy ? Math.round(48 * root.d) : 0
        from: 0.2
        to: 0.8
        wash: IrisTone.light ? 0.2 : 0.12 // iris-literal: the page over its picture
    }
    // Glass keeps the picture to the foot, out of focus: the words stand on a last veil of the ground.
    Rectangle {
        width: parent.width
        height: Math.round(parent.height * 0.7)
        y: parent.height - height
        visible: IrisTone.glassy
        gradient: Gradient {
            GradientStop { position: 0; color: Qt.alpha(IrisTone.ground, 0) }
            GradientStop { position: 1; color: Qt.alpha(IrisTone.ground, Math.max(IrisStyle.glassTint, IrisTone.light ? 0.7 : 0.58)) }
        }
    }
    AlbumGlow { anchors.fill: parent; from: "bottom"; strength: IrisTone.light ? 0.2 : 0.4 }
    MouseArea {
        anchors.fill: parent
        onClicked: {
            if (root.asked) root.host.pending = ""
            else GlobalStates.sessionOpen = false
        }
    }

    Column {
        x: root.edge
        y: Math.round(root.height - height - Math.max(40 * root.d, root.height * 0.1) + (root.shown ? 0 : 24 * root.d))
        width: root.width - 2 * root.edge
        Behavior on y { enabled: IrisStyle.motionEnabled; NumberAnimation { duration: IrisStyle.morphDuration; easing.type: Easing.OutCubic } }

        AlbumWords { voice: "shelf"; text: Translation.locale.toString(DateTime.clock.date, "dddd, d MMMM") }
        IrisClock {
            pixelSize: IrisStyle.typeDotXL
            color: IrisTone.ink
            separatorColor: IrisTone.ink3
        }
        AlbumWords {
            width: parent.width
            level: root.asked || root.host?.warning ? 1 : 2
            text: root.host?.line ?? ""
        }
        Item { width: 1; height: Math.round(24 * root.d) }
        Rectangle { width: parent.width; height: 1; color: IrisTone.line }
        Item { width: 1; height: Math.round(24 * root.d) }
        Row {
            spacing: Math.round(28 * root.d)
            Repeater {
                model: root.host?.actions ?? []
                Item {
                    id: act
                    required property var modelData
                    required property int index
                    readonly property bool armed: root.host.pending === act.modelData.id
                    readonly property bool lit: hand.containsMouse || (root.host.keyboardNavigation && root.host.focusIndex === act.index)
                    width: Math.max(tile.width, said.width)
                    height: tile.height + said.anchors.topMargin + said.height
                    Rectangle {
                        id: tile
                        width: Math.round(56 * root.d)
                        height: width
                        radius: Math.round(width * 0.28) // iris-literal: a tile's corner in Album
                        color: act.armed ? IrisTone.danger : act.lit ? IrisTone.solid : IrisTone.key
                        scale: hand.pressed ? IrisStyle.pressScale(0.94) : 1
                        Behavior on color { enabled: !Recolour.moving; ColorAnimation { duration: IrisStyle.duration(140); easing.type: IrisStyle.feedbackEasing } }
                        Behavior on scale { NumberAnimation { duration: IrisStyle.feedbackDuration; easing.type: IrisStyle.feedbackEasing } }
                        MaterialSymbol {
                            anchors.centerIn: parent
                            text: act.modelData.icon
                            fill: 1
                            iconSize: Math.round(26 * root.d)
                            color: act.armed ? IrisStyle.onTintFor(IrisTone.danger) : act.lit ? IrisTone.solidInk : IrisTone.ink
                        }
                    }
                    AlbumWords {
                        id: said
                        anchors.top: tile.bottom
                        anchors.topMargin: Math.round(10 * root.d)
                        text: act.armed ? Translation.tr("Confirm") : act.modelData.label
                        color: act.armed ? IrisTone.danger : act.lit ? IrisTone.ink : IrisTone.ink2
                    }
                    MouseArea {
                        id: hand
                        anchors.fill: parent
                        anchors.margins: -Math.round(8 * root.d)
                        hoverEnabled: true
                        cursorShape: Qt.PointingHandCursor
                        Accessible.role: Accessible.Button
                        Accessible.name: act.modelData.label
                        onEntered: root.host.keyboardNavigation = false
                        onClicked: root.host.trigger(act.index)
                    }
                }
            }
        }
    }
}
