pragma ComponentBehavior: Bound

import QtQuick
import "../common"
import "../services"

// Ryoku's own card, held in space (ryokucard.frag): it leans towards the
// pointer, sways a little by itself, and a press brings it closer. Its
// three doors (share, binder, Card Studio) are on the thread under it
// (CardThread.qml).
Item {
    id: root

    // Its width at rest; closer it takes `closeWidth`.
    property real restWidth: 196
    property real closeWidth: 340
    property bool close: false
    readonly property real ratio: 880 / 630
    // Air for the shadow and the leaning edges.
    readonly property real air: 26
    readonly property bool there: art.status === Image.Ready

    property real cardWidth: root.close ? root.closeWidth : root.restWidth
    Behavior on cardWidth {
        NumberAnimation {
            duration: Theme.t500
            easing.type: Easing.OutCubic
        }
    }
    readonly property real cardHeight: root.cardWidth * root.ratio

    implicitWidth: Math.max(root.cardWidth, root.restWidth, 196)
    implicitHeight: root.cardHeight

    Component.onCompleted: RyokuCard.refresh(false)

    Image {
        id: art
        visible: false
        source: RyokuCard.source
        asynchronous: true
        cache: false
        mipmap: true
        smooth: true
        // Sharp when it is closer, on a scaled screen too.
        sourceSize.width: 1260
        // The old drawing stays until the new one is read (from Qt 6.8).
        Component.onCompleted: if ("retainWhileLoading" in art)
            art["retainWhileLoading"] = true
    }

    Item {
        id: stage
        x: (root.width - width) / 2
        width: root.cardWidth
        height: root.cardHeight

        ShaderEffect {
            id: held
            visible: root.there
            anchors.fill: parent
            anchors.margins: -root.air
            property variant source: art
            readonly property vector2d size: Qt.vector2d(width, height)
            readonly property vector2d card: Qt.vector2d(root.cardWidth, root.cardHeight)
            // By itself it sways slowly; under the pointer it follows.
            readonly property real swayX: Theme.live ? Math.sin(pulse.t * 0.55) * 0.085 : 0
            readonly property real swayY: Theme.live ? Math.sin(pulse.t * 0.41 + 1.3) * 0.045 : 0
            property real px: hand.hovered ? Math.max(-1, Math.min(1, hand.point.position.x / Math.max(1, stage.width) * 2 - 1)) : 0
            property real py: hand.hovered ? Math.max(-1, Math.min(1, hand.point.position.y / Math.max(1, stage.height) * 2 - 1)) : 0
            property real follow: hand.hovered ? 1 : 0
            Behavior on px {
                SpringAnimation {
                    spring: 3
                    damping: 0.32
                    epsilon: 0.002
                }
            }
            Behavior on py {
                SpringAnimation {
                    spring: 3
                    damping: 0.32
                    epsilon: 0.002
                }
            }
            Behavior on follow {
                NumberAnimation {
                    duration: Math.max(1, Theme.t500)
                    easing.type: Easing.OutCubic
                }
            }
            // It turns once into place when it first shows.
            property real turn: 0
            readonly property vector2d tilt: Qt.vector2d(px * 0.24 + swayX * (1 - follow) + turn, -py * 0.17 + swayY * (1 - follow))
            readonly property vector2d light: Qt.vector2d(px * follow - swayX * 5 * (1 - follow), py * follow - 0.35 * (1 - follow))
            readonly property real lit: 0.55 + 0.45 * follow
            readonly property real t: pulse.t % 62.83
            readonly property color tone: Theme.ryoku ? Theme.accent : Theme.select
            fragmentShader: Qt.resolvedUrl("../shaders/ryokucard.frag.qsb")

            onVisibleChanged: if (visible && Theme.k > 0)
                arrive.restart()
        }
        SequentialAnimation {
            id: arrive
            loops: 1
            ParallelAnimation {
                NumberAnimation {
                    target: held
                    property: "turn"
                    from: -1.1
                    to: 0
                    duration: Math.max(1, Math.round(900 * Theme.k))
                    easing.type: Easing.OutCubic
                }
                NumberAnimation {
                    target: held
                    property: "opacity"
                    from: 0
                    to: 1
                    duration: Math.max(1, Theme.t300)
                }
            }
        }

        // Until it is drawn, and when it cannot be.
        Rectangle {
            visible: !root.there
            anchors.fill: parent
            radius: Theme.ryoku ? 0 : 12
            color: Theme.alpha(Theme.raised, 0.6)
            border.width: 1
            border.color: Theme.hairline

            Txt {
                anchors.centerIn: parent
                width: parent.width - 24
                horizontalAlignment: Text.AlignHCenter
                wrapMode: Text.WordWrap
                text: I18n.t(RyokuCard.error !== "" && !RyokuCard.drawing ? "cardNone" : "cardDrawing")
                font.pixelSize: 13
                color: Theme.text2
            }
        }

        HoverHandler {
            id: hand
            cursorShape: Qt.PointingHandCursor
        }
        TapHandler {
            enabled: root.there
            onTapped: root.close = !root.close
        }
        activeFocusOnTab: true
        Accessible.role: Accessible.Button
        Accessible.name: I18n.t("ryokuCard")
        Keys.onReturnPressed: root.close = !root.close
        Keys.onSpacePressed: root.close = !root.close
        Pulse {
            id: pulse
            want: root.there
        }
    }
}
