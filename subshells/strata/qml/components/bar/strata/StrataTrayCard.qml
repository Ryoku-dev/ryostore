import QtQuick
import Ryoku.Ui.Singletons

// Shared unfolding tray card: gliding Overview/Media switcher, quick Settings trigger,
// bounded overflow Flickable, and lazily loaded content panes (0 MB idle RAM).
Rectangle {
    id: card
    required property var controller
    required property var style
    required property var config
    required property string barEdge
    property int maxContentHeight: 620
    readonly property bool hovered: trayHover.hovered
    readonly property bool trayVisible: controller.trayOpen || opacity > 0.01

    readonly property bool isHorizontal: barEdge === "top" || barEdge === "bottom"
    readonly property bool isVertical: !isHorizontal

    width: 396
    implicitHeight: Math.max(160, trayBodyCol.implicitHeight + 32)
    height: Math.min(maxContentHeight + 32, implicitHeight)

    x: controller.trayOpen ? 0 : (barEdge === "left" ? -28 : (barEdge === "right" ? 28 : 0))
    y: controller.trayOpen ? 0 : (barEdge === "top" ? -24 : (barEdge === "bottom" ? 24 : 0))
    scale: controller.trayOpen ? 1.0 : 0.95
    opacity: controller.trayOpen ? 1.0 : 0.0
    transformOrigin: barEdge === "right" ? Item.Right : (barEdge === "top" ? Item.Top : (barEdge === "bottom" ? Item.Bottom : Item.Left))
    radius: style.frameRadius
    color: Qt.alpha(style.surface, style.trayAlpha)
    border.width: 1
    border.color: style.frameBorder
    clip: true

    Behavior on x { enabled: !card.style.reduceMotion; NumberAnimation { duration: card.controller.trayOpen ? 260 : 170; easing.type: card.controller.trayOpen ? Easing.OutExpo : Easing.InCubic } }
    Behavior on y { enabled: !card.style.reduceMotion; NumberAnimation { duration: card.controller.trayOpen ? 260 : 170; easing.type: card.controller.trayOpen ? Easing.OutExpo : Easing.InCubic } }
    Behavior on scale { enabled: !card.style.reduceMotion; NumberAnimation { duration: card.controller.trayOpen ? 260 : 170; easing.type: card.controller.trayOpen ? Easing.OutExpo : Easing.InCubic } }
    Behavior on opacity { enabled: !card.style.reduceMotion; NumberAnimation { duration: card.controller.trayOpen ? 200 : 140; easing.type: Easing.OutCubic } }
    Behavior on radius { enabled: !card.style.reduceMotion; NumberAnimation { duration: 200 } }

    // Square off the side flush against the rail in Docked mode
    Rectangle {
        visible: !card.config.floating
        x: card.barEdge === "right" ? (parent.width - width) : 0
        y: card.barEdge === "bottom" ? (parent.height - height) : 0
        width: card.isVertical ? Math.min(20, parent.radius) : parent.width
        height: card.isHorizontal ? Math.min(20, parent.radius) : parent.height
        color: parent.color
    }

    HoverHandler {
        id: trayHover
        onHoveredChanged: if (hovered) card.controller.pointerVisitedTray = true
    }

    focus: controller.trayOpen
    Keys.onEscapePressed: controller.closeTray()

    // Subtle specular top accent line
    Rectangle {
        visible: card.style.showSpecular
        anchors { top: parent.top; topMargin: 1; horizontalCenter: parent.horizontalCenter }
        width: card.style.styleName === "lithic" ? parent.width - 10 : parent.width * 0.56
        height: 1
        gradient: Gradient {
            orientation: Gradient.Horizontal
            GradientStop { position: 0.0; color: "transparent" }
            GradientStop { position: 0.5; color: Qt.alpha(card.style.primary, 0.45) }
            GradientStop { position: 1.0; color: "transparent" }
        }
    }

    Column {
        id: trayBodyCol
        anchors { top: parent.top; topMargin: 16; left: parent.left; leftMargin: 16; right: parent.right; rightMargin: 16 }
        spacing: 14

        // Gliding 2-Tab Header (Overview | Media) + Quick Settings Studio Button
        Row {
            visible: card.controller.activeTab === "overview" || card.controller.activeTab === "media"
            width: parent.width
            spacing: 8

            Rectangle {
                id: tabBar
                width: parent.width - 44
                height: 36
                radius: card.style.cardRadius
                color: card.style.cardFill

                readonly property int activeIdx: card.controller.activeTab === "media" ? 1 : 0
                readonly property real tabW: (width - 8) / 2

                Rectangle {
                    x: 4 + tabBar.activeIdx * tabBar.tabW
                    y: 4
                    width: tabBar.tabW
                    height: tabBar.height - 8
                    radius: Math.max(4, card.style.cardRadius - 4)
                    color: card.style.accentWash(0.24)
                    border.width: 1
                    border.color: Qt.alpha(card.style.primary, 0.50)
                    Behavior on x { enabled: !card.style.reduceMotion; SpringAnimation { spring: 5.5; damping: 0.58; epsilon: 0.3 } }
                }

                Row {
                    anchors { fill: parent; margins: 4 }
                    Repeater {
                        model: [
                            { id: "overview", label: "Overview" },
                            { id: "media",    label: "Media" }
                        ]
                        Item {
                            id: tBtn
                            required property var modelData
                            readonly property bool sel: card.controller.activeTab === modelData.id
                            width: tabBar.tabW
                            height: parent.height
                            Text {
                                anchors.centerIn: parent
                                text: tBtn.modelData.label
                                color: tBtn.sel ? card.style.fg : card.style.fgMuted
                                font { family: card.style.fontSans; pixelSize: 12; weight: tBtn.sel ? Font.Bold : Font.Medium }
                                Behavior on color { enabled: !card.style.reduceMotion; ColorAnimation { duration: 140 } }
                            }
                            MouseArea {
                                anchors.fill: parent; cursorShape: Qt.PointingHandCursor
                                onClicked: card.controller.activeTab = tBtn.modelData.id
                            }
                        }
                    }
                }
            }

            Rectangle {
                width: 36; height: 36; radius: card.style.cardRadius
                color: qSetHov.containsMouse ? card.style.accentWash(0.22) : card.style.cardFill
                scale: qSetHov.pressed ? 0.92 : 1.0
                Behavior on scale { enabled: !card.style.reduceMotion; NumberAnimation { duration: 90 } }
                StrataIcon {
                    anchors.centerIn: parent; width: 15; height: 15; name: "settings"
                    tint: qSetHov.containsMouse ? card.style.primary : card.style.fgMuted
                }
                MouseArea {
                    id: qSetHov; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor
                    onClicked: card.controller.toggleSettingsApp()
                }
            }
        }

        // Bounded overflow Flickable wrapping lazily loaded content pane
        Flickable {
            width: parent.width
            height: Math.min(paneLoader.implicitHeight, Math.max(120, card.maxContentHeight - 54))
            contentWidth: width
            contentHeight: paneLoader.implicitHeight
            clip: true
            interactive: contentHeight > height + 2
            boundsBehavior: Flickable.StopAtBounds

            Loader {
                id: paneLoader
                width: parent.width
                active: card.trayVisible
                asynchronous: true
                sourceComponent: {
                    if (card.controller.activeTab === "media") return mediaComp;
                    if (card.controller.activeTab === "window") return windowComp;
                    if (card.controller.activeTab === "power") return powerComp;
                    return overviewComp;
                }
            }
        }
    }

    Component {
        id: overviewComp
        StrataOverview {
            style: card.style
            config: card.config
            activity: card.controller.activity
            dateObj: card.controller.dateObj
            audioSink: card.controller.sink
            output: card.controller.output
            focusActive: card.controller.focusActive
            focusLabel: card.controller.focusLabel
            focusProgress: card.controller.focusProgress
            onInteractingChanged: busy => card.controller.trayInteracting = busy
            onRequestTab: t => card.controller.activeTab = t
            onToggleFocusSprint: card.controller.toggleFocusSprint()
            onCloseTray: card.controller.closeTray()
        }
    }

    Component {
        id: mediaComp
        StrataMedia {
            style: card.style
            audioSink: card.controller.sink
            audioSource: card.controller.source
            sinkName: card.controller.sinkLabel
            sourceName: card.controller.sourceLabel
            onInteractingChanged: busy => card.controller.trayInteracting = busy
        }
    }

    Component {
        id: windowComp
        StrataWindow {
            style: card.style
            target: card.controller.inspectedWindow || Wm.focusedWindow
            onCloseTray: card.controller.closeTray()
        }
    }

    Component {
        id: powerComp
        StrataPower {
            style: card.style
            output: card.controller.output
            onCloseTray: card.controller.closeTray()
        }
    }
}
