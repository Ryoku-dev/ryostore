pragma Singleton

import QtQuick
import Quickshell
import Ryoku.Ui.Singletons
import shell.services as Ryoku

// The reference's night-light service, by its name and API, on Ryoku's night light: the daemon owns the tint, the
// warmth and the schedule (Ryoku.Nightlight streams them and takes the switch back), so nothing here starts a
// program or reads the clock. Where the compositor cannot tint the screen (Wm.caps.nightLight) the switch opens
// Ryoku Settings' Displays page, whose Night light section says why.
Singleton {
    id: root

    readonly property bool available: Wm.caps.nightLight === true
    readonly property bool active: Ryoku.Nightlight.on
    readonly property int colorTemperature: Ryoku.Nightlight.temperature
    // On by itself: sunset to sunrise ("sun") or the hours set in Ryoku Settings ("clock").
    readonly property bool automatic: Ryoku.Nightlight.schedule !== "off"
    readonly property string schedule: Ryoku.Nightlight.schedule

    // The reference's toggle: no argument flips it, a boolean sets it.
    function toggle(active = undefined): void {
        const next = active === undefined ? !root.active : Boolean(active)
        if (!root.available) {
            Spawn.run(["ryoku-shell", "hub", "open", "displays"])
            return
        }
        Ryoku.Nightlight.setEnabled(next, root.colorTemperature)
    }
    // Upstream's callers ask for a read; the daemon streams the state already.
    function load(): void {}
    function fetchState(): void {}
    function enable(): void { root.toggle(true) }
    function disable(): void { root.toggle(false) }
    function setColorTemperature(kelvin: int): void { Ryoku.Nightlight.setTemperature(kelvin) }
}
