/* SPDX-License-Identifier: GPL-3.0-only */
import QtQuick
import QtQuick3D
import "../theme"

// A View3D rendered at 1/pixel resolution, then blown up nearest-neighbour
// through an ordered-dither 15-bit quantiser. Children go into the 3D scene;
// `overlay` children sit on top in full-resolution 2D (for the pixel fire).
Item {
    id: stage

    property int pixel: Pyro.stagePixel
    property real levels: 32
    property alias camera: cam
    property alias view: view3d
    property alias sceneRoot: root3d
    default property alias scene: root3d.data
    property alias overlay: overlayLayer.data
    property real outlinePx: 1.0
    readonly property InkMaterial ink: InkMaterial {
        outlinePx: stage.outlinePx
        viewport: Qt.vector2d(lowres.width, lowres.height)
    }

    // Map a scene-space position to this item's full-resolution coordinates.
    function project(scenePos) {
        if (!view3d.camera || lowres.width <= 1 || lowres.height <= 1)
            return Qt.point(0, 0);
        var p = view3d.mapFrom3DScene(scenePos);
        return Qt.point(p.x * stage.pixel, p.y * stage.pixel);
    }

    Item {
        id: lowres
        width: Math.max(1, Math.ceil(stage.width / stage.pixel))
        height: Math.max(1, Math.ceil(stage.height / stage.pixel))
        visible: false
        layer.enabled: false

        View3D {
            id: view3d
            anchors.fill: parent
            renderMode: View3D.Offscreen
            environment: SceneEnvironment {
                backgroundMode: SceneEnvironment.Transparent
                antialiasingMode: SceneEnvironment.NoAA
                tonemapMode: SceneEnvironment.TonemapModeNone
            }
            camera: cam
            PerspectiveCamera {
                id: cam
                position: Qt.vector3d(0, 40, 320)
                fieldOfView: 28
                clipNear: 10
                clipFar: 4000
            }
            Node { id: root3d }
        }
    }

    ShaderEffectSource {
        id: tex
        sourceItem: lowres
        hideSource: true
        smooth: false
        mipmap: false
        live: true
        visible: false
        width: lowres.width
        height: lowres.height
    }

    ShaderEffect {
        anchors.fill: parent
        property var source: tex
        property real pixel: stage.pixel
        property real levels: stage.levels
        property vector2d size: Qt.vector2d(lowres.width * stage.pixel, lowres.height * stage.pixel)
        fragmentShader: Qt.resolvedUrl("../shaders/ps2.frag.qsb")
    }

    Item {
        id: overlayLayer
        anchors.fill: parent
    }
}
