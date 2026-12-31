pragma Singleton
import QtQuick
import "."

// Ryoku adapter for upstream services/IdleService.qml. Ryoku dims, locks and
// suspends; the item runs no idle timers of its own.
QtObject {
    readonly property bool owner: false
    readonly property bool enabled: false
    readonly property var settings: ShellSettingsStore.savedValues.idle
    readonly property var customInhibit: ({ manual: false, audio: false, error: "", known: true })
    function refreshInhibit() {}
}
