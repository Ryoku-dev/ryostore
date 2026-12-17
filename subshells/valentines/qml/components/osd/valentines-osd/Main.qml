/* SPDX-License-Identifier: GPL-3.0-only */
import QtQuick
import "../../../ryoku"
import "../../../modules/osd"

Item {
    id: root
    property string kind: "volume"
    property var screen: null
    property real us: 1
    property bool shown: false
    property real value: 0
    property real maxValue: 1
    property bool muted: false
    property string icon: ""
    property url iconSource: ""
    property string label: ""

    readonly property string placement: "bottom"
    implicitWidth: Math.ceil(capsule.implicitWidth * root.us)
    implicitHeight: Math.ceil(capsule.implicitHeight * root.us)

    RyokuAdapter {}

    OsdCapsule {
        id: capsule
        targetScreen: root.screen
        scale: root.us
        transformOrigin: Item.TopLeft
        kind: root.kind
        value: root.maxValue > 0 ? root.value / root.maxValue : root.value
        muted: root.muted
        label: root.label
        shown: root.shown
    }
}
