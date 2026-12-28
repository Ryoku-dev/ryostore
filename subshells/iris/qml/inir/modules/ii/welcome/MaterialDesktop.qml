pragma ComponentBehavior: Bound

import QtQuick
import inir.modules.common
import inir.modules.common.functions
import inir.modules.common.widgets

Item {
    id: desk
    readonly property var look: parent?.look ?? ({})
    readonly property bool composed: "material.sidebar.right.enabledWidgets" in desk.look

    function value(key: string, fallback: var): var {
        return key in desk.look ? desk.look[key] : Config.getNestedValue(key, fallback) ?? fallback
    }

    readonly property bool low: Boolean(desk.value("material.bar.bottom", false))
    readonly property string dockSide: String(desk.value("material.dock.position", "bottom"))
    readonly property bool media: Boolean(desk.value("material.bar.modules.media", true))
    readonly property bool tools: Boolean(desk.value("material.bar.modules.utilButtons", true))
    readonly property bool clock: Boolean(desk.value("background.widgets.clock.enable", false))
    readonly property bool monitor: Boolean(desk.value("background.widgets.systemMonitor.enable", false))
    readonly property bool leftOpen: desk.composed && Boolean(desk.value("material.sidebar.tools.enable", false))
    readonly property bool rightOpen: desk.composed && (desk.look["material.sidebar.quickToggles.android.toggles"]?.length ?? 0) > 4
    readonly property int toggles: desk.look["material.sidebar.quickToggles.android.toggles"]?.length ?? 4
    readonly property int band: 26
    readonly property int edge: 7
    readonly property color body: Appearance.m3colors.m3surfaceContainerLow
    readonly property color plate: Appearance.m3colors.m3surfaceContainerHighest
    readonly property color ink: Appearance.m3colors.m3onSurface
    readonly property color faint: ColorUtils.applyAlpha(desk.ink, 0.34)
    readonly property color accent: Appearance.m3colors.m3primary
    readonly property color second: Appearance.m3colors.m3secondaryContainer
    readonly property color third: Appearance.m3colors.m3tertiaryContainer

    component Pill: Rectangle {
        height: 16
        radius: 8
        color: desk.plate
        anchors.verticalCenter: parent?.verticalCenter
    }
    component Panel: Rectangle {
        y: desk.low ? desk.edge : desk.band + desk.edge
        height: desk.height - desk.band - 2 * desk.edge
        radius: 14
        color: desk.body
    }

    Rectangle {
        id: bar
        y: desk.low ? desk.height - height : 0
        width: desk.width
        height: desk.band
        color: desk.body

        Row {
            x: 6
            height: parent.height
            spacing: 5
            Pill { width: 16; color: desk.leftOpen ? desk.accent : desk.plate }
            Pill {
                visible: desk.media && desk.width > 260
                width: 46
                color: desk.third
                Rectangle { x: 6; anchors.verticalCenter: parent.verticalCenter; width: 5; height: 5; radius: 2.5; color: desk.ink }
                Rectangle { x: 15; anchors.verticalCenter: parent.verticalCenter; width: 24; height: 4; radius: 2; color: desk.faint }
            }
            Pill {
                width: 50
                Row {
                    anchors.centerIn: parent
                    spacing: 4
                    Repeater {
                        model: 4
                        Rectangle {
                            required property int index
                            width: index === 0 ? 14 : 6
                            height: 6
                            radius: 3
                            color: index === 0 ? desk.accent : desk.faint
                        }
                    }
                }
            }
        }
        Row {
            anchors.right: parent.right
            anchors.rightMargin: 6
            height: parent.height
            spacing: 5
            Pill {
                visible: desk.tools && desk.width > 260
                width: 30
                Row {
                    anchors.centerIn: parent
                    spacing: 4
                    Repeater {
                        model: 2
                        Rectangle { width: 7; height: 7; radius: 3.5; color: desk.faint }
                    }
                }
            }
            Pill {
                width: 38
                color: desk.second
                Text {
                    anchors.centerIn: parent
                    text: "10:24"
                    color: desk.ink
                    font.family: Appearance.font.family.numbers
                    font.pixelSize: 10
                    font.weight: Font.DemiBold
                }
            }
            Pill { width: 16; color: desk.rightOpen ? desk.accent : desk.plate }
        }
    }

    Rectangle {
        id: dock
        readonly property bool upright: desk.dockSide !== "bottom"
        readonly property real thick: 32
        readonly property int room: Math.floor(((upright ? desk.height - desk.band : free.width) - 28) / 25)
        readonly property real span: icons.count * 20 + (icons.count - 1) * 5 + 14
        width: upright ? thick : span
        height: upright ? span : thick
        radius: 14
        color: desk.body
        x: desk.dockSide === "left" ? desk.edge : desk.dockSide === "right" ? desk.width - width - desk.edge
            : Math.round(free.x + (free.width - width) / 2)
        y: upright ? Math.round((desk.height - height + (desk.low ? -desk.band : desk.band)) / 2)
            : desk.height - height - desk.edge - (desk.low ? desk.band : 0)
        Grid {
            anchors.centerIn: parent
            spacing: 5
            columns: dock.upright ? 1 : icons.count
            Repeater {
                id: icons
                model: [desk.accent, desk.plate, desk.third, desk.plate, desk.second].slice(0, Math.max(2, dock.room))
                Rectangle {
                    required property color modelData
                    width: 20
                    height: 20
                    radius: 7
                    color: modelData
                }
            }
        }
    }

    Panel {
        id: left
        visible: desk.leftOpen
        x: desk.edge
        width: Math.round(desk.width * 0.27)
        Column {
            x: 8
            y: 8
            width: parent.width - 16
            spacing: 6
            Rectangle { width: parent.width; height: 44; radius: 9; color: desk.third }
            Row {
                spacing: 5
                Repeater {
                    model: 3
                    Rectangle {
                        required property int index
                        width: (left.width - 26) / 3
                        height: width
                        radius: index === 1 ? width / 2 : 7
                        color: index === 1 ? desk.accent : desk.plate
                    }
                }
            }
            Repeater {
                model: Math.max(0, Math.floor((left.height - 60 - (left.width - 26) / 3 - 14) / 30))
                Rectangle {
                    required property int index
                    width: left.width - 16
                    height: 24
                    radius: 8
                    color: desk.plate
                    Rectangle { x: 8; anchors.verticalCenter: parent.verticalCenter; width: parent.width * [0.6, 0.42, 0.7, 0.5][index % 4]; height: 4; radius: 2; color: desk.faint }
                }
            }
        }
    }

    Panel {
        id: right
        visible: desk.rightOpen
        width: Math.round(desk.width * 0.36)
        x: desk.width - width - desk.edge
        Column {
            x: 8
            y: 8
            width: parent.width - 16
            spacing: 7
            Grid {
                columns: 4
                spacing: 5
                Repeater {
                    model: desk.toggles
                    Rectangle {
                        required property int index
                        width: (right.width - 31) / 4
                        height: width
                        radius: [0, 3, 5].includes(index) ? 7 : width / 2
                        color: [0, 3, 5].includes(index) ? desk.accent : desk.plate
                    }
                }
            }
            Repeater {
                model: [0.68, 0.42]
                Row {
                    required property real modelData
                    spacing: 3
                    Rectangle { width: (right.width - 24) * modelData; height: 11; radius: 5.5; color: desk.accent }
                    Rectangle { anchors.verticalCenter: parent.verticalCenter; width: 2; height: 16; radius: 1; color: desk.accent }
                    Rectangle { width: (right.width - 24) * (1 - modelData); height: 11; radius: 5.5; color: desk.second }
                }
            }
            Rectangle {
                width: parent.width
                height: 54
                radius: 9
                color: desk.plate
                Column {
                    x: 9
                    anchors.verticalCenter: parent.verticalCenter
                    spacing: 7
                    Rectangle { width: right.width * 0.4; height: 5; radius: 2.5; color: ColorUtils.applyAlpha(desk.ink, 0.7) }
                    Rectangle { width: right.width * 0.56; height: 4; radius: 2; color: desk.faint }
                }
            }
        }
        Grid {
            x: 10
            anchors.bottom: parent.bottom
            anchors.bottomMargin: 12
            columns: 7
            columnSpacing: (right.width - 20 - 7 * 8) / 6
            rowSpacing: 8
            Repeater {
                model: 35
                Rectangle {
                    required property int index
                    width: 8
                    height: 8
                    radius: 4
                    color: index === 11 ? desk.accent : desk.plate
                }
            }
        }
    }

    Item {
        id: free
        readonly property real start: desk.leftOpen ? left.x + left.width : 0
        readonly property real end: desk.rightOpen ? right.x : desk.width
        x: start
        width: end - start
        y: desk.low ? 0 : desk.band
        height: desk.height - desk.band - dock.thick

        MaterialCookie {
            id: face
            visible: desk.clock
            implicitSize: Math.round(Math.max(44, Math.min(96, free.width * 0.6, free.height * 0.5)))
            x: Math.round((free.width - width) / 2)
            y: Math.round(free.height * (desk.monitor ? 0.16 : 0.24))
            sides: 12
            color: desk.second
            Rectangle {
                x: parent.width / 2 - 2
                y: parent.height * 0.28
                width: 4
                height: parent.height * 0.24
                radius: 2
                color: desk.ink
                transformOrigin: Item.Bottom
                rotation: -50
            }
            Rectangle {
                x: parent.width / 2 - 1.5
                y: parent.height * 0.18
                width: 3
                height: parent.height * 0.34
                radius: 1.5
                color: desk.accent
                transformOrigin: Item.Bottom
                rotation: 144
            }
            Rectangle { anchors.centerIn: parent; width: 7; height: 7; radius: 3.5; color: desk.accent }
        }
        Rectangle {
            visible: desk.monitor
            width: Math.min(84, free.width - 18)
            height: 46
            radius: 12
            x: Math.round((free.width - width) / 2)
            y: face.y + face.height + 12
            color: desk.body
            Column {
                anchors.centerIn: parent
                width: parent.width - 18
                spacing: 6
                Repeater {
                    model: [0.72, 0.44, 0.58]
                    Rectangle {
                        required property real modelData
                        width: parent?.width ?? 0
                        height: 5
                        radius: 2.5
                        color: desk.plate
                        Rectangle { width: parent.width * parent.modelData; height: 5; radius: 2.5; color: desk.accent }
                    }
                }
            }
        }
    }
}
