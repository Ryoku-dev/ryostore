import QtQuick
import "../../../chroma" as C

// Ryoku OSD entry for CHROMA's OSD (upstream ChromaOsd): the accent capsule
// with the glyph block, mode label, percentage and notched track. Ryoku's OSD
// feed decides when it shows and hands the level in; Ryoku's window centres it
// on the edge `placement` names, clear of bars and docks.
//
// CHROMA's own OSD settings, read from its settings store:
// - Position (osdPosition TOP / BOTTOM) is the placement.
// - Show OSD off (showOsd false) draws nothing: reveal stays 0, so Ryoku's
//   window holds an empty, click-through surface for the flash.
// - Upstream showed the OSD on the bar's monitor only (barMonitor, AUTO = the
//   first output); the other outputs draw nothing, as upstream.
// - Duration (osdDuration) is not used: Ryoku's feed times the flash for every
//   OSD, so the card shows for Ryoku's hold.
// Upstream's card appeared and vanished with no transition; reveal is 1 or 0.
// The card and its ChromaShell are built only while Ryoku shows the OSD.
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

    readonly property string placement:
        body.item && body.item.position === "TOP" ? "top" : "bottom"
    readonly property real reveal: root.shown && body.item && body.item.wanted ? 1 : 0

    // Ryoku's level is 1.0 at 100% (boost runs to 1.5); upstream clamped to 0..100.
    readonly property int percent: Math.max(0, Math.min(100, Math.round(root.value * 100)))

    implicitWidth: Math.ceil(370 * root.us)
    implicitHeight: Math.ceil(72 * root.us)

    Loader {
        id: body
        active: root.shown
        sourceComponent: Item {
            readonly property string position: chroma.osdPosition
            readonly property bool wanted: chroma.showOsd
                && (!root.screen || root.screen.name === chroma.resolvedBarMonitor)

            C.ChromaShell {
                id: chroma
                monitor: root.screen ? root.screen.name : ""
            }

            C.ChromaOsd {
                shell: chroma
                visible: root.reveal > 0
                kind: root.kind
                value: root.percent
                muted: root.muted
                scale: root.us
                transformOrigin: Item.TopLeft
            }
        }
    }
}
