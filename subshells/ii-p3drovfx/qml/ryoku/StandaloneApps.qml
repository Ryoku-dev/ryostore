import QtQuick
import Quickshell
import Quickshell.Hyprland
import Quickshell.Io
import Quickshell.Wayland
import ".."
import "../modules/common"

// The desktop and bar hold one shared host; independent parts do not ship its apps.
Scope {
    id: root
    Component.onCompleted: GlobalStates.appHost = root
    Component.onDestruction: {
        if (GlobalStates.appHost === root)
            GlobalStates.appHost = null;
    }

    /// Standalone Clock app (apps/clock.qml). Runs in its own qs -p process so closing it
    /// returns 100% of its memory to the OS while alarms/timers keep running in the shell.
    function openClockApp(tab = ""): void {
        if (!(Config.options?.clockApp?.enable ?? true))
            return;
        const entry = Directories.shellPath("apps/clock.qml");
        const cleanTab = String(tab ?? "").trim();
        const floating = Config.options?.clockApp?.openFloating ?? true;
        const launchScript = floating
            ? "hyprctl dispatch \"hl.dsp.exec_cmd(\\\"[float; center] env II_CLOCK_INITIAL_TAB=$TAB qs -p $ENTRY\\\")\" 2>/dev/null | grep -qi '^ok' || hyprctl dispatch exec \"[float; center] env II_CLOCK_INITIAL_TAB=$TAB qs -p $ENTRY\" 2>/dev/null | grep -qi '^ok' || II_CLOCK_INITIAL_TAB=\"$TAB\" setsid -f qs -p \"$ENTRY\" >/dev/null 2>&1 </dev/null"
            : "II_CLOCK_INITIAL_TAB=\"$TAB\" setsid -f qs -p \"$ENTRY\" >/dev/null 2>&1 </dev/null";
        Quickshell.execDetached([
            "bash", "-c",
            "ENTRY=\"$1\"; TAB=\"$2\"; qs -p \"$ENTRY\" ipc call clock open \"$TAB\" >/dev/null 2>&1 || { " + launchScript + "; }",
            "--", entry, cleanTab
        ]);
    }

    function closeClockApp(): void {
        Quickshell.execDetached(["qs", "-p", Directories.shellPath("apps/clock.qml"), "ipc", "call", "clock", "quit"]);
    }

    function toggleClockApp(): void {
        const entry = Directories.shellPath("apps/clock.qml");
        Quickshell.execDetached([
            "bash", "-c",
            "ENTRY=\"$1\"; qs -p \"$ENTRY\" ipc call clock quit >/dev/null 2>&1 || qs -c ii ipc call clock open >/dev/null 2>&1",
            "--", entry
        ]);
    }

    /// Standalone Email app (apps/email.qml). Runs in its own qs -p process so closing it
    /// returns 100% of its memory to the OS; reuses the running instance via IPC when open.
    function openEmailApp(tab = "", composeTo = "", composeSubject = ""): void {
        if (!(Config.options?.emailApp?.enable ?? true))
            return;
        const entry = Directories.shellPath("apps/email.qml");
        const cleanTab = String(tab ?? "").trim();
        const cleanTo = String(composeTo ?? "").trim();
        const cleanSubject = String(composeSubject ?? "").trim();
        const floating = Config.options?.emailApp?.openFloating ?? true;
        const launchScript = floating
            ? "hyprctl dispatch \"hl.dsp.exec_cmd(\\\"[float; center] env II_EMAIL_INITIAL_TAB=$TAB qs -p $ENTRY\\\")\" 2>/dev/null | grep -qi '^ok' || hyprctl dispatch exec \"[float; center] env II_EMAIL_INITIAL_TAB=$TAB qs -p $ENTRY\" 2>/dev/null | grep -qi '^ok' || II_EMAIL_INITIAL_TAB=\"$TAB\" setsid -f qs -p \"$ENTRY\" >/dev/null 2>&1 </dev/null"
            : "II_EMAIL_INITIAL_TAB=\"$TAB\" setsid -f qs -p \"$ENTRY\" >/dev/null 2>&1 </dev/null";
        if (cleanTo.length > 0 || cleanSubject.length > 0) {
            Quickshell.execDetached([
                "bash", "-c",
                "ENTRY=\"$1\"; TAB=compose; qs -p \"$ENTRY\" ipc call email compose \"$2\" \"$3\" >/dev/null 2>&1 || { " + launchScript + "; }",
                "--", entry, cleanTo, cleanSubject
            ]);
            return;
        }
        Quickshell.execDetached([
            "bash", "-c",
            "ENTRY=\"$1\"; TAB=\"$2\"; qs -p \"$ENTRY\" ipc call email open \"$TAB\" >/dev/null 2>&1 || { " + launchScript + "; }",
            "--", entry, cleanTab
        ]);
    }

    /// Standalone Calendar app (apps/calendar.qml). Runs in its own qs -p process so closing it
    /// returns 100% of its memory to the OS; reuses the running instance via IPC when open.
    function openCalendarApp(dateStr = "", mode = ""): void {
        if (!(Config.options?.calendarApp?.enable ?? true))
            return;
        const entry = Directories.shellPath("apps/calendar.qml");
        const cleanDate = String(dateStr ?? "").trim();
        const cleanMode = String(mode ?? "").trim();
        const floating = Config.options?.calendarApp?.openFloating ?? true;
        const launchScript = floating
            ? "hyprctl dispatch \"hl.dsp.exec_cmd(\\\"[float; center] env II_CALENDAR_INITIAL_DATE=$DATE II_CALENDAR_INITIAL_MODE=$MODE qs -p $ENTRY\\\")\" 2>/dev/null | grep -qi '^ok' || hyprctl dispatch exec \"[float; center] env II_CALENDAR_INITIAL_DATE=$DATE II_CALENDAR_INITIAL_MODE=$MODE qs -p $ENTRY\" 2>/dev/null | grep -qi '^ok' || II_CALENDAR_INITIAL_DATE=\"$DATE\" II_CALENDAR_INITIAL_MODE=\"$MODE\" setsid -f qs -p \"$ENTRY\" >/dev/null 2>&1 </dev/null"
            : "II_CALENDAR_INITIAL_DATE=\"$DATE\" II_CALENDAR_INITIAL_MODE=\"$MODE\" setsid -f qs -p \"$ENTRY\" >/dev/null 2>&1 </dev/null";
        if (cleanDate.length > 0) {
            Quickshell.execDetached([
                "bash", "-c",
                "ENTRY=\"$1\"; DATE=\"$2\"; MODE=\"$3\"; qs -p \"$ENTRY\" ipc call calendar openDate \"$DATE\" >/dev/null 2>&1 || { " + launchScript + "; }",
                "--", entry, cleanDate, cleanMode
            ]);
            return;
        }
        Quickshell.execDetached([
            "bash", "-c",
            "ENTRY=\"$1\"; DATE=\"\"; MODE=\"$2\"; qs -p \"$ENTRY\" ipc call calendar open \"$MODE\" >/dev/null 2>&1 || { " + launchScript + "; }",
            "--", entry, cleanMode
        ]);
    }

    /// Standalone Gallery app (apps/gallery.qml). Runs in its own qs -p process so closing it
    /// returns 100% of its memory to the OS; reuses the running instance via IPC when open.
    function openGalleryApp(tab = "", path = ""): void {
        if (!(Config.options?.galleryApp?.enable ?? true))
            return;
        const entry = Directories.shellPath("apps/gallery.qml");
        const cleanTab = String(tab ?? "").trim();
        const cleanPath = String(path ?? "").trim();
        const floating = Config.options?.galleryApp?.openFloating ?? true;
        const launchScript = floating
            ? "hyprctl dispatch \"hl.dsp.exec_cmd(\\\"[float; center; size 1240 780] env II_GALLERY_INITIAL_TAB=$TAB qs -p $ENTRY\\\")\" 2>/dev/null | grep -qi '^ok' || hyprctl dispatch exec \"[float; center; size 1240 780] env II_GALLERY_INITIAL_TAB=$TAB qs -p $ENTRY\" 2>/dev/null | grep -qi '^ok' || II_GALLERY_INITIAL_TAB=\"$TAB\" setsid -f qs -p \"$ENTRY\" >/dev/null 2>&1 </dev/null"
            : "II_GALLERY_INITIAL_TAB=\"$TAB\" setsid -f qs -p \"$ENTRY\" >/dev/null 2>&1 </dev/null";
        if (cleanPath.length > 0) {
            Quickshell.execDetached([
                "bash", "-c",
                "ENTRY=\"$1\"; TAB=\"$2\"; FILE=\"$3\"; qs -p \"$ENTRY\" ipc call gallery openPath \"$FILE\" >/dev/null 2>&1 || { " + launchScript + "; }",
                "--", entry, cleanTab, cleanPath
            ]);
            return;
        }
        Quickshell.execDetached([
            "bash", "-c",
            "ENTRY=\"$1\"; TAB=\"$2\"; qs -p \"$ENTRY\" ipc call gallery open \"$TAB\" >/dev/null 2>&1 || { " + launchScript + "; }",
            "--", entry, cleanTab
        ]);
    }

    /// Standalone File Manager app (apps/filemanager.qml). Runs in its own qs -p process so closing
    /// it returns 100% of its memory to the OS; reuses the running instance via IPC when open.
    function openFileManagerApp(path = "", newTab = false): void {
        if (!(Config.options?.fileManagerApp?.enable ?? true))
            return;
        const entry = Directories.shellPath("apps/filemanager.qml");
        const cleanPath = String(path ?? "").trim();
        const floating = Config.options?.fileManagerApp?.openFloating ?? true;
        const launchScript = floating
            ? "hyprctl dispatch \"hl.dsp.exec_cmd(\\\"[float; center; size 1800 860] env II_FILEMANAGER_INITIAL_PATH=$TARGET qs -p $ENTRY\\\")\" 2>/dev/null | grep -qi '^ok' || hyprctl dispatch exec \"[float; center; size 1800 860] env II_FILEMANAGER_INITIAL_PATH=$TARGET qs -p $ENTRY\" 2>/dev/null | grep -qi '^ok' || II_FILEMANAGER_INITIAL_PATH=\"$TARGET\" setsid -f qs -p \"$ENTRY\" >/dev/null 2>&1 </dev/null"
            : "II_FILEMANAGER_INITIAL_PATH=\"$TARGET\" setsid -f qs -p \"$ENTRY\" >/dev/null 2>&1 </dev/null";
        const ipcMethod = newTab ? "openTab" : "open";
        Quickshell.execDetached([
            "bash", "-c",
            "ENTRY=\"$1\"; TARGET=\"$2\"; qs -p \"$ENTRY\" ipc call filemanager " + ipcMethod + " \"$TARGET\" >/dev/null 2>&1 || { " + launchScript + "; }",
            "--", entry, cleanPath
        ]);
    }

    function quitCalendar(): void {
        Quickshell.execDetached(["qs", "-p", Directories.shellPath("apps/calendar.qml"), "ipc", "call", "calendar", "quit"]);
    }

    IpcHandler {
        target: "email"

        function open(): void {
            root.openEmailApp("");
        }

        function openTab(tab: string): void {
            root.openEmailApp(tab);
        }

        function compose(to: string, subject: string): void {
            root.openEmailApp("compose", to, subject);
        }

        function quit(): void {
            Quickshell.execDetached(["qs", "-p", Directories.shellPath("apps/email.qml"), "ipc", "call", "email", "quit"]);
        }
    }

    GlobalShortcut {
        name: "emailOpen"
        description: "Opens the standalone Email app"
        onPressed: root.openEmailApp("")
    }

    GlobalShortcut {
        name: "calendarOpen"
        description: "Opens the standalone Calendar app"
        onPressed: root.openCalendarApp("")
    }

    IpcHandler {
        target: "clock"

        function open(): void {
            root.openClockApp("");
        }

        function openTab(tab: string): void {
            root.openClockApp(String(tab ?? ""));
        }

        function close(): void {
            root.closeClockApp();
        }

        function quit(): void {
            root.closeClockApp();
        }

        function toggle(): void {
            root.toggleClockApp();
        }
    }

    GlobalShortcut {
        name: "clockOpen"
        description: "Opens the standalone Clock app"
        onPressed: root.openClockApp("")
    }

    GlobalShortcut {
        name: "clockToggle"
        description: "Toggles the standalone Clock app"
        onPressed: root.toggleClockApp()
    }

    GlobalShortcut {
        name: "clockClose"
        description: "Closes the standalone Clock app"
        onPressed: root.closeClockApp()
    }

    IpcHandler {
        target: "gallery"

        function open(): void {
            root.openGalleryApp("");
        }

        function openTab(tab: string): void {
            root.openGalleryApp(tab);
        }

        function openPath(path: string): void {
            root.openGalleryApp("", path);
        }

        function quit(): void {
            Quickshell.execDetached(["qs", "-p", Directories.shellPath("apps/gallery.qml"), "ipc", "call", "gallery", "quit"]);
        }

        function setAvatar(path: string): void {
            const src = String(path ?? "").trim();
            if (!src || !Config.ready || !Config.options?.userProfile)
                return;
            const extMatch = /\.([a-zA-Z0-9]+)$/.exec(src);
            const ext = extMatch ? extMatch[1].toLowerCase() : "png";
            const dest = `${Directories.shellConfig}/profile.${ext}`;
            const pngDest = `${Directories.shellConfig}/profile.png`;
            Quickshell.execDetached([
                "sh", "-c",
                'mkdir -p "$1" && cp -f -- "$2" "$3" && cp -f -- "$2" "$4" && cp -f -- "$2" "$HOME/.face" 2>/dev/null || true',
                "sh", Directories.shellConfig, src, dest, pngDest
            ]);
            Config.options.userProfile.imageStyle = "custom";
            Config.options.userProfile.imagePath = "";
            Config.options.userProfile.imagePath = dest;
        }
    }

    GlobalShortcut {
        name: "galleryOpen"
        description: "Opens the standalone Gallery app"
        onPressed: root.openGalleryApp("")
    }

    IpcHandler {
        target: "filemanager"

        function open(): void {
            root.openFileManagerApp("");
        }

        function openPath(path: string): void {
            root.openFileManagerApp(String(path ?? ""), false);
        }

        function openTab(path: string): void {
            root.openFileManagerApp(String(path ?? ""), true);
        }

        function quit(): void {
            Quickshell.execDetached(["qs", "-p", Directories.shellPath("apps/filemanager.qml"), "ipc", "call", "filemanager", "quit"]);
        }
    }

    GlobalShortcut {
        name: "fileManagerOpen"
        description: "Opens the standalone File Manager app"
        onPressed: root.openFileManagerApp("")
    }
}
