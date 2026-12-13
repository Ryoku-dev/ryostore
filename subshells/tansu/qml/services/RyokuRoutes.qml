import QtQuick
import Quickshell

// What an upstream part opens when it asks for another part (the Apps screen,
// the overview). With the complete Tansu subshell running its phone answers;
// otherwise the request goes to the part the user selected through Ryoku's
// own route, whichever item provides it.
QtObject {
    function toggleAppsOn(screen) {
        if (PhoneLink.panel)
            PhoneLink.panel.toggleAppsOn(screen);
        else
            Quickshell.execDetached(["ryoku-shell", "launcher"]);
    }
    function toggleOn(screen) {
        Quickshell.execDetached(["ryoku-shell", "overview"]);
    }
}
