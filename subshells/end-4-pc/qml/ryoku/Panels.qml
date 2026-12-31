pragma Singleton
pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import Ryoku.Ui.Singletons
import shell.services as Ryoku
import "../end4pc"
import "../end4pc/modules/common"
import "../end4pc/services"

// One instance of each upstream panel, however many Ryoku hosts ask for it.
// The bar entry, the full-desktop extras and every component wrapper acquire
// the panels they show and release them when Ryoku unloads them, so a panel
// lives exactly while one of its owners is selected. Panels load by URL, and
// each acquirer hands over the URLs of its own panels: the dock alone never
// compiles the settings window, and a part installed alone carries exactly the
// panels its acquirer names.
//
// It is also the route bridge. Upstream panels open each other by flipping
// GlobalStates flags (the bar's search button sets overviewOpen). When the
// panel behind a flag is not loaded here, the part is someone else's (Ryoku's
// own, or another item's), so the flag is handed to Ryoku's route for that kind
// instead of opening nothing.
Singleton {
    id: root

    property var counts: ({})
    // slot -> panel URL, from the acquirers (resolved against their own files).
    property var urls: ({})
    // The loaded overview scope, for the clipboard wrapper's prefix call.
    readonly property var overview: overviewPanel.item
    // Set while a wrapper writes a flag itself, so the bridge lets it through.
    property bool writing: false

    // `sources` maps the panel slots this owner shows to their URLs.
    function acquire(name, sources) {
        if (sources) {
            const urls = Object.assign({}, root.urls);
            let changed = false;
            for (const slot in sources) {
                const url = String(sources[slot]);
                if (urls[slot] !== url) {
                    urls[slot] = url;
                    changed = true;
                }
            }
            if (changed)
                root.urls = urls;
        }
        const next = Object.assign({}, root.counts);
        next[name] = (next[name] ?? 0) + 1;
        root.counts = next;
    }
    function release(name) {
        const next = Object.assign({}, root.counts);
        next[name] = Math.max(0, (next[name] ?? 0) - 1);
        root.counts = next;
    }
    function loaded(name) {
        return (root.counts[name] ?? 0) > 0;
    }
    // A wrapper going away closes a shared panel only as its last owner: the
    // launcher, overview and clipboard parts all show the one overview, and the
    // shell keeps a closed part loaded for a while, so a part unloading late
    // must not shut the overview another part opened since.
    function lastOwner(name) {
        return (root.counts[name] ?? 0) <= 1;
    }
    // A wrapper's own write of a GlobalStates flag.
    function set(flag, value) {
        root.writing = true;
        GlobalStates[flag] = value;
        root.writing = false;
    }

    component Panel: LazyLoader {
        required property string name
        required property string slot
        property bool extraCondition: true
        // A LazyLoader compiles its source (the panel's whole import tree) as
        // soon as it has one, so the URL is set only while the panel is wanted:
        // with every URL set up front, the first part to touch Panels compiled
        // all sixteen panels on the spot. Active follows the URL, since a
        // source set after activation would not load.
        readonly property bool wanted: Config.ready && root.loaded(name) && extraCondition
        source: wanted ? (root.urls[slot] ?? "") : ""
        active: wanted && source != ""
    }

    Panel { name: "bar"; slot: "bar"; extraCondition: !Config.options.bar.vertical }
    Panel { name: "bar"; slot: "verticalBar"; extraCondition: Config.options.bar.vertical }
    Panel { name: "dock"; slot: "dock" }
    Panel { id: overviewPanel; name: "overview"; slot: "overview" }
    Panel { name: "session"; slot: "session" }
    Panel { name: "wallpaperSelector"; slot: "wallpaperSelector" }
    Panel { name: "polkit"; slot: "polkit" }
    Panel { name: "extras"; slot: "sidebarLeft" }
    Panel { name: "extras"; slot: "mediaControls" }
    Panel { name: "extras"; slot: "onScreenKeyboard" }
    Panel { name: "extras"; slot: "overlay" }
    Panel { name: "extras"; slot: "screenCorners" }
    Panel { name: root.loaded("extras") ? "extras" : "settingsRoute"; slot: "settings" }
    Panel { name: "extras"; slot: "desktopMenu" }
    Panel { name: "extras"; slot: "dropShelf"; extraCondition: GlobalStates.dropShelfOpen }
    Panel { name: "extras"; slot: "frame" }
    // Loaded only while open: the media player's equalizer button opens it,
    // from the complete subshell's media controls or the right sidebar part.
    Panel { name: "extras"; slot: "equalizer"; extraCondition: GlobalStates.equalizerOpen }
    // upstream's welcome app, on the subshell's first run (FirstRunExperience).
    Panel { name: "extras"; slot: "welcome"; extraCondition: FirstRunExperience.welcomeOpen }
    Panel { name: "sidebar"; slot: "sidebarEqualizer"; extraCondition: GlobalStates.equalizerOpen && !root.loaded("extras") }

    // flag -> [panel that answers it (any of a|b), Ryoku route used otherwise]
    readonly property var routes: ({
        "overviewOpen": ["overview", "launcher"],
        "sessionOpen": ["session", "power"],
        "wallpaperSelectorOpen": ["wallpaperSelector", "wallpaper-picker"],
        "sidebarRightOpen": ["sidebar", "sidebar-left"],
        "sidebarLeftOpen": ["extras", "ask"],
        "settingsOpen": ["extras|settingsRoute", "hub:subshell-settings"],
        "regionSelectorOpen": ["", "screenshot"],
        "screenTranslatorOpen": ["", "screenshot"],
        "mediaControlsOpen": ["extras", ""],
        "overlayOpen": ["extras", ""],
        "oskOpen": ["extras", ""],
        "equalizerOpen": ["extras|sidebar", ""]
    })

    function bridge(flag) {
        if (root.writing || GlobalStates[flag] !== true)
            return;
        const route = root.routes[flag];
        if (route[0] !== "" && route[0].split("|").some(name => root.loaded(name)))
            return;
        root.set(flag, false);
        if (route[1].startsWith("hub:"))
            Bus.run("hub open " + route[1].slice(4));
        else if (route[1] !== "")
            Ryoku.ShellState.requestSurfaceActive(route[1], Wm.focusedOutput);
    }

    Connections {
        target: GlobalStates
        function onOverviewOpenChanged() { root.bridge("overviewOpen"); }
        function onSessionOpenChanged() { root.bridge("sessionOpen"); }
        function onWallpaperSelectorOpenChanged() { root.bridge("wallpaperSelectorOpen"); }
        function onSidebarRightOpenChanged() { root.bridge("sidebarRightOpen"); }
        function onSidebarLeftOpenChanged() { root.bridge("sidebarLeftOpen"); }
        function onSettingsOpenChanged() { root.bridge("settingsOpen"); }
        function onRegionSelectorOpenChanged() { root.bridge("regionSelectorOpen"); }
        function onScreenTranslatorOpenChanged() { root.bridge("screenTranslatorOpen"); }
        function onMediaControlsOpenChanged() { root.bridge("mediaControlsOpen"); }
        function onOverlayOpenChanged() { root.bridge("overlayOpen"); }
        function onOskOpenChanged() { root.bridge("oskOpen"); }
        function onEqualizerOpenChanged() { root.bridge("equalizerOpen"); }
        // Locking is Ryoku's lock process; the item's lock surface draws inside it.
        function onScreenLockedChanged() {
            if (root.writing || !GlobalStates.screenLocked)
                return;
            root.set("screenLocked", false);
            Bus.run("lock");
        }
    }

    // The bar's recording button and dynamic island read upstream's
    // Persistent.states.record.enable, which upstream's record.sh set. Ryoku's
    // Recorder owns recording, so its state is mirrored there; the item's
    // scripts/videos/record.sh turns the buttons into `ryoku-shell record` calls.
    function syncRecorder() {
        if (Persistent.states.record.enable !== Ryoku.Recorder.active)
            Persistent.states.record.enable = Ryoku.Recorder.active;
    }
    Component.onCompleted: root.syncRecorder()
    Connections {
        target: Ryoku.Recorder
        function onActiveChanged() { root.syncRecorder(); }
    }
    // a states.json read back from disk carries the last session's value
    Connections {
        target: Persistent
        function onReadyChanged() { root.syncRecorder(); }
    }
}
