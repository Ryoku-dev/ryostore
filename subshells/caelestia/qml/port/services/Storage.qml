pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Io
import "../../config"

// Every physical disk with a mounted file system, the one holding / first.
Singleton {
    id: root

    property list<DiskInfo> disks
    property DiskInfo manualPrimaryDisk: null
    readonly property DiskInfo primaryDisk: manualPrimaryDisk ?? disks[0] ?? null
    readonly property real percentage: {
        const size = disks.reduce((a, d) => a + d.total, 0);
        return size > 0 ? disks.reduce((a, d) => a + d.used, 0) / size : 0;
    }
    property var refs: []

    function ref(owner: QtObject): void {
        if (!refs.includes(owner))
            refs = refs.concat([owner]);
    }

    function unref(owner: QtObject): void {
        refs = refs.filter(r => r !== owner);
    }

    function read(text: string): void {
        const found = [];
        for (const device of JSON.parse(text).blockdevices ?? []) {
            const seen = new Set();
            const disk = {
                mount: device.name,
                used: 0,
                total: 0,
                hasRoot: false
            };
            const walk = node => {
                if (Number(node.fssize) > 0 && !seen.has(node.name)) {
                    seen.add(node.name);
                    disk.used += Number(node.fsused) / 1024;
                    disk.total += Number(node.fssize) / 1024;
                    disk.hasRoot = disk.hasRoot || node.mountpoints.includes("/");
                }
                (node.children ?? []).forEach(walk);
            };
            walk(device);
            if (disk.total > 0)
                found.push(disk);
        }
        found.sort((a, b) => a.hasRoot !== b.hasRoot ? (a.hasRoot ? -1 : 1) : a.mount.localeCompare(b.mount));

        const old = Array.from(disks);
        const next = found.map(values => Object.assign(old.find(d => d.mount === values.mount) ?? component.createObject(root), values));
        if (next.length === old.length && next.every((d, i) => d === old[i]))
            return;
        if (!next.includes(manualPrimaryDisk))
            manualPrimaryDisk = null;
        disks = next;
        old.filter(d => !next.includes(d)).forEach(d => d.destroy(1000));
    }

    Component {
        id: component

        DiskInfo {}
    }

    Process {
        id: lsblk

        command: ["lsblk", "-Jbo", "NAME,MOUNTPOINTS,FSUSED,FSSIZE"]
        stdout: StdioCollector {
            onStreamFinished: {
                if (text)
                    root.read(text);
            }
        }
    }

    Timer {
        interval: Math.max(GlobalConfig.dashboard.resourceUpdateInterval, 10000)
        running: root.refs.length > 0
        repeat: true
        triggeredOnStart: true
        onTriggered: lsblk.running = true
    }
}
