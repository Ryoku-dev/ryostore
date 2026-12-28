pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Layouts
import inir.services
import inir.modules.common
import inir.modules.common.widgets
import inir.modules.iris.style

ColumnLayout {
    id: root

    property bool outputs: true
    property bool inputs: true
    property bool headings: root.outputs && root.inputs
    readonly property real d: IrisStyle.density
    // Album says which one plays by its weight and a mark, with no plate.
    readonly property bool flat: IrisDesign.albumAt(root)
    // Its rows' corner: the plate it lies in sets it, so the rows stay concentric with that plate.
    property real rowRadius: IrisStyle.radiusTile
    spacing: Math.round(6 * root.d)

    Repeater {
        model: [
            { input: false, title: Translation.tr("Output"), devices: Audio.outputDevices },
            { input: true, title: Translation.tr("Input"), devices: Audio.inputDevices }
        ].filter(group => group.input ? root.inputs : root.outputs)
        ColumnLayout {
            id: deviceGroup
            required property var modelData
            Layout.fillWidth: true
            spacing: 2 * root.d
            IrisText {
                visible: root.headings
                Layout.leftMargin: root.flat ? 0 : 10 * root.d
                Layout.topMargin: 4 * root.d
                text: deviceGroup.modelData.title
                role: IrisText.Meta
                font.weight: IrisStyle.weight(Font.DemiBold)
            }
            Repeater {
                model: deviceGroup.modelData.devices
                IrisButton {
                    id: deviceRow
                    required property var modelData
                    readonly property bool input: deviceGroup.modelData.input
                    readonly property bool current: (deviceRow.input ? Audio.source?.id : Audio.defaultSink?.id) === deviceRow.modelData?.id
                    Layout.fillWidth: true
                    quiet: root.flat || !deviceRow.current
                    selected: deviceRow.current && !root.flat
                    implicitHeight: Math.round((root.flat ? 38 : 46) * root.d)
                    Accessible.name: Audio.friendlyDeviceName(deviceRow.modelData)
                    Accessible.role: Accessible.RadioButton
                    Accessible.checked: deviceRow.current
                    buttonRadius: root.rowRadius
                    onClicked: {
                        if (deviceRow.input) Audio.setDefaultSource(deviceRow.modelData)
                        else Audio.setDefaultSink(deviceRow.modelData)
                    }
                    RowLayout {
                        anchors.fill: parent
                        anchors.leftMargin: root.flat ? 0 : 10 * root.d
                        anchors.rightMargin: root.flat ? 0 : 10 * root.d
                        opacity: root.flat && !deviceRow.current && !deviceRow.buttonHovered ? 0.72 : 1 // iris-literal: Album's second ink
                        spacing: 10 * root.d
                        MaterialSymbol {
                            text: deviceRow.input ? "mic"
                                : IrisStyle.soundDeviceGlyph(deviceRow.modelData, false)
                            iconSize: Math.round(18 * root.d)
                            color: deviceRow.foreground
                        }
                        IrisText {
                            Layout.fillWidth: true
                            text: Audio.friendlyDeviceName(deviceRow.modelData)
                            elide: Text.ElideRight
                            font.pixelSize: IrisStyle.typeLabel
                            color: deviceRow.foreground
                            font.weight: IrisStyle.weight(deviceRow.current ? Font.DemiBold : Font.Medium)
                        }
                        MaterialSymbol {
                            visible: deviceRow.current
                            text: "check"
                            iconSize: Math.round(18 * root.d)
                            color: deviceRow.foreground
                        }
                    }
                }
            }
        }
    }
}
