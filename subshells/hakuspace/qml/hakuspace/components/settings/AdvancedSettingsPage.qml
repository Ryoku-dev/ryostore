import QtQuick

// Ryoku adapter for upstream components/settings/AdvancedSettingsPage.qml: it edits the maker's
// compositor config, which Ryoku writes itself, so "Advanced" is not in the categories.
Item {
    property Item shortcutTarget: null
    property string highlightedId: ""
    signal closeRequested
}
