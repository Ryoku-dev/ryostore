import QtQuick
import Quickshell
import Quickshell.Hyprland
import Quickshell.Io
import Quickshell.Wayland
import ".."
import "../modules/common"
import "../services"
import "../services/notes"
import "../services/aiCore"
import "../services/dictationService"

// The desktop and bar hold one shared host; independent parts do not ship its apps.
Scope {
    id: root
    Component.onCompleted: GlobalStates.appHost = root
    Component.onDestruction: {
        if (GlobalStates.appHost === root)
            GlobalStates.appHost = null;
        // Nothing of an app stays behind when the shell goes or changes.
        for (const app of ["calculator", "calendar", "camera", "clock", "email", "filemanager", "gallery", "monitor", "music", "notes", "programs", "texteditor", "video", "weather"])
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

    function openNotesApp(noteId = ""): void {
        if (!(Config.options?.notes?.enable ?? true))
            return;
        const cleanNote = String(noteId ?? "").trim();
        root.start("notes", Config.options?.notes, ["-", "-"], [`II_NOTES_INITIAL_NOTE=${cleanNote}`], ["open", cleanNote]);
    }

    function closeNotesApp(): void {
        root.call("notes", "quit");
    }

    function toggleNotesApp(): void {
        root.toggle("notes", Config.options?.notes);
    }

    function openCameraApp(): void {
        if (!(Config.options?.cameraApp?.enable ?? true))
            return;
        root.start("camera", Config.options?.cameraApp, ["-", "-"], [], ["open"]);
    }

    function openMonitorApp(page = ""): void {
        if (!(Config.options?.monitorApp?.enable ?? true))
            return;
        const id = /^[a-z]+$/.test(String(page ?? "")) ? String(page) : "";
        root.start("monitor", Config.options?.monitorApp, ["-", "-"], [`II_MONITOR_PAGE=${id}`], id ? ["page", id] : ["open"]);
    }

    function closeMonitorApp(): void {
        root.call("monitor", "quit");
    }

    function toggleMonitorApp(): void {
        root.toggle("monitor", Config.options?.monitorApp);
    }

    function openProgramsApp(desktopId = ""): void {
        if (!(Config.options?.programsApp?.enable ?? true))
            return;
        const cleanId = String(desktopId ?? "").trim();
        root.start("programs", Config.options?.programsApp, ["1240", "780"],
            [`II_PROGRAMS_UNINSTALL=${encodeURIComponent(cleanId)}`], cleanId ? ["uninstall", cleanId] : ["open"]);
    }

    function closeProgramsApp(): void {
        root.call("programs", "quit");
    }

    function toggleProgramsApp(): void {
        root.toggle("programs", Config.options?.programsApp);
    }

    // Video and the text editor come with the maker's own start scripts.
    function script(folder, settings, args): void {
        if (!(settings?.enable ?? true))
            return;
        Quickshell.execDetached(["bash", `${Directories.scriptPath}/${folder}/launch.sh`,
            (settings?.openFloating ?? true) ? "--floating" : "--tiling", ...args]);
    }

    function openMusicApp(): void {
        root.script("ytmusic", Config.options?.musicApp, []);
    }

    function openVideoApp(path = ""): void {
        const cleanPath = String(path ?? "").trim();
        root.script("video", Config.options?.videoApp, cleanPath ? ["--", cleanPath] : []);
    }

    function openTextEditorApp(path = ""): void {
        const cleanPath = String(path ?? "").trim();
        root.script("texteditor", Config.options?.textEditorApp, cleanPath ? [cleanPath] : []);
    }

    function quitCalendar(): void {
        root.call("calendar", "quit");
    }

    function openCalculatorApp(page = "", expression = ""): void {
        if (!(Config.options?.calculatorApp?.enable ?? true))
            return;
        const cleanPage = ["calc", "history", "convert", "settings"].includes(page) ? page : "";
        const text = String(expression ?? "");
        root.start("calculator", Config.options?.calculatorApp, ["420", "820"],
            [`II_CALCULATOR_INITIAL_PAGE=${cleanPage}`, `II_CALCULATOR_EXPR=${encodeURIComponent(text)}`],
            text ? ["openExpr", text] : ["open", cleanPage]);
    }

    function openWeatherApp(page = ""): void {
        if (!(Config.options?.weatherApp?.enable ?? true))
            return;
        const cleanPage = String(page ?? "").trim();
        root.start("weather", Config.options?.weatherApp, ["-", "-"], [`II_WEATHER_INITIAL_PAGE=${cleanPage}`], ["open", cleanPage]);
    }

    function toggle(app, settings): void {
        if (!(settings?.enable ?? true))
            return;
        Quickshell.execDetached(["sh", root.launcher, "toggle", app, (settings?.openFloating ?? true) ? "1" : "0"]);
    }

    function closeCalculatorApp(): void {
        root.call("calculator", "quit");
    }

    function toggleCalculatorApp(): void {
        root.toggle("calculator", Config.options?.calculatorApp);
    }

    function closeWeatherApp(): void {
        root.call("weather", "quit");
    }

    function toggleWeatherApp(): void {
        root.toggle("weather", Config.options?.weatherApp);
    }

    IpcHandler {
        target: "calculatorApp"

        function open(): void {
            root.openCalculatorApp("");
        }

        function openPage(page: string): void {
            root.openCalculatorApp(page);
        }

        function quit(): void {
            root.closeCalculatorApp();
        }

        function toggle(): void {
            root.toggleCalculatorApp();
        }
    }

    GlobalShortcut {
        name: "calculatorAppOpen"
        description: "Opens the standalone ii Calculator app"
        onPressed: root.openCalculatorApp("")
    }

    GlobalShortcut {
        name: "calculatorAppToggle"
        description: "Toggles the standalone ii Calculator app"
        onPressed: root.toggleCalculatorApp()
    }

    IpcHandler {
        target: "weatherApp"

        function open(): void {
            root.openWeatherApp("");
        }

        function openPage(page: string): void {
            root.openWeatherApp(page);
        }

        function quit(): void {
            root.closeWeatherApp();
        }

        function toggle(): void {
            root.toggleWeatherApp();
        }
    }

    GlobalShortcut {
        name: "weatherAppOpen"
        description: "Opens the standalone ii Weather app"
        onPressed: root.openWeatherApp("")
    }

    GlobalShortcut {
        name: "weatherAppToggle"
        description: "Toggles the standalone ii Weather app"
        onPressed: root.toggleWeatherApp()
    }

    // What the notes app asks the shell to do, and the ways in upstream gives it.
    IpcHandler {
        target: "notes"

        function open(): void {
            root.openNotesApp("");
        }

        function openNote(noteId: string): void {
            root.openNotesApp(noteId);
        }

        function close(): void {
            root.closeNotesApp();
        }

        function quit(): void {
            root.closeNotesApp();
        }

        function toggle(): void {
            root.toggleNotesApp();
        }

        function capture(text: string): string {
            const result = NotesService.create("", String(text ?? ""), null);
            return result.ok ? "ok" : String(result.error ?? "failed");
        }

        function trash(noteId: string): string {
            return NotesService.deleteNote(String(noteId ?? "")) ? "ok" : "unknownNote";
        }

        function list(): string {
            return NotesService.notes.map(note => `${note.id}\t${note.title}`).join("\n");
        }

        function setState(key: string, valueJson: string): void {
            const clean = String(key ?? "").trim();
            if (!clean || !Persistent.ready || !Persistent.states.notes)
                return;
            let val;
            try {
                val = JSON.parse(valueJson);
            } catch (e) {
                return;
            }
            if (Persistent.states.notes[clean] !== undefined)
                Persistent.states.notes[clean] = val;
        }

        function toggleDriveBackup(): void {
            NotesSync.toggleDriveBackup();
        }

        function toggleDictation(): void {
            DictationService.toggle();
        }
    }

    // AI text in the apps runs in the shell, which holds the keys and the models.
    IpcHandler {
        target: "aiTask"

        function info(): string {
            return Ai.aiTaskInfo();
        }

        function start(taskId: string, specPath: string): string {
            return Ai.startBridgeTask(String(taskId ?? ""), String(specPath ?? ""));
        }

        function cancel(taskId: string): string {
            return Ai.cancelBridgeTask(String(taskId ?? ""));
        }
    }

    GlobalShortcut {
        name: "notesOpen"
        description: "Opens the standalone Notes app"
        onPressed: root.openNotesApp("")
    }

    GlobalShortcut {
        name: "notesToggle"
        description: "Toggles the standalone Notes app"
        onPressed: root.toggleNotesApp()
    }

    GlobalShortcut {
        name: "notesClose"
        description: "Closes the standalone Notes app"
        onPressed: root.closeNotesApp()
    }

    IpcHandler {
        target: "cameraApp"

        function open(): void {
            root.openCameraApp();
        }

        function quit(): void {
            root.call("camera", "quit");
        }
    }

    GlobalShortcut {
        name: "cameraOpen"
        description: "Opens the standalone Camera app"
        onPressed: root.openCameraApp()
    }

    IpcHandler {
        target: "monitorApp"

        function open(): void {
            root.openMonitorApp("");
        }

        function openPage(page: string): void {
            root.openMonitorApp(page);
        }

        function close(): void {
            root.closeMonitorApp();
        }

        function quit(): void {
            root.closeMonitorApp();
        }

        function toggle(): void {
            root.toggleMonitorApp();
        }
    }

    GlobalShortcut {
        name: "monitorAppOpen"
        description: "Opens the standalone System Monitor app"
        onPressed: root.openMonitorApp("")
    }

    GlobalShortcut {
        name: "monitorAppToggle"
        description: "Toggles the standalone System Monitor app"
        onPressed: root.toggleMonitorApp()
    }

    IpcHandler {
        target: "music"

        function open(): void {
            root.openMusicApp();
        }

        function quit(): void {
            root.call("music", "quit");
        }

        function toggle(): void {
            root.call("music", "toggle");
        }

        function next(): void {
            root.call("music", "next");
        }

        function previous(): void {
            root.call("music", "previous");
        }
    }

    GlobalShortcut {
        name: "musicOpen"
        description: "Opens the standalone Music app"
        onPressed: root.openMusicApp()
    }

    IpcHandler {
        target: "programsApp"

        function open(): void {
            root.openProgramsApp("");
        }

        function uninstall(desktopId: string): void {
            root.openProgramsApp(desktopId);
        }

        function close(): void {
            root.closeProgramsApp();
        }

        function quit(): void {
            root.closeProgramsApp();
        }

        function toggle(): void {
            root.toggleProgramsApp();
        }
    }

    GlobalShortcut {
        name: "programsAppOpen"
        description: "Opens the standalone Programs app"
        onPressed: root.openProgramsApp("")
    }

    GlobalShortcut {
        name: "programsAppToggle"
        description: "Toggles the standalone Programs app"
        onPressed: root.toggleProgramsApp()
    }

    IpcHandler {
        target: "video"

        function open(): void {
            root.openVideoApp("");
        }

        function openPath(path: string): void {
            root.openVideoApp(path);
        }

        function quit(): void {
            root.call("video", "quit");
        }
    }

    GlobalShortcut {
        name: "videoOpen"
        description: "Opens the standalone Video player"
        onPressed: root.openVideoApp("")
    }

    IpcHandler {
        target: "texteditor"

        function open(path: string): void {
            root.openTextEditorApp(path);
        }

        function quit(): void {
            root.call("texteditor", "quit");
        }
    }

    GlobalShortcut {
        name: "textEditorOpen"
        description: "Opens the standalone Text editor"
        onPressed: root.openTextEditorApp("")
    }

    IpcHandler {
        target: "soundPreview"

        function event(theme: string, name: string): void {
            SoundService.preview(theme, name);
        }

        function file(path: string): void {
            SoundService.previewFile(path);
        }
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
