pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import "../services"

// Caelestia's settings app, Nexus, as the item's `[shell] settingsWindow`
// (Super+.). It opens where the frame opens it from its bar popouts: detached
// in the middle of the screen, on its Appearance page, with Nexus's own button
// to move it into a window of its own. `shown` reads every screen, so Nexus
// opened from the bar or through `settings#caelestia` closes on Super+. too.
// Only the full desktop carries it, so the frame is always there.
Scope {
    id: root

    readonly property bool shown: Screens.screens.some(screen => root.popoutsOn(screen)?.detachedMode === "any")

    function popoutsOn(screen: ShellScreen): var {
        return ShellState.componentsFor(screen)?.panels?.popouts ?? null;
    }

    function screenFor(mon: string): ShellScreen {
        const screens = Screens.screens;
        return screens.find(s => s.name === mon)
            || screens.find(s => s.name === Hypr.focusedMonitor?.name)
            || screens[0] || null;
    }

    function show(mon: string): void {
        const screen = root.screenFor(mon);
        const popouts = screen ? root.popoutsOn(screen) : null;
        if (!popouts)
            return;
        root.hide();
        popouts.detach("appearance");
    }

    function hide(): void {
        for (const screen of Screens.screens) {
            const popouts = root.popoutsOn(screen);
            if (popouts?.detachedMode === "any")
                popouts.close();
        }
    }

    function toggle(mon: string): void {
        if (root.shown)
            root.hide();
        else
            root.show(mon);
    }
}
