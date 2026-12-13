import QtQuick
import QtQuick.Layouts
import "../../../Core"
import "../../../Core/Components"
import "../../../Core/Services"
import "../../../Modules/Bar/Styles/Island" as IslandStyle

// Ryoku OSD design in minflair's look. Upstream shows volume, microphone and
// brightness inside the island pill at the top of the screen: a level row
// (icon, bar, value) and a discrete badge row for toggles. This is that pill
// on its own, fed by Ryoku's OSD feed, so it works under any bar. With the
// minflair bar itself on screen the bar draws its own notch OSD instead.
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

    readonly property string placement: "top"
    readonly property real level: root.maxValue > 0 ? Math.max(0, Math.min(1, root.value / root.maxValue)) : 0
    readonly property bool showProgress: root.kind === "volume" || root.kind === "mic" || root.kind === "brightness"
    readonly property string iconName: {
        if (root.kind === "volume")
            return (root.muted || root.level === 0) ? "volume-off" : "volume";

        if (root.kind === "mic")
            return (root.muted || root.level === 0) ? "microphone-off" : "microphone";

        if (root.kind === "brightness")
            return "sun";

        return "info";
    }
    readonly property string title: root.label !== "" ? root.label : (root.kind === "mic" ? "Microphone" : (root.kind === "brightness" ? "Brightness" : "Volume"))
    readonly property string valueText: root.muted ? "Muted" : (Math.round(root.level * 100) + "%")
    readonly property real pillWidth: root.showProgress ? 260 : Math.round(discreteRow.implicitWidth + (Constants.sizeSm + 4) * 2)
    property real reveal: root.shown ? 1 : 0

    implicitWidth: root.pillWidth + Constants.sizeLg * 2
    implicitHeight: Constants.islandBarHeight + Constants.sizeLg * 2

    Behavior on reveal {
        enabled: HyprlandService.enableAnimations

        NumberAnimation {
            duration: root.shown ? Constants.animFast : Constants.animNormal
            easing.type: Easing.OutCubic
        }

    }

    IslandStyle.IslandBackground {
        anchors.centerIn: parent
        width: root.pillWidth
        height: Constants.islandBarHeight
        opacity: root.reveal
        scale: 0.94 + 0.06 * root.reveal
        visible: opacity > 0.001

        RowLayout {
            anchors.fill: parent
            anchors.leftMargin: Constants.sizeSm + 4
            anchors.rightMargin: Constants.sizeSm + 4
            spacing: Constants.sizeXs
            visible: root.showProgress

            SvgIcon {
                Layout.alignment: Qt.AlignVCenter
                icon: root.iconName
                iconColor: root.muted ? Theme.muted : Theme.accent
                flat: true
                iconSize: Constants.sizeSm + 2
            }

            Rectangle {
                Layout.fillWidth: true
                Layout.alignment: Qt.AlignVCenter
                height: Constants.size2Xs + 1
                radius: height / 2
                color: Theme.bgSecondary

                Rectangle {
                    height: parent.height
                    radius: parent.radius
                    color: root.muted ? Theme.muted : Theme.accent
                    width: root.level * parent.width

                    Behavior on width {
                        NumberAnimation {
                            duration: Constants.animFast
                            easing.type: Easing.OutQuad
                        }

                    }

                }

            }

            ThemedText {
                Layout.alignment: Qt.AlignVCenter
                text: root.valueText
                customSize: Constants.sizeXs + 1
                font.weight: Font.DemiBold
                color: root.muted ? Theme.muted : Theme.fg
            }

        }

        RowLayout {
            id: discreteRow

            anchors.centerIn: parent
            spacing: Constants.sizeSm
            visible: !root.showProgress

            SvgIcon {
                Layout.alignment: Qt.AlignVCenter
                icon: root.iconName
                iconColor: root.muted ? Theme.muted : Theme.accent
                flat: true
                iconSize: Constants.sizeSm + 2
            }

            ThemedText {
                Layout.alignment: Qt.AlignVCenter
                text: root.title
                customSize: Constants.sizeXs + 1
                font.weight: Font.Medium
                color: root.muted ? Theme.muted : Theme.fg
            }

        }

    }

}
