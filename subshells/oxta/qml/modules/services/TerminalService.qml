pragma Singleton
pragma ComponentBehavior: Bound
import QtQuick
import Quickshell

// Ryoku adapter for Ambxst's TerminalService: the same execDetached(shellCmd)
// API, run in the terminal the user picked in Ryoku Settings > Default apps.
// Upstream kept its own terminal choice (Config.general.terminal, plus a
// $TERMINAL/$COMMAND template for emulators without `-e`); Ryoku owns that
// choice system-wide, and `ryoku-app terminal --` already hands a program over
// the way each emulator takes one (trailing argv, `start --`, or `-e`). The
// general.terminal* keys stay in Config but nothing reads them; the settings
// window's Terminal section opens Ryoku's Default apps page instead.
Singleton {
    id: root

    function execDetached(shellCmd) {
        if (!shellCmd)
            return;
        Quickshell.execDetached(["ryoku-app", "terminal", "--", "bash", "-c", shellCmd]);
    }
}
