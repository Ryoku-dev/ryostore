import QtQuick
import shell.barkit as Kit
import shell.services as Ryoku
import Ryoku.Ui.Singletons as Ui

// A stepped slider of the CHROMA widget options (upstream's SettingsStepper:
// minimum, maximum, step, suffix). It reports the value while dragging and
// once on release; the page writes on release.
Item {
    id: slider

    property string label: ""
    property real from: 0
    property real to: 100
    property real step: 1
    property real value: 0
    property string suffix: ""
    signal released(real value)

    width: parent ? parent.width : 0
    implicitHeight: 34

    property real live: slider.value
    property bool dragging: false
    onValueChanged: if (!slider.dragging) slider.live = slider.value

    readonly property color ink: Ryoku.Theme.onSurface
    readonly property real frac: slider.to > slider.from
        ? Math.max(0, Math.min(1, (slider.live - slider.from) / (slider.to - slider.from))) : 0

    function at(x) {
        const fraction = Math.max(0, Math.min(1, x / Math.max(1, track.width)));
        const raw = slider.from + fraction * (slider.to - slider.from);
        return Math.max(slider.from, Math.min(slider.to,
            slider.from + Math.round((raw - slider.from) / slider.step) * slider.step));
    }

    Text {
        id: name
        anchors {
            left: parent.left
            leftMargin: 9
            verticalCenter: parent.verticalCenter
        }
        width: Math.min(implicitWidth, slider.width * 0.36)
        text: Ui.I18n.tr(slider.label)
        color: Ryoku.Theme.onSurfaceVariant
        elide: Text.ElideRight
        maximumLineCount: 1
        font.family: Ryoku.Config.fontFamily
        font.pixelSize: 13
        font.weight: Font.DemiBold
    }

    Text {
        id: readout
        anchors {
            right: parent.right
            rightMargin: 9
            verticalCenter: parent.verticalCenter
        }
        text: Math.round(slider.live) + slider.suffix
        color: Ryoku.Theme.onSurfaceVariant
        font.family: "JetBrainsMono Nerd Font"
        font.pixelSize: 10
    }

    Item {
        id: track
        x: name.x + name.width + 13
        width: Math.max(0, readout.x - 13 - x)
        height: 26
        anchors.verticalCenter: parent.verticalCenter

        Kit.StyleRect {
            anchors.verticalCenter: parent.verticalCenter
            width: parent.width
            height: 2
            radius: 1
            color: Qt.rgba(slider.ink.r, slider.ink.g, slider.ink.b, 0.16)

            Kit.StyleRect {
                width: Math.round(parent.width * slider.frac)
                height: parent.height
                radius: 1
                color: slider.ink
            }
        }

        Kit.StyleRect {
            width: 12
            height: 12
            radius: Ryoku.Theme.designRadius(6, Ryoku.Theme.cuts.small)
            anchors.verticalCenter: parent.verticalCenter
            x: Math.round((track.width - width) * slider.frac)
            color: Ryoku.Theme.surface
            border.width: 1
            border.color: slider.ink
            scale: drag.pressed ? 1.25 : drag.containsMouse ? 1.15 : 1
            Behavior on scale { NumberAnimation { duration: 160; easing.type: Easing.OutBack } }
        }

        MouseArea {
            id: drag
            anchors.fill: parent
            anchors.margins: -7
            preventStealing: true
            hoverEnabled: true
            cursorShape: Qt.PointingHandCursor
            onPressed: (mouse) => {
                slider.dragging = true;
                slider.live = slider.at(mouse.x);
            }
            onPositionChanged: (mouse) => {
                if (pressed)
                    slider.live = slider.at(mouse.x);
            }
            onReleased: (mouse) => {
                slider.live = slider.at(mouse.x);
                slider.dragging = false;
                slider.released(slider.live);
            }
        }
    }
}
