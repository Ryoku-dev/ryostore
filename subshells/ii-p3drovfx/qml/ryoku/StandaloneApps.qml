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
        // Nothing of an app stays behind when the shell goes or changes.
        for (const app of ["calendar", "clock", "email", "filemanager", "gallery"])
            root.call(app, "quit");
    }

    // Every app starts through launch.sh: `qs -p apps/<app>.qml` would make apps/ the
    // root, and Quickshell then drops the imports that leave it.
    readonly property string launcher: Directories.shellPath("apps/ryoku/launch.sh")

    // Asks the running app, or starts one with `env` set. "-" keeps the app's own size.
    function start(app, settings, size, env, ipc): void {
        const floating = (settings?.openFloating ?? true) ? "1" : "0";
        Quickshell.execDetached(["env", ...env, "sh", root.launcher, "open", app, floating, ...size, ...ipc]);
    }

    function call(app, ...ipc): void {
        Quickshell.execDetached(["sh", root.launcher, "call", app, ...ipc]);
    }

    /// The apps run in their own processes, so closing one gives all its memory back
    /// while alarms and timers keep running in the shell.
    function openClockApp(tab = ""): void {
        if (!(Config.options?.clockApp?.enable ?? true))
            return;
        const cleanTab = String(tab ?? "").trim();
        root.start("clock", Config.options?.clockApp, ["-", "-"], [`II_CLOCK_INITIAL_TAB=${cleanTab}`], ["open", cleanTab]);
    }

    function closeClockApp(): void {
        root.call("clock", "quit");
    }

    function toggleClockApp(): void {
        const floating = (Config.options?.clockApp?.openFloating ?? true) ? "1" : "0";
        Quickshell.execDetached(["sh", root.launcher, "toggle", "clock", floating]);
    }

    function openEmailApp(tab = "", composeTo = "", composeSubject = ""): void {
        if (!(Config.options?.emailApp?.enable ?? true))
            return;
        const cleanTab = String(tab ?? "").trim();
        const cleanTo = String(composeTo ?? "").trim();
        const cleanSubject = String(composeSubject ?? "").trim();
        if (cleanTo.length > 0 || cleanSubject.length > 0)
            root.start("email", Config.options?.emailApp, ["-", "-"], ["II_EMAIL_INITIAL_TAB=compose"], ["compose", cleanTo, cleanSubject]);
        else
            root.start("email", Config.options?.emailApp, ["-", "-"], [`II_EMAIL_INITIAL_TAB=${cleanTab}`], ["open", cleanTab]);
    }

    // One message, asked for by the calendar dashboard's email links.
    function openEmailMessage(account = "", messageId = ""): void {
        if (!(Config.options?.emailApp?.enable ?? true))
            return;
        // Reuse a running window; otherwise launch it, then deliver the
        // message once its IPC answers (up to ~6 s).
        root.openEmailApp("");
        Quickshell.execDetached([
            "sh", "-c",
            "i=0; while [ $i -lt 24 ]; do sh \"$1\" call email openMessage \"$2\" \"$3\" && exit 0; i=$((i+1)); sleep 0.25; done",
            "--", root.launcher, String(account ?? ""), String(messageId ?? "")
        ]);
    }

    // The calendar app's Dashboard: openDashboard, openSpace, openTask, openHabit or openDates.
    function openCalendarDashboard(fn = "openDashboard", arg = ""): void {
        if (!(Config.options?.calendarApp?.enable ?? true))
            return;
        const functions = { openDashboard: "", openSpace: "space:", openTask: "task:", openHabit: "habit:", openDates: "dates:" };
        const cleanFn = Object.prototype.hasOwnProperty.call(functions, fn) ? fn : "openDashboard";
        const cleanArg = String(arg ?? "").trim();
        const target = cleanFn === "openDashboard" ? (cleanArg || "overview") : functions[cleanFn] + cleanArg;
        root.start("calendar", Config.options?.calendarApp, ["-", "-"],
            ["II_CALENDAR_INITIAL_MODE=dashboard", `II_CALENDAR_DASHBOARD=${target}`], [cleanFn, cleanArg]);
    }

    function openCalendarApp(dateStr = "", mode = ""): void {
        if (!(Config.options?.calendarApp?.enable ?? true))
            return;
        const cleanDate = String(dateStr ?? "").trim();
        const cleanMode = String(mode ?? "").trim();
        root.start("calendar", Config.options?.calendarApp, ["-", "-"],
            [`II_CALENDAR_INITIAL_DATE=${cleanDate}`, `II_CALENDAR_INITIAL_MODE=${cleanMode}`],
            cleanDate.length > 0 ? ["openDate", cleanDate] : ["open", cleanMode]);
    }

    function openGalleryApp(tab = "", path = ""): void {
        if (!(Config.options?.galleryApp?.enable ?? true))
            return;
        const cleanTab = String(tab ?? "").trim();
        const cleanPath = String(path ?? "").trim();
        root.start("gallery", Config.options?.galleryApp, ["1240", "780"],
            [`II_GALLERY_INITIAL_TAB=${cleanTab}`],
            cleanPath.length > 0 ? ["openPath", cleanPath] : ["open", cleanTab]);
    }

    function openFileManagerApp(path = "", newTab = false): void {
        if (!(Config.options?.fileManagerApp?.enable ?? true))
            return;
        const cleanPath = String(path ?? "").trim();
        root.start("filemanager", Config.options?.fileManagerApp, ["1800", "860"],
            [`II_FILEMANAGER_INITIAL_PATH=${cleanPath}`], [newTab ? "openTab" : "open", cleanPath]);
    }

    function quitCalendar(): void {
        root.call("calendar", "quit");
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
            root.call("email", "quit");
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
            root.call("gallery", "quit");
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
            root.call("filemanager", "quit");
        }
    }

    GlobalShortcut {
        name: "fileManagerOpen"
        description: "Opens the standalone File Manager app"
        onPressed: root.openFileManagerApp("")
    }
}
