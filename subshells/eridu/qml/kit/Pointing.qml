pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io
import Ryoku.Ui.Singletons
import shell.services as Ryoku

// Where the pointer is on any screen, from compositors that tell (Hyprland, Umbriel). `live` once they do.
Singleton {
    id: root
    property bool live: false
    signal moved(string output, real x, real y)     // 0 to 1 of that screen

    Process {
        running: Prefs.loaded && Prefs.gaze && !Ryoku.Presence.dark && Quickshell.screens.some(s => !Wm.outputHasFullscreen(s.name))
        command: ["python3", decodeURIComponent(Qt.resolvedUrl("../../bin/eridu/pointer.py").toString().replace("file://", ""))]
        stdout: SplitParser {
            onRead: line => {
                const [output, ...n] = line.split(" "), [x, y, wide, tall] = n.map(Number);
                if (!(wide > 0 && tall > 0)) return;
                // Hyprland counts in scaled dots where the protocol asks for pixels
                const s = Wm.provider === "hyprland" ? Quickshell.screens.find(q => q.name === output) : null;
                root.live = true;
                root.moved(output, x / (s?.width ?? wide), y / (s?.height ?? tall));
            }
        }
        onRunningChanged: if (!running) root.live = false
    }
}
