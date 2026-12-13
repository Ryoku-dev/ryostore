pragma Singleton
pragma ComponentBehavior: Bound

import QtQuick
import Quickshell

// Upstream's FontSyncService pushed the shell's typography into GTK (gsettings) and KDE (kwriteconfig6). Under Ryoku
// the system fonts are Ryoku's (Ryoku Settings › Fonts & icons, which writes them for every app), so that sync is
// Ryoku's and stays there. What the family still asks of it is the list a font picker offers.
Singleton {
    id: root

    // Every family Qt can draw, once each, without the hidden ones (".SF NS"-style names). Upstream also dropped
    // bitmap families by asking fc-list; that is a system probe, so a bitmap face may still be listed.
    function pickableFamilies(): var {
        const seen = {}
        return Qt.fontFamilies().filter(family => {
            if (family.startsWith(".") || seen[family]) return false
            seen[family] = true
            return true
        })
    }
}
