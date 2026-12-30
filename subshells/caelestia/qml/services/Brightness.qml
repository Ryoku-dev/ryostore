pragma Singleton
pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import Quickshell.Io
import shell.services as Ryoku
import "../config"
import "../components/misc"
import "."

Singleton {
    id: root

    readonly property var ddcMonitors: Ryoku.Devices.ddcMonitors
    readonly property list<Monitor> monitors: variants.instances
    property bool active: false

    function setActive(value: bool): void {
        if (active === value)
            return;
        if (value)
            Ryoku.Devices.startProbes(root);
        active = value;
        if (!value)
            Ryoku.Devices.stopProbes(root);
    }

    function getMonitorForScreen(screen: ShellScreen): var {
        return monitors.find(m => m.modelData === screen);
    }

    function getMonitor(query: string): var {
        if (query === "active") {
            return monitors.find(m => Hypr.monitorFor(m.modelData)?.focused);
        }

        if (query.startsWith("model:")) {
            const model = query.slice(6);
            return monitors.find(m => m.modelData.model === model);
        }

        if (query.startsWith("serial:")) {
            const serial = query.slice(7);
            return monitors.find(m => m.modelData.serialNumber === serial);
        }

        if (query.startsWith("id:")) {
            const id = parseInt(query.slice(3), 10);
            return monitors.find(m => Hypr.monitorFor(m.modelData)?.id === id);
        }

        return monitors.find(m => m.modelData.name === query);
    }

    function increaseBrightness(): void {
        const monitor = getMonitor("active");
        if (monitor)
            monitor.setBrightness(monitor.brightness + GlobalConfig.services.brightnessIncrement);
    }

    function decreaseBrightness(): void {
        const monitor = getMonitor("active");
        if (monitor)
            monitor.setBrightness(monitor.brightness - GlobalConfig.services.brightnessIncrement);
    }

    onActiveChanged: {
        if (active) {
            for (const monitor of monitors)
                monitor.readBrightness();
        }
    }

    Variants {
        id: variants

        model: Quickshell.screens // Don't respect excluded screens cause ipc

        Monitor {}
    }


    // qmllint disable unresolved-type
    CustomShortcut {
        // qmllint enable unresolved-type
        name: "brightnessUp"
        description: "Increase brightness"
        onPressed: root.increaseBrightness()
    }

    // qmllint disable unresolved-type
    CustomShortcut {
        // qmllint enable unresolved-type
        name: "brightnessDown"
        description: "Decrease brightness"
        onPressed: root.decreaseBrightness()
    }

    InternalIpc.Handler {
        function get(): real {
            return getFor("active");
        }

        // Allows searching by active/model/serial/id/name
        function getFor(query: string): real {
            const monitor = root.getMonitor(query);
            return monitor?.available ? monitor.brightness : -1;
        }

        function set(value: string): string {
            return setFor("active", value);
        }

        // Handles brightness value like brightnessctl: 0.1, +0.1, 0.1-, 10%, +10%, 10%-
        function setFor(query: string, value: string): string {
            const monitor = root.getMonitor(query);
            if (!monitor)
                return "Invalid monitor: " + query;
            if (!monitor.available)
                return "Brightness unavailable for monitor: " + query;

            let targetBrightness;
            if (value.endsWith("%-")) {
                const percent = parseFloat(value.slice(0, -2));
                targetBrightness = monitor.brightness - (percent / 100);
            } else if (value.startsWith("+") && value.endsWith("%")) {
                const percent = parseFloat(value.slice(1, -1));
                targetBrightness = monitor.brightness + (percent / 100);
            } else if (value.endsWith("%")) {
                const percent = parseFloat(value.slice(0, -1));
                targetBrightness = percent / 100;
            } else if (value.startsWith("+")) {
                const increment = parseFloat(value.slice(1));
                targetBrightness = monitor.brightness + increment;
            } else if (value.endsWith("-")) {
                const decrement = parseFloat(value.slice(0, -1));
                targetBrightness = monitor.brightness - decrement;
            } else if (value.includes("%") || value.includes("-") || value.includes("+")) {
                return `Invalid brightness format: ${value}\nExpected: 0.1, +0.1, 0.1-, 10%, +10%, 10%-`;
            } else {
                targetBrightness = parseFloat(value);
            }

            if (isNaN(targetBrightness))
                return `Failed to parse value: ${value}\nExpected: 0.1, +0.1, 0.1-, 10%, +10%, 10%-`;

            monitor.setBrightness(targetBrightness);

            return `Set monitor ${monitor.modelData.name} brightness to ${+monitor.brightness.toFixed(2)}`;
        }

        target: "brightness"
    }

    component Monitor: QtObject {
        id: monitor

        required property ShellScreen modelData
        readonly property var ddcInfo: root.ddcMonitors.find(m => m.label === modelData.name) ?? null
        readonly property bool isDdc: !isAppleDisplay && ddcInfo !== null
        readonly property string busNum: isDdc ? ddcInfo.bus : ""
        readonly property bool isPanel: /^(eDP|LVDS)/i.test(modelData.name)
        readonly property bool isAppleDisplay: /studio\s*display/i.test(modelData.model || "")
        readonly property string appleSerial: modelData.serialNumber || ""
        readonly property bool appleIdentifiable: appleSerial !== "" ||
            Quickshell.screens.filter(s => /studio\s*display/i.test(s.model || "")).length === 1
        readonly property bool available: isAppleDisplay
            ? appleIdentifiable && Ryoku.Devices.appleLevels[appleSerial] !== undefined
            : isDdc ? Ryoku.Devices.ddcLevels[busNum] !== undefined
            : isPanel && Ryoku.Devices.backlightAvailable
        readonly property real brightness: isAppleDisplay
            ? (Ryoku.Devices.appleLevels[appleSerial] ?? 0) / 100
            : isDdc ? (Ryoku.Devices.ddcLevels[busNum] ?? 0) / 100
            : isPanel && Ryoku.Devices.backlightAvailable ? Ryoku.Devices.backlightPct / 100 : 0

        function setBrightness(value: real): void {
            if (!available || !isFinite(value))
                return;
            const rounded = Math.round(Math.max(0, Math.min(1, value)) * 100);
            if (isAppleDisplay)
                Ryoku.Devices.setAppleBrightness(appleSerial, rounded);
            else if (isDdc)
                Ryoku.Devices.setBrightness(busNum, rounded);
            else
                Ryoku.Devices.setBacklight(rounded);
        }

        function readBrightness(): void {
            if (!root.active)
                return;
            if (isAppleDisplay && appleIdentifiable)
                Ryoku.Devices.readAppleBrightness(appleSerial);
            else if (isDdc)
                Ryoku.Devices.readBrightness(busNum);
        }

        onBusNumChanged: readBrightness()
        onAppleSerialChanged: readBrightness()
        onAppleIdentifiableChanged: readBrightness()
        Component.onCompleted: readBrightness()
    }
}
