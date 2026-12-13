import QtQuick
import QtQuick.Layouts
import "widgets"

// CHROMA's widget frame (upstream desktop/WidgetFrame.qml): the plate, the
// accent rail and the widget inside it. Changed for Ryoku:
// - Ryoku's desktop host draws edit mode (selection frame, title, drag, resize,
//   lock, remove), so upstream's edit-mode border and type badge are gone and
//   `editMode`/`selected` with them.
// - `ryokuStyle`: the Ryoku slot's backing is the plate, so the frame draws no
//   plate, border or rail and keeps CHROMA's content inset.
// - Only the widget the frame hosts is loaded (one Ryoku widget per type).
Rectangle {
    id: frame

    required property var shell
    required property var widgetData

    property bool ryokuStyle: false

    readonly property string surfaceMode:
        String(widgetData.settings && widgetData.settings.surface
            ? widgetData.settings.surface
            : (widgetData.type === "clock" ? "TRANSPARENT" : "SOLID")).toUpperCase()
    readonly property bool transparentSurface: surfaceMode === "TRANSPARENT"
    readonly property bool translucentSurface: surfaceMode === "TRANSLUCENT"
    readonly property bool plateless: transparentSurface || ryokuStyle
    readonly property bool roundedGeometry: shell.panelRadius > 4
    readonly property int railInset:
        roundedGeometry ? Math.max(10, Math.round(shell.panelRadius * 0.72)) : 0
    readonly property int contentInset:
        transparentSurface ? 4 : Math.max(14, shell.panelPadding - 2)

    color:
        plateless
            ? "transparent"
            : translucentSurface
                ? Qt.rgba(shell.surface.r, shell.surface.g, shell.surface.b, 0.76)
                : shell.surface

    border.width: plateless ? 0 : shell.borderWidth
    border.color: shell.border
    radius: plateless ? 0 : shell.panelRadius
    clip: true

    Rectangle {
        id: accentRail
        visible: !frame.plateless
        x: frame.railInset
        y: frame.roundedGeometry ? 4 : 0
        width: Math.max(0, parent.width - frame.railInset * 2)
        height: 4
        color: shell.uiPalette[
            Math.abs(frame.widgetData.id.length + frame.widgetData.type.length)
            % shell.uiPalette.length
        ]
        radius: frame.roundedGeometry ? 2 : 0
        antialiasing: frame.roundedGeometry
    }

    Loader {
        anchors {
            fill: parent
            margins: frame.contentInset
            topMargin:
                frame.plateless
                    ? frame.contentInset
                    : Math.max(
                        frame.contentInset,
                        frame.roundedGeometry
                            ? frame.railInset + 2
                            : shell.panelPadding + 2
                    )
        }
        sourceComponent:
            frame.widgetData.type === "music" ? musicComponent
            : frame.widgetData.type === "system" ? systemComponent
            : frame.widgetData.type === "cava" ? cavaComponent
            : clockComponent
    }

    Component {
        id: clockComponent
        ClockWidget { shell: frame.shell; widgetData: frame.widgetData }
    }
    Component {
        id: musicComponent
        MusicWidget { shell: frame.shell; widgetData: frame.widgetData }
    }
    Component {
        id: systemComponent
        SystemWidget { shell: frame.shell; widgetData: frame.widgetData }
    }
    Component {
        id: cavaComponent
        CavaWidget { shell: frame.shell; widgetData: frame.widgetData }
    }
}
