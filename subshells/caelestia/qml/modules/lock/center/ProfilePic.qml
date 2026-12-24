pragma ComponentBehavior: Bound

import QtQuick
import "../../../port/shapes"
import "../../../port/core"
import "../../../config"
import "../../../port/multimedia"
import "../../../port/core/Scheme"
import "../../../components"
import "../../../components/effects"
import "../../../utils"

Item {
    id: root

    required property int centerWidth
    readonly property color bgColour: Colours.tPalette.surfaceContainerHighest

    implicitWidth: Math.round(centerWidth * 0.7)
    implicitHeight: {
        CUtils.dependency(shape.height); // Force update when shape height changes
        return shape.pathBounds().height;
    }

    MaterialShape {
        id: shape

        anchors.centerIn: parent
        implicitSize: root.implicitWidth

        shape: MaterialShape.ClamShell
        color: Qt.alpha(root.bgColour, 1)
        opacity: root.bgColour.a
        layer.enabled: true
    }

    MaterialIcon {
        anchors.centerIn: parent

        text: "person"
        color: Colours.palette.onSurfaceVariant
        fontStyle: Tokens.font.icon.size(root.centerWidth / 4).build()
        visible: !pfp.ready
    }

    Visual {
        id: pfp

        anchors.fill: shape
        source: `${Paths.home}/.face`
        playing: true

        layer.enabled: true
        layer.effect: Mask {
            maskSource: shape
        }
    }
}
