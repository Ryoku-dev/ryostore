pragma Singleton
pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import Quickshell.Hyprland
import Quickshell.Io
import "../modules/common"
import "../modules/common/functions"

Singleton {
    id: root
    signal reloaded()
    signal welcomeKeyboardLayoutPersisted(bool success, string message)
    readonly property string configuratorScriptPath: Directories.shellPath("scripts/hyprland/hyprconfigurator.py")
    readonly property string welcomeKeyboardPersistenceScriptPath: Directories.shellPath("scripts/hyprland/persist_welcome_keyboard_layout.py")
    // Ryoku: its Hyprland never reads ~/.config/hypr/hyprland or hypr/custom, so both files live
    // in this subshell's folder and are applied to the running compositor from here.
    readonly property string shellOverridesPath: FileUtils.trimFileProtocol(`${Directories.shellConfig}/hypr-overrides.lua`)
    readonly property string customInputPath: FileUtils.trimFileProtocol(`${Directories.shellConfig}/hypr-input.lua`)
    property var configWriteQueue: []
    readonly property bool busy: root.configWriteQueue.length > 0 || configWriterProcess.running

    function set(key: string, value: var) {
        root._queueShellOverridesCommand(root._configurator(`--set ${root._shellQuote(key)} ${root._shellQuote(value)}`), false);
    }
    function setMany(entries: var, extras: var) {
        let args = ""
        for (let key in entries) args += `--set ${root._shellQuote(key)} ${root._shellQuote(entries[key])} `
        args += root._extraArgs(extras)
        root._queueShellOverridesCommand(root._configurator(args), false);
    }
    // This is deliberately separate from set/setMany: the latter belongs to
    // transient shellOverrides, while Welcome owns only its marker-delimited
    // block in custom/input.lua.
    function persistWelcomeKeyboardLayout(layout: string, variant: string): bool {
        if (layout.length === 0)
            return false;

        root._applyKeyboardLayoutRuntime(layout, variant);
        root._queueConfigWrite({
            kind: "welcomeKeyboard",
            layout: layout,
            variant: variant,
            command: [
                "python3",
                root.welcomeKeyboardPersistenceScriptPath,
                "--custom-input", root.customInputPath,
                "--shell-overrides", root.shellOverridesPath,
                "--layout", layout,
                "--variant", variant
            ]
        });
        return true;
    }
    function _applyKeyboardLayoutRuntime(layout: string, variant: string) {
        Quickshell.execDetached(["hyprctl", "eval", `hl.config({ input = { kb_layout = ${JSON.stringify(layout)}, kb_variant = ${JSON.stringify(variant)} } })`]);
    }
    // Everything that reaches the shell goes through _shellQuote: values include file names.
    function _configurator(args: string): string {
        return `python3 ${root._shellQuote(root.configuratorScriptPath)} --file ${root._shellQuote(root.shellOverridesPath)} ${args}`;
    }
    function _queueShellOverridesCommand(command: string, removes: bool) {
        // removing a line does not undo it in the compositor: reload, and configreloaded applies the rest
        const then = removes ? "hyprctl reload" : `hyprctl eval ${root._shellQuote(root._luaFor(root.shellOverridesPath))}`;
        root._queueConfigWrite({
            kind: "shellOverrides",
            command: ["bash", "-c", `${command} && ${then}`]
        });
    }
    function _queueConfigWrite(operation: var) {
        root.configWriteQueue = root.configWriteQueue.concat([operation]);
        root._startNextConfigWrite();
    }
    function _startNextConfigWrite() {
        if (configWriterProcess.running || configWriterProcess.activeOperation || root.configWriteQueue.length === 0)
            return;

        configWriterProcess.activeOperation = root.configWriteQueue[0];
        root.configWriteQueue = root.configWriteQueue.slice(1);
        configWriterProcess.command = configWriterProcess.activeOperation.command;
        configWriterProcess.running = true;
    }
    function reset(key: string) {
        root._queueShellOverridesCommand(root._configurator(`--reset ${root._shellQuote(key)}`), true);
    }
    function resetMany(keys: list<string>, extras: var) {
        let args = ""
        for (let i = 0; i < keys.length; i++) args += `--reset ${root._shellQuote(keys[i])} `
        args += root._extraArgs(extras)
        root._queueShellOverridesCommand(root._configurator(args), true);
    }
    function _extraArgs(extras: var): string {
        if (!extras) return ""
        let args = ""
        const addLines = extras.addLines ?? []
        const removeMatching = extras.removeMatching ?? []
        for (let i = 0; i < addLines.length; i++)
            args += `--add-line ${root._shellQuote(addLines[i])} `
        for (let i = 0; i < removeMatching.length; i++)
            args += `--remove-matching ${root._shellQuote(removeMatching[i])} `
        return args
    }
    function _shellQuote(value: var): string {
        return `'${String(value).replace(/'/g, `'\\''`)}'`
    }
    function _finishConfigWrite(success: bool, errorMessage: string) {
        const operation = configWriterProcess.activeOperation;
        if (!operation)
            return;

        configWriterProcess.activeOperation = null;
        if (operation.kind === "welcomeKeyboard") {
            if (success) {
                root._applyKeyboardLayoutRuntime(operation.layout, operation.variant);
                root.welcomeKeyboardLayoutPersisted(true, "");
            } else {
                root.welcomeKeyboardLayoutPersisted(false, errorMessage || "Could not save keyboard layout.");
            }
        } else if (success) {
            root.reloaded(); // option readers look again
        } else {
            console.warn(`[HyprlandConfig] write failed: ${errorMessage}`);
        }
        Qt.callLater(root._startNextConfigWrite);
    }
    function _luaFor(path: string): string {
        const file = JSON.stringify(path);
        return `local f = io.open(${file}) if f then f:close() dofile(${file}) end`;
    }
    function _apply() {
        for (const path of [root.customInputPath, root.shellOverridesPath])
            Quickshell.execDetached(["hyprctl", "eval", root._luaFor(path)]);
    }
    Component.onCompleted: root._apply()
    // The shell pushes its own rounding and gaps after a write or reload
    // (Appearance.applyHyprlandRules). What a mode wrote goes on top of that.
    function overridesGoLast() {
        lastWord.restart();
    }
    Timer {
        id: lastWord
        interval: 300 // the pushes are separate hyprctl processes
        onTriggered: Quickshell.execDetached(["hyprctl", "eval", root._luaFor(root.shellOverridesPath)])
    }
    Process {
        id: configWriterProcess
        property var activeOperation: null
        stderr: StdioCollector {
            id: configWriterErrors
        }
        onExited: (exitCode, exitStatus) => {
            root._finishConfigWrite(exitCode === 0, configWriterErrors.text.trim());
        }
        onRunningChanged: {
            if (!running)
                Qt.callLater(root._startNextConfigWrite);
        }
    }
    Connections {
        target: Hyprland
        function onRawEvent(event) {
            if (event.name != "configreloaded")
                return;
            root._apply();
            root.reloaded();
        }
    }
}
