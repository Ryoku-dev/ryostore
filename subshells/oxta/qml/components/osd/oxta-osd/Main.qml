pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Layouts
import "../../../modules/components"
import "../../../modules/theme"
import "../../../modules/services"
import "../../../config"

// 0xta's OSD pill in Ryoku's OSD window, once per readout. Upstream's OSD.qml is
// a whole window that listens to the audio and brightness services itself; this
// is its pill, unchanged in layout, drawn from the values Ryoku's OSD feed
// passes in. Upstream sits 100 px above the bottom edge; Ryoku keeps a 24 px gap
// from that edge, so the rest is room below the pill.
Item {
    id: root
    property string kind: ""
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
    property real reveal: root.shown ? 1 : 0
    Behavior on reveal {
        enabled: Config.animDuration > 0
        NumberAnimation {
            duration: Config.animDuration / 2
            easing.type: Easing.OutQuart
        }
    }

    // Upstream's names for the readouts, and its raw value (volume may pass 1).
    readonly property string indicator: root.kind === "mic" || root.kind === "brightness" ? root.kind : "volume"
    readonly property real osdValue: root.value
    readonly property bool osdMuted: root.kind !== "brightness" && root.muted

    implicitWidth: osdRect.implicitWidth
    implicitHeight: osdRect.implicitHeight + Math.max(0, 100 - 24 * root.us)
    opacity: root.reveal

    StyledRect {
        id: osdRect
        variant: "popup"
        anchors.horizontalCenter: parent.horizontalCenter
        anchors.top: parent.top
        implicitWidth: 220
        implicitHeight: 52
        radius: Styling.radius(16)

        RowLayout {
            anchors.fill: parent
            anchors.leftMargin: 12
            anchors.rightMargin: 24
            anchors.topMargin: 8
            anchors.bottomMargin: 8
            spacing: 14

            Text {
                id: iconText
                text: {
                    if (root.indicator === "volume") {
                        // Audio.volumeIcon(), without waking 0xta's audio service.
                        if (root.osdMuted)
                            return Icons.speakerX;
                        if (root.osdValue <= 0)
                            return Icons.speakerNone;
                        if (root.osdValue < 0.33)
                            return Icons.speakerLow;
                        return Icons.speakerHigh;
                    } else if (root.indicator === "mic") {
                        return root.osdMuted ? Icons.micSlash : Icons.mic;
                    } else {
                        return Icons.sun;
                    }
                }
                font.family: Icons.font
                font.pixelSize: 22
                color: Colors.overBackground
                Layout.alignment: Qt.AlignVCenter

                rotation: root.indicator === "brightness" ? (root.osdValue * 180) : 0
                scale: root.indicator === "brightness" ? (0.8 + (root.osdValue * 0.2)) : 1

                Behavior on rotation {
                    enabled: Config.animDuration > 0
                    NumberAnimation {
                        duration: Config.animDuration
                        easing.type: Easing.OutQuart
                    }
                }

                Behavior on scale {
                    enabled: Config.animDuration > 0
                    NumberAnimation {
                        duration: Config.animDuration
                        easing.type: Easing.OutQuart
                    }
                }
            }

            ColumnLayout {
                Layout.fillWidth: true
                Layout.alignment: Qt.AlignVCenter
                spacing: 0

                RowLayout {
                    Layout.fillWidth: true
                    spacing: 0

                    Text {
                        text: {
                            if (root.indicator === "volume")
                                return I18n.t("osd.volume");
                            if (root.indicator === "mic")
                                return I18n.t("osd.mic");
                            if (root.indicator === "brightness")
                                return I18n.t("osd.brightness");
                            return "";
                        }
                        font.family: Config.theme.font
                        font.pixelSize: 15
                        font.bold: false
                        color: Colors.overBackground
                        Layout.alignment: Qt.AlignBottom
                    }

                    Item {
                        Layout.fillWidth: true
                    }

                    Text {
                        text: Math.round(root.osdValue * 100)
                        font.family: Config.theme.font
                        font.pixelSize: 15
                        font.bold: false
                        color: Colors.overBackground
                        Layout.alignment: Qt.AlignBottom
                    }
                }

                StyledSlider {
                    Layout.fillWidth: true
                    Layout.preferredHeight: 12
                    value: root.osdValue
                    wavy: false
                    enabled: false
                    thickness: 3
                    handleSpacing: 0
                    progressColor: root.osdMuted ? Colors.outline : Styling.srItem("overprimary")
                    backgroundColor: Qt.rgba(Colors.overBackground.r, Colors.overBackground.g, Colors.overBackground.b, 0.2)
                }
            }
        }
    }
}
