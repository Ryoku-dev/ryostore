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

// The Island's designs as themselves: each one alive in a small Island on a strip of the person's own wallpaper, its name
// under it, as any picture of a choice here. A press wears it; what it shows is said when its card is asked. The faces are the
// shell's own (bar/island/designs/<id>/Face.qml), never a drawing of them.
Item {
    id: root
    property var choices: []
    property var current
    property bool compact: false
    signal picked(var value)

    readonly property real gap: PrismTheme.dp(12)
    readonly property int columns: root.compact ? 2 : Math.max(2, Math.min(4, Math.floor((root.width + root.gap) / (PrismTheme.dp(208) + root.gap))))
    // The worn one's ring stands off its picture, inside the room these are given.
    readonly property real ring: PrismTheme.dp(4)
    readonly property real cardWidth: Math.floor((root.width - 2 * root.ring - (root.columns - 1) * root.gap) / root.columns)
    readonly property real sceneHeight: PrismTheme.dp(root.compact ? 52 : 62)
    readonly property real cardHeight: root.sceneHeight + PrismTheme.dp(8) + Math.ceil(nameMetrics.height)
    FontMetrics { id: nameMetrics; font.family: PrismTheme.fontMain; font.pixelSize: PrismTheme.small }
    readonly property url wallpaper: Wallpapers.stillUrlFor(String(Wallpapers.effectiveWallpaperPath ?? ""))
    function step(from: int, by: int): void {
        const to = from + by
        if (to >= 0 && to < root.choices.length) cards.itemAt(to)?.forceActiveFocus()
    }
    implicitHeight: 2 * root.ring + Math.max(0, Math.ceil(root.choices.length / root.columns) * (root.cardHeight + root.gap) - root.gap)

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
            x: root.ring + (card.index % root.columns) * (root.cardWidth + root.gap)
            y: root.ring + Math.floor(card.index / root.columns) * (root.cardHeight + root.gap)
            width: root.cardWidth
            height: root.cardHeight
            readonly property bool awake: press.containsMouse || card.activeFocus
            function pick(): void { if (!card.chosen) root.picked(card.modelData.value) }
            activeFocusOnTab: true
            Accessible.role: Accessible.RadioButton
            Accessible.name: Translation.tr(card.modelData.label)
            Accessible.description: Translation.tr(String(card.modelData.detail ?? ""))
            Accessible.checked: card.chosen
            Accessible.onPressAction: card.pick()
            Keys.onReturnPressed: card.pick()
            Keys.onSpacePressed: card.pick()
            Keys.onLeftPressed: root.step(card.index, -1)
            Keys.onRightPressed: root.step(card.index, 1)
            Keys.onUpPressed: root.step(card.index, -root.columns)
            Keys.onDownPressed: root.step(card.index, root.columns)

            ClippingRectangle {
                id: strip
                width: parent.width
                height: root.sceneHeight
                radius: PrismTheme.dp(12)
                color: PrismTheme.night
                Item {
                    id: screen
                    anchors.fill: parent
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
                        anchors.verticalCenter: parent.verticalCenter
                        readonly property real fit: Math.max(0, Math.min(1, (body.width - PrismTheme.dp(6)) / Math.max(1, body.want)))
                        width: Math.min(screen.width - PrismTheme.dp(16), body.want)
                        height: sample.compactHeight
                        radius: height / 2
                        color: IrisStyle.bodySurface
                        clip: true
                        Behavior on width { NumberAnimation { duration: PrismTheme.ms(260); easing.type: Easing.OutCubic } }
                        Loader {
                            id: face
                            anchors.centerIn: parent
                            width: Math.max(body.width, body.want)
                            height: body.height
                            scale: body.fit
                            asynchronous: true
                            sourceComponent: card.modelData.value === "halo" ? haloFace
                                : Qt.createComponent(Qt.resolvedUrl("../../bar/island/designs/" + card.modelData.value + "/Face.qml"), Component.Asynchronous)
                            onLoaded: if (item && item.island !== undefined) item.island = sample
                            // A card torn down while its face still compiles keeps the Loader alive a moment in a dead
                            // context, and Qt creates the face there ("invalid context"): let go while it still lives.
                            Component.onDestruction: face.active = false
                        }
                    }
                }
            }
            // Worn, the ring stands off the picture, as any picked picture's does here.
            Rectangle {
                visible: card.chosen || card.activeFocus
                anchors.fill: strip
                anchors.margins: -PrismTheme.dp(3)
                radius: strip.radius + PrismTheme.dp(3)
                color: "transparent"
                border.width: PrismTheme.dp(2)
                border.color: card.activeFocus && !card.chosen ? PrismTheme.ink : PrismTheme.accent
            }
            PrismText {
                y: root.sceneHeight + PrismTheme.dp(8)
                width: card.width
                horizontalAlignment: Text.AlignHCenter
                text: Translation.tr(card.modelData.label)
                font.pixelSize: PrismTheme.small
                font.weight: card.chosen ? Font.DemiBold : Font.Medium
                color: card.chosen || card.awake ? PrismTheme.ink : PrismTheme.ink2
                elide: Text.ElideRight
            }
            PrismHint {
                say: Translation.tr(String(card.modelData.detail ?? ""))
                extraVisibleCondition: press.containsMouse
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
