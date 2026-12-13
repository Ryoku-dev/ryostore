import QtQuick
import "../.."
import "../../shared/services"
import "../../shared/common"

// Pure computed state for one monitor's bar.
// Instantiated by BarContent, which provides screen + hasActiveWindows.
// No Connections here — BarContent owns the HyprlandData watcher.
//
// Rule: all multi-line property bindings use JS blocks ({ return ...; })
// to prevent QML parser from misreading singletons (Config/GlobalStates)
// at line-start as QML child elements.
QtObject {
    id: root

    // ── Inputs ────────────────────────────────────────────────────────────────
    required property var screen
    required property bool hasActiveWindows

    // ── Background ────────────────────────────────────────────────────────────
    readonly property bool showBarBackground: {
        return (root.hasActiveWindows && Config.options.bar.barBackgroundStyle === 2) || Config.options.bar.barBackgroundStyle === 1 || Config.options.bar.barBackgroundStyle === 3;
    }

    // ── Bar style ─────────────────────────────────────────────────────────────
    readonly property bool isDynamicIsland: BarInteraction.cornerStyle === 3

    // ── Search ────────────────────────────────────────────────────────────────
    readonly property bool isSearchActiveHere: {
        return GlobalStates.classicOverviewOpen && (root.screen ? GlobalStates.activeSearchMonitor === root.screen.name : false);
    }

    // The selected launcher owns its query and mode state.
    readonly property bool isSearchClipboardMode: false
    readonly property bool isSearchBluetoothMode: false
    readonly property bool isSearchTranslatorMode: false
    readonly property bool isSearchMediaDownloaderMode: false
    readonly property bool isSearchSpecialMode: {
        return root.isSearchClipboardMode || root.isSearchBluetoothMode || root.isSearchTranslatorMode || root.isSearchMediaDownloaderMode;
    }

    readonly property real expectedSearchWidth: {
        return root.isSearchSpecialMode ? (Config.options.search.clipboard.panelWidth ?? 860) + 48 : Config.options.search.baseWidth + 48;
    }

    // ── Frame ─────────────────────────────────────────────────────────────────
    readonly property real frameThickness: {
        return (Config.options.appearance.fakeScreenRounding === 3) ? Config.options.appearance.wrappedFrameThickness : 0;
    }
}
