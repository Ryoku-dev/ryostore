pragma ComponentBehavior: Bound

import QtQuick
import shell.barkit as PlatformShape
import QtQuick.Effects
import inir.modules.common.functions
import inir.modules.iris.style

Item {
    id: root
    property string source: ""
    property real radius: 0
    property real strength: 0.62
    readonly property bool masked: root.radius > 0 && !skin.active

    readonly property real overscan: 48

    // A Design may lay the cover its own way (AIRISU: the record's lacquer); the cover and where it sits stay the owner's.
    IrisSkin { id: skin; part: "mediaBackdrop"; host: root }

    IrisImage {
        id: cover
        anchors.fill: parent
        anchors.margins: -root.overscan
        source: skin.active ? "" : root.source
        // A blurred cover needs few pixels.
        decodeWidth: 160 / cover.pixelRatio
        decodeHeight: 160 / cover.pixelRatio
        // Its own texture: a mipmapped cover of the same size elsewhere shared it and flipped its filtering.
        cache: false
        // An effect samples this texture without mipmaps.
        mipmap: false
        visible: false
    }
    PlatformShape.StyleRect {
        id: composed
        anchors.fill: parent
        visible: !skin.active
        radius: root.radius
        clipContent: root.masked
        MultiEffect {
            anchors.fill: parent
            anchors.margins: -root.overscan
            source: cover
            autoPaddingEnabled: false
            blurEnabled: true
            blur: 1
            blurMax: 64
            opacity: root.strength
            visible: cover.painted
        }
        Rectangle {
            anchors.fill: parent
            gradient: Gradient {
                GradientStop { position: 0; color: IrisStyle.artVeil }
                GradientStop { position: 1; color: IrisStyle.artVeilHeavy }
            }
        }
    }
}
