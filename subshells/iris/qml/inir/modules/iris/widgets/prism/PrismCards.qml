pragma ComponentBehavior: Bound

import QtQuick
import inir.modules.shared.background.widgets

PrismFolder {
    id: root
    tabGlyph: DesktopWidgetRegistry.glyph(root.widget.configEntryName)
    tabText: DesktopWidgetRegistry.displayName(root.widget.configEntryName)
    readonly property real deckInset: root.paneTop
}
