pragma Singleton

import QtQuick
import Quickshell

// How lively the Terminal star and the workspaces are, as one choice. A
// level sets several options at once; change any of them by hand and the
// level reads "custom" (nothing is stored for it: it is worked out from the
// options themselves).
Singleton {
    id: root

    readonly property var levels: ({
            calm: {
                starMotes: 0,
                starGlint: false,
                starSpeed: 50,
                starGlow: 40,
                starMusic: false,
                wsFlow: false,
                wsTwinkle: false,
                wsTrail: true,
                wsMusic: false
            },
            lively: {
                starMotes: 4,
                starGlint: true,
                starSpeed: 100,
                starGlow: 70,
                starMusic: true,
                wsFlow: true,
                wsTwinkle: true,
                wsTrail: true,
                wsMusic: true
            },
            vivid: {
                starMotes: 8,
                starGlint: true,
                starSpeed: 160,
                starGlow: 100,
                starMusic: true,
                wsFlow: true,
                wsTwinkle: true,
                wsTrail: true,
                wsMusic: true
            }
        })

    readonly property string current: {
        for (const name of ["calm", "lively", "vivid"]) {
            const l = root.levels[name];
            let same = true;
            for (const k in l)
                if (Settings.o[k] !== l[k])
                    same = false;
            if (same)
                return name;
        }
        return "custom";
    }

    function apply(name) {
        const l = root.levels[name];
        if (!l)
            return;
        for (const k in l)
            Settings.o[k] = l[k];
    }
}
