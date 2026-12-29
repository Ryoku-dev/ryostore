pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Services.Pipewire

// Whether an app is sending sound to an output, from PipeWire itself: many apps have no media controls, and a player
// that hangs never says it plays. A paused app has no running link, so nothing listens for it; one that is muted or
// sends silence still has.
// Made when it is first read.
Singleton {
    id: root

    readonly property var _routes: Pipewire.linkGroups.values.filter(route => route.source?.isStream && route.target?.isSink
        && !route.target.isStream && !String(route.source.name).startsWith("ryoku_equalizer"))
    readonly property bool playing: root._routes.some(route => route.state === PwLinkState.Active)

    PwObjectTracker { objects: root._routes }
}
