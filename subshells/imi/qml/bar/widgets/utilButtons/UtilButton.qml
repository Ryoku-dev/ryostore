import QtQuick
import shell.barkit as HyperionShape
import QtQuick.Layouts
import "../../../shared/common"
import "../../../shared/common/widgets"
import "../../../shared/common/models"
import "../../../shared/common/functions"

Item {
    id: root
    signal clicked(event: var)
    property bool vertical: false
    property alias iconText: symbol.text
    property bool isActive: false
    property bool forceHovered: false
    property var altAction: null

    readonly property real baseSize: (vertical ? Appearance.sizes.verticalBarWidth : Appearance.sizes.baseBarHeight) - 14
    implicitWidth: vertical ? baseSize : (hovered ? baseSize + 28 : baseSize)
    implicitHeight: vertical ? (hovered ? baseSize + 28 : baseSize) : baseSize

    property bool hovered: mouseArea.containsMouse || forceHovered

    readonly property int animDuration: Math.round(120 * Appearance.animMultiplier)

    Behavior on implicitWidth {
        animation: Appearance.animation.barResize.numberAnimation.createObject(this)
    }

    Behavior on implicitHeight {
        animation: Appearance.animation.barResize.numberAnimation.createObject(this)
    }

    BarWidgetPalette {
        id: widgetPalette
        colorMode: Config.options.bar.utilButtons.colorMode
    }

    HyperionShape.StyleRect {
        anchors.fill: parent
        radius: Appearance.rounding.full
        color: root.hovered ? widgetPalette.colBackgroundVariant : ColorUtils.transparentize(widgetPalette.colOnBackground, 0.88)

        Behavior on color {
            ColorAnimation { duration: root.animDuration }
        }
        Behavior on opacity {
            NumberAnimation { duration: root.animDuration }
        }

        MaterialSymbol {
            id: symbol
            anchors.centerIn: parent
            iconSize: Appearance.font.pixelSize.large
            color: root.hovered ? widgetPalette.colOnBackgroundVariant : widgetPalette.colOnBackground

            Behavior on color {
                ColorAnimation { duration: root.animDuration }
            }
        }
    }

    MouseArea {
        id: mouseArea
        anchors.fill: parent
        hoverEnabled: true
        cursorShape: Qt.PointingHandCursor
        acceptedButtons: Qt.LeftButton | (root.altAction ? Qt.RightButton : Qt.NoButton)
        onClicked: (e) => {
            if (e.button === Qt.RightButton) {
                if (root.altAction) root.altAction();
                return;
            }
            root.clicked(e);
        }
    }
}