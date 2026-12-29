pragma Singleton
pragma ComponentBehavior: Bound

import QtQuick
import Quickshell

// Editions: the whole look in one choice (Settings → Appearance → Edition).
// "sparkfrost" is the shell as it is; "ryoku" is made for Ryoku Linux, after
// ryoku.dev: bone on black, engraved lines, Hyperion's red sun. An edition's
// ink is Theme's; the rest is ordinary settings it sets once, so each can
// still be changed on its own. What they were is kept, and going back puts
// exactly that back.
Singleton {
    id: root

    readonly property string current: Settings.o.edition
    readonly property var touched: ["barStyle", "accent", "frameCurrent", "tagCurrent", "bannerFx", "bannerFxAmount", "wsLook"]

    function choose(id) {
        if (id === root.current)
            return;
        if (id === "ryoku") {
            const was = {};
            for (const k of root.touched)
                was[k] = Settings.o[k];
            // The tag worn here last time; "" is the edition's own.
            const tag = Settings.o.editionBefore?.tagRyoku ?? "";
            Settings.o.editionBefore = was;
            // Its frame joins yours, once.
            if (!Frames.saved.some(f => f.id === "ryoku"))
                Settings.o.frames = Frames.saved.concat([Object.assign({}, Frames.templates.find(f => f.style === "burin"), {
                        id: "ryoku"
                    })]);
            Settings.o.frameCurrent = "ryoku";
            Settings.o.tagCurrent = tag;
            Settings.o.barStyle = "engraved";
            Settings.o.accent = "sun";
            Settings.o.bannerFx = "engrave";
            Settings.o.bannerFxAmount = 60;
            Settings.o.wsLook = "tabs";
        } else {
            const was = Settings.o.editionBefore ?? {};
            Settings.o.editionBefore = Object.assign({}, was, {
                tagRyoku: Settings.o.tagCurrent
            });
            for (const k of root.touched)
                if (was[k] !== undefined)
                    Settings.o[k] = was[k];
        }
        Settings.o.edition = id;
    }
}
