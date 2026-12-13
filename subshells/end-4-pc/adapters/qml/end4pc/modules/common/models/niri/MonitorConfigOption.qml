pragma ComponentBehavior: Bound
import QtQml
import QtQuick
import "../hyprland" as Shared

// Ryoku adapter: upstream drives niri with `niri msg output` and writes
// qssettings/outputs.kdl. Ryoku's outputs seam is the same on every
// compositor (`ryoku-hub outputs list|apply`), so this is the shared model;
// see models/hyprland/MonitorConfigOption.qml.
Shared.MonitorConfigOption {}
