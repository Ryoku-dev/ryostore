pragma ComponentBehavior: Bound
import QtQuick
import shell.services as Ryoku
import inir.modules.common as Common

// One desktop widget kind for the whole vendored iRiS roster. It is the slot
// content Ryoku's WidgetSlot measures and frames, so the slot's colour push and
// backing land on exactly this item.
//
//   kind "face": a hidden IrisFaceProvider builds the real inir widget as a
//                data source and only its own irisFace is rendered here.
//   kind "canvas": a visible IrisCanvasProvider renders the whole upstream
//                  widget at the origin.
//
// Style is per widget (widgets.json <prefix>Style, "ryoku" unless the reader
// picked the original), never the global iris.appearance.frontend: the original
// draws upstream, including the faces' own glass; "ryoku" lets the slot's
// backing, the design's corner and the host's ink and accent roles stand in for
// the face's plate and private colours. Colour modes ride the slot's inkColorA:
// Fixed pins ink+accent, Gradient is masked by the slot.
Item {
    id: adapter

    property string faceId: "clock"
    property string prefix: "irisClock"
    property string kind: "face"          // "face" | "canvas"
    property var screen: null
    property real hostX: 0
    property real hostY: 0
    property real scaleCfg: 1
    property string sizeCfg: ""
    property string inkColorA: ""
    property bool ryokuStyle: true
    property real radiusCfg: -1
    property var optionOverrides: ({})

    readonly property bool _fixed: adapter.inkColorA.length > 0
    readonly property color _ink: adapter._fixed ? adapter.inkColorA
        : adapter.ryokuStyle ? Ryoku.Theme.onSurface : "transparent"
    readonly property color _accent: adapter._fixed ? adapter.inkColorA
        : adapter.ryokuStyle ? Ryoku.Theme.primary : "transparent"
    // The corner the slot's backing draws for this design; an original subshell design keeps the face's own.
    readonly property real _radius: adapter.radiusCfg >= 0 ? adapter.radiusCfg
        : adapter.ryokuStyle ? Ryoku.Theme.designRadius(-1, Ryoku.Theme.cornerRadius(Ryoku.Theme.cuts.mid, adapter.width, adapter.height))
        : -1

    readonly property int _screenW: adapter.screen ? adapter.screen.width : 1920
    readonly property int _screenH: adapter.screen ? adapter.screen.height : 1080
    readonly property string _outputName: adapter.screen ? adapter.screen.name : ""

    implicitWidth: adapter.kind === "canvas"
        ? (canvasLoader.item ? canvasLoader.item.implicitWidth : 240)
        : (faceProv.item && faceProv.item.widget ? faceProv.item.widget.irisFaceWidth : 170)
    implicitHeight: adapter.kind === "canvas"
        ? (canvasLoader.item ? canvasLoader.item.implicitHeight : 160)
        : (faceProv.item && faceProv.item.widget ? faceProv.item.widget.irisFaceHeight : 170)

    // Face path
    Loader {
        id: faceProv
        active: Common.Directories.ready && adapter.kind === "face"
        sourceComponent: IrisFaceProvider {
            faceId: adapter.faceId
            screenW: adapter._screenW
            screenH: adapter._screenH
            outputName: adapter._outputName
            hostX: adapter.hostX
            hostY: adapter.hostY
            ryokuStyle: adapter.ryokuStyle
            inkOverride: adapter._ink
            accentOverride: adapter._accent
            sizeOverride: adapter.sizeCfg
            scaleOverride: adapter.scaleCfg
            radiusOverride: adapter._radius
            optionOverrides: adapter.optionOverrides
        }
    }
    Loader {
        id: face
        anchors.fill: parent
        active: Common.Directories.ready && adapter.kind === "face" && faceProv.item !== null && faceProv.item.widget !== null
        sourceComponent: (faceProv.item && faceProv.item.widget) ? faceProv.item.widget.irisFace : null
    }
    // The Ryoku skin hollows the face's own plate so the slot backing shows.
    Binding {
        target: face.item
        property: "ryokuBare"
        value: adapter.ryokuStyle
        when: face.item !== null
    }

    // Canvas path
    Loader {
        id: canvasLoader
        anchors.fill: parent
        active: Common.Directories.ready && adapter.kind === "canvas"
        sourceComponent: IrisCanvasProvider {
            faceId: adapter.faceId
            screenW: adapter._screenW
            screenH: adapter._screenH
            outputName: adapter._outputName
            hostX: adapter.hostX
            hostY: adapter.hostY
            ryokuStyle: adapter.ryokuStyle
            inkOverride: adapter._ink
            accentOverride: adapter._accent
            scaleOverride: adapter.scaleCfg
            radiusOverride: adapter._radius
            slotRadius: Math.max(0, adapter._radius)
            optionOverrides: adapter.optionOverrides
        }
    }
}
