pragma Singleton
import QtQuick
import Quickshell
import shell.services as Platform

Singleton {
    id: root

    readonly property real brightness: Platform.OsdFeed.brightness
    property int lastSeq: 0

    Component.onCompleted: lastSeq = Platform.OsdFeed.brightnessSeq

    signal changed()

    Connections {
        target: Platform.OsdFeed
        function onBrightnessSeqChanged() {
            const seq = Platform.OsdFeed.brightnessSeq;
            if (seq > root.lastSeq)
                root.changed();
            root.lastSeq = seq;
        }
    }
}
