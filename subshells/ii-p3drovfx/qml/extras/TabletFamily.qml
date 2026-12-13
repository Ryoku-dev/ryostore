import QtQuick
import Quickshell
import Quickshell.Wayland
import shell.services as R
import "../ryoku"
import "../services"
import "../modules/common"
import "../modules/tablet/appWindow"
import "../modules/tablet/homeScreen"
import "../modules/tablet/hubMode"
import "../modules/tablet/liveDraw"
import "../modules/tablet/navigation"
import "../modules/tablet/setup"
import "../modules/tablet/sidebarDashboard"
import "../modules/tablet/windows"
import "../modules/ii/usage"
import "../modules/ii/modes"
import "../modules/ii/cheatsheet"
import "../modules/ii/cheatsheet/commands"
import "../modules/ii/notes"
import "../modules/ii/sidebarPolicies"
import "../modules/ii/sidebarPolicies/phone"
import ".."
import "../services/penMode"
import "../services/touchGestureService"

// The tablet family's own surfaces that are not Ryoku parts, as upstream's
// panelFamilies/TabletFamily.qml loads them while panelFamily is "tablet". Its other
// surfaces are Ryoku parts the ii-p3drovfx-tablet preset selects: the status bar is
// the item's bar (pinned to the top), the app drawer the launcher, Recents the
// overview, the taskbar the dock, the shade the control menu, and ii's lock,
// session screen, polkit prompt, OSD and notifications. The borrowed ii panels are
// claimed by extras/Main.qml with this family's conditions. The wallpaper is
// Ryogami's and the desktop widgets are Ryoku's Desktop, so the home-screen icons
// get a surface of their own here instead of riding ii's widget canvas.
Scope {
    id: root

    // Hyprland IPC/shortcut names whose actions differ from ii: Super opens the drawer,
    // the overview shortcut opens Recents, the policies key opens the first policies app.
    TabletSystemKeybinds {}

    // ── Home screen ─────────────────────────────────────────────────────────
    // The swipe between workspaces (the workspaces are the home screens)
    PanelClaim {
        name: "tabletHomeScreen"
        path: "modules/tablet/homeScreen/TabletHomeScreen.qml"
    }

    // The home screen's app icons, pairs and folders on each screen, above the wallpaper.
    // Upstream injects them into ii's widget canvas; that canvas is Ryoku's Desktop here,
    // so they get a bottom-layer surface that takes input only where an icon (or an open
    // folder) is, leaving the rest of the desktop to Ryoku.
    Variants {
        model: Quickshell.screens

        PanelWindow {
            id: homeWindow
            required property var modelData

            screen: homeWindow.modelData
            visible: Config.ready && !GlobalStates.screenLocked
            color: "transparent"
            exclusionMode: ExclusionMode.Ignore
            WlrLayershell.layer: WlrLayer.Bottom
            WlrLayershell.namespace: "quickshell:tabletHomeIcons"
            anchors {
                top: true
                bottom: true
                left: true
                right: true
            }

            readonly property var folderDialog: homeIcons.children.find(child => child && child.folderData !== undefined) ?? null
            readonly property bool folderOpen: homeWindow.folderDialog !== null && homeWindow.folderDialog.visible
            readonly property rect iconsBounds: {
                const icons = homeIcons.icons ?? [];
                if (icons.length === 0)
                    return Qt.rect(0, 0, 0, 0);
                let x1 = Infinity, y1 = Infinity, x2 = -Infinity, y2 = -Infinity;
                for (const icon of icons) {
                    x1 = Math.min(x1, icon.x);
                    y1 = Math.min(y1, icon.y);
                    x2 = Math.max(x2, icon.x + homeIcons.cellSize);
                    y2 = Math.max(y2, icon.y + homeIcons.cellSize);
                }
                return Qt.rect(x1, y1, x2 - x1, y2 - y1);
            }

            mask: Region {
                item: homeWindow.folderOpen ? homeIcons : iconsHitBox
            }

            Item {
                id: iconsHitBox
                x: homeWindow.iconsBounds.x
                y: homeWindow.iconsBounds.y
                width: homeWindow.iconsBounds.width
                height: homeWindow.iconsBounds.height
            }

            TabletHomeIconsLayer {
                id: homeIcons
                anchors.fill: parent
            }
        }
    }

    Connections {
        target: TabletHomeIcons
        function onRevisionChanged() {
            GlobalStates.homeScreenAppsRevision++;
        }
    }

    // ── Shell surfaces presented as apps ────────────────────────────────────
    // Listed in the drawer next to real applications; ii's standalone content is hosted
    // in TabletAppWindow, a normal client window rather than an overlay.
    PanelClaim {
        name: "tabletAppWindows"
        path: "modules/tablet/appWindow/TabletAppWindows.qml"
    }

    Component {
        id: usageAppContent
        UsageAppContent {
            embedded: true
        }
    }
    Component {
        id: modesAppContent
        ModesAppContent {
            embedded: true
        }
    }
    Component { id: timetableAppContent; CheatsheetTimetable {} }
    Component { id: keybindsAppContent; CheatsheetKeybinds {} }
    Component { id: elementsAppContent; CheatsheetPeriodicTable {} }
    Component { id: aminoAcidsAppContent; CheatsheetAminoAcids {} }
    Component { id: commandsAppContent; CheatsheetCommands {} }
    Component { id: workspacesAppContent; CheatsheetWorkspaces {} }
    Component { id: emailAppContent; CheatsheetEmail {} }
    Component { id: typingTestAppContent; CheatsheetTypingTest {} }
    Component { id: devToolsAppContent; CheatsheetDevTools {} }
    Component { id: notesAppContent; NotesAppContent {} }
    Component { id: policiesIntelligence; AiChat {} }
    Component { id: policiesTranslator; Translator {} }
    Component { id: policiesMedia; SidebarPlayerControl {} }
    Component { id: policiesWallpapers; WallpaperBrowserUI {} }
    Component { id: policiesAnime; Anime {} }
    Component { id: policiesPhone; Phone {} }

    Component.onCompleted: {
        TabletSystemApps.hostedContent = {
            "usage": usageAppContent,
            "modes": modesAppContent,
            "timetable": timetableAppContent,
            "keybinds": keybindsAppContent,
            "elements": elementsAppContent,
            "aminoAcids": aminoAcidsAppContent,
            "commands": commandsAppContent,
            "workspaces": workspacesAppContent,
            "email": emailAppContent,
            "typingTest": typingTestAppContent,
            "devTools": devToolsAppContent,
            "policies.intelligence": policiesIntelligence,
            "policies.translator": policiesTranslator,
            "policies.media": policiesMedia,
            "policies.wallpapers": policiesWallpapers,
            "policies.anime": policiesAnime,
            "policies.phone": policiesPhone,
            "notes": notesAppContent
        };
        GlobalStates.addAppToHomeScreenHandler = (appId, x, y) => {
            const workspace = TabletHomeIcons.currentWorkspace;
            if (x !== undefined && y !== undefined) {
                TabletHomeIcons.add(workspace, appId, x, y);
            } else {
                const slot = TabletHomeIcons.nextFreeSlot(workspace, 8);
                TabletHomeIcons.add(workspace, appId, slot.x, slot.y);
            }
        };
        GlobalStates.addAppPairToHomeScreenHandler = (app1, app2, name) => {
            const ws = TabletHomeIcons.currentWorkspace;
            const slot = TabletHomeIcons.nextFreeSlot(ws, 8);
            TabletHomeIcons.addPair(ws, app1, app2, name, slot.x, slot.y);
        };
        GlobalStates.addFolderToHomeScreenHandler = (name, appsList) => {
            const ws = TabletHomeIcons.currentWorkspace;
            const slot = TabletHomeIcons.nextFreeSlot(ws, 8);
            TabletHomeIcons.addFolder(ws, name, appsList, slot.x, slot.y);
        };
        GlobalStates.removeAppFromHomeScreenHandler = appId => {
            TabletHomeIcons.remove(TabletHomeIcons.currentWorkspace, appId);
        };
        GlobalStates.isAppOnHomeScreenHandler = appId => {
            return TabletHomeIcons.has(TabletHomeIcons.currentWorkspace, appId);
        };
        GlobalStates.liveDrawHandler = () => {
            LiveDraw.toggle();
        };
        GlobalStates.clearHomeScreenAppsHandler = () => {
            const ws = TabletHomeIcons.currentWorkspace;
            for (const icon of TabletHomeIcons.iconsFor(ws)) {
                TabletHomeIcons.remove(ws, icon.id);
            }
        };
    }

    Component.onDestruction: {
        GlobalStates.addAppToHomeScreenHandler = null;
        GlobalStates.addAppPairToHomeScreenHandler = null;
        GlobalStates.addFolderToHomeScreenHandler = null;
        GlobalStates.removeAppFromHomeScreenHandler = null;
        GlobalStates.isAppOnHomeScreenHandler = null;
        GlobalStates.clearHomeScreenAppsHandler = null;
        GlobalStates.liveDrawHandler = null;
    }

    // ── Gestures and windows ────────────────────────────────────────────────
    // Both side edges go Back; the bottom edge is Home, the drawer, or Recents on a hold;
    // the top edge pulls the shade down.
    TabletSideEdgeDragHandler {}
    TabletBottomEdgeHandler {}
    TabletShadeDragHandler {}

    // The policy that floats new windows, and the touch handles that move them and the
    // dividers between tiled ones (all off unless the user turns them on).
    TabletWindowFloating {}
    PanelClaim {
        name: "tabletFloatingWindowControls"
        path: "modules/tablet/windows/TabletFloatingWindowControls.qml"
    }
    PanelClaim {
        name: "tabletSplitHandles"
        path: "modules/tablet/windows/TabletSplitHandles.qml"
    }

    // One control that stays where the user left it, over fullscreen apps too
    PanelClaim {
        name: "tabletFloatingBubble"
        path: "modules/tablet/floatingBubble/TabletFloatingBubble.qml"
    }

    // The pull-down shade with its frozen, blurred backdrop. When the shade is the
    // selected Ryoku control menu (the ii-p3drovfx-tshade part), Ryoku's panel hosts it
    // instead and this window stays unloaded, so one shade answers the flag.
    PanelClaim {
        name: "tabletShade"
        path: "modules/tablet/sidebarDashboard/TabletSidebarDashboard.qml"
        active: PanelHost.booted && !root.shadeIsControlMenu
    }
    readonly property bool shadeIsControlMenu: {
        const selected = R.Shells.selected("sidebar");
        return selected !== null && String(selected.id) === "ii-p3drovfx-tshade";
    }

    // Says once that the touch helpers (on-screen keyboard, touch gestures) are missing
    TabletHelperSetup {}

    // Pen ink over the screen; owns its per-screen windows
    TabletLiveDraw {}

    // Charging and idle: the tablet becomes a clock-and-media display (Pixel Tablet hub)
    TabletHubMode {}

    // Pen mode and the touch gesture service are singletons whose IPC targets and cursor
    // handling must exist while this family runs, as upstream's family touches them.
    readonly property var _touchGestureService: TouchGestureService
    readonly property var _penMode: PenMode
}
