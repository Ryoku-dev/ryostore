pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Effects
import Quickshell
import Quickshell.Widgets
import inir.services
import inir.modules.common
import inir.modules.common.functions
import inir.modules.common.widgets

ClippingRectangle {
    id: art

    property string style: "material"
    property real head: 0
    property real inset: 15
    readonly property var m: Appearance.m3colors
    readonly property bool dark: art.m.darkmode
    readonly property color gold: "#e8c56b"

    anchors.fill: parent
    color: "transparent"

    component Line: Rectangle {
        property real share: 0.5
        height: 5
        radius: 2.5
        width: (parent?.width ?? 0) * share
    }
    component Plate: Rectangle {
        x: art.inset
        y: 0
        width: stage.width - x + 26
        height: stage.height + 26
    }

    Item {
        id: stage
        anchors { left: parent.left; right: parent.right; bottom: parent.bottom }
        height: Math.max(0, art.height - art.head)

        Loader {
            anchors.fill: parent
            sourceComponent: ({
                cards: cardsArt, aurora: auroraArt, liquid: liquidArt, inir: inirArt, angel: angelArt,
                regalia: regaliaArt, zzz: zzzArt, cookie: cookieArt, editorial: editorialArt
            })[art.style] ?? materialArt
        }
    }

    Component {
        id: materialArt
        Item {
            Plate {
                radius: 24
                color: art.m.m3surfaceContainer
                Row {
                    x: 12
                    y: 12
                    spacing: 7
                    Rectangle {
                        width: 74
                        height: 34
                        radius: 17
                        color: art.m.m3primary
                        Rectangle { x: 6; y: 6; width: 22; height: 22; radius: 11; color: art.m.m3onPrimary; opacity: 0.9 }
                        Line { x: 35; anchors.verticalCenter: parent.verticalCenter; width: 27; color: art.m.m3onPrimary }
                    }
                    Rectangle { width: 34; height: 34; radius: 11; color: art.m.m3secondaryContainer }
                    Rectangle { width: 34; height: 34; radius: 17; color: art.m.m3tertiaryContainer }
                    Rectangle { width: 74; height: 34; radius: 17; color: art.m.m3secondaryContainer }
                    Rectangle { width: 74; height: 34; radius: 17; color: art.m.m3primary }
                }
                Row {
                    x: 12
                    y: 56
                    spacing: 4
                    Rectangle { width: (stage.width - art.inset) * 0.5; height: 18; radius: 7; color: art.m.m3primary }
                    Rectangle { anchors.verticalCenter: parent.verticalCenter; width: 3; height: 28; radius: 1.5; color: art.m.m3primary }
                    Rectangle { width: stage.width; height: 18; radius: 7; color: art.m.m3secondaryContainer }
                }
                Line { x: 12; y: 92; width: stage.width * 0.4; color: art.m.m3onSurfaceVariant; opacity: 0.5 }
            }
        }
    }
    Component {
        id: cardsArt
        Item {
            Rectangle {
                id: firstCard
                x: art.inset
                width: (stage.width - art.inset) * 0.56
                height: 58
                radius: 15
                color: art.m.m3surfaceContainerHighest
                Column {
                    x: 12
                    y: 13
                    width: parent.width - 24
                    spacing: 7
                    Line { share: 0.72; color: art.m.m3onSurface }
                    Rectangle { width: 34; height: 16; radius: 8; color: art.m.m3primary }
                }
            }
            Rectangle {
                x: firstCard.x + firstCard.width + 8
                width: stage.width
                height: 58
                radius: 15
                color: art.m.m3secondaryContainer
                Rectangle { x: 13; y: 14; width: 30; height: 30; radius: 10; color: art.m.m3primary; opacity: 0.8 }
            }
            Rectangle {
                x: art.inset
                y: 66
                width: stage.width
                height: stage.height
                radius: 15
                color: art.m.m3surfaceContainerHighest
                Line { x: 12; y: 14; width: stage.width * 0.36; color: art.m.m3onSurface; opacity: 0.7 }
                Line { x: 12; y: 27; width: stage.width * 0.58; color: art.m.m3onSurfaceVariant; opacity: 0.4 }
            }
        }
    }
    Component {
        id: auroraArt
        Item {
            Item {
                anchors.fill: parent
                layer.enabled: true
                layer.effect: MultiEffect { blurEnabled: true; blur: 1; blurMax: 40 }
                Rectangle { x: stage.width * 0.5; y: -stage.height * 0.16; width: stage.height * 0.95; height: width; radius: width / 2; color: art.m.m3primary }
                Rectangle { x: -stage.height * 0.1; y: stage.height * 0.42; width: stage.height * 0.7; height: width; radius: width / 2; color: art.m.m3tertiary; opacity: 0.85 }
            }
            Plate {
                y: 12
                radius: 20
                color: Qt.alpha("white", art.dark ? 0.14 : 0.4)
                border.width: 1
                border.color: Qt.alpha("white", art.dark ? 0.32 : 0.7)
                Column {
                    x: 15
                    y: 16
                    width: stage.width - art.inset - 30
                    spacing: 8
                    Line { share: 0.5; color: art.m.m3onSurface }
                    Line { share: 0.32; color: art.m.m3onSurface; opacity: 0.5 }
                    Rectangle { width: 62; height: 22; radius: 11; color: Qt.alpha("white", 0.24); border.width: 1; border.color: Qt.alpha("white", 0.38) }
                }
            }
        }
    }
    Component {
        id: liquidArt
        Item {
            id: liquidDesk
            ClippingRectangle {
                x: art.inset
                width: stage.width
                height: stage.height + 26
                radius: 18
                color: art.m.m3surfaceContainerHighest
                Image {
                    anchors.fill: parent
                    source: WallpaperListener.wallpaperUrlForScreen(art.QsWindow?.window?.screen ?? null)
                    sourceSize.width: 480
                    fillMode: Image.PreserveAspectCrop
                    asynchronous: true
                    cache: false
                }
            }
            LiquidGlass {
                x: art.inset + 14
                y: 16
                width: stage.width - x + 30
                height: Math.max(44, stage.height * 0.56)
                radius: height / 2
                screenX: x
                screenY: y
                screenWidth: liquidDesk.width
                screenHeight: liquidDesk.height
                blur: LiquidStyle.blur / 4
                bevel: LiquidStyle.bevel / 3
                depth: LiquidStyle.depth / 3
                Column {
                    x: 24
                    anchors.verticalCenter: parent.verticalCenter
                    width: parent.width - 80
                    spacing: 7
                    Line { share: 0.5; color: art.m.m3onSurface }
                    Line { share: 0.32; color: art.m.m3onSurface; opacity: 0.6 }
                }
            }
        }
    }
    Component {
        id: inirArt
        Item {
            Plate {
                radius: 3
                color: art.m.m3background
                border.width: 1
                border.color: art.m.m3outline
                Rectangle { y: 22; width: parent.width; height: 1; color: art.m.m3outlineVariant }
                Row {
                    x: 10
                    y: 8
                    spacing: 5
                    Repeater {
                        model: 3
                        Rectangle { required property int index; width: 7; height: 7; color: index === 0 ? art.m.m3primary : art.m.m3outlineVariant }
                    }
                }
                Column {
                    x: 10
                    y: 30
                    spacing: 4
                    Repeater {
                        model: ["~ shima status", "  shell   ok", "  bar     on", "  dock    on", "  blur   off"]
                        Text {
                            required property string modelData
                            required property int index
                            text: modelData
                            font.family: Appearance.font.family.monospace
                            font.pixelSize: 11
                            color: index === 0 ? art.m.m3primary : art.m.m3onSurfaceVariant
                        }
                    }
                }
            }
        }
    }
    Component {
        id: angelArt
        Item {
            Rectangle { x: art.inset + 9; y: 9; width: stage.width; height: stage.height + 26; radius: 7; color: art.gold; opacity: 0.6 }
            Plate {
                width: stage.width - x - 16
                height: stage.height - 18
                radius: 7
                color: art.m.m3surfaceContainerHigh
                Rectangle { width: parent.width * 0.62; height: 2; color: art.gold }
                Rectangle { width: 2; height: parent.height * 0.62; color: art.gold }
                Column {
                    x: 15
                    y: 17
                    width: parent.width - 30
                    spacing: 8
                    Line { share: 0.66; color: art.m.m3onSurface }
                    Line { share: 0.42; color: art.gold }
                    Line { share: 0.54; color: art.m.m3onSurfaceVariant; opacity: 0.45 }
                }
            }
        }
    }
    Component {
        id: regaliaArt
        Item {
            readonly property color ivory: "#ece3cf"
            readonly property color brass: "#b9965b"
            Plate {
                radius: 5
                color: "#1c1814"
                border.width: 1
                border.color: "#4a3e30"
                Text {
                    x: 14
                    y: 8
                    text: "R"
                    font.family: Appearance.editorial.serifFamily
                    font.pixelSize: 42
                    color: parent.parent.ivory
                }
                Column {
                    x: 60
                    y: 22
                    width: stage.width
                    spacing: 8
                    Line { share: 0.36; color: parent.parent.parent.ivory }
                    Line { share: 0.24; color: parent.parent.parent.ivory; opacity: 0.45 }
                }
                Rectangle { x: 14; y: 62; width: parent.width; height: 1; color: parent.parent.brass }
                Rectangle { x: 14; y: 74; width: 64; height: 20; radius: 3; color: "#5a1f22"; border.width: 1; border.color: parent.parent.brass }
            }
        }
    }
    Component {
        id: zzzArt
        Item {
            Plate {
                color: "#0d0d0d"
                clip: true
                Text {
                    x: 8
                    y: -6
                    text: "ZZZ"
                    font.family: "Oxanium"
                    font.pixelSize: Math.round(Math.min(96, stage.height * 0.86))
                    font.weight: Font.Black
                    font.letterSpacing: -5
                    color: "#f2f2f2"
                }
                Rectangle {
                    x: stage.width * 0.2
                    y: stage.height * 0.56
                    width: stage.width
                    height: 26
                    rotation: -5
                    color: art.m.m3primary
                    Row {
                        x: 10
                        anchors.verticalCenter: parent.verticalCenter
                        spacing: 6
                        Repeater {
                            model: 12
                            Rectangle { width: 12; height: 6; rotation: -45; color: art.m.m3onPrimary }
                        }
                    }
                }
            }
        }
    }
    Component {
        id: cookieArt
        Item {
            MaterialShape {
                implicitSize: Math.round(stage.height * 1.35)
                x: stage.width - width * 0.82
                y: stage.height * 0.02
                shape: MaterialShape.Shape.Cookie9Sided
                color: art.m.m3primary
            }
            MaterialShape {
                implicitSize: Math.round(stage.height * 0.62)
                x: art.inset
                y: stage.height * 0.12
                shape: MaterialShape.Shape.Clover4Leaf
                color: art.m.m3tertiaryContainer
            }
            MaterialShape {
                implicitSize: Math.round(stage.height * 0.5)
                x: stage.width * 0.36
                y: stage.height * 0.58
                shape: MaterialShape.Shape.Sunny
                color: art.m.m3secondary
            }
        }
    }
    Component {
        id: editorialArt
        Item {
            readonly property color ink: art.dark ? "#ece6da" : "#1f1c18"
            Plate {
                radius: 3
                color: art.dark ? "#2a2723" : "#f3eee4"
                Text {
                    id: letters
                    x: 12
                    y: -stage.height * 0.12
                    text: "Aa"
                    font.family: Appearance.editorial.serifFamily
                    font.pixelSize: Math.round(Math.min(104, stage.height * 0.94))
                    font.weight: Font.DemiBold
                    color: parent.parent.ink
                }
                Column {
                    x: letters.x + letters.width + 14
                    y: 18
                    width: stage.width
                    spacing: 7
                    Repeater {
                        model: 7
                        Rectangle {
                            required property int index
                            width: stage.width
                            height: index === 0 ? 3 : 1.5
                            color: index === 0 ? art.m.m3primary : letters.color
                            opacity: index === 0 ? 1 : 0.45
                        }
                    }
                }
            }
        }
    }
}
