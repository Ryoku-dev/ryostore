/* SPDX-License-Identifier: GPL-3.0-only */
pragma ComponentBehavior: Bound
import QtQuick
import "../../../ryoku"
import "../../../modules/osd"

// Ryoku modular OSD controller (`pyromaniac-osd`).
// Loaded by OsdDesignLoader when Shells.selected("osd") selects this item.
Item {
    id: root

    required property string kind
    required property var screen
    property real us: 1
    property bool shown: false
    property real value: 0
    property real maxValue: 1.5
    property bool muted: false
    property string icon: ""
    property url iconSource: ""
    property string label: ""

    readonly property string placement: "bottom"
    readonly property real reveal: osd.reveal

    implicitWidth: osd.implicitWidth
    implicitHeight: osd.implicitHeight

    RyokuAdapter {}

    PyroOsd {
        id: osd
        anchors.centerIn: parent
        kind: root.kind
        us: root.us
        shown: root.shown
        value: root.value
        maxValue: root.maxValue
        muted: root.muted
        label: root.label
    }
}
