pragma Singleton
import QtQuick
import "."

// Ryoku adapter for upstream services/SettingsStore.qml. Upstream keeps options
// for its own scripts here (welcome message, folders, recorder command); Ryoku
// does those jobs, so there is nothing of them to keep. The font family and size
// are the item's own settings.
QtObject {
    readonly property bool ready: true
    readonly property bool loading: false
    readonly property bool saving: false
    property string error: ""
    readonly property bool dirty: false
    readonly property bool valid: true
    readonly property var values: ({})
    readonly property var savedValues: ({})
    readonly property bool fontsReady: ShellSettingsStore.ready
    readonly property var fontValues: ({ family: ShellSettingsStore.fontFamily, size: ShellSettingsStore.fontSize })
    readonly property var savedFontValues: fontValues
    function value(key) { return undefined }
    function themeCommand(action) { return ["sh", "-c", "fc-list :spacing=100 family | sed 's/,.*//' | sort -u"] }
    function isKeyEditable(key) { return false }
    function validationMessage(key) { return "Set in Ryoku's settings" }
    function validateAll(draft) { return ({}) }
    function validateFonts(draft) { return draft.size >= 8 && draft.size <= 32 && !!String(draft.family).trim() }
    function setValue(key, value) {}
    function setFontValue(key, value) { ShellSettingsStore.setExtra("font", key, value) }
    function apply(keys) {}
    function discard() {}
    function load() {}
    function reload() {}
}
