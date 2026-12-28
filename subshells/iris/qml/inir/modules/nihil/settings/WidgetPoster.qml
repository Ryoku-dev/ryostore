import QtQuick
import Quickshell.Widgets
import inir.services
import inir.modules.common.widgets
import inir.modules.nihil.style

MouseArea {
    id: root

    property string title: ""
    property string glyph: "widgets"
    property string picture: ""
    property bool on: false
    property bool wide: false
    readonly property bool awake: root.wide || root.on || root.containsMouse || root.activeFocus || keys.containsMouse || keys.activeFocus
    readonly property int pad: NihilStyle.s(root.wide ? 20 : 14)
    signal toggled()

    implicitHeight: NihilStyle.s(root.wide ? 216 : 164)
    hoverEnabled: !root.wide
    cursorShape: root.wide ? Qt.ArrowCursor : Qt.PointingHandCursor
    activeFocusOnTab: activeFocus || !root.wide
    Keys.onReturnPressed: root.clicked(null)
    Keys.onSpacePressed: root.clicked(null)
    Accessible.role: Accessible.Button
    Accessible.name: root.title
    Accessible.description: root.on ? Translation.tr("On the desktop") : ""

    Rectangle {
        anchors.fill: parent
        radius: NihilStyle.radiusCard
        color: root.pressed ? "#1a1a20" : root.containsMouse ? "#101014" : "#050507"
        border.width: 1
        border.color: NihilStyle.border
        Behavior on color { ColorAnimation { duration: NihilStyle.durationShort } }
    }
    ClippingRectangle {
        anchors.fill: parent
        anchors.margins: 1
        radius: NihilStyle.radiusCard - 1
        color: "transparent"

        Item {
            id: art
            anchors.fill: parent

            ClippingRectangle {
                id: stage
                visible: shot.status === Image.Ready
                readonly property real head: NihilStyle.s(root.wide ? 58 : 46)
                anchors.fill: parent
                color: NihilStyle.inset
                NWallpaperPreview { anchors.fill: parent }
                PosterShade { id: shade; anchors.fill: parent }
                Image {
                    id: shot
                    readonly property real ratio: implicitHeight > 0 ? implicitWidth / implicitHeight : 1
                    readonly property real room: stage.height - stage.head - NihilStyle.s(14)
                    width: Math.round(Math.min(stage.width - NihilStyle.s(24), shot.room * shot.ratio))
                    height: Math.round(width / shot.ratio)
                    x: Math.round((stage.width - width) / 2)
                    y: stage.head + Math.round((stage.height - stage.head - NihilStyle.s(12) - height) / 2)
                    source: root.picture
                    asynchronous: true
                    mipmap: true
                    retainWhileLoading: true
                }
            }
            Loader {
                anchors.fill: parent
                active: !stage.visible
                sourceComponent: NLight {
                    glyph: root.glyph
                    centre: Qt.point(root.wide ? 0.78 : 0.5, 0.64)
                    reach: root.wide ? 0.8 : 0.62
                    awake: root.awake
                }
            }
        }
    }
    NText {
        x: root.pad
        anchors.verticalCenter: keys.verticalCenter
        width: (root.wide ? root.width - root.pad : keys.x - NihilStyle.s(6)) - x
        text: root.title
        color: shade.words
        elide: Text.ElideRight
        font.pixelSize: root.wide ? NihilStyle.s(20) : NihilStyle.textSmall
        font.weight: Font.DemiBold
    }
    NButton {
        id: keys
        visible: !root.wide
        x: root.width - width - NihilStyle.s(root.wide ? 16 : 10)
        y: NihilStyle.s(root.wide ? 14 : 10)
        width: NihilStyle.s(30)
        height: width
        icon: root.on ? "check" : "add"
        iconSize: NihilStyle.s(16)
        tone: "transparent"
        hoverBorder: "transparent"
        highlighted: root.on
        ink: shade.words
        Accessible.name: Translation.tr("On the desktop") + ", " + root.title
        Accessible.checkable: true
        Accessible.checked: root.on
        onClicked: root.toggled()
    }
    NFocusRing { gap: 0; round: NihilStyle.radiusCard }
}
