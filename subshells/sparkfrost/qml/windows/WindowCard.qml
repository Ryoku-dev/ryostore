import QtQuick
import "../common"
import "../services"
import "../launcher"

// One open window: its picture, and under it the program and its title.
Item {
    id: root

    // { toplevel, item } from WindowsPlate: item is what the launcher knows.
    property var win: null
    property bool picked: false
    property bool now: false
    property bool drawn: true
    property bool movable: false
    property real pictureHeight: 200
    property real come: 1
    property real go: 0
    property int serial: 0
    property int looks: 0
    readonly property bool lifted: drag.active
    readonly property bool moving: root.come < 1 || root.go > 0
    signal chosen
    signal closing
    signal pointed
    signal dragged(point at)
    signal dropped(point at)

    height: root.pictureHeight + 46

    Item {
        id: body
        x: drag.active ? drag.activeTranslation.x : 0
        y: drag.active ? drag.activeTranslation.y : 0
        width: root.width
        height: root.height
        scale: drag.active ? 0.8 : 1
        opacity: root.drawn ? (root.go < 1 ? 1 : 0) : root.come * (1 - root.go)

        Behavior on scale {
            NumberAnimation {
                duration: Theme.fast
            }
        }

        Rectangle {
            id: pane
            width: parent.width
            height: root.pictureHeight
            color: Theme.alpha(Theme.deepest, 0.72)

            Loader {
                id: shot
                // Only Hyprland hands out pictures of windows. Asking niri fills
                // the log, and ends the shell when niri runs in a window.
                readonly property bool able: Compositor.kind === "hyprland" || (Compositor.ryoku && !Compositor.perOutput)
                anchors.fill: parent
                active: shot.able && Settings.o.winShots && !Privacy.titles && !!root.win?.toplevel
                sourceComponent: WindowShot {
                    window: root.win?.toplevel ?? null
                    looks: root.looks
                    live: root.picked && Settings.o.winLive && !root.moving && !ShellState.quiet
                }
            }
            // No picture: the program's own, large.
            AppIcon {
                anchors.centerIn: parent
                visible: !(shot.item?.there ?? false)
                size: Math.min(84, root.pictureHeight * 0.45)
                item: root.win?.item ?? null
            }
            Rectangle {
                anchors.fill: parent
                color: "transparent"
                border.width: 1
                border.color: root.now ? Theme.accent : Theme.alpha(Theme.khaki, over.hovered ? 0.6 : 0.28)
            }
            // The one you came from.
            Rectangle {
                visible: root.now
                width: 5
                height: 5
                rotation: 45
                antialiasing: true
                x: (parent.width - width) / 2
                y: -2.5
                color: Theme.accent
            }
        }
        Item {
            y: root.pictureHeight + 7
            width: parent.width
            height: 34

            AppIcon {
                id: mark
                width: 26
                height: 26
                size: 26
                y: 4
                item: root.win?.item ?? null
            }
            Txt {
                x: 36
                width: parent.width - 36
                text: root.win?.item?.sub ?? ""
                font.pixelSize: 11
                weight: Font.Medium
                color: Theme.gold
                elide: Text.ElideRight
            }
            Txt {
                x: 36
                y: 16
                width: parent.width - 36
                text: root.win?.item?.title ?? ""
                font.pixelSize: 13
                color: root.picked ? Theme.select : Theme.text1
                elide: Text.ElideRight
            }
        }

        MouseArea {
            anchors.fill: parent
            acceptedButtons: Qt.LeftButton | Qt.MiddleButton
            cursorShape: Qt.PointingHandCursor
            onClicked: event => event.button === Qt.MiddleButton ? root.closing() : root.chosen()
        }
        IconBtn {
            anchors.right: parent.right
            anchors.rightMargin: 6
            y: 6
            implicitWidth: 28
            implicitHeight: 28
            icon: "x"
            iconSize: 14
            label: I18n.t("winClose")
            visible: opacity > 0
            opacity: over.hovered && !drag.active ? 1 : 0
            onClicked: root.closing()
        }
    }
    Loader {
        active: root.drawn && root.moving && root.go < 1 && root.width > 0
        sourceComponent: Fall {
            face: body
            pad: 4
            cell: 30
            come: root.come
            go: root.go
            seed: (root.serial * 0.377) % 1
        }
    }

    HoverHandler {
        id: over
        onHoveredChanged: if (over.hovered && !root.moving)
            root.pointed()
    }
    DragHandler {
        id: drag
        target: null
        enabled: root.movable && !root.moving
        property point last: Qt.point(0, 0)
        onCentroidChanged: if (drag.active) {
            drag.last = drag.centroid.scenePosition;
            root.dragged(drag.last);
        }
        // Called off, it hears so right after it ends.
        property bool off: false
        onCanceled: drag.off = true
        onActiveChanged: {
            drag.off = false;
            if (!drag.active)
                Qt.callLater(() => root.dropped(drag.off ? Qt.point(-1e6, -1e6) : drag.last));
        }
    }
}
