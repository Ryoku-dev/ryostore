/* SPDX-License-Identifier: GPL-3.0-only */
import QtQuick
import QtQuick.Layouts
import "../../theme"
import "../../primitives"
import "../../services"

Item {
    id: root

    property string notifId: ""
    property string appName: ""
    property string summary: ""
    property string body: ""
    property string timeStr: ""
    property string iconSource: ""
    property var actions: []
    property int urgency: 1
    property int lifespanMs: 5500
    property string anchorSide: "right"
    property var backdrop: null
    property real screenX: 0
    property real screenY: 0

    signal activated()
    signal dismissed()
    signal closed()
    signal actionInvoked(var actionObj)

    readonly property bool hasBody: String(body || "").trim().length > 0
    readonly property bool hasActions: actions && actions.length > 0
    readonly property int cardWidth: 364

    implicitWidth: cardWidth
    implicitHeight: Math.max(66, contentCol.implicitHeight + 24)

    property real _dragX: 0
    property bool _hovered: false
    property real _lifeFrac: 1.0
    property real _pourW: 1.0
    property real _pourH: 1.0
    property real _gulp: 0.0

    readonly property real pourMin: Math.min(_pourW, _pourH)
    readonly property bool isPouring: _pourW < 0.995 || _pourH < 0.995
    readonly property real contentReveal: Math.max(0.0, Math.min(1.0, (pourMin - 0.25) / 0.75))

    Behavior on _dragX {
        enabled: !swipeArea.dragging
        NumberAnimation { duration: 240; easing.type: Easing.OutBack; easing.overshoot: 1.15 }
    }

    NumberAnimation {
        id: lifeAnim
        target: root
        property: "_lifeFrac"
        from: 1.0
        to: 0.0
        duration: Math.max(1500, root.lifespanMs)
        running: root.visible && root.lifespanMs > 0 && root.urgency < 2 && !root._hovered && !swipeArea.dragging
    }

    ValenSpring {
        id: pourWSpring
        stiffness: Motion.springMenuPourAcross.stiffness
        dampingRatio: Motion.springMenuPourAcross.dampingRatio
        value: 1.0
        target: 1.0
        onValueChanged: root._pourW = value
    }

    ValenSpring {
        id: pourHSpring
        stiffness: Motion.springBloom.stiffness
        dampingRatio: Motion.springBloom.dampingRatio
        value: 1.0
        target: 1.0
        onValueChanged: root._pourH = value
    }

    ValenSpring {
        id: gulpSpring
        stiffness: Motion.springJelly.stiffness
        dampingRatio: Motion.springJelly.dampingRatio
        value: 0.0
        target: 0.0
        onValueChanged: root._gulp = value
    }

    Timer {
        id: gulpDelay
        interval: 110
        onTriggered: if (!Motion.reducedMotion) gulpSpring.impulse(1.0, 0.0, 0.0)
    }

    Component.onCompleted: {
        if (!Motion.reducedMotion) {
            _pourW = 0.0;
            _pourH = 0.0;
            pourWSpring.impulse(0.0, 1.0, 0.0);
            pourHSpring.impulse(0.0, 1.0, 0.0);
            gulpDelay.restart();
        } else {
            pourWSpring.snapTo(1.0);
            pourHSpring.snapTo(1.0);
            _pourW = 1.0;
            _pourH = 1.0;
        }
    }

    HoverHandler {
        onHoveredChanged: root._hovered = hovered
    }

    Item {
        id: pourStage
        anchors.fill: parent
        opacity: Math.max(0.0, Math.min(1.0, root.pourMin * 1.7))
            * Math.max(0.12, 1.0 - Math.abs(root._dragX) / (root.cardWidth * 0.72))

        transform: [
            Translate { x: root._dragX },
            Scale {
                origin.x: root.anchorSide === "left" ? 28 : (root.anchorSide === "center" ? root.cardWidth * 0.5 : root.cardWidth - 28)
                origin.y: root.implicitHeight * 0.5
                xScale: 1.0 + root._gulp * 0.022
                yScale: 1.0 - root._gulp * 0.028
            }
        ]

        Item {
            id: pourClip
            readonly property real dropD: Math.min(54.0, root.implicitHeight)
            readonly property real aw: Math.max(0.0, Math.min(1.0, root._pourW))
            readonly property real ah: Math.max(0.0, Math.min(1.0, root._pourH))
            readonly property real wNow: dropD + (root.cardWidth - dropD) * aw
            readonly property real hNow: dropD + (root.implicitHeight - dropD) * ah

            x: {
                if (!root.isPouring) return 0;
                if (root.anchorSide === "left") return 0;
                if (root.anchorSide === "center") return (root.cardWidth - wNow) * 0.5;
                return root.cardWidth - wNow;
            }
            y: root.isPouring ? (root.implicitHeight - hNow) * 0.5 : 0
            width: root.isPouring ? Math.max(dropD, wNow) : root.cardWidth
            height: root.isPouring ? Math.max(dropD, hNow) : root.implicitHeight
            clip: root.isPouring

            GlassSurface {
                id: toastGlass
                x: -pourClip.x
                y: -pourClip.y
                width: root.cardWidth
                height: root.implicitHeight
                radius: 26
                backdrop: root.backdrop
                screenX: root.screenX + root._dragX
                screenY: root.screenY
                magnifyMul: 0.28
                blurRadius: Math.max(10, Settings.glassBlurRadius)
                tintStrength: Math.min(0.46, Settings.glassTint + 0.06)
                rimStrength: Math.max(0.92, Settings.glassRim)
                mediaTinted: root.urgency >= 2
                sweepKey: root.notifId

                Rectangle {
                    visible: root.urgency >= 2
                    anchors.left: parent.left
                    anchors.leftMargin: 6
                    anchors.verticalCenter: parent.verticalCenter
                    width: 3
                    height: Math.max(20, parent.height - 28)
                    radius: 1.5
                    color: ValenPalette.danger
                }

                MouseArea {
                    id: swipeArea
                    anchors.fill: parent
                    acceptedButtons: Qt.LeftButton | Qt.RightButton | Qt.MiddleButton
                    cursorShape: dragging ? Qt.ClosedHandCursor : Qt.PointingHandCursor
                    property real px0: 0
                    property bool dragging: false

                    onPressed: function(ev) {
                        if (ev.button === Qt.LeftButton) {
                            px0 = ev.x;
                            dragging = false;
                        }
                    }
                    onPositionChanged: function(ev) {
                        if (!(ev.buttons & Qt.LeftButton)) return;
                        var dx = ev.x - px0;
                        if (!dragging && Math.abs(dx) > 10) dragging = true;
                        if (dragging) {
                            if (root.anchorSide === "left") root._dragX = Math.min(20, dx);
                            else if (root.anchorSide === "right") root._dragX = Math.max(-20, dx);
                            else root._dragX = dx;
                        }
                    }
                    onReleased: function(ev) {
                        if (ev.button === Qt.RightButton) { root.dismissed(); return; }
                        if (ev.button === Qt.MiddleButton) { root.closed(); return; }
                        if (dragging) {
                            dragging = false;
                            if (Math.abs(root._dragX) > 74) {
                                root.dismissed();
                            } else {
                                root._dragX = 0;
                            }
                        } else {
                            root.activated();
                        }
                    }
                    onCanceled: {
                        dragging = false;
                        root._dragX = 0;
                    }
                }

                ColumnLayout {
                    id: contentCol
                    anchors.left: parent.left
                    anchors.right: parent.right
                    anchors.verticalCenter: parent.verticalCenter
                    anchors.leftMargin: root.urgency >= 2 ? 16 : 14
                    anchors.rightMargin: 12
                    spacing: 8
                    opacity: root.contentReveal
                    scale: 0.96 + 0.04 * root.contentReveal

                    RowLayout {
                        Layout.fillWidth: true
                        spacing: 12

                        Item {
                            Layout.preferredWidth: 42
                            Layout.preferredHeight: 42
                            Layout.alignment: Qt.AlignTop

                            Item {
                                anchors.fill: parent
                                visible: iconImg.status === Image.Ready
                                rotation: -1.6

                                Rectangle {
                                    anchors.fill: parent
                                    radius: 12
                                    color: ValenPalette.surface
                                    clip: true

                                    Image {
                                        id: iconImg
                                        anchors.fill: parent
                                        source: (root.iconSource.length > 0 && root.iconSource.indexOf("material:") !== 0)
                                            ? root.iconSource : ""
                                        fillMode: Image.PreserveAspectCrop
                                        asynchronous: true
                                        smooth: true
                                    }
                                }

                                Rectangle {
                                    anchors.top: parent.top
                                    anchors.right: parent.right
                                    anchors.topMargin: -2
                                    anchors.rightMargin: -1
                                    width: 14
                                    height: 5
                                    radius: 1
                                    rotation: 28
                                    color: ValenPalette.tape
                                }
                            }

                            Rectangle {
                                anchors.fill: parent
                                visible: iconImg.status !== Image.Ready
                                radius: 21
                                color: root.urgency >= 2
                                    ? ValenPalette.withAlpha(ValenPalette.danger, 0.22)
                                    : ValenPalette.withAlpha(ValenPalette.primary, 0.22)
                                border.width: 1
                                border.color: root.urgency >= 2
                                    ? ValenPalette.withAlpha(ValenPalette.danger, 0.45)
                                    : ValenPalette.withAlpha(ValenPalette.primary, 0.42)

                                MaterialIcon {
                                    anchors.centerIn: parent
                                    icon: root.iconSource.indexOf("material:") === 0
                                        ? root.iconSource.slice(9)
                                        : (root.urgency >= 2 ? "priority_high" : "notifications")
                                    size: 19
                                    filled: true
                                    color: root.urgency >= 2 ? ValenPalette.danger : ValenPalette.primary
                                }
                            }
                        }

                        ColumnLayout {
                            Layout.fillWidth: true
                            spacing: 2

                            RowLayout {
                                Layout.fillWidth: true
                                spacing: 6

                                Text {
                                    visible: root.appName.length > 0
                                    text: root.appName
                                    color: root.urgency >= 2 ? ValenPalette.danger : ValenPalette.primary
                                    font.family: Type.uiFamily
                                    font.weight: Font.DemiBold
                                    font.pixelSize: 11
                                    elide: Text.ElideRight
                                    Layout.maximumWidth: 185
                                }

                                Text {
                                    visible: root.timeStr.length > 0
                                    text: "· " + root.timeStr
                                    color: ValenPalette.text3
                                    font.family: Type.uiMediumFamily
                                    font.pixelSize: 10
                                    font.features: Type.tabularFeatures
                                }

                                Item { Layout.fillWidth: true }

                                ValenTap {
                                    Layout.preferredWidth: 24
                                    Layout.preferredHeight: 24
                                    radius: 12
                                    onClicked: root.dismissed()
                                    MaterialIcon {
                                        anchors.centerIn: parent
                                        icon: "close"
                                        size: 14
                                        color: ValenPalette.text2
                                    }
                                }
                            }

                            Text {
                                Layout.fillWidth: true
                                visible: String(root.summary || "").length > 0
                                text: root.summary
                                color: ValenPalette.text
                                font.family: Type.displayFamily
                                font.weight: Font.DemiBold
                                font.pixelSize: 14
                                font.letterSpacing: Type.tracking(14, -0.02)
                                elide: Text.ElideRight
                                maximumLineCount: 2
                                wrapMode: Text.WordWrap
                            }

                            Text {
                                visible: root.hasBody
                                Layout.fillWidth: true
                                text: root.body
                                color: ValenPalette.text2
                                font.family: Type.uiMediumFamily
                                font.weight: Font.Medium
                                font.pixelSize: 12
                                wrapMode: Text.WordWrap
                                maximumLineCount: 3
                                elide: Text.ElideRight
                            }
                        }
                    }

                    Flow {
                        visible: root.hasActions
                        Layout.fillWidth: true
                        Layout.leftMargin: 54
                        spacing: 6

                        Repeater {
                            model: root.actions || []
                            ValenTap {
                                id: actBtn
                                required property var modelData
                                required property int index
                                width: actTxt.implicitWidth + 18
                                height: 26
                                radius: 13
                                baseColor: actBtn.index === 0 ? ValenPalette.primary : ValenPalette.fillStrong
                                onClicked: root.actionInvoked(actBtn.modelData)

                                Text {
                                    id: actTxt
                                    anchors.centerIn: parent
                                    text: actBtn.modelData.text || ""
                                    color: actBtn.index === 0 ? ValenPalette.textOnPrimary : ValenPalette.text
                                    font.family: Type.uiFamily
                                    font.weight: Font.DemiBold
                                    font.pixelSize: 11
                                }
                            }
                        }
                    }
                }

                Item {
                    visible: root.lifespanMs > 0 && root.urgency < 2 && root._lifeFrac > 0.01
                    anchors.left: parent.left
                    anchors.right: parent.right
                    anchors.bottom: parent.bottom
                    anchors.leftMargin: 24
                    anchors.rightMargin: 24
                    anchors.bottomMargin: 4
                    height: 4

                    Rectangle {
                        anchors.verticalCenter: parent.verticalCenter
                        width: parent.width
                        height: 2
                        radius: 1
                        color: "#18FFFFFF"
                    }

                    Rectangle {
                        id: paintFill
                        anchors.verticalCenter: parent.verticalCenter
                        width: Math.max(0, parent.width * root._lifeFrac)
                        height: 2
                        radius: 1
                        color: ValenPalette.withAlpha(ValenPalette.primary, 0.85)
                    }

                    Rectangle {
                        visible: paintFill.width > 4
                        x: paintFill.width - width * 0.5
                        anchors.verticalCenter: parent.verticalCenter
                        width: root._hovered ? 5 : 4
                        height: width
                        radius: width * 0.5
                        color: ValenPalette.primary
                    }
                }
            }
        }
    }
}
