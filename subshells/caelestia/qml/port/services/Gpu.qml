pragma Singleton

import QtQuick
import Quickshell
import shell.services as Ryoku
import "../../config"

Singleton {
    id: root

    readonly property var monitor: Ryoku.StatsFeed.graphics
    property bool detecting: true
    readonly property int type: {
        const user = GlobalConfig.services.gpuType;
        if (user !== GpuType.Auto)
            return user;
        if (!Ryoku.StatsFeed.gpuAvailable && !monitor.gpuName)
            return GpuType.None;
        return /nvidia|geforce|quadro|rtx|gtx/i.test(monitor.gpuName) ? GpuType.Nvidia : GpuType.Generic;
    }
    readonly property string name: type === GpuType.None ? "" : monitor.gpuName.replace(/\(R\)|\(TM\)|Graphics/gi, "").replace(/\s+/g, " ").trim()
    readonly property real percentage: type === GpuType.None ? 0 : Math.max(0, Ryoku.StatsFeed.gpuPct) / 100
    readonly property real temperature: type === GpuType.None ? 0 : Ryoku.StatsFeed.gpuTempC

    function ref(owner: QtObject): void {
        Ryoku.StatsFeed.setActive(owner, true);
    }

    function unref(owner: QtObject): void {
        Ryoku.StatsFeed.setActive(owner, false);
    }

    // The cards mount only once a GPU is known, and Ryoku reads the GPU only for a claimant.
    Component.onCompleted: Ryoku.StatsFeed.setActive(root, true)

    Connections {
        function onSampleCountChanged(): void {
            if (root.detecting && root.monitor.sampleCount > 0) {
                root.detecting = false;
                Ryoku.StatsFeed.setActive(root, false);
            }
        }

        target: root.monitor
    }
}
