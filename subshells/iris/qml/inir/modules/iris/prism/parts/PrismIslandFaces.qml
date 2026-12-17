pragma ComponentBehavior: Bound
import QtQuick
import Quickshell.Widgets
import inir
import inir.services
import inir.modules.common
import inir.modules.iris.style
import inir.modules.iris.components
import inir.modules.iris.prism.core
import inir.modules.iris.prism.model
import inir.modules.iris.prism.controls

// The Island's designs as themselves: each one alive in a small Island hanging from a strip of the person's own
// wallpaper, its name and what it shows over it. The worn one stands on Prism's solid card; a press wears it. The faces are the shell's own (bar/island/designs/<id>/Face.qml), never a drawing of them.
Item {
    id: root
    property var choices: []
    property var current
    property bool compact: false
    signal picked(var value)

    readonly property real gap: PrismTheme.dp(10)
    readonly property int columns: root.width >= PrismTheme.dp(600) ? 3 : 2
    readonly property real cardWidth: Math.floor((root.width - (root.columns - 1) * root.gap) / root.columns)
    property int lines: 2
    readonly property real head: PrismTheme.dp(46) + Math.ceil(detailMetrics.height * root.lines)
    readonly property real cardHeight: root.head + PrismTheme.dp(root.compact ? 54 : 84)
    FontMetrics { id: detailMetrics; font.family: PrismTheme.fontMain; font.pixelSize: PrismTheme.caption }
    readonly property url wallpaper: Wallpapers.stillUrlFor(String(Wallpapers.effectiveWallpaperPath ?? ""))
    function step(from: int, by: int): void {
        const to = from + by
        if (to >= 0 && to < root.choices.length) cards.itemAt(to)?.forceActiveFocus()
    }
    implicitHeight: Math.max(0, Math.ceil(root.choices.length / root.columns) * (root.cardHeight + root.gap) - root.gap)

    // What a face reads of the Island, at a card's size.
    QtObject {
        id: sample
        readonly property real compactHeight: PrismTheme.dp(34)
        readonly property real faceRoom: Math.max(0, root.cardWidth - PrismTheme.dp(52))
        readonly property color clockAccent: IrisStyle.clockAccent
        readonly property real figureSize: IrisStyle.typeHeadline
        readonly property bool nothingLook: IrisStyle.nothingAt("island")
        readonly property bool zoned: false
        readonly property bool vertical: false
    }
    // Halo is the Island's own clock, drawn inline by the bar: here the same clock.
    Component {
        id: haloFace
        Item {
            readonly property real contentWidth: haloClock.implicitWidth + PrismTheme.dp(22)
            IrisClock {
                id: haloClock
                anchors.centerIn: parent
                family: IrisStyle.figureFace(pixelSize)
                minorFamily: family
                pixelSize: IrisStyle.typeHeadline
                separatorColor: IrisStyle.clockAccent
            }
        }
    }

    Repeater {
        id: cards
        model: root.choices
        delegate: Item {
            id: card
            required property var modelData
            required property int index
            readonly property bool chosen: PrismModel.same(card.modelData.value, root.current)
            x: (card.index % root.columns) * (root.cardWidth + root.gap)
            y: Math.floor(card.index / root.columns) * (root.cardHeight + root.gap)
            width: root.cardWidth
            height: root.cardHeight
            readonly property bool awake: card.chosen || press.containsMouse || card.activeFocus
            readonly property color ink: IrisStyle.onMedia
            function pick(): void { if (!card.chosen) root.picked(card.modelData.value) }
            activeFocusOnTab: true
            Accessible.role: Accessible.RadioButton
            Accessible.name: Translation.tr(card.modelData.label)
            Accessible.checked: card.chosen
            Accessible.onPressAction: card.pick()
            Keys.onReturnPressed: card.pick()
            Keys.onSpacePressed: card.pick()
            Keys.onLeftPressed: root.step(card.index, -1)
            Keys.onRightPressed: root.step(card.index, 1)
            Keys.onUpPressed: root.step(card.index, -root.columns)
            Keys.onDownPressed: root.step(card.index, root.columns)

            // A strip of the person's screen running off the card, the Island hanging from its top edge as it does on
            // theirs.
            ClippingRectangle {
                anchors.fill: parent
                radius: PrismTheme.dp(18)
                color: PrismTheme.step(IrisStyle.posterGround, IrisStyle.onMedia, press.pressed ? 0.09 : press.containsMouse ? 0.045 : 0)
                Behavior on color { ColorAnimation { duration: PrismTheme.ms(160); easing.type: Easing.OutCubic } }
                Item {
                    id: screen
                    y: root.head
                    width: parent.width
                    height: parent.height - y
                    Image {
                        id: backdrop
                        anchors.fill: parent
                        source: root.wallpaper
                        sourceSize.width: PrismTheme.dp(360)
                        fillMode: Image.PreserveAspectCrop
                        asynchronous: true
                        cache: true
                    }
                    // The wallpaper settles under the Island so its face reads as it does on a bright desktop.
                    Rectangle {
                        anchors.fill: parent
                        visible: backdrop.status === Image.Ready
                        gradient: Gradient {
                            GradientStop { position: 0; color: Qt.alpha(PrismTheme.night, 0.5) }
                            GradientStop { position: 1; color: Qt.alpha(PrismTheme.night, 0.15) }
                        }
                    }
                    Rectangle {
                        id: body
                        readonly property real want: (face.item?.contentWidth ?? PrismTheme.dp(110)) + PrismTheme.dp(24)
                        anchors.horizontalCenter: parent.horizontalCenter
                        y: PrismTheme.dp(9)
                        readonly property real fit: root.compact ? Math.max(0, Math.min(1, (body.width - PrismTheme.dp(6)) / Math.max(1, body.want))) : 1
                        width: Math.min(screen.width - PrismTheme.dp(16), body.want)
                        height: sample.compactHeight
                        radius: height / 2
                        color: IrisStyle.bodySurface
                        clip: true
                        Behavior on width { NumberAnimation { duration: PrismTheme.ms(260); easing.type: Easing.OutCubic } }
                        Loader {
                            id: face
                            anchors.centerIn: parent
                            width: root.compact ? Math.max(body.width, body.want) : body.width
                            height: body.height
                            scale: body.fit
                            asynchronous: true
                            sourceComponent: card.modelData.value === "halo" ? haloFace : null
                            source: card.modelData.value === "halo" ? "" : Qt.resolvedUrl("../../bar/island/designs/" + card.modelData.value + "/Face.qml")
                            onLoaded: if (item && item.island !== undefined) item.island = sample
                            // A card torn down while its face still compiles keeps the Loader alive a moment in a dead
                            // context, and Qt creates the face there ("invalid context"): let go while it still lives.
                            Component.onDestruction: face.active = false
                        }
                    }
                }
            }
            Rectangle {
                visible: card.activeFocus
                anchors.fill: parent
                radius: PrismTheme.dp(18)
                color: "transparent"
                border.width: PrismTheme.dp(2)
                border.color: PrismTheme.accent
            }
            PrismText {
                id: label
                x: PrismTheme.dp(14)
                y: PrismTheme.dp(11)
                width: card.width - 2 * x - (tick.visible ? PrismTheme.dp(22) : 0)
                text: Translation.tr(card.modelData.label)
                font.pixelSize: PrismTheme.row
                font.weight: Font.DemiBold
                color: card.ink
            }
            PrismGlyph {
                id: tick
                visible: card.chosen
                x: card.width - width - PrismTheme.dp(12)
                anchors.verticalCenter: label.verticalCenter
                text: "check"
                iconSize: PrismTheme.dp(17)
                color: IrisStyle.accentOnMedia
            }
            PrismText {
                anchors.top: label.bottom
                anchors.topMargin: PrismTheme.dp(2)
                x: label.x
                width: card.width - 2 * x
                text: Translation.tr(String(card.modelData.detail ?? ""))
                color: IrisStyle.onMediaSecondary
                font.pixelSize: PrismTheme.caption
                wrapMode: Text.WordWrap
                maximumLineCount: 3
                elide: Text.ElideRight
                onLineCountChanged: root.lines = Math.max(root.lines, lineCount)
            }
            MouseArea {
                id: press
                anchors.fill: parent
                hoverEnabled: true
                cursorShape: Qt.PointingHandCursor
                onClicked: card.pick()
            }
        }
    }
}
