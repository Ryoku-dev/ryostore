
import QtQuick
import Quickshell
import Lithic
import shell.services as Ryoku

Item {
    id: root

    property string faceId: ""
    property string kind: ""
    property string prefix: ""
    property var screen: null
    property real hostX: 0
    property real hostY: 0
    property real scaleCfg: 1
    property real radiusCfg: -1
    property string sizeCfg: ""
    property string inkColorA: ""
    property bool ryokuStyle: false
    property var optionOverrides: ({})

    readonly property real s: scaleCfg > 0 ? scaleCfg : 1
    readonly property real cardRadius: radiusCfg >= 0 ? radiusCfg : 18

    implicitWidth: 280 * s
    implicitHeight: 142 * s

    function formatSpeed(bytesPerSecond) {
        const speed = Math.max(0, Number(bytesPerSecond) || 0);

        if (speed >= 1024 * 1024)
            return (speed / (1024 * 1024)).toFixed(2) + " MB/s";

        return (speed / 1024).toFixed(1) + " KB/s";
    }

    Component.onCompleted: {
        Ryoku.Network.setTrafficActive("netscope-widget", true);
    }

    Component.onDestruction: {
        Ryoku.Network.setTrafficActive("netscope-widget", false);
    }

    Column {
        width: 280
        spacing: 10
        scale: root.s
        transformOrigin: Item.TopLeft

        // DOWNLOAD CARD
        Rectangle {
            width: 200
            height: 66
            radius: height / 2
            color: Ryoku.Theme.surfaceContainer
            border.width: 1
            border.color: Ryoku.Theme.outlineVariant

            Row {
                anchors.fill: parent
                anchors.leftMargin: 18
                anchors.rightMargin: 18
                spacing: 12

                Item {
                    width: 44
                    height: 44
                    anchors.verticalCenter: parent.verticalCenter

                    Rectangle {
                        x: 4
                        y: 7
                        width: 34
                        height: 30
                        radius: 12
                        rotation: -13
                        color: Ryoku.Theme.primaryContainer
                    }

                    Rectangle {
                        x: 10
                        y: 3
                        width: 30
                        height: 36
                        radius: 13
                        rotation: 12
                        color: Ryoku.Theme.primaryContainer
                    }

                    Label {
                        anchors.centerIn: parent
                        text: "↓"
                        color: Ryoku.Theme.primary
                        typeRole: "title"
                        renderType: Text.NativeRendering
                        font.hintingPreference: Font.PreferFullHinting
                    }
                }

                Column {
                    anchors.verticalCenter: parent.verticalCenter
                    spacing: 3

                    Label {
                        text: "DOWNLOAD"
                        typeRole: "label"
                        color: Ryoku.Theme.onSurfaceVariant
                        renderType: Text.NativeRendering
                        font.hintingPreference: Font.PreferFullHinting
                    }

                    Label {
                        text: root.formatSpeed(Ryoku.Network.downBps)
                        typeRole: "title"
                        numeric: true
                        color: Ryoku.Theme.onSurface
                        renderType: Text.NativeRendering
                        font.hintingPreference: Font.PreferFullHinting
                    }
                }
            }
        }

        // UPLOAD CARD
        Rectangle {
            width: 200
            height: 66
            radius: height / 2
            color: Ryoku.Theme.surfaceContainer
            border.width: 1
            border.color: Ryoku.Theme.outlineVariant

            Row {
                anchors.fill: parent
                anchors.leftMargin: 18
                anchors.rightMargin: 18
                spacing: 12

                Item {
                    width: 44
                    height: 44
                    anchors.verticalCenter: parent.verticalCenter

                    Rectangle {
                        x: 5
                        y: 4
                        width: 32
                        height: 35
                        radius: 13
                        rotation: 14
                        color: Ryoku.Theme.secondaryContainer
                    }

                    Rectangle {
                        x: 3
                        y: 10
                        width: 36
                        height: 29
                        radius: 12
                        rotation: -12
                        color: Ryoku.Theme.secondaryContainer
                    }

                    Label {
                        anchors.centerIn: parent
                        text: "↑"
                        color: Ryoku.Theme.secondary
                        typeRole: "title"
                        renderType: Text.NativeRendering
                        font.hintingPreference: Font.PreferFullHinting
                    }
                }

                Column {
                    anchors.verticalCenter: parent.verticalCenter
                    spacing: 3

                    Label {
                        text: "UPLOAD"
                        typeRole: "label"
                        color: Ryoku.Theme.onSurfaceVariant
                        renderType: Text.NativeRendering
                        font.hintingPreference: Font.PreferFullHinting
                    }

                    Label {
                        text: root.formatSpeed(Ryoku.Network.upBps)
                        typeRole: "title"
                        numeric: true
                        color: Ryoku.Theme.onSurface
                        renderType: Text.NativeRendering
                        font.hintingPreference: Font.PreferFullHinting
                    }
                }
            }
        }
    }
}
