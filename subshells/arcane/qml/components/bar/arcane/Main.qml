pragma ComponentBehavior: Bound
import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Wayland
import shell.services as R
import stage as Stage
import "../../../shared" as S
import "Cards.js" as C

Item {
    id: root
    required property var modelData
    width: 0
    height: 0
    readonly property string output: modelData ? modelData.name : ""
    property bool opened: false
    property bool quickOnly: false
    property string selection: ""
    property bool grimoireOpen: false
    property string panel: ""
    readonly property bool motion: settings.motion && !R.Perf.reduceMotion

    function draw(id) {
        quickOnly = false;
        if (opened && id === "") { close(); return; }
        if (opened && !grimoireOpen && panel === "" && reading.item && id !== "") {
            reading.item.choose(id);
            reading.item.activate();
            return;
        }
        panel = "";
        selection = id;
        grimoireOpen = false;
        opened = true;
    }
    function close() { quickOnly = false; opened = false; selection = ""; grimoireOpen = false; panel = ""; }
    function openPanel(name) { selection = ""; grimoireOpen = false; panel = name; opened = true; }

    IpcHandler {
        target: "arcane-"+root.output
        function openCard(id: string): void {
            if (!C.cards.some(c=>c.id===id)) return;
            root.draw(id);
            root.quickOnly = true;
        }
    }
    S.ArcanePalette { id: scheme; night: settings.darkPaper }
    FileView {
        id: settingsFile
        blockLoading: true
        path: (Quickshell.env("XDG_CONFIG_HOME") || Quickshell.env("HOME")+"/.config")+"/ryoku/subshells/arcane/settings.json"
        watchChanges: true
        printErrors: false
        onFileChanged: reload()
        adapter: JsonAdapter {
            id: settings
            property bool motion: true
            property bool darkPaper: false
            property bool showMedia: true
            property bool showWeather: true
            property string barStyle: "framed"
            property string barLayout: "spread"
            property string fitAlignment: "center"
            property var moduleOrder: C.moduleIds.slice()
            property var hiddenModules: []
            property var modulePositions: ({})
            property string deckDepth: "balanced"
            property var previousChimes: ({})
        }
    }
    PanelWindow {
        id: barWindow
        screen: root.modelData
        anchors { top: true; left: true; right: true }
        color: "transparent"
        implicitHeight: 54
        exclusiveZone: 54
        WlrLayershell.layer: WlrLayer.Top
        WlrLayershell.namespace: "ryoku-bar"
        WlrLayershell.keyboardFocus: WlrKeyboardFocus.None
        Bar {
            anchors.fill: parent
            anchors.margins: 3
            colors: scheme
            output: root.output
            motion: root.motion
            opened: root.opened
            showMedia: settings.showMedia
            showWeather: settings.showWeather
            barStyle: settings.barStyle
            barLayout: settings.barLayout
            fitAlignment: settings.fitAlignment
            moduleOrder: settings.moduleOrder
            hiddenModules: settings.hiddenModules
            modulePositions: settings.modulePositions
            onDraw: card => root.draw(card)
            onSettingsRequested: root.openPanel("settings")
            onWallpapersRequested: root.openPanel("wallpapers")
        }
        Component.onCompleted: {
            R.Shells.activeBarEdge = "top";
            Stage.GlobalStates.setBarInset(root.output, "arcane", "top", exclusiveZone);
        }
        Component.onDestruction: Stage.GlobalStates.setBarInset(root.output, "arcane", "", 0)
    }
    PanelWindow {
        id: readingWindow
        screen: root.modelData
        visible: root.opened
        anchors { top: true; bottom: true; left: true; right: true }
        color: "transparent"
        exclusionMode: ExclusionMode.Ignore
        WlrLayershell.layer: WlrLayer.Overlay
        WlrLayershell.namespace: "ryoku-arcane-reading"
        WlrLayershell.keyboardFocus: root.opened ? WlrKeyboardFocus.Exclusive : WlrKeyboardFocus.None
        Item {
            anchors.fill: parent
            focus: root.opened
            Keys.onEscapePressed: root.close()

            MouseArea { anchors.fill: parent; onClicked: root.close() }
            Loader {
                id: reading
                active: root.opened
                anchors.horizontalCenter: parent.horizontalCenter
                y: root.grimoireOpen ? Math.max(16,parent.height*0.19) : (parent.height-height)/2
                width: Math.max(0,Math.min(root.panel === "settings" ? 690 : root.panel === "wallpapers" ? 1120 : root.grimoireOpen ? 620 : 920,parent.width-24))
                height: Math.max(0,Math.min(root.panel === "settings" ? 740 : root.panel === "wallpapers" ? 650 : root.grimoireOpen ? 430 : 720,parent.height-(root.grimoireOpen ? parent.height*0.19+24 : 24)))
                sourceComponent: root.panel === "settings" ? settingsPanel : root.panel === "wallpapers" ? wallpaperPanel : root.grimoireOpen ? book : deck
                Component {
                    id: deck
                    Reading {
                        colors: scheme
                        output: root.output
                        motion: root.motion
                        depth: settings.deckDepth
                        quickOnly: root.quickOnly
                        onCloseRequested: root.close()
                        onGrimoireRequested: root.grimoireOpen = true
                        onSettingsRequested: root.openPanel("settings")
                        Component.onCompleted: if (root.selection !== "") { choose(root.selection); activate(); }
                    }
                }
                Component {
                    id: settingsPanel
                    SettingsPanel {
                        colors: scheme
                        prefs: settings
                        onChanged: settingsFile.writeAdapter()
                        onCloseRequested: root.close()
                        onWallpapersRequested: root.openPanel("wallpapers")
                    }
                }
                Component {
                    id: wallpaperPanel
                    WallpaperPanel { colors: scheme; output: root.output; onCloseRequested: root.close() }
                }
                Component {
                    id: book
                    S.GrimoireController { onCloseRequested: root.close() }
                }
            }
        }
    }
}
