pragma ComponentBehavior: Bound
import QtQuick
import "../../../chroma" as C
import "../../../chroma/desktop" as D
import "../../../chroma/desktop/WidgetSettings.js" as WidgetSettings

// One CHROMA desktop widget (clock, music, system, CAVA) in Ryoku's desktop
// widget host. Upstream's DesktopWidgets/WidgetStore placed the widgets in
// their own layer windows with their own edit mode; Ryoku's host places,
// drags, resizes, snaps, locks and removes them (Stage editor, widget menu),
// and loads this only while <prefix>Enabled is on for the output. The widget
// is upstream's WidgetFrame with its widget, drawn from a ChromaShell (palette,
// style tokens, settings, player, clock, spectrum). Its per-widget settings
// (font, text scale, surface, width, height, the type's toggles) are the
// widget's <prefix>Opts, edited in options/Options.qml.
Item {
    id: face

    property string faceId: "clock"
    property string kind: "face"
    property string prefix: "chromaClock"
    property var screen: null
    property real hostX: 0
    property real hostY: 0
    property real scaleCfg: 1
    property real radiusCfg: -1
    property string sizeCfg: "default"
    property string inkColorA: ""
    property bool ryokuStyle: false
    property var optionOverrides: ({})

    readonly property var widgetData: WidgetSettings.record(face.faceId, face.optionOverrides)
    readonly property string type: face.widgetData.type
    readonly property real effectiveScale: face.scaleCfg > 0 ? face.scaleCfg : 1
    // Ryoku fades a slot out by hiding it; nothing the widget feeds runs then.
    readonly property bool live: face.visible

    implicitWidth: face.widgetData.width * face.effectiveScale
    implicitHeight: face.widgetData.height * face.effectiveScale
    width: implicitWidth
    height: implicitHeight

    C.ChromaShell {
        id: chroma
        monitor: face.screen ? face.screen.name : ""
        // Upstream's 1 s clock also advanced the player position, so the
        // music widget's time and progress keep the clock while it plays.
        clockWanted: face.live
            && (face.type === "clock" || (face.type === "music" && chroma.mediaPlaying))
        spectrumWanted: face.live && face.type === "cava"
        systemStats: face.type === "system" ? stats : null
    }

    D.SystemStats {
        id: stats
        enabled: face.live && face.type === "system"
    }

    D.WidgetLook {
        id: look
        shell: chroma
        ryokuStyle: face.ryokuStyle
        inkColorA: face.inkColorA
        radiusCfg: face.radiusCfg
    }

    D.WidgetFrame {
        width: face.widgetData.width
        height: face.widgetData.height
        scale: face.effectiveScale
        transformOrigin: Item.TopLeft
        shell: look
        widgetData: face.widgetData
        ryokuStyle: face.ryokuStyle
    }
}
