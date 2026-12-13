pragma ComponentBehavior: Bound

import QtQuick
import inir.modules.background.widgets
import inir.modules.iris.widgets

// SekaiPop's lyrics, our way: the song that plays sung along on the desktop. The words come from LyricsService
// only (the face holds it while it shows); the face draws the stack and times the words.
AbstractBackgroundWidget {
    id: root

    configEntryName: "lyrics"
    irisFace: Component { IrisLyricsFace { widget: root } }
    irisSizes: ["small", "medium", "large"]
    irisDefaultSize: "medium"
    irisOnly: true
    implicitWidth: root.irisFaceWidth
    implicitHeight: root.irisFaceHeight
    semanticPaletteControls: false
    widgetSurfaceEnabled: false
    needsColText: false
}
