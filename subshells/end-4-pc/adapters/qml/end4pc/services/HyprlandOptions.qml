pragma Singleton
pragma ComponentBehavior: Bound

// Ryoku adapter: upstream polls `hyprctl getoption` for each key. Here the
// values come from Ryoku's desktop store through HyprlandConfig (read when a
// page asks), and apply() writes the store, or opens the Ryoku Settings page
// for a key Ryoku has no setting for (HyprlandConfig.keyMap).

import QtQuick
import Quickshell
import "."

Singleton {
    id: root

    readonly property list<string> keys: [
        "general:resize_on_border", "general:extend_border_grab_area", "general:allow_tearing",
        "decoration:shadow:enabled", "decoration:shadow:range", "decoration:dim_inactive", "decoration:dim_strength",
        "decoration:blur:noise", "decoration:blur:vibrancy",
        "input:sensitivity", "input:accel_profile", "input:force_no_accel", "input:left_handed",
        "input:kb_variant", "input:kb_options",
        "input:touchpad:tap-to-click", "input:touchpad:tap-and-drag", "input:touchpad:middle_button_emulation",
        "misc:vrr", "misc:disable_hyprland_logo", "misc:disable_splash_rendering",
        "misc:mouse_move_enables_dpms", "misc:key_press_enables_dpms", "misc:animate_manual_resizes",
        "misc:enable_swallow", "misc:middle_click_paste", "misc:close_special_on_empty",
        "cursor:no_hardware_cursors", "cursor:inactive_timeout", "cursor:hide_on_key_press", "cursor:warp_on_change_workspace",
        "dwindle:preserve_split", "dwindle:smart_split", "dwindle:force_split", "dwindle:default_split_ratio",
        "master:new_status", "master:mfact", "master:orientation",
        "xwayland:force_zero_scaling", "render:direct_scanout",
        "binds:workspace_back_and_forth", "binds:allow_workspace_cycles", "group:auto_group"
    ]

    readonly property var values: {
        const doc = HyprlandConfig.doc;
        const out = {};
        for (const key of root.keys) {
            const v = HyprlandConfig.valueOf(key);
            if (v !== undefined)
                out[key] = v;
        }
        return out;
    }

    function get(key, fallback) {
        if (!HyprlandConfig.loaded && !HyprlandConfig.loading)
            Qt.callLater(HyprlandConfig.ensureLoaded);
        const value = root.values[key];
        return value === undefined ? fallback : value;
    }

    function apply(key, value) {
        HyprlandConfig.set(key, value);
    }

    function refresh() {
        HyprlandConfig.refresh();
    }
}
