import QtQuick
import Quickshell
import shell.services as Ryoku
import "../../../services"

// What the upstream bar calls its `quickPanel` and `picker`. While the complete
// Tansu subshell runs, its phone (PhoneLink.panel) answers. With the bar chosen on
// its own, the notification key and status pill open Ryoku's control menu, the
// counts come from Ryoku's notification server, and the wallpaper key opens the
// selected wallpaper picker through Ryogami.
QtObject {
    id: link

    readonly property var panel: PhoneLink.panel

    readonly property bool hotEdge: link.panel ? link.panel.hotEdge : false
    readonly property real hotWidth: link.panel ? link.panel.hotWidth : 360
    readonly property real hotHeight: link.panel ? link.panel.hotHeight : 4

    readonly property QtObject standaloneNotifications: QtObject {
        readonly property int count: Ryoku.Notifs.history.length
    }
    readonly property QtObject standaloneSource: QtObject {
        readonly property bool notificationsOn: !Ryoku.Notifs.dnd
    }
    readonly property var notificationSource: link.panel ? link.panel.notificationSource : link.standaloneNotifications
    readonly property var source: link.panel ? link.panel.source : link.standaloneSource

    function toggleOn(screen) {
        if (link.panel)
            link.panel.toggleOn(screen);
        else
            Ryoku.SidebarState.toggle(screen);
    }

    readonly property QtObject picker: QtObject {
        function openOn(screen, which) {
            if (link.panel)
                link.panel.openWallpapers(screen, which);
            else
                Quickshell.execDetached(["ryogami", "wallpaper", "ui"]);
        }
        function toggleOn(screen, which) {
            if (link.panel)
                link.panel.toggleWallpapersOn(screen, which);
            else
                Quickshell.execDetached(["ryogami", "wallpaper", "ui"]);
        }
    }
}
