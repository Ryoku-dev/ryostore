import QtQuick
import Quickshell
import Ryoku.Ui.Singletons
import "../../../end4pc"
import "../../../end4pc/modules/common/panels/lock"
import "../../../end4pc/modules/ii/lock"

// end-4-PC's lock screen, drawn by Ryoku's lock process on each locked output.
// PAM, the session lock and suspend protection stay Ryoku's: the surface signs in
// only through the `lock` object Ryoku hands it.
Item {
    id: root
    property var screen: null
    property var lock: null

    LockContext {
        id: context
        lockApi: root.lock
        onUnlocked: targetAction => {
            // The surface's power buttons ask for a password first; once it
            // checks out the session action runs through Ryoku's session verbs.
            if (targetAction === LockContext.ActionEnum.Poweroff)
                Bus.call("session.shutdown", {});
            else if (targetAction === LockContext.ActionEnum.Reboot)
                Bus.call("session.reboot", {});
            context.reset();
        }
    }

    // end-4's own wallpaper path starts empty, which left the screen black. The person's
    // wallpaper (Ryogami's still, never the video) lies under the surface; end-4's own
    // covers it once set, and the password field never waits for either.
    readonly property string shellDir: (Quickshell.env("RYOKU_SHELL_DIR")
        || (Quickshell.env("XDG_CONFIG_HOME") || Quickshell.env("HOME") + "/.config")) + "/quickshell"
    Loader {
        id: feed
        Component.onCompleted: setSource("file://" + root.shellDir + "/shell/modules/wallpaper/Wallpaper.qml", { screen: root.screen })
    }
    Image {
        anchors.fill: parent
        source: feed.item?.wallpaperUrl ?? ""
        fillMode: Image.PreserveAspectCrop
        asynchronous: true
    }

    LockSurface {
        anchors.fill: parent
        context: context
        active: true
    }

    Component.onCompleted: GlobalStates.screenLocked = true
}
