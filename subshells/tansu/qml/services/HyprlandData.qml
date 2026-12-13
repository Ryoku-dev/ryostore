pragma Singleton
import QtQuick
import Quickshell
import Ryoku.Ui.Singletons
import "../compat/wm"

// Ryoku adapter: window and monitor geometry for the Overview and the dock previews, in
// the shape upstream read from the compositor's JSON, built from Ryoku's Wm (which keeps
// every window's place current on every window manager; nothing is asked for here).
//
//   windowByAddress["0x<id>"] / windowByAddress["<id>"]   one window: { address, class,
//                       title, at, size, floating, fullscreen, mapped, hidden,
//                       workspace { id, name }, monitor (the monitor's id below) }
//   monitors            [{ id, name, x, y, width, height, scale, transform, reserved,
//                       activeWorkspace { id, name } }]; width / height are scaled up by
//                       `scale` the way upstream's were, so width / scale is the logical size
//
// `active` is still set by the Overview while it is open; the data follows Wm either way.
Singleton {
    id: root

    property bool active: false

    readonly property var monitors: {
        const outs = Wm.outputs
        const out = []
        for (let i = 0; i < outs.length; i++) {
            const o = outs[i]
            const sc = Wm.outputScale(o.name)
            const m = Hyprland.monitorFor({ name: o.name })
            const aw = m ? m.activeWorkspace : null
            out.push({
                id: i,
                name: o.name,
                x: o.x || 0,
                y: o.y || 0,
                width: Math.round((o.width || 0) * sc),
                height: Math.round((o.height || 0) * sc),
                scale: sc,
                transform: 0,
                reserved: [0, 0, 0, 0],
                focused: o.name === Wm.focusedOutput,
                activeWorkspace: aw ? { id: aw.id, name: aw.name } : null
            })
        }
        return out
    }

    readonly property var windowList: {
        const ids = {}
        for (const m of root.monitors)
            ids[m.name] = m.id
        return Hyprland.toplevels.values.map(t => Object.assign({}, t.lastIpcObject, {
            monitor: ids[t.monitor.name] ?? -1
        }))
    }

    readonly property var windowByAddress: {
        const byAddress = {}
        for (const w of root.windowList) {
            byAddress[w.address] = w
            byAddress["0x" + w.address] = w
        }
        return byAddress
    }

    function updateAll() {
    }
}
