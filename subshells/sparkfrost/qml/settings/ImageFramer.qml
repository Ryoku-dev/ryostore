import QtQuick
import QtQuick.Effects
import QtQuick.Shapes
import "../common"

// Arrange a picture before it is used: the banner in the portrait's arch or
// the avatar in its circle. The whole picture shows dimmed around the frame;
// drag it to move it, scroll or use the slider to enlarge it, turn it to any
// angle and mirror it. Apply keeps the
// picture and its framing; Cancel leaves everything as it was.
Item {
    id: root

    // "banner" or "avatar"
    property string kind: "banner"
    property url source
    property var frame: root.centred()
    property bool shown: false

    signal applied(var frame)
    signal canceled

    function centred() {
        return {
            x: 0.5,
            y: 0.5,
            zoom: 1,
            turn: 0,
            flip: false
        };
    }
    function open(kind, source, frame) {
        root.kind = kind;
        root.source = source;
        const f = frame ?? root.centred();
        root.frame = {
            x: Number(f.x ?? 0.5),
            y: Number(f.y ?? 0.5),
            zoom: Number(f.zoom ?? 1),
            turn: Number(f.turn ?? 0),
            flip: !!f.flip
        };
        root.shown = true;
        keys.forceActiveFocus();
    }
    function finish(apply) {
        root.shown = false;
        if (apply)
            root.applied(root.frame);
        else
            root.canceled();
    }

    // The frame as the profile shows it, enlarged to work on.
    readonly property bool arch: root.kind === "banner"
    readonly property real boxW: root.arch ? 164 * 1.55 : 92 * 2.6
    readonly property real boxH: root.arch ? 214 * 1.55 : 92 * 2.6

    // The same placement as FramedArt.
    readonly property real ratio: dim.ratio
    readonly property real angle: root.frame.turn * Math.PI / 180
    readonly property real needW: root.needs(root.frame.turn).w
    readonly property real needH: root.needs(root.frame.turn).h
    readonly property real pictureWidth: root.sized(root.frame.zoom, root.frame.turn).w
    readonly property real pictureHeight: root.sized(root.frame.zoom, root.frame.turn).h
    function needs(turn) {
        const c = Math.abs(Math.cos(turn * Math.PI / 180)), s = Math.abs(Math.sin(turn * Math.PI / 180));
        return {
            w: root.boxW * c + root.boxH * s,
            h: root.boxW * s + root.boxH * c
        };
    }
    function sized(zoom, turn) {
        const n = root.needs(turn), z = Math.max(1, zoom);
        const wider = root.ratio > n.w / n.h;
        return {
            w: (wider ? n.h * root.ratio : n.w) * z,
            h: (wider ? n.h : n.w / Math.max(0.001, root.ratio)) * z
        };
    }
    function place(focus, box, size) {
        return Math.max(box - size, Math.min(0, box / 2 - focus * size));
    }
    // Keep the frame covered: the focus point may not bring an edge in.
    function bounded(x, y, zoom, turn, flip) {
        const z = Math.max(1, Math.min(4, zoom)), a = turn ?? root.frame.turn;
        const n = root.needs(a), p = root.sized(z, a);
        const hx = n.w / 2 / p.w, hy = n.h / 2 / p.h;
        return {
            x: Math.max(hx, Math.min(1 - hx, x)),
            y: Math.max(hy, Math.min(1 - hy, y)),
            zoom: z,
            turn: a,
            flip: flip ?? root.frame.flip
        };
    }
    function archPath(x, y, w, h, foot) {
        const r = w / 2;
        return `M ${x} ${y + r} A ${r} ${r} 0 0 1 ${x + w} ${y + r} L ${x + w} ${y + h - foot} Q ${x + w} ${y + h} ${x + w - foot} ${y + h} L ${x + foot} ${y + h} Q ${x} ${y + h} ${x} ${y + h - foot} Z`;
    }

    visible: opacity > 0.01
    opacity: root.shown ? 1 : 0

    Behavior on opacity {
        NumberAnimation {
            duration: Theme.t200
        }
    }

    // Nothing behind it can be reached while it is open.
    Rectangle {
        anchors.fill: parent
        color: Qt.rgba(0.02, 0.03, 0.05, 0.78)

        MouseArea {
            anchors.fill: parent
            hoverEnabled: true
            onWheel: wheel => wheel.accepted = true
        }
    }

    Rectangle {
        id: plate
        anchors.centerIn: parent
        width: Math.max(root.boxW + 140, 420)
        height: content.implicitHeight + 40
        scale: Math.min(1, (root.height - 16) / Math.max(1, plate.height), (root.width - 16) / Math.max(1, plate.width))
        color: Theme.panel
        border.width: 1
        border.color: Theme.hairline

        Column {
            id: content
            x: 20
            y: 20
            width: plate.width - 40
            spacing: 12

            Txt {
                text: I18n.t(root.arch ? "arrangeBanner" : "arrangeAvatar")
                font.pixelSize: 15
                weight: Font.DemiBold
                color: Theme.text1
            }
            Txt {
                width: parent.width
                text: I18n.t("arrangeHint")
                font.pixelSize: 11
                color: Theme.text3
                wrapMode: Text.Wrap
            }

            // The picture around the frame, dimmed, and inside it as it will show.
            Item {
                id: viewport
                width: parent.width
                height: root.boxH + 60
                clip: true

                Item {
                    id: box
                    anchors.centerIn: parent
                    width: root.boxW
                    height: root.boxH

                    Item {
                        anchors.centerIn: parent
                        width: root.needW
                        height: root.needH
                        rotation: root.frame.turn

                        Art {
                            id: dim
                            x: root.place(root.frame.x, root.needW, root.pictureWidth)
                            y: root.place(root.frame.y, root.needH, root.pictureHeight)
                            width: root.pictureWidth
                            height: root.pictureHeight
                            source: root.source
                            fillMode: Image.Stretch
                            loadHeight: Math.min(2048, 2 * root.pictureHeight)
                            play: root.shown
                            opacity: 0.3
                            transform: Scale {
                                origin.x: dim.width / 2
                                xScale: root.frame.flip ? -1 : 1
                            }
                        }
                    }

                    Item {
                        anchors.fill: parent
                        layer.enabled: root.shown
                        layer.effect: MultiEffect {
                            maskEnabled: true
                            maskSource: Frames.current ? ownMask : shapeMask
                            maskThresholdMin: 0.5
                            maskSpreadAtMin: 1.0
                        }

                        FramedArt {
                            anchors.fill: parent
                            source: root.source
                            frame: root.frame
                            play: root.shown
                        }
                    }

                    FrameShape {
                        id: ownMask
                        anchors.fill: parent
                        visible: false
                        layer.enabled: !!Frames.current
                        design: Frames.current
                        face: !root.arch
                    }
                    Item {
                        id: shapeMask
                        anchors.fill: parent
                        visible: false
                        layer.enabled: true

                        Shape {
                            anchors.fill: parent
                            visible: root.arch
                            preferredRendererType: Shape.CurveRenderer

                            ShapePath {
                                strokeColor: "transparent"
                                fillColor: "white"
                                PathSvg {
                                    path: root.archPath(0, 0, root.boxW, root.boxH, 18)
                                }
                            }
                        }
                        Rectangle {
                            anchors.fill: parent
                            visible: !root.arch
                            radius: width / 2
                            color: "white"
                        }
                    }

                    // The frame's edge.
                    FrameShape {
                        anchors.fill: parent
                        visible: !!Frames.current
                        design: Frames.current
                        face: !root.arch
                        edge: 1
                        opacity: 0.8
                    }
                    Shape {
                        anchors.fill: parent
                        visible: root.arch && !Frames.current
                        preferredRendererType: Shape.CurveRenderer

                        ShapePath {
                            strokeColor: Theme.gold
                            strokeWidth: 1.5
                            fillColor: "transparent"
                            PathSvg {
                                path: root.archPath(0.5, 0.5, root.boxW - 1, root.boxH - 1, 18)
                            }
                        }
                    }
                    Rectangle {
                        anchors.fill: parent
                        visible: !root.arch && !Frames.current
                        radius: width / 2
                        color: "transparent"
                        border.width: 2
                        border.color: Theme.warmGold
                    }
                }

                MouseArea {
                    id: drag
                    anchors.fill: parent
                    cursorShape: pressed ? Qt.ClosedHandCursor : Qt.OpenHandCursor
                    preventStealing: true
                    property point start
                    property var from: root.centred()

                    onPressed: m => {
                        drag.start = Qt.point(m.x, m.y);
                        drag.from = root.frame;
                    }
                    onPositionChanged: m => {
                        if (!pressed)
                            return;
                        // The hand's way, along the turned picture's own sides.
                        const dx = m.x - drag.start.x, dy = m.y - drag.start.y;
                        const c = Math.cos(root.angle), s = Math.sin(root.angle);
                        const ax = dx * c + dy * s, ay = dy * c - dx * s;
                        root.frame = root.bounded(drag.from.x - ax / root.pictureWidth, drag.from.y - ay / root.pictureHeight, drag.from.zoom);
                    }
                    onWheel: wheel => {
                        const f = root.frame;
                        root.frame = root.bounded(f.x, f.y, f.zoom * Math.pow(1.1, wheel.angleDelta.y / 120));
                    }
                }
            }

            Row {
                spacing: 12

                Txt {
                    anchors.verticalCenter: parent.verticalCenter
                    text: I18n.t("zoom")
                    font.pixelSize: 12
                    color: Theme.text2
                }
                Slider {
                    anchors.verticalCenter: parent.verticalCenter
                    width: Math.min(260, content.width - 140)
                    from: 1
                    to: 4
                    step: 0.05
                    value: root.frame.zoom
                    label: I18n.t("zoom")
                    readout: false
                    onMoved: v => {
                        const f = root.frame;
                        root.frame = root.bounded(f.x, f.y, v);
                    }
                }
                Txt {
                    anchors.verticalCenter: parent.verticalCenter
                    text: root.frame.zoom.toFixed(2) + "×"
                    mono: true
                    font.pixelSize: 11
                    color: Theme.text3
                }
            }

            Row {
                spacing: 12

                Txt {
                    anchors.verticalCenter: parent.verticalCenter
                    text: I18n.t("turn")
                    font.pixelSize: 12
                    color: Theme.text2
                }
                Slider {
                    anchors.verticalCenter: parent.verticalCenter
                    width: Math.min(260, content.width - 240)
                    from: -180
                    to: 180
                    step: 1
                    value: root.frame.turn
                    label: I18n.t("turn")
                    readout: false
                    onMoved: v => {
                        const f = root.frame;
                        // It rests at the right angles.
                        const near = Math.round(v / 90) * 90;
                        root.frame = root.bounded(f.x, f.y, f.zoom, Math.abs(v - near) < 4 ? near : v);
                    }
                }
                Txt {
                    anchors.verticalCenter: parent.verticalCenter
                    width: 34
                    text: Math.round(root.frame.turn) + "°"
                    mono: true
                    font.pixelSize: 11
                    color: Theme.text3
                }
                Btn {
                    ends: false
                    anchors.verticalCenter: parent.verticalCenter
                    size: 26
                    text: I18n.t("mirror")
                    selected: root.frame.flip
                    onClicked: {
                        const f = root.frame;
                        root.frame = root.bounded(f.x, f.y, f.zoom, f.turn, !f.flip);
                    }
                }
            }

            Row {
                anchors.right: parent.right
                spacing: 8

                Btn {
                    ends: false
                    text: I18n.t("reset")
                    onClicked: root.frame = root.centred()
                }
                Btn {
                    ends: false
                    text: I18n.t("cancel")
                    onClicked: root.finish(false)
                }
                Btn {
                    ends: false
                    text: I18n.t("apply")
                    onClicked: root.finish(true)
                }
            }
        }
    }

    // Arrows move it, + and − enlarge it, Enter keeps it, Esc leaves it.
    Item {
        id: keys
        focus: root.shown
        Keys.onPressed: event => {
            const f = root.frame, step = 0.02;
            if (event.key === Qt.Key_Escape)
                root.finish(false);
            else if (event.key === Qt.Key_Return || event.key === Qt.Key_Enter)
                root.finish(true);
            else if (event.key === Qt.Key_Left)
                root.frame = root.bounded(f.x - step, f.y, f.zoom);
            else if (event.key === Qt.Key_Right)
                root.frame = root.bounded(f.x + step, f.y, f.zoom);
            else if (event.key === Qt.Key_Up)
                root.frame = root.bounded(f.x, f.y - step, f.zoom);
            else if (event.key === Qt.Key_Down)
                root.frame = root.bounded(f.x, f.y + step, f.zoom);
            else if (event.key === Qt.Key_Plus || event.key === Qt.Key_Equal)
                root.frame = root.bounded(f.x, f.y, f.zoom * 1.1);
            else if (event.key === Qt.Key_Minus)
                root.frame = root.bounded(f.x, f.y, f.zoom / 1.1);
            else
                return;
            event.accepted = true;
        }
    }
}
