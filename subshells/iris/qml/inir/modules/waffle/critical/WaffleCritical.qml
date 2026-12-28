pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import Quickshell.Io
import inir
import inir.modules.common
import inir.modules.shared.background
import inir.modules.waffle.state

Item {
    id: root

    Verbs {}

    /// Waffle quick settings: network, sound, brightness, toggles and media.
    IpcHandler {
        target: "wactionCenter"
        /// Open or close quick settings
        function toggle(): void { Panes.toggle("quick") }
        /// Close quick settings
        function close(): void { Panes.close("quick") }
        /// Open quick settings
        function open(): void { Panes.open("quick") }
    }

    /// Waffle notifications and calendar.
    IpcHandler {
        target: "wnotificationCenter"
        /// Open or close notifications and the calendar
        function toggle(): void { Panes.toggle("notices") }
        /// Close notifications and the calendar
        function close(): void { Panes.close("notices") }
        /// Open notifications and the calendar
        function open(): void { Panes.open("notices") }
    }

    /// Waffle widgets board.
    IpcHandler {
        target: "wwidgets"
        /// Open or close the widgets board
        function toggle(): void { Panes.toggle("board") }
        /// Close the widgets board
        function close(): void { Panes.close("board") }
        /// Open the widgets board
        function open(): void { Panes.open("board") }
    }

    component Panel: LazyLoader {
        required property string identifier
        property bool also: true
        active: Config.ready && (Config.options?.enabledPanels ?? []).includes(identifier) && also
    }

    Panel {
        identifier: "wBackground"
        component: Background { family: "waffle" }
    }
    Panel {
        identifier: "wBackdrop"
        also: Config.options?.waffles?.background?.backdrop?.enable ?? true
        component: Backdrop { family: "waffle" }
    }
}
