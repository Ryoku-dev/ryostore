// Ryoku: an instance per clipboard part (Ryoku builds one per monitor), not a singleton.
import QtQuick
// Ryoku: the history is Ryoku's clipboard service.
import shell.services as Ryoku
import "../../"

ScreenToggleController {
    id: root

    property int revision: 0

    // Ryoku: every change to Ryoku's clipboard history (the daemon's
    // clipboard topic) counts, instead of `serpantinum-core watch clipboard`.
    Connections {
        target: Ryoku.Clipboard
        function onEntriesChanged() { root.revision++; }
    }
}
