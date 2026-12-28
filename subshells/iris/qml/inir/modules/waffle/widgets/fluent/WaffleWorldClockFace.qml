pragma ComponentBehavior: Bound

import QtQuick
import inir.services
import inir.modules.waffle.looks

// The cities: side by side, each its name, its time large and how far it is; in rows when there are many or room for
// more. One city alone fills the card at any size. A city where it is night steps back a shade.
WaffleWidgetFace {
    id: root

    readonly property var cities: Array.from(root.widget.cities ?? []).slice(0, 4)
    readonly property bool rows: root.cities.length > (root.large ? 1 : root.small ? 2 : 3)
    readonly property bool offsets: root.widget.showOffsets ?? true

    function parts(text: string): var {
        const match = String(text).match(/^(.*?)\s*([AaPp]\.?\s?[Mm]\.?)$/)
        return match ? { main: match[1], suffix: match[2].toUpperCase() } : { main: String(text), suffix: "" }
    }

    FaceBlank {
        face: root
        visible: root.cities.length === 0
        glyph: "globe"
        title: Translation.tr("No cities")
        detail: Translation.tr("Add cities in the widget's options")
    }

    Row {
        anchors.fill: parent
        visible: !root.rows
        spacing: root.dp(root.small ? 8 : 14)

        Repeater {
            model: root.rows ? [] : root.cities

            delegate: Item {
                id: city
                required property var modelData
                required property int index
                readonly property var time: root.parts(city.modelData.time)

                width: (parent.width - parent.spacing * (root.cities.length - 1)) / Math.max(1, root.cities.length)
                height: parent.height

                Rectangle {
                    visible: city.index > 0
                    x: -Math.round(parent.parent.spacing / 2)
                    width: 1
                    height: parent.height
                    color: Qt.alpha(root.foreground, 0.1)
                }
                FaceText {
                    anchors.top: parent.top
                    width: parent.width
                    text: city.modelData.name
                    visible: root.widget.showNames ?? true
                    fontSizeMode: Text.HorizontalFit
                    minimumPixelSize: Math.max(1, root.dp(9))
                    font.pixelSize: root.dp(13)
                    font.weight: Font.DemiBold
                    color: city.modelData.isDay ? root.accent : root.foregroundSecondary
                }
                Row {
                    anchors.verticalCenter: parent.verticalCenter
                    anchors.verticalCenterOffset: root.dp(3)
                    spacing: root.dp(3)
                    FaceDisplay {
                        id: figure
                        text: city.time.main
                        color: city.modelData.isDay ? root.foreground : root.foregroundSecondary
                        size: root.figureSize(city.time.main, city.width - (city.time.suffix ? root.dp(24) : 0), city.height * 0.44)
                    }
                    FaceText {
                        anchors.baseline: figure.baseline
                        visible: city.time.suffix.length > 0
                        text: city.time.suffix
                        font.pixelSize: root.dp(11)
                        font.weight: Font.DemiBold
                        color: root.foregroundSecondary
                    }
                }
                Row {
                    anchors.bottom: parent.bottom
                    spacing: root.dp(4)
                    FaceIcon {
                        anchors.verticalCenter: parent.verticalCenter
                        text: city.modelData.isDay ? "sun" : "moon"
                        size: root.dp(13)
                        color: root.foregroundTertiary
                    }
                    FaceText {
                        anchors.verticalCenter: parent.verticalCenter
                        visible: root.offsets
                        text: city.modelData.offset
                        figures: true
                        font.pixelSize: root.dp(12)
                        color: root.foregroundTertiary
                    }
                }
            }
        }
    }

    Column {
        anchors.fill: parent
        visible: root.rows

        Repeater {
            model: root.rows ? root.cities : []

            delegate: Item {
                id: line
                required property var modelData
                required property int index
                readonly property var time: root.parts(line.modelData.time)

                width: parent.width
                height: parent.height / Math.max(1, root.cities.length)

                Rectangle {
                    visible: line.index > 0
                    width: parent.width
                    height: 1
                    color: Qt.alpha(root.foreground, 0.08)
                }
                Column {
                    anchors.left: parent.left
                    anchors.right: clock.left
                    anchors.rightMargin: root.dp(8)
                    anchors.verticalCenter: parent.verticalCenter
                    spacing: root.dp(2)
                    FaceText {
                        width: parent.width
                        text: line.modelData.name
                        visible: root.widget.showNames ?? true
                        fontSizeMode: Text.HorizontalFit
                        minimumPixelSize: Math.max(1, root.dp(9))
                        font.pixelSize: root.dp(root.large ? 15 : 13)
                        font.weight: Font.DemiBold
                        color: line.modelData.isDay ? root.foreground : root.foregroundSecondary
                    }
                    Row {
                        visible: !root.small
                        spacing: root.dp(4)
                        FaceIcon {
                            anchors.verticalCenter: parent.verticalCenter
                            text: line.modelData.isDay ? "sun" : "moon"
                            size: root.dp(12)
                            color: line.modelData.isDay ? root.accent : root.foregroundTertiary
                        }
                        FaceText {
                            anchors.verticalCenter: parent.verticalCenter
                            visible: root.offsets
                            text: line.modelData.offset
                            figures: true
                            font.pixelSize: root.dp(12)
                            color: root.foregroundTertiary
                        }
                    }
                }
                Row {
                    id: clock
                    anchors.right: parent.right
                    anchors.verticalCenter: parent.verticalCenter
                    spacing: root.dp(3)
                    FaceDisplay {
                        id: rowFigure
                        text: line.time.main
                        color: line.modelData.isDay ? root.foreground : root.foregroundSecondary
                        size: Math.min(line.height * 0.6, root.dp(root.large ? 34 : 22))
                    }
                    FaceText {
                        anchors.baseline: rowFigure.baseline
                        visible: line.time.suffix.length > 0
                        text: line.time.suffix
                        font.pixelSize: root.dp(11)
                        font.weight: Font.DemiBold
                        color: root.foregroundSecondary
                    }
                }
            }
        }
    }
}
