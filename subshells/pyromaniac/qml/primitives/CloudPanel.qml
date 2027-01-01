/* SPDX-License-Identifier: GPL-3.0-only */
import QtQuick
import QtQuick.Shapes
import "../theme"
import "Facets.js" as Facets

// A low-poly smoke cloud cut from char mesh: faceted billowing outline, 3 px
// ink stroke, a hard ink shadow, and the flat-shaded mesh as its fill. The
// lobes breathe at the pixel frame rate while `breathing` is on.
Item {
    id: cloud

    property real seed: 4
    property int lobes: 7
    property real depth: 34
    property bool breathing: true
    property point lightAt: Qt.point(0, height / 2)
    property real heat: 0.5
    property real shadow: 10
    default property alias content: inner.data

    property real _t: 0
    readonly property var _pts: Facets.cloud(width, height, seed, _t, lobes, depth)

    Timer {
        interval: Pyro.pixelFrameMs * 2
        repeat: true
        running: cloud.breathing && cloud.visible && !Pyro.reducedMotion
        onTriggered: cloud._t += interval / 1000
    }

    CharMesh {
        id: meshFill
        width: cloud.width + cloud.depth * 4
        height: cloud.height + cloud.depth * 4
        visible: false
        cellSize: 58
        seed: cloud.seed
        lightAt: Qt.point(cloud.lightAt.x + cloud.depth * 2, cloud.lightAt.y + cloud.depth * 2)
        lightReach: Math.max(width, height) * 0.85
        heat: cloud.heat
        layer.enabled: true
    }

    Shape {
        x: cloud.shadow; y: cloud.shadow
        width: cloud.width; height: cloud.height
        preferredRendererType: Shape.GeometryRenderer
        ShapePath {
            fillColor: Pyro.ink
            strokeColor: "transparent"
            PathPolyline { path: cloud._pts }
        }
    }

    Shape {
        width: cloud.width; height: cloud.height
        preferredRendererType: Shape.GeometryRenderer
        ShapePath {
            fillItem: meshFill
            fillTransform: PlanarTransform.fromTranslate(-cloud.depth * 2, -cloud.depth * 2)
            strokeColor: Pyro.ink
            strokeWidth: Pyro.stroke
            joinStyle: ShapePath.MiterJoin
            PathPolyline { path: cloud._pts }
        }
    }

    Item {
        id: inner
        anchors.fill: parent
    }
}
