import QtQuick
import Quickshell
import shell.services as Ryoku
import "../../../shared"

// Shima (iNiR)-inspired Visual Settings Studio for Strata 3.2.
// Loaded lazily via Loader (0 MB idle RAM when closed).
Rectangle {
    id: app
    required property var style
    required property var config
    property int currentPage: 0
    property string searchQuery: ""
    property string highlightedSection: ""
    property bool previewMediaTab: false
    SystemClock { id: previewClock; precision: SystemClock.Minutes }
    signal closeRequested()

    radius: style.frameRadius + 2
    color: Qt.alpha(style.surface, style.trayAlpha)
    border.width: 1
    border.color: style.frameBorder
    clip: true

    // Keyboard shortcuts: Ctrl+F focuses search, Escape clears search or closes Studio
    Keys.onPressed: event => {
        if ((event.modifiers & Qt.ControlModifier) && event.key === Qt.Key_F) {
            searchInput.forceActiveFocus();
            searchInput.selectAll();
            event.accepted = true;
        } else if (event.key === Qt.Key_Escape) {
            if (app.searchQuery.length > 0) {
                app.searchQuery = "";
                searchInput.text = "";
                event.accepted = true;
            } else {
                app.closeRequested();
                event.accepted = true;
            }
        }
    }

    readonly property var pagesMeta: [
        { id: "home",    title: "Home",            sub: "Live preview & looks" },
        { id: "style",   title: "Style & Colors",  sub: (app.config.colorPalette === "live" ? "Ryoku Live" : app.config.colorPalette) + " · " + app.style.styleName },
        { id: "rail",    title: "Rail & Spaces",   sub: app.config.barEdge.toUpperCase() + " · " + app.config.workspaceStyle },
        { id: "logo",    title: "Logo & Actions",  sub: app.logoLabelFor(app.config.logoPreset) + " · " + app.config.logoSize + "px" },
        { id: "widgets", title: "Widgets & Stage", sub: app.config.showStageClock ? ("Stage · " + app.config.stageClockCorner) : "Stage off · Peek " + (app.config.showMediaPeek ? "on" : "off") },
        { id: "system",  title: "System & IPC",    sub: "v3.2 · Keybind hooks" }
    ]

    // Searchable index of every Strata setting (Ctrl+F jumps straight to page + highlights section!)
    readonly property var searchIndex: [
        { title: "One-Click Look Presets",     desc: "Apply Strata Glass, Lithic Sheet, or Zen Minimal", page: 0, sec: "looks",     keys: "preset look theme glass lithic minimal zen" },
        { title: "Ryoku Live Wallpaper Sync",  desc: "Pull live colors from wallpaper & Light/Dark",     page: 1, sec: "palette",   keys: "ryoku live wallpaper matugen color palette auto" },
        { title: "Built-in Color Palettes",    desc: "Glacier, Obsidian, Botanical, Amber, Sakura, Alabaster", page: 1, sec: "palette", keys: "palette color glacier obsidian botanical amber sakura alabaster light dark" },
        { title: "Surface Finish",             desc: "Auto, Glass, Lithic, Material, Adwaita, Fluent",   page: 1, sec: "finish",    keys: "surface finish style glass lithic material adwaita fluent corners ruler" },
        { title: "Glass & Surface Opacity",    desc: "Tune translucency from 45% to 98%",                page: 1, sec: "opacity",   keys: "opacity transparency alpha glass blur" },
        { title: "Rail Edge Position",         desc: "Flip Strata to Left, Right, Top, or Bottom edge",  page: 2, sec: "baredge",  keys: "edge position left right top bottom side horizontal vertical flip bar" },
        { title: "Floating vs Docked Concave", desc: "Inset rounded rail or docked with concave fillets", page: 2, sec: "railmode", keys: "floating docked concave fillet corner flush edge" },
        { title: "Quick Controls Deck",        desc: "Radial 6-slot Specimen Disc Ring or toggle cards", page: 2, sec: "deck",      keys: "disc ring cards quick controls toggles radial" },
        { title: "Workspace Indicators",       desc: "01, 1, Kanji, Roman, or Dots",                     page: 2, sec: "workspaces",keys: "workspace 01 kanji roman dots spine numbers" },
        { title: "Auto-Hide Rail",             desc: "Reveal on left-edge hover for full screen width",  page: 2, sec: "behavior",  keys: "auto hide autohide edge reveal fullscreen" },
        { title: "Auto-Retract Tray",          desc: "Glide tray closed after cursor leaves",            page: 2, sec: "behavior",  keys: "auto retract close hover tray" },
        { title: "Media & Window Rail Buttons",desc: "Toggle rail media hub and focused window icon",    page: 2, sec: "behavior",  keys: "media window button tab rail module" },
        { title: "Top Emblem & Distro Logo",   desc: "Strata, Ryoku, Arch, CachyOS, NixOS, Void",        page: 3, sec: "emblem",    keys: "logo emblem icon arch cachyos nixos void ryoku strata" },
        { title: "Custom Logo File / Symbol",  desc: "Use your own PNG/SVG/WebP or custom glyph",        page: 3, sec: "emblem",    keys: "custom image svg png file path circle symbol glyph" },
        { title: "Logo Size & Click Actions",  desc: "Resize 16-28px and bind left/right click",         page: 3, sec: "actions",   keys: "logo size left right click launcher overview settings" },
        { title: "Desktop Stage Clock",        desc: "Click-through editorial wallpaper clock widget",   page: 4, sec: "stage",     keys: "stage clock widget desktop corner bottom top right left" },
        { title: "Media Hover Peek & Seconds", desc: "Rail track peek pill and live clock seconds",      page: 4, sec: "peek",      keys: "media peek hover seconds clock time" },
        { title: "IPC Keybind Hooks",          desc: "qs ipc call strata commands for Hyprland/Niri",    page: 5, sec: "ipc",       keys: "ipc keybind shortcut cli focus sprint hyprland niri umbriel" },
        { title: "Reset All Defaults",         desc: "Restore clean Strata 3.2 factory configuration",   page: 5, sec: "reset",     keys: "reset default restore factory" }
    ]

    readonly property var searchResults: {
        const q = app.searchQuery.trim().toLowerCase();
        if (!q) return [];
        const out = [];
        for (let i = 0; i < searchIndex.length; i++) {
            const it = searchIndex[i];
            if (it.title.toLowerCase().indexOf(q) >= 0
                || it.desc.toLowerCase().indexOf(q) >= 0
                || it.keys.indexOf(q) >= 0) {
                out.push(it);
            }
        }
        return out;
    }

    readonly property var logoChoices: [
        { id: "strata",        label: "Strata",       sub: "3-layer" },
        { id: "ryoku",         label: "Ryoku",        sub: "Crest" },
        { id: "arch",          label: "Arch",         sub: "Classic A" },
        { id: "cachyos",       label: "CachyOS",      sub: "Faceted C" },
        { id: "nixos",         label: "NixOS",        sub: "Flake" },
        { id: "void",          label: "Void",         sub: "Split" },
        { id: "custom_image",  label: "Custom File",  sub: "PNG/SVG" },
        { id: "custom_symbol", label: "Symbol",       sub: "Glyph" }
    ]

    readonly property var builtInPalettes: [
        { id: "glacier",   label: "Glacier",   sub: "Frost slate",  bg: "#101620", pri: "#8ab4f8", ter: "#81d4c4" },
        { id: "obsidian",  label: "Obsidian",  sub: "Ink & silver", bg: "#0e1014", pri: "#d6dee9", ter: "#9aa8bc" },
        { id: "botanical", label: "Botanical", sub: "Forest sage",  bg: "#0f1714", pri: "#7dd3a8", ter: "#a7f3d0" },
        { id: "amber",     label: "Amber",     sub: "Warm bronze",  bg: "#171310", pri: "#f0a96b", ter: "#e5c78f" },
        { id: "sakura",    label: "Sakura",    sub: "Dusk rose",    bg: "#17121a", pri: "#e89cb8", ter: "#b9a7f5" },
        { id: "alabaster", label: "Alabaster", sub: "Crisp light",  bg: "#f3f5f8", pri: "#2563eb", ter: "#0f766e" }
    ]

    function logoLabelFor(id) {
        for (let i = 0; i < logoChoices.length; i++) {
            if (logoChoices[i].id === id) return logoChoices[i].label;
        }
        return "Strata";
    }

    function previewBadge(idx, styleOverride) {
        const ws = styleOverride || app.config.workspaceStyle;
        const kanji = ["一", "二", "三"];
        const roman = ["I", "II", "III"];
        if (ws === "kanji") return kanji[idx] || String(idx + 1);
        if (ws === "roman") return roman[idx] || String(idx + 1);
        if (ws === "plain") return String(idx + 1);
        return "0" + (idx + 1);
    }

    function jumpToResult(item) {
        if (!item) return;
        app.currentPage = item.page;
        app.highlightedSection = item.sec;
        app.searchQuery = "";
        searchInput.text = "";
        scroller.contentY = 0;
    }

    function applyLookPreset(presetId) {
        if (presetId === "glass") {
            app.config.surfaceStyle = "glass";
            app.config.floating = true;
            app.config.autoHide = false;
            app.config.quickControlStyle = "disc";
            app.config.workspaceStyle = "padded";
            app.config.glassOpacity = 0.78;
        } else if (presetId === "lithic") {
            app.config.surfaceStyle = "lithic";
            app.config.floating = false;
            app.config.autoHide = false;
            app.config.quickControlStyle = "disc";
            app.config.workspaceStyle = "roman";
            app.config.glassOpacity = 0.94;
        } else if (presetId === "zen") {
            app.config.surfaceStyle = "glass";
            app.config.floating = true;
            app.config.autoHide = true;
            app.config.quickControlStyle = "disc";
            app.config.workspaceStyle = "kanji";
            app.config.showStageClock = true;
            app.config.glassOpacity = 0.74;
        }
        app.config.save();
    }

    // Subtle atmospheric top gradient
    Rectangle {
        anchors { top: parent.top; left: parent.left; right: parent.right }
        height: 110
        gradient: Gradient {
            orientation: Gradient.Vertical
            GradientStop { position: 0.0; color: Qt.alpha(app.style.primary, app.style.isLight ? 0.05 : 0.07) }
            GradientStop { position: 1.0; color: "transparent" }
        }
    }

    Rectangle {
        visible: app.style.showSpecular
        anchors { top: parent.top; topMargin: 1; horizontalCenter: parent.horizontalCenter }
        width: parent.width * 0.56; height: 1
        gradient: Gradient {
            orientation: Gradient.Horizontal
            GradientStop { position: 0.0; color: "transparent" }
            GradientStop { position: 0.5; color: Qt.alpha(app.style.primary, 0.50) }
            GradientStop { position: 1.0; color: "transparent" }
        }
    }

    // =========================================================================
    // LEFT STUDIO NAVIGATION SIDEBAR (232px) — Search + Quiet Tonal Nav
    // =========================================================================
    Item {
        id: sidebar
        anchors { top: parent.top; bottom: parent.bottom; left: parent.left }
        width: 232

        Rectangle {
            anchors { top: parent.top; bottom: parent.bottom; right: parent.right }
            width: 1; color: app.style.frameBorder
        }

        // Studio Brand Header
        Item {
            id: brandBox
            anchors { top: parent.top; left: parent.left; right: parent.right }
            height: 58

            Row {
                anchors { left: parent.left; leftMargin: 18; verticalCenter: parent.verticalCenter }
                spacing: 10

                Rectangle {
                    width: 30; height: 30; radius: app.style.pillRadius
                    anchors.verticalCenter: parent.verticalCenter
                    color: app.style.accentWash(0.18)
                    StrataLogo {
                        anchors.centerIn: parent; width: 18; height: 18
                        preset: app.config.logoPreset
                        customPath: app.config.customLogoPath
                        customSymbol: app.config.customLogoSymbol
                        circularMask: app.config.customLogoCircular
                        primaryColor: app.style.primary
                        tertiaryColor: app.style.tertiary
                        textColor: app.style.fg
                    }
                }

                Column {
                    anchors.verticalCenter: parent.verticalCenter
                    spacing: 0
                    Row {
                        spacing: 6
                        Text { text: "Strata"; color: app.style.fg; font { family: app.style.fontSans; pixelSize: 15; weight: Font.Bold } }
                        Rectangle {
                            anchors.verticalCenter: parent.verticalCenter
                            height: 17; width: vTxt.implicitWidth + 10; radius: 8.5
                            color: app.style.accentWash(0.18)
                            Text { id: vTxt; anchors.centerIn: parent; text: "3.2"; color: app.style.primary; font { family: app.style.fontMono; pixelSize: 9; weight: Font.Bold } }
                        }
                    }
                    Text { text: "Settings Studio"; color: app.style.fgMuted; font { family: app.style.fontSans; pixelSize: 10 } }
                }
            }
        }

        // Instant Ctrl+F Search Input (iNiR / Shima signature!)
        Rectangle {
            id: searchBox
            anchors { top: brandBox.bottom; left: parent.left; right: parent.right; leftMargin: 14; rightMargin: 14 }
            height: 36
            radius: Math.max(8, app.style.cardRadius - 2)
            color: searchInput.activeFocus ? Qt.alpha(app.style.containerHigh, 0.85) : app.style.cardFill
            border.width: 1
            border.color: searchInput.activeFocus ? Qt.alpha(app.style.primary, 0.65) : app.style.cardBorder

            Text {
                visible: searchInput.text.length === 0
                anchors { left: parent.left; leftMargin: 11; verticalCenter: parent.verticalCenter }
                text: "Search settings..."
                color: Qt.alpha(app.style.fgMuted, 0.72)
                font { family: app.style.fontSans; pixelSize: 12 }
            }

            TextInput {
                id: searchInput
                anchors { fill: parent; leftMargin: 11; rightMargin: 44 }
                verticalAlignment: TextInput.AlignVCenter
                color: app.style.fg
                selectionColor: app.style.accentWash(0.32)
                selectedTextColor: app.style.fg
                font { family: app.style.fontSans; pixelSize: 12 }
                onTextEdited: app.searchQuery = text
                Keys.onReturnPressed: if (app.searchResults.length > 0) app.jumpToResult(app.searchResults[0])
            }

            Rectangle {
                anchors { right: parent.right; rightMargin: 7; verticalCenter: parent.verticalCenter }
                height: 20; width: kbdTxt.implicitWidth + 10; radius: 6
                color: app.style.wash(0.08)
                Text {
                    id: kbdTxt; anchors.centerIn: parent
                    text: app.searchQuery.length > 0 ? "Esc" : "Ctrl+F"
                    color: app.style.fgMuted
                    font { family: app.style.fontMono; pixelSize: 9; weight: Font.Bold }
                }
                MouseArea {
                    anchors.fill: parent; cursorShape: Qt.PointingHandCursor
                    onClicked: {
                        if (app.searchQuery.length > 0) { app.searchQuery = ""; searchInput.text = ""; }
                        else searchInput.forceActiveFocus();
                    }
                }
            }
        }

        // Quiet Tonal Category Navigation (Shima/Editorial: no noisy vertical ornaments!)
        Column {
            anchors { top: searchBox.bottom; topMargin: 14; left: parent.left; right: parent.right; leftMargin: 12; rightMargin: 12 }
            spacing: 4

            Repeater {
                model: app.pagesMeta
                Rectangle {
                    id: navRow
                    required property var modelData
                    required property int index
                    readonly property bool sel: app.currentPage === index && app.searchQuery.trim().length === 0
                    width: parent.width
                    height: 46
                    radius: app.style.cardRadius
                    color: sel ? app.style.accentWash(0.20) : (navArea.containsMouse ? app.style.hoverFill : "transparent")
                    Behavior on color { enabled: !app.style.reduceMotion; ColorAnimation { duration: 120 } }

                    Column {
                        anchors { left: parent.left; leftMargin: 12; right: parent.right; rightMargin: 10; verticalCenter: parent.verticalCenter }
                        spacing: 1
                        Text {
                            width: parent.width; elide: Text.ElideRight
                            text: navRow.modelData.title
                            color: navRow.sel ? app.style.fg : app.style.fgMuted
                            font { family: app.style.fontSans; pixelSize: 13; weight: navRow.sel ? Font.Bold : Font.DemiBold }
                        }
                        Text {
                            width: parent.width; elide: Text.ElideRight
                            text: navRow.modelData.sub
                            color: navRow.sel ? app.style.primary : Qt.alpha(app.style.fgMuted, 0.72)
                            font { family: app.style.fontMono; pixelSize: 9 }
                        }
                    }

                    MouseArea {
                        id: navArea; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor
                        onClicked: {
                            app.searchQuery = "";
                            searchInput.text = "";
                            app.highlightedSection = "";
                            app.currentPage = navRow.index;
                            scroller.contentY = 0;
                        }
                    }
                }
            }
        }

        // Bottom Sidebar Footer: Quick Ryoku Live status pill + Reset
        Rectangle {
            anchors { left: parent.left; right: parent.right; bottom: parent.bottom; margins: 12 }
            height: 44; radius: app.style.cardRadius
            color: app.style.cardFill
            border.width: app.style.cardBorderWidth; border.color: app.style.cardBorder

            Row {
                anchors { left: parent.left; leftMargin: 10; verticalCenter: parent.verticalCenter }
                spacing: 6
                Rectangle { width: 10; height: 10; radius: 5; anchors.verticalCenter: parent.verticalCenter; color: app.style.primary }
                Column {
                    anchors.verticalCenter: parent.verticalCenter
                    Text {
                        text: app.config.colorPalette === "live" ? "Ryoku Live" : app.config.colorPalette.toUpperCase()
                        color: app.style.fg
                        font { family: app.style.fontSans; pixelSize: 11; weight: Font.Bold }
                    }
                    Text {
                        text: app.config.barEdge.toUpperCase() + (app.config.floating ? " · Floating" : " · Docked")
                        color: app.style.fgMuted
                        font { family: app.style.fontMono; pixelSize: 9 }
                    }
                }
            }

            Rectangle {
                anchors { right: parent.right; rightMargin: 8; verticalCenter: parent.verticalCenter }
                height: 24; width: rstSm.implicitWidth + 14; radius: 12
                color: rstSmHov.containsMouse ? app.style.accentWash(0.22) : app.style.wash(0.06)
                Text { id: rstSm; anchors.centerIn: parent; text: "Reset"; color: rstSmHov.containsMouse ? app.style.primary : app.style.fgMuted; font { family: app.style.fontSans; pixelSize: 10; weight: Font.DemiBold } }
                MouseArea { id: rstSmHov; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor; onClicked: app.config.resetDefaults() }
            }
        }
    }

    // =========================================================================
    // RIGHT STUDIO STAGE: Header + Search Overlay OR Active Page
    // =========================================================================
    Item {
        id: rightStage
        anchors { top: parent.top; bottom: parent.bottom; left: sidebar.right; right: parent.right }

        // Minimal Editorial Header with Close Button
        Item {
            id: stageHeader
            anchors { top: parent.top; left: parent.left; right: parent.right }
            height: 64

            Column {
                anchors { left: parent.left; leftMargin: 24; verticalCenter: parent.verticalCenter }
                spacing: 5
                Text {
                    text: app.searchQuery.trim().length > 0 ? ("Search · “" + app.searchQuery.trim() + "”") : app.pagesMeta[app.currentPage].title
                    color: app.style.fg
                    font { family: app.style.fontSans; pixelSize: 20; weight: Font.Bold }
                }
                // EditorialRule short rounded accent mark (24px -> 48px when searching/highlighted)
                Rectangle {
                    width: (app.searchQuery.trim().length > 0 || app.highlightedSection.length > 0) ? 48 : 26
                    height: 2.5
                    radius: 1.5
                    color: app.style.primary
                    Behavior on width { enabled: !app.style.reduceMotion; NumberAnimation { duration: 180; easing.type: Easing.OutCubic } }
                }
            }

            Rectangle {
                anchors { right: parent.right; rightMargin: 20; verticalCenter: parent.verticalCenter }
                width: 32; height: 32; radius: 16
                color: clsHov.containsMouse ? Qt.alpha(app.style.error, 0.20) : app.style.cardFill
                StrataIcon { anchors.centerIn: parent; width: 12; height: 12; name: "close"; tint: clsHov.containsMouse ? app.style.error : app.style.fgMuted }
                MouseArea { id: clsHov; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor; onClicked: app.closeRequested() }
            }
        }

        // LIVE SEARCH RESULTS VIEW (Shown whenever Ctrl+F query is non-empty!)
        Flickable {
            visible: app.searchQuery.trim().length > 0
            anchors { top: stageHeader.bottom; bottom: parent.bottom; left: parent.left; right: parent.right; leftMargin: 24; rightMargin: 24; bottomMargin: 18 }
            contentWidth: width
            contentHeight: srchCol.implicitHeight + 12
            clip: true

            Column {
                id: srchCol
                width: parent.width
                spacing: 8

                Text {
                    visible: app.searchResults.length === 0
                    text: "No matching settings. Try “palette”, “kanji”, “disc”, “logo”, “clock”, or “ipc”."
                    color: app.style.fgMuted
                    font { family: app.style.fontSans; pixelSize: 13 }
                }

                Repeater {
                    model: app.searchResults
                    Rectangle {
                        id: srCard
                        required property var modelData
                        width: parent.width
                        height: 56
                        radius: app.style.cardRadius
                        color: srHov.containsMouse ? app.style.accentWash(0.18) : app.style.cardFill
                        border.width: srHov.containsMouse ? 1 : app.style.cardBorderWidth
                        border.color: srHov.containsMouse ? app.style.primary : app.style.cardBorder

                        Column {
                            anchors { left: parent.left; leftMargin: 14; right: srTag.left; rightMargin: 10; verticalCenter: parent.verticalCenter }
                            spacing: 2
                            Text { width: parent.width; elide: Text.ElideRight; text: srCard.modelData.title; color: app.style.fg; font { family: app.style.fontSans; pixelSize: 13; weight: Font.Bold } }
                            Text { width: parent.width; elide: Text.ElideRight; text: srCard.modelData.desc; color: app.style.fgMuted; font { family: app.style.fontSans; pixelSize: 11 } }
                        }

                        Rectangle {
                            id: srTag
                            anchors { right: parent.right; rightMargin: 12; verticalCenter: parent.verticalCenter }
                            height: 22; width: srTagTxt.implicitWidth + 14; radius: 11
                            color: app.style.accentWash(0.16)
                            Text { id: srTagTxt; anchors.centerIn: parent; text: app.pagesMeta[srCard.modelData.page].title; color: app.style.primary; font { family: app.style.fontMono; pixelSize: 10; weight: Font.Bold } }
                        }

                        MouseArea {
                            id: srHov; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor
                            onClicked: app.jumpToResult(srCard.modelData)
                        }
                    }
                }
            }
        }

        // MAIN SCROLLABLE PAGES
        Flickable {
            id: scroller
            visible: app.searchQuery.trim().length === 0
            anchors { top: stageHeader.bottom; bottom: parent.bottom; left: parent.left; right: parent.right; leftMargin: 24; rightMargin: 24; bottomMargin: 18 }
            contentWidth: width
            contentHeight: pageStack.implicitHeight + 16
            clip: true
            boundsBehavior: Flickable.StopAtBounds

            Item {
                id: pageStack
                width: scroller.width
                implicitHeight: {
                    if (app.currentPage === 0) return pageHome.implicitHeight;
                    if (app.currentPage === 1) return pageStyle.implicitHeight;
                    if (app.currentPage === 2) return pageRail.implicitHeight;
                    if (app.currentPage === 3) return pageLogo.implicitHeight;
                    if (app.currentPage === 4) return pageWidgets.implicitHeight;
                    return pageSystem.implicitHeight;
                }

                // =============================================================
                // PAGE 0: HOME — LIVE MINIATURE DESKTOP CANVAS + LOOK PRESETS
                // =============================================================
                Column {
                    id: pageHome
                    visible: app.currentPage === 0
                    width: parent.width
                    spacing: 18

                    // LIVE MINIATURE DESKTOP CANVAS (Updates in real time!)
                    Rectangle {
                        width: parent.width
                        height: 204
                        radius: app.style.cardRadius + 2
                        clip: true
                        color: Qt.alpha(app.style.container, 0.92)
                        border.width: 1; border.color: app.style.frameBorder

                        // Soft wallpaper-toned atmospheric wash
                        Rectangle {
                            anchors.fill: parent
                            gradient: Gradient {
                                orientation: Gradient.Horizontal
                                GradientStop { position: 0.0; color: Qt.alpha(app.style.primary, app.style.isLight ? 0.16 : 0.22) }
                                GradientStop { position: 0.55; color: Qt.alpha(app.style.surface, 0.10) }
                                GradientStop { position: 1.0; color: Qt.alpha(app.style.tertiary, app.style.isLight ? 0.14 : 0.18) }
                            }
                        }

                        // Miniature 4-Edge Rail (updates live to Left / Right / Top / Bottom!)
                        Rectangle {
                            id: miniRail
                            readonly property bool hMode: app.config.barEdge === "top" || app.config.barEdge === "bottom"
                            x: {
                                if (app.config.barEdge === "left") return app.config.floating ? 12 : 0;
                                if (app.config.barEdge === "right") return parent.width - width - (app.config.floating ? 12 : 0);
                                return app.config.floating ? 12 : 0;
                            }
                            y: {
                                if (app.config.barEdge === "top") return app.config.floating ? 10 : 0;
                                if (app.config.barEdge === "bottom") return parent.height - height - (app.config.floating ? 10 : 0);
                                return app.config.floating ? 10 : 0;
                            }
                            width: hMode ? (app.config.floating ? parent.width - 24 : parent.width) : 30
                            height: hMode ? 24 : (app.config.floating ? parent.height - 20 : parent.height)
                            radius: app.config.floating ? Math.min(10, app.style.frameRadius) : 0
                            color: Qt.alpha(app.style.surface, app.style.railAlpha)
                            border.width: 1; border.color: app.style.frameBorder

                            Grid {
                                columns: miniRail.hMode ? 4 : 1
                                spacing: 5
                                horizontalItemAlignment: Grid.AlignHCenter
                                verticalItemAlignment: Grid.AlignVCenter
                                anchors {
                                    top: !miniRail.hMode ? parent.top : undefined
                                    topMargin: 8
                                    horizontalCenter: !miniRail.hMode ? parent.horizontalCenter : undefined
                                    left: miniRail.hMode ? parent.left : undefined
                                    leftMargin: 8
                                    verticalCenter: miniRail.hMode ? parent.verticalCenter : undefined
                                }
                                StrataLogo {
                                    width: 13; height: 13
                                    preset: app.config.logoPreset
                                    customPath: app.config.customLogoPath
                                    customSymbol: app.config.customLogoSymbol
                                    circularMask: app.config.customLogoCircular
                                    primaryColor: app.style.primary
                                    tertiaryColor: app.style.tertiary
                                    textColor: app.style.fg
                                }
                                Repeater {
                                    model: 3
                                    Rectangle {
                                        id: mWs; required property int index
                                        readonly property bool act: index === 1
                                        width: app.config.workspaceStyle === "dots" ? (act ? 7 : 5) : (act ? 15 : 12)
                                        height: app.config.workspaceStyle === "dots" ? (act ? 7 : 5) : (act ? 14 : 11)
                                        radius: app.style.styleName === "lithic" ? 2 : 5
                                        color: act ? app.style.primary : app.style.wash(0.16)
                                        Text {
                                            visible: app.config.workspaceStyle !== "dots"
                                            anchors.centerIn: parent
                                            text: app.previewBadge(mWs.index, "")
                                            color: mWs.act ? app.style.accentFg : app.style.fgMuted
                                            font { family: app.style.fontMono; pixelSize: 6; weight: Font.Bold }
                                        }
                                    }
                                }
                            }

                            Text {
                                anchors {
                                    bottom: !miniRail.hMode ? parent.bottom : undefined
                                    bottomMargin: 7
                                    horizontalCenter: !miniRail.hMode ? parent.horizontalCenter : undefined
                                    right: miniRail.hMode ? parent.right : undefined
                                    rightMargin: 8
                                    verticalCenter: miniRail.hMode ? parent.verticalCenter : undefined
                                }
                                text: Qt.formatDateTime(previewClock.date, miniRail.hMode ? "HH:mm" : "HH\nmm")
                                horizontalAlignment: Text.AlignHCenter
                                color: app.style.primary
                                font { family: app.style.fontDisplay; pixelSize: 8; weight: Font.Bold }
                            }
                        }

                        // Miniature Unfolding Tray (follows active edge live!)
                        Rectangle {
                            x: {
                                if (app.config.barEdge === "left") return miniRail.x + miniRail.width + (app.config.floating ? 6 : 0);
                                if (app.config.barEdge === "right") return miniRail.x - width - (app.config.floating ? 6 : 0);
                                return 16;
                            }
                            y: {
                                if (app.config.barEdge === "top") return miniRail.y + miniRail.height + (app.config.floating ? 6 : 0);
                                if (app.config.barEdge === "bottom") return miniRail.y - height - (app.config.floating ? 6 : 0);
                                return Math.round((parent.height - height) / 2);
                            }
                            width: 122; height: 138
                            radius: Math.min(12, app.style.frameRadius)
                            color: Qt.alpha(app.style.surface, app.style.trayAlpha)
                            border.width: 1; border.color: app.style.frameBorder

                            // Mini Daybar strip (Overview mode) OR Mini Cover Stage (Sound Deck mode)
                            Row {
                                visible: !app.previewMediaTab
                                anchors { top: parent.top; topMargin: 12; left: parent.left; leftMargin: 10; right: parent.right; rightMargin: 10 }
                                height: 10; spacing: 3
                                Rectangle { width: 44; height: 10; radius: 3; color: app.style.primary }
                                Rectangle { width: 32; height: 10; radius: 3; color: Qt.alpha(app.style.tertiary, 0.55) }
                                Rectangle { width: 20; height: 10; radius: 3; color: app.style.wash(0.18) }
                            }
                            Rectangle {
                                visible: app.previewMediaTab
                                anchors { top: parent.top; topMargin: 10; left: parent.left; leftMargin: 10; right: parent.right; rightMargin: 10 }
                                height: 52; radius: 6
                                color: app.style.accentWash(0.32)
                                Text { anchors { left: parent.left; leftMargin: 6; bottom: parent.bottom; bottomMargin: 5 } text: "Sound Deck"; color: app.style.fg; font { family: app.style.fontSans; pixelSize: 8; weight: Font.Bold } }
                            }
                            Row {
                                visible: app.previewMediaTab
                                anchors { horizontalCenter: parent.horizontalCenter; top: parent.top; topMargin: 72 }
                                spacing: 2
                                Repeater {
                                    model: 14
                                    Rectangle {
                                        required property int index
                                        width: 4; radius: 2
                                        height: 6 + ((index * 7) % 14)
                                        anchors.verticalCenter: parent.verticalCenter
                                        color: index < 9 ? app.style.primary : app.style.wash(0.24)
                                    }
                                }
                            }

                            // Mini Disc Ring OR Mini Cards
                            Item {
                                visible: !app.previewMediaTab && app.config.quickControlStyle !== "cards"
                                anchors { horizontalCenter: parent.horizontalCenter; top: parent.top; topMargin: 32 }
                                width: 72; height: 72
                                Rectangle {
                                    anchors.centerIn: parent; width: 58; height: 58; radius: 29
                                    color: Qt.rgba(0, 0, 0, 0.002); border.width: 1; border.color: app.style.wash(0.24)
                                }
                                Rectangle {
                                    anchors.centerIn: parent; width: 24; height: 24; radius: 12
                                    color: app.style.cardFill; border.width: 1; border.color: app.style.primary
                                }
                                Repeater {
                                    model: 6
                                    Rectangle {
                                        required property int index
                                        readonly property real a: (-Math.PI / 2) + index * Math.PI / 3
                                        width: 12; height: 12; radius: 6
                                        x: Math.round(36 + Math.cos(a) * 26 - 6)
                                        y: Math.round(36 + Math.sin(a) * 26 - 6)
                                        color: index < 2 ? app.style.primary : app.style.wash(0.20)
                                    }
                                }
                            }

                            Grid {
                                visible: !app.previewMediaTab && app.config.quickControlStyle === "cards"
                                anchors { horizontalCenter: parent.horizontalCenter; top: parent.top; topMargin: 38 }
                                columns: 3; spacing: 4
                                Repeater {
                                    model: 6
                                    Rectangle { required property int index; width: 30; height: 22; radius: 4; color: index < 2 ? app.style.accentWash(0.45) : app.style.wash(0.12) }
                                }
                            }

                            // Mini volume line
                            Rectangle {
                                anchors { bottom: parent.bottom; bottomMargin: 12; left: parent.left; leftMargin: 10; right: parent.right; rightMargin: 10 }
                                height: 5; radius: 2.5; color: app.style.wash(0.14)
                                Rectangle { width: parent.width * 0.72; height: parent.height; radius: 2.5; color: app.style.primary }
                            }
                        }

                        // Miniature Stage Clock preview in exact chosen corner
                        Rectangle {
                            visible: app.config.showStageClock
                            width: 106; height: 52; radius: Math.min(10, app.style.cardRadius)
                            color: Qt.alpha(app.style.surface, 0.84)
                            border.width: 1; border.color: app.style.frameBorder
                            anchors {
                                right: (app.config.stageClockCorner === "bottom-right" || app.config.stageClockCorner === "top-right") ? parent.right : undefined
                                left: (app.config.stageClockCorner === "bottom-left" || app.config.stageClockCorner === "top-left") ? parent.left : undefined
                                bottom: (app.config.stageClockCorner === "bottom-right" || app.config.stageClockCorner === "bottom-left") ? parent.bottom : undefined
                                top: (app.config.stageClockCorner === "top-right" || app.config.stageClockCorner === "top-left") ? parent.top : undefined
                                rightMargin: 14; leftMargin: 52; bottomMargin: 12; topMargin: 12
                            }
                            Column {
                                anchors.centerIn: parent; spacing: 1
                                Text { anchors.horizontalCenter: parent.horizontalCenter; text: Qt.formatDateTime(previewClock.date, "HH:mm"); color: app.style.fg; font { family: app.style.fontDisplay; pixelSize: 20; weight: Font.Black } }
                                Text { anchors.horizontalCenter: parent.horizontalCenter; text: "STAGE CLOCK"; color: app.style.primary; font { family: app.style.fontMono; pixelSize: 7; weight: Font.Bold } }
                            }
                        }

                        // Live Configuration Readout on Right Side of Hero
                        Column {
                            anchors { left: parent.left; leftMargin: app.config.barEdge === "right" ? 18 : 186; right: parent.right; rightMargin: app.config.barEdge === "right" ? 186 : 18; top: parent.top; topMargin: app.config.barEdge === "top" ? 42 : 22 }
                            spacing: 6
                            Text {
                                text: "PREVIEW ON DESKTOP"
                                color: app.style.tertiary
                                font { family: app.style.fontMono; pixelSize: 9; weight: Font.Black; letterSpacing: 1.0 }
                            }
                            Text {
                                width: parent.width; elide: Text.ElideRight
                                text: (app.config.colorPalette === "live" ? "Ryoku Live" : app.config.colorPalette.toUpperCase()) + " · " + app.style.styleName.toUpperCase()
                                color: app.style.fg
                                font { family: app.style.fontDisplay; pixelSize: 26; weight: Font.Bold }
                            }
                            Text {
                                width: parent.width; wrapMode: Text.WordWrap
                                text: app.config.barEdge.toUpperCase() + " · " + (app.config.floating ? "Floating rail" : "Docked + concave fillets")
                                    + " · " + (app.config.quickControlStyle === "disc" ? "Specimen Disc Ring" : "Toggle Cards")
                                    + (app.config.autoHide ? " · Auto-Hide" : "")
                                color: app.style.fgMuted
                                font { family: app.style.fontSans; pixelSize: 11 }
                            }
                            Row {
                                spacing: 6
                                Rectangle {
                                    height: 22; width: pv1.implicitWidth + 14; radius: 11
                                    color: !app.previewMediaTab ? app.style.primary : Qt.alpha(app.style.surface, 0.65)
                                    Text { id: pv1; anchors.centerIn: parent; text: "Overview"; color: !app.previewMediaTab ? app.style.accentFg : app.style.fgMuted; font { family: app.style.fontSans; pixelSize: 10; weight: Font.Bold } }
                                    MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: app.previewMediaTab = false }
                                }
                                Rectangle {
                                    height: 22; width: pv2.implicitWidth + 14; radius: 11
                                    color: app.previewMediaTab ? app.style.primary : Qt.alpha(app.style.surface, 0.65)
                                    Text { id: pv2; anchors.centerIn: parent; text: "Sound Deck"; color: app.previewMediaTab ? app.style.accentFg : app.style.fgMuted; font { family: app.style.fontSans; pixelSize: 10; weight: Font.Bold } }
                                    MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: app.previewMediaTab = true }
                                }
                            }
                        }
                    }

                    // ONE-CLICK VISUAL LOOK PRESETS (See each look drawn before picking!)
                    Column {
                        width: parent.width
                        spacing: 10
                        Column {
                            spacing: 4
                            Text { text: "One-Click Look Presets"; color: app.style.fg; font { family: app.style.fontSans; pixelSize: 14; weight: Font.Bold } }
                            Rectangle { width: app.highlightedSection === "looks" ? 48 : 22; height: 2; radius: 1; color: app.style.primary }
                        }

                        Row {
                            width: parent.width
                            spacing: 10
                            Repeater {
                                model: [
                                    { id: "glass",  title: "Strata Glass", sub: "Floating · Disc · 01",     docked: false, lithic: false, hide: false },
                                    { id: "lithic", title: "Lithic Sheet", sub: "Docked · Concave · Roman", docked: true,  lithic: true,  hide: false },
                                    { id: "zen",    title: "Zen Minimal",  sub: "Auto-Hide · Kanji · Stage",docked: false, lithic: false, hide: true  }
                                ]
                                Rectangle {
                                    id: lkCard; required property var modelData
                                    width: Math.floor((pageHome.width - 20) / 3)
                                    height: 126
                                    radius: app.style.cardRadius
                                    color: lkHov.containsMouse ? app.style.accentWash(0.18) : app.style.cardFill
                                    border.width: lkHov.containsMouse ? 1 : app.style.cardBorderWidth
                                    border.color: lkHov.containsMouse ? app.style.primary : app.style.cardBorder

                                    // Drawn miniature schematic
                                    Rectangle {
                                        anchors { top: parent.top; left: parent.left; right: parent.right; margins: 10 }
                                        height: 62; radius: lkCard.modelData.lithic ? 3 : 9
                                        color: Qt.alpha(app.style.surface, 0.80)
                                        border.width: 1; border.color: app.style.frameBorder

                                        Rectangle {
                                            x: lkCard.modelData.docked ? 0 : (lkCard.modelData.hide ? 2 : 8)
                                            y: lkCard.modelData.docked ? 0 : 7
                                            width: lkCard.modelData.hide ? 4 : 12
                                            height: lkCard.modelData.docked ? parent.height : (parent.height - 14)
                                            radius: lkCard.modelData.lithic ? 1 : 4
                                            color: app.style.primary
                                        }
                                        Rectangle {
                                            visible: !lkCard.modelData.hide
                                            x: lkCard.modelData.docked ? 12 : 24
                                            anchors.verticalCenter: parent.verticalCenter
                                            width: 44; height: 36; radius: lkCard.modelData.lithic ? 2 : 6
                                            color: app.style.accentWash(0.28)
                                        }
                                        Rectangle {
                                            visible: lkCard.modelData.hide
                                            anchors { right: parent.right; bottom: parent.bottom; margins: 8 }
                                            width: 46; height: 22; radius: 5
                                            color: app.style.accentWash(0.28)
                                        }
                                    }

                                    Column {
                                        anchors { bottom: parent.bottom; bottomMargin: 11; left: parent.left; leftMargin: 12; right: parent.right; rightMargin: 10 }
                                        spacing: 1
                                        Text { text: lkCard.modelData.title; color: app.style.fg; font { family: app.style.fontSans; pixelSize: 12; weight: Font.Bold } }
                                        Text { width: parent.width; elide: Text.ElideRight; text: lkCard.modelData.sub; color: app.style.fgMuted; font { family: app.style.fontMono; pixelSize: 9 } }
                                    }

                                    MouseArea {
                                        id: lkHov; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor
                                        onClicked: app.applyLookPreset(lkCard.modelData.id)
                                    }
                                }
                            }
                        }
                    }

                    // QUICK JUMP SHORTCUT TILES
                    Grid {
                        width: parent.width
                        columns: 2
                        spacing: 10
                        Repeater {
                            model: [
                                { p: 1, title: "Change Color Palette",  sub: "Ryoku Live wallpaper sync + 6 built-in palettes" },
                                { p: 3, title: "Customize Rail Logo",   sub: "CachyOS, Arch, Ryoku, NixOS, or custom SVG/PNG" },
                                { p: 2, title: "Rail & Workspaces",     sub: "Concave docked fillets, Auto-Hide, Kanji/Roman" },
                                { p: 4, title: "Stage Clock & Peek",    sub: "Click-through desktop clock & hover track peek" }
                            ]
                            Rectangle {
                                id: qTile; required property var modelData
                                width: Math.floor((pageHome.width - 10) / 2)
                                height: 56; radius: app.style.cardRadius
                                color: qTHov.containsMouse ? app.style.hoverFill : app.style.cardFill
                                border.width: app.style.cardBorderWidth; border.color: app.style.cardBorder
                                Column {
                                    anchors { left: parent.left; leftMargin: 13; right: parent.right; rightMargin: 12; verticalCenter: parent.verticalCenter }
                                    spacing: 2
                                    Text { text: qTile.modelData.title; color: app.style.fg; font { family: app.style.fontSans; pixelSize: 12; weight: Font.Bold } }
                                    Text { width: parent.width; elide: Text.ElideRight; text: qTile.modelData.sub; color: app.style.fgMuted; font { family: app.style.fontSans; pixelSize: 10 } }
                                }
                                MouseArea {
                                    id: qTHov; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor
                                    onClicked: { app.currentPage = qTile.modelData.p; scroller.contentY = 0; }
                                }
                            }
                        }
                    }
                }

                // =============================================================
                // PAGE 1: STYLE & COLORS (Ryoku Live + 6 Palettes + Drawn Finishes)
                // =============================================================
                Column {
                    id: pageStyle
                    visible: app.currentPage === 1
                    width: parent.width
                    spacing: 16

                    // SECTION: COLOR PALETTE
                    Column {
                        width: parent.width
                        spacing: 10
                        Column {
                            spacing: 4
                            Text { text: "Color Palette"; color: app.style.fg; font { family: app.style.fontSans; pixelSize: 14; weight: Font.Bold } }
                            Rectangle { width: app.highlightedSection === "palette" ? 48 : 22; height: 2; radius: 1; color: app.style.primary }
                        }

                        // Featured Ryoku Live Wallpaper Sync Card
                        Rectangle {
                            id: liveCard
                            readonly property bool sel: app.config.colorPalette === "live"
                            width: parent.width; height: 62; radius: app.style.cardRadius
                            color: sel ? app.style.accentWash(0.22) : (liveArea.containsMouse ? app.style.hoverFill : app.style.cardFill)
                            border.width: sel ? 1.5 : app.style.cardBorderWidth
                            border.color: sel ? app.style.primary : app.style.cardBorder

                            Item {
                                anchors { fill: parent; leftMargin: 14; rightMargin: 14 }
                                Column {
                                    anchors { left: parent.left; verticalCenter: parent.verticalCenter }
                                    spacing: 2
                                    Row {
                                        spacing: 8
                                        Text { text: "Ryoku Live"; color: app.style.fg; font { family: app.style.fontSans; pixelSize: 14; weight: Font.Bold } }
                                        Rectangle {
                                            visible: liveCard.sel; anchors.verticalCenter: parent.verticalCenter
                                            height: 17; width: syncTxt.implicitWidth + 10; radius: 8.5
                                            color: app.style.primary
                                            Text { id: syncTxt; anchors.centerIn: parent; text: "WALLPAPER SYNC"; color: app.style.accentFg; font { family: app.style.fontMono; pixelSize: 8; weight: Font.Black } }
                                        }
                                    }
                                    Text { text: "Automatically adapts to your current wallpaper & Light/Dark mode"; color: app.style.fgMuted; font { family: app.style.fontSans; pixelSize: 11 } }
                                }
                                Row {
                                    anchors { right: parent.right; verticalCenter: parent.verticalCenter }
                                    spacing: 5
                                    Rectangle { width: 16; height: 16; radius: 8; color: Ryoku.Theme.surface; border.width: 1; border.color: app.style.frameBorder }
                                    Rectangle { width: 16; height: 16; radius: 8; color: Ryoku.Theme.primary }
                                    Rectangle { width: 16; height: 16; radius: 8; color: Ryoku.Theme.tertiary }
                                }
                            }
                            MouseArea {
                                id: liveArea; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor
                                onClicked: { app.config.colorPalette = "live"; app.config.save(); }
                            }
                        }

                        // 6 Curated Built-in Palettes
                        Grid {
                            width: parent.width; columns: 3; spacing: 10
                            Repeater {
                                model: app.builtInPalettes
                                Rectangle {
                                    id: pCard; required property var modelData
                                    readonly property bool sel: app.config.colorPalette === modelData.id
                                    width: Math.floor((pageStyle.width - 20) / 3)
                                    height: 60; radius: app.style.cardRadius
                                    color: sel ? app.style.accentWash(0.22) : (pArea.containsMouse ? app.style.hoverFill : app.style.cardFill)
                                    border.width: sel ? 1.5 : app.style.cardBorderWidth
                                    border.color: sel ? app.style.primary : app.style.cardBorder

                                    Row {
                                        anchors { left: parent.left; leftMargin: 12; right: parent.right; rightMargin: 10; verticalCenter: parent.verticalCenter }
                                        spacing: 10
                                        Row {
                                            anchors.verticalCenter: parent.verticalCenter; spacing: -5
                                            Rectangle { width: 16; height: 16; radius: 8; color: pCard.modelData.bg; border.width: 1; border.color: app.style.frameBorder }
                                            Rectangle { width: 16; height: 16; radius: 8; color: pCard.modelData.pri }
                                            Rectangle { width: 16; height: 16; radius: 8; color: pCard.modelData.ter }
                                        }
                                        Column {
                                            anchors.verticalCenter: parent.verticalCenter; spacing: 1
                                            Text { text: pCard.modelData.label; color: app.style.fg; font { family: app.style.fontSans; pixelSize: 12; weight: pCard.sel ? Font.Bold : Font.DemiBold } }
                                            Text { text: pCard.modelData.sub; color: pCard.sel ? app.style.primary : app.style.fgMuted; font { family: app.style.fontSans; pixelSize: 10 } }
                                        }
                                    }
                                    MouseArea {
                                        id: pArea; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor
                                        onClicked: { app.config.colorPalette = pCard.modelData.id; app.config.save(); }
                                    }
                                }
                            }
                        }
                    }

                    // SECTION: DRAWN VISUAL SURFACE FINISH CARDS (See each finish before picking!)
                    Column {
                        width: parent.width
                        spacing: 10
                        Column {
                            spacing: 4
                            Text { text: "Surface Finish"; color: app.style.fg; font { family: app.style.fontSans; pixelSize: 14; weight: Font.Bold } }
                            Rectangle { width: app.highlightedSection === "finish" ? 48 : 22; height: 2; radius: 1; color: app.style.primary }
                        }

                        Grid {
                            width: parent.width; columns: 3; spacing: 10
                            Repeater {
                                model: [
                                    { id: "auto",     label: "Auto",     sub: "Follow Ryoku",   rad: 10, bw: 1, ruler: false, bar: false, spec: true  },
                                    { id: "glass",    label: "Glass",    sub: "Frosted sheen",  rad: 12, bw: 1, ruler: false, bar: false, spec: true  },
                                    { id: "lithic",   label: "Lithic",   sub: "Cut + rulers",   rad: 2,  bw: 1, ruler: true,  bar: false, spec: false },
                                    { id: "material", label: "Material", sub: "Tonal pills",    rad: 15, bw: 0, ruler: false, bar: false, spec: false },
                                    { id: "adwaita",  label: "Adwaita",  sub: "Clean frames",   rad: 8,  bw: 1, ruler: false, bar: false, spec: false },
                                    { id: "fluent",   label: "Fluent",   sub: "Accent bottom",  rad: 6,  bw: 1, ruler: false, bar: true,  spec: true  }
                                ]
                                Rectangle {
                                    id: fCard; required property var modelData
                                    readonly property bool sel: app.config.surfaceStyle === modelData.id
                                    width: Math.floor((pageStyle.width - 20) / 3)
                                    height: 108; radius: app.style.cardRadius
                                    color: sel ? app.style.accentWash(0.20) : (fArea.containsMouse ? app.style.hoverFill : app.style.cardFill)
                                    border.width: sel ? 1.5 : app.style.cardBorderWidth
                                    border.color: sel ? app.style.primary : app.style.cardBorder

                                    // Miniature drawn UI sample matching that finish's true geometry!
                                    Rectangle {
                                        anchors { top: parent.top; left: parent.left; right: parent.right; margins: 10 }
                                        height: 48
                                        radius: fCard.modelData.rad
                                        color: Qt.alpha(app.style.surface, 0.85)
                                        border.width: fCard.modelData.bw
                                        border.color: fCard.sel ? Qt.alpha(app.style.primary, 0.65) : app.style.frameBorder

                                        // Specular top sheen (Glass / Fluent)
                                        Rectangle {
                                            visible: fCard.modelData.spec
                                            anchors { top: parent.top; topMargin: 1; horizontalCenter: parent.horizontalCenter }
                                            width: parent.width * 0.55; height: 1; color: Qt.alpha(app.style.primary, 0.60)
                                        }

                                        // Sample pill + slider inside miniature preview
                                        Rectangle {
                                            anchors { left: parent.left; leftMargin: 10; top: parent.top; topMargin: 10 }
                                            width: 28; height: 10; radius: Math.min(5, fCard.modelData.rad)
                                            color: app.style.primary
                                        }
                                        // Ruler ticks for Lithic
                                        Row {
                                            visible: fCard.modelData.ruler
                                            anchors { left: parent.left; leftMargin: 10; bottom: parent.bottom; bottomMargin: 13 }
                                            spacing: 5
                                            Repeater { model: 9; Rectangle { width: 1; height: 4; color: app.style.fgMuted } }
                                        }
                                        Rectangle {
                                            anchors { left: parent.left; leftMargin: 10; right: parent.right; rightMargin: 10; bottom: parent.bottom; bottomMargin: 8 }
                                            height: 4; radius: fCard.modelData.ruler ? 1 : 2; color: app.style.wash(0.18)
                                            Rectangle { width: parent.width * 0.62; height: parent.height; radius: parent.radius; color: app.style.tertiary }
                                        }
                                        // Fluent bottom indicator bar
                                        Rectangle {
                                            visible: fCard.modelData.bar
                                            anchors { bottom: parent.bottom; bottomMargin: 2; horizontalCenter: parent.horizontalCenter }
                                            width: 26; height: 2; radius: 1; color: app.style.primary
                                        }
                                    }

                                    Column {
                                        anchors { bottom: parent.bottom; bottomMargin: 9; left: parent.left; leftMargin: 12 }
                                        spacing: 1
                                        Text { text: fCard.modelData.label; color: app.style.fg; font { family: app.style.fontSans; pixelSize: 12; weight: fCard.sel ? Font.Bold : Font.DemiBold } }
                                        Text { text: fCard.modelData.sub; color: fCard.sel ? app.style.primary : app.style.fgMuted; font { family: app.style.fontSans; pixelSize: 10 } }
                                    }

                                    MouseArea {
                                        id: fArea; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor
                                        onClicked: { app.config.surfaceStyle = fCard.modelData.id; app.config.save(); }
                                    }
                                }
                            }
                        }
                    }

                    // SECTION: SURFACE OPACITY
                    Rectangle {
                        width: parent.width; height: 64; radius: app.style.cardRadius
                        color: app.style.cardFill
                        border.width: app.highlightedSection === "opacity" ? 1.5 : app.style.cardBorderWidth
                        border.color: app.highlightedSection === "opacity" ? app.style.primary : app.style.cardBorder
                        Column {
                            anchors { left: parent.left; right: parent.right; verticalCenter: parent.verticalCenter; leftMargin: 14; rightMargin: 14 }
                            spacing: 6
                            Item {
                                width: parent.width; height: 16
                                Text { anchors.left: parent.left; text: "Glass & Surface Opacity"; color: app.style.fg; font { family: app.style.fontSans; pixelSize: 13; weight: Font.DemiBold } }
                                Text { anchors.right: parent.right; text: Math.round(app.config.glassOpacity * 100) + "%"; color: app.style.primary; font { family: app.style.fontMono; pixelSize: 12; weight: Font.Bold } }
                            }
                            StrataSlider {
                                style: app.style
                                value: (app.config.glassOpacity - 0.45) / 0.53
                                onMoved: r => { app.config.glassOpacity = 0.45 + r * 0.53; }
                                onReleased: app.config.save()
                            }
                        }
                    }
                }

                // =============================================================
                // PAGE 2: RAIL & WORKSPACES (4-Edge Position, Geometry, Disc, Spaces)
                // =============================================================
                Column {
                    id: pageRail
                    visible: app.currentPage === 2
                    width: parent.width
                    spacing: 16

                    // DRAWN 4-EDGE RAIL POSITION PICKER (Left / Right / Top / Bottom)
                    Column {
                        width: parent.width; spacing: 10
                        Column {
                            spacing: 4
                            Text { text: "Rail Screen Edge"; color: app.style.fg; font { family: app.style.fontSans; pixelSize: 14; weight: Font.Bold } }
                            Rectangle { width: app.highlightedSection === "baredge" ? 48 : 22; height: 2; radius: 1; color: app.style.primary }
                        }

                        Row {
                            width: parent.width; spacing: 10
                            Repeater {
                                model: [
                                    { id: "left",   lbl: "Left" },
                                    { id: "right",  lbl: "Right" },
                                    { id: "top",    lbl: "Top" },
                                    { id: "bottom", lbl: "Bottom" }
                                ]
                                Rectangle {
                                    id: edCard; required property var modelData
                                    readonly property bool sel: app.config.barEdge === modelData.id
                                    width: Math.floor((pageRail.width - 30) / 4)
                                    height: 98; radius: app.style.cardRadius
                                    color: sel ? app.style.accentWash(0.20) : (edHov.containsMouse ? app.style.hoverFill : app.style.cardFill)
                                    border.width: sel ? 1.5 : app.style.cardBorderWidth
                                    border.color: sel ? app.style.primary : app.style.cardBorder

                                    // Drawn miniature screen showing exact edge rail + unfolding tray
                                    Rectangle {
                                        anchors { top: parent.top; left: parent.left; right: parent.right; margins: 10 }
                                        height: 52; radius: 7; color: Qt.alpha(app.style.surface, 0.86)
                                        border.width: 1; border.color: app.style.frameBorder
                                        clip: true

                                        // Mini rail on chosen edge
                                        Rectangle {
                                            readonly property bool h: edCard.modelData.id === "top" || edCard.modelData.id === "bottom"
                                            x: edCard.modelData.id === "right" ? (parent.width - width - 3) : 3
                                            y: edCard.modelData.id === "bottom" ? (parent.height - height - 3) : 3
                                            width: h ? (parent.width - 6) : 9
                                            height: h ? 9 : (parent.height - 6)
                                            radius: 3
                                            color: edCard.sel ? app.style.primary : app.style.wash(0.38)
                                        }

                                        // Mini unfolding tray beside chosen edge
                                        Rectangle {
                                            readonly property string e: edCard.modelData.id
                                            width: (e === "top" || e === "bottom") ? 36 : 24
                                            height: (e === "top" || e === "bottom") ? 22 : 28
                                            x: e === "left" ? 15 : (e === "right" ? (parent.width - width - 15) : Math.round((parent.width - width) / 2))
                                            y: e === "top" ? 15 : (e === "bottom" ? (parent.height - height - 15) : Math.round((parent.height - height) / 2))
                                            radius: 4
                                            color: edCard.sel ? app.style.accentWash(0.40) : app.style.wash(0.14)
                                        }
                                    }

                                    Text {
                                        anchors { bottom: parent.bottom; bottomMargin: 10; horizontalCenter: parent.horizontalCenter }
                                        text: edCard.modelData.lbl
                                        color: edCard.sel ? app.style.primary : app.style.fg
                                        font { family: app.style.fontSans; pixelSize: 11; weight: edCard.sel ? Font.Bold : Font.Medium }
                                    }

                                    MouseArea {
                                        id: edHov; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor
                                        onClicked: { app.config.barEdge = edCard.modelData.id; app.config.save(); }
                                    }
                                }
                            }
                        }
                    }

                    // DRAWN RAIL GEOMETRY: Floating vs Docked Concave
                    Column {
                        width: parent.width; spacing: 10
                        Column {
                            spacing: 4
                            Text { text: "Rail Geometry"; color: app.style.fg; font { family: app.style.fontSans; pixelSize: 14; weight: Font.Bold } }
                            Rectangle { width: app.highlightedSection === "railmode" ? 48 : 22; height: 2; radius: 1; color: app.style.primary }
                        }

                        Row {
                            width: parent.width; spacing: 10
                            Repeater {
                                model: [
                                    { flt: true,  title: "Floating Slide Rail",    sub: "Inset from edge with detached floating tray" },
                                    { flt: false, title: "Docked + Concave Fillet", sub: "Flush edge rail with molded extruded tray corners" }
                                ]
                                Rectangle {
                                    id: rmCard; required property var modelData
                                    readonly property bool sel: app.config.floating === modelData.flt
                                    width: Math.floor((pageRail.width - 10) / 2)
                                    height: 112; radius: app.style.cardRadius
                                    color: sel ? app.style.accentWash(0.20) : (rmHov.containsMouse ? app.style.hoverFill : app.style.cardFill)
                                    border.width: sel ? 1.5 : app.style.cardBorderWidth
                                    border.color: sel ? app.style.primary : app.style.cardBorder

                                    Rectangle {
                                        anchors { top: parent.top; left: parent.left; right: parent.right; margins: 10 }
                                        height: 50; radius: 8; color: Qt.alpha(app.style.surface, 0.85)
                                        border.width: 1; border.color: app.style.frameBorder
                                        clip: true
                                        Rectangle {
                                            x: rmCard.modelData.flt ? 8 : 0
                                            y: rmCard.modelData.flt ? 6 : 0
                                            width: 14
                                            height: rmCard.modelData.flt ? (parent.height - 12) : parent.height
                                            radius: rmCard.modelData.flt ? 5 : 0
                                            color: app.style.primary
                                        }
                                        Rectangle {
                                            x: rmCard.modelData.flt ? 28 : 14
                                            anchors.verticalCenter: parent.verticalCenter
                                            width: 58; height: 28; radius: 7
                                            color: app.style.accentWash(0.35)
                                            border.width: 1; border.color: Qt.alpha(app.style.primary, 0.65)
                                        }
                                    }

                                    Column {
                                        anchors { bottom: parent.bottom; bottomMargin: 10; left: parent.left; leftMargin: 12; right: parent.right; rightMargin: 10 }
                                        spacing: 1
                                        Text { text: rmCard.modelData.title; color: app.style.fg; font { family: app.style.fontSans; pixelSize: 12; weight: Font.Bold } }
                                        Text { width: parent.width; elide: Text.ElideRight; text: rmCard.modelData.sub; color: rmCard.sel ? app.style.primary : app.style.fgMuted; font { family: app.style.fontSans; pixelSize: 10 } }
                                    }

                                    MouseArea {
                                        id: rmHov; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor
                                        onClicked: { app.config.floating = rmCard.modelData.flt; app.config.save(); }
                                    }
                                }
                            }
                        }
                    }

                    // DRAWN QUICK CONTROLS DECK: Specimen Disc Ring vs Cards
                    Column {
                        width: parent.width; spacing: 10
                        Column {
                            spacing: 4
                            Text { text: "Quick Controls Deck"; color: app.style.fg; font { family: app.style.fontSans; pixelSize: 14; weight: Font.Bold } }
                            Rectangle { width: app.highlightedSection === "deck" ? 48 : 22; height: 2; radius: 1; color: app.style.primary }
                        }

                        Row {
                            width: parent.width; spacing: 10
                            Repeater {
                                model: [
                                    { id: "disc",  title: "Specimen Disc Ring", sub: "Radial 6-slot dial + live Core hub" },
                                    { id: "cards", title: "Toggle Cards",       sub: "Classic 3×2 tonal quick-toggle grid" }
                                ]
                                Rectangle {
                                    id: qcCard; required property var modelData
                                    readonly property bool sel: app.config.quickControlStyle === modelData.id
                                    width: Math.floor((pageRail.width - 10) / 2)
                                    height: 112; radius: app.style.cardRadius
                                    color: sel ? app.style.accentWash(0.20) : (qcHov.containsMouse ? app.style.hoverFill : app.style.cardFill)
                                    border.width: sel ? 1.5 : app.style.cardBorderWidth
                                    border.color: sel ? app.style.primary : app.style.cardBorder

                                    Rectangle {
                                        anchors { top: parent.top; left: parent.left; right: parent.right; margins: 10 }
                                        height: 50; radius: 8; color: Qt.alpha(app.style.surface, 0.85)
                                        border.width: 1; border.color: app.style.frameBorder

                                        // Disc Ring miniature drawing
                                        Item {
                                            visible: qcCard.modelData.id === "disc"
                                            anchors.centerIn: parent; width: 42; height: 42
                                            Rectangle { anchors.centerIn: parent; width: 34; height: 34; radius: 17; color: Qt.rgba(0, 0, 0, 0.002); border.width: 1; border.color: app.style.wash(0.26) }
                                            Rectangle { anchors.centerIn: parent; width: 14; height: 14; radius: 7; color: app.style.primary }
                                            Repeater {
                                                model: 6
                                                Rectangle {
                                                    required property int index
                                                    readonly property real a: (-Math.PI / 2) + index * Math.PI / 3
                                                    width: 7; height: 7; radius: 3.5
                                                    x: Math.round(21 + Math.cos(a) * 16 - 3.5)
                                                    y: Math.round(21 + Math.sin(a) * 16 - 3.5)
                                                    color: index < 2 ? app.style.tertiary : app.style.wash(0.28)
                                                }
                                            }
                                        }

                                        // Cards miniature drawing
                                        Grid {
                                            visible: qcCard.modelData.id === "cards"
                                            anchors.centerIn: parent; columns: 3; spacing: 4
                                            Repeater {
                                                model: 6
                                                Rectangle { required property int index; width: 28; height: 15; radius: 4; color: index < 2 ? app.style.primary : app.style.wash(0.16) }
                                            }
                                        }
                                    }

                                    Column {
                                        anchors { bottom: parent.bottom; bottomMargin: 10; left: parent.left; leftMargin: 12; right: parent.right; rightMargin: 10 }
                                        spacing: 1
                                        Text { text: qcCard.modelData.title; color: app.style.fg; font { family: app.style.fontSans; pixelSize: 12; weight: Font.Bold } }
                                        Text { width: parent.width; elide: Text.ElideRight; text: qcCard.modelData.sub; color: qcCard.sel ? app.style.primary : app.style.fgMuted; font { family: app.style.fontSans; pixelSize: 10 } }
                                    }

                                    MouseArea {
                                        id: qcHov; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor
                                        onClicked: { app.config.quickControlStyle = qcCard.modelData.id; app.config.save(); }
                                    }
                                }
                            }
                        }
                    }

                    // DRAWN WORKSPACE INDICATOR PRESETS (01 / 1 / Kanji / Roman / Dots)
                    Column {
                        width: parent.width; spacing: 10
                        Column {
                            spacing: 4
                            Text { text: "Workspace Indicators"; color: app.style.fg; font { family: app.style.fontSans; pixelSize: 14; weight: Font.Bold } }
                            Rectangle { width: app.highlightedSection === "workspaces" ? 48 : 22; height: 2; radius: 1; color: app.style.primary }
                        }

                        Row {
                            width: parent.width; spacing: 8
                            Repeater {
                                model: [
                                    { id: "padded", label: "Padded" },
                                    { id: "plain",  label: "Plain" },
                                    { id: "kanji",  label: "Kanji" },
                                    { id: "roman",  label: "Roman" },
                                    { id: "dots",   label: "Dots" }
                                ]
                                Rectangle {
                                    id: wsCard; required property var modelData
                                    readonly property bool sel: app.config.workspaceStyle === modelData.id
                                    width: Math.floor((pageRail.width - 32) / 5)
                                    height: 82; radius: app.style.cardRadius
                                    color: sel ? app.style.accentWash(0.20) : (wsHov.containsMouse ? app.style.hoverFill : app.style.cardFill)
                                    border.width: sel ? 1.5 : app.style.cardBorderWidth
                                    border.color: sel ? app.style.primary : app.style.cardBorder

                                    Row {
                                        anchors { horizontalCenter: parent.horizontalCenter; top: parent.top; topMargin: 16 }
                                        spacing: 4
                                        Repeater {
                                            model: 3
                                            Rectangle {
                                                id: wDot; required property int index
                                                readonly property bool act: index === 1
                                                width: wsCard.modelData.id === "dots" ? (act ? 14 : 6) : (act ? 20 : 16)
                                                height: wsCard.modelData.id === "dots" ? 6 : 20
                                                radius: wsCard.modelData.id === "dots" ? 3 : 6
                                                anchors.verticalCenter: parent.verticalCenter
                                                color: act ? app.style.primary : app.style.wash(0.14)
                                                Text {
                                                    visible: wsCard.modelData.id !== "dots"
                                                    anchors.centerIn: parent
                                                    text: app.previewBadge(wDot.index, wsCard.modelData.id)
                                                    color: wDot.act ? app.style.accentFg : app.style.fgMuted
                                                    font { family: wsCard.modelData.id === "kanji" ? app.style.fontSans : app.style.fontMono; pixelSize: 9; weight: Font.Bold }
                                                }
                                            }
                                        }
                                    }

                                    Text {
                                        anchors { bottom: parent.bottom; bottomMargin: 10; horizontalCenter: parent.horizontalCenter }
                                        text: wsCard.modelData.label
                                        color: wsCard.sel ? app.style.primary : app.style.fg
                                        font { family: app.style.fontSans; pixelSize: 11; weight: wsCard.sel ? Font.Bold : Font.Medium }
                                    }

                                    MouseArea {
                                        id: wsHov; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor
                                        onClicked: { app.config.workspaceStyle = wsCard.modelData.id; app.config.save(); }
                                    }
                                }
                            }
                        }
                    }

                    // QUIET SETTINGS GROUP: BEHAVIOR & RAIL MODULES
                    Rectangle {
                        width: parent.width
                        implicitHeight: behCol.implicitHeight + 12
                        radius: app.style.cardRadius
                        color: app.style.cardFill
                        border.width: app.highlightedSection === "behavior" ? 1.5 : app.style.cardBorderWidth
                        border.color: app.highlightedSection === "behavior" ? app.style.primary : app.style.cardBorder

                        Column {
                            id: behCol
                            anchors { left: parent.left; right: parent.right; top: parent.top; margins: 6 }
                            spacing: 2
                            Repeater {
                                model: [
                                    { key: "autoHide",      label: "Auto-Hide Rail",        hint: "Reclaim full screen width; reveal smoothly on left-edge hover", val: app.config.autoHide },
                                    { key: "autoRetract",   label: "Auto-Retract Tray",     hint: "Glide the unfolding tray closed after your cursor leaves",      val: app.config.autoRetract },
                                    { key: "showMediaTab",  label: "Media & Volume Button", hint: "Show the media and scroll-volume control on the left rail",     val: app.config.showMediaTab },
                                    { key: "showWindowTab", label: "Focused Window Button", hint: "Show the window inspector when an app is focused",              val: app.config.showWindowTab }
                                ]
                                Rectangle {
                                    id: bRow; required property var modelData
                                    width: parent.width; height: 48; radius: Math.max(6, app.style.cardRadius - 4)
                                    color: bHov.containsMouse ? app.style.hoverFill : "transparent"

                                    Column {
                                        anchors { left: parent.left; leftMargin: 10; right: bSw.left; rightMargin: 10; verticalCenter: parent.verticalCenter }
                                        spacing: 1
                                        Text { text: bRow.modelData.label; color: app.style.fg; font { family: app.style.fontSans; pixelSize: 13; weight: Font.DemiBold } }
                                        Text { text: bRow.modelData.hint; color: app.style.fgMuted; font { family: app.style.fontSans; pixelSize: 10 } }
                                    }

                                    Rectangle {
                                        id: bSw
                                        anchors { right: parent.right; rightMargin: 10; verticalCenter: parent.verticalCenter }
                                        width: 38; height: 20; radius: 10
                                        color: bRow.modelData.val ? app.style.primary : app.style.wash(0.20)
                                        Rectangle {
                                            width: 14; height: 14; radius: 7; anchors.verticalCenter: parent.verticalCenter
                                            x: bRow.modelData.val ? parent.width - width - 3 : 3
                                            color: bRow.modelData.val ? app.style.accentFg : app.style.fg
                                            Behavior on x { enabled: !app.style.reduceMotion; NumberAnimation { duration: 150; easing.type: Easing.OutCubic } }
                                        }
                                    }

                                    MouseArea {
                                        id: bHov; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor
                                        onClicked: { app.config[bRow.modelData.key] = !app.config[bRow.modelData.key]; app.config.save(); }
                                    }
                                }
                            }
                        }
                    }
                }

                // =============================================================
                // PAGE 3: LOGO & BUTTON ACTIONS
                // =============================================================
                Column {
                    id: pageLogo
                    visible: app.currentPage === 3
                    width: parent.width
                    spacing: 16

                    Column {
                        width: parent.width; spacing: 10
                        Column {
                            spacing: 4
                            Text { text: "Rail & Launcher Emblem"; color: app.style.fg; font { family: app.style.fontSans; pixelSize: 14; weight: Font.Bold } }
                            Rectangle { width: app.highlightedSection === "emblem" ? 48 : 22; height: 2; radius: 1; color: app.style.primary }
                        }

                        Grid {
                            width: parent.width; columns: 4; spacing: 10
                            Repeater {
                                model: app.logoChoices
                                Rectangle {
                                    id: lCard; required property var modelData
                                    readonly property bool sel: app.config.logoPreset === modelData.id
                                    width: Math.floor((pageLogo.width - 30) / 4)
                                    height: 86; radius: app.style.cardRadius
                                    color: sel ? app.style.accentWash(0.20) : (lArea.containsMouse ? app.style.hoverFill : app.style.cardFill)
                                    border.width: sel ? 1.5 : app.style.cardBorderWidth
                                    border.color: sel ? app.style.primary : app.style.cardBorder

                                    Column {
                                        anchors.centerIn: parent; spacing: 6
                                        StrataLogo {
                                            anchors.horizontalCenter: parent.horizontalCenter
                                            width: 26; height: 26
                                            preset: lCard.modelData.id
                                            customPath: app.config.customLogoPath
                                            customSymbol: app.config.customLogoSymbol
                                            circularMask: app.config.customLogoCircular
                                            hovered: lArea.containsMouse
                                            primaryColor: lCard.sel ? app.style.primary : app.style.fg
                                            tertiaryColor: app.style.tertiary
                                            textColor: app.style.fg
                                        }
                                        Column {
                                            anchors.horizontalCenter: parent.horizontalCenter; spacing: 1
                                            Text { anchors.horizontalCenter: parent.horizontalCenter; text: lCard.modelData.label; color: app.style.fg; font { family: app.style.fontSans; pixelSize: 11; weight: lCard.sel ? Font.Bold : Font.DemiBold } }
                                            Text { anchors.horizontalCenter: parent.horizontalCenter; text: lCard.modelData.sub; color: lCard.sel ? app.style.primary : app.style.fgMuted; font { family: app.style.fontSans; pixelSize: 9 } }
                                        }
                                    }
                                    MouseArea {
                                        id: lArea; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor
                                        onClicked: { app.config.logoPreset = lCard.modelData.id; app.config.save(); }
                                    }
                                }
                            }
                        }

                        // Custom Image Path Input
                        Rectangle {
                            visible: app.config.logoPreset === "custom_image"
                            width: parent.width; implicitHeight: imgBoxCol.implicitHeight + 24
                            radius: app.style.cardRadius; color: app.style.cardFill
                            border.width: 1; border.color: Qt.alpha(app.style.primary, 0.42)
                            Column {
                                id: imgBoxCol
                                anchors { left: parent.left; right: parent.right; top: parent.top; margins: 12 }
                                spacing: 8
                                Text { text: "Custom Logo File Path (PNG, SVG, WebP)"; color: app.style.fg; font { family: app.style.fontSans; pixelSize: 12; weight: Font.Bold } }
                                Rectangle {
                                    width: parent.width; height: 36; radius: Math.max(6, app.style.cardRadius - 4)
                                    color: Qt.alpha(app.style.surface, 0.72)
                                    border.width: 1; border.color: pathInput.activeFocus ? app.style.primary : app.style.frameBorder
                                    Text { visible: pathInput.text.length === 0; anchors { left: parent.left; leftMargin: 10; verticalCenter: parent.verticalCenter } text: "~/Pictures/my-logo.svg"; color: Qt.alpha(app.style.fgMuted, 0.65); font { family: app.style.fontMono; pixelSize: 12 } }
                                    TextInput {
                                        id: pathInput; anchors { fill: parent; leftMargin: 10; rightMargin: 56 }
                                        verticalAlignment: TextInput.AlignVCenter; color: app.style.fg
                                        selectionColor: app.style.accentWash(0.32); selectedTextColor: app.style.fg
                                        font { family: app.style.fontMono; pixelSize: 12 }
                                        text: app.config.customLogoPath
                                        onTextEdited: { app.config.customLogoPath = text; app.config.save(); }
                                    }
                                    Rectangle {
                                        visible: app.config.customLogoPath.length > 0
                                        anchors { right: parent.right; rightMargin: 6; verticalCenter: parent.verticalCenter }
                                        height: 22; width: 44; radius: 6; color: app.style.hoverFill
                                        Text { anchors.centerIn: parent; text: "Clear"; color: app.style.fgMuted; font { family: app.style.fontSans; pixelSize: 10; weight: Font.DemiBold } }
                                        MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: { app.config.customLogoPath = ""; app.config.save(); } }
                                    }
                                }
                                Item {
                                    width: parent.width; height: 26
                                    Text { anchors { left: parent.left; verticalCenter: parent.verticalCenter } text: "Crop to circle (avatars & round badges)"; color: app.style.fgMuted; font { family: app.style.fontSans; pixelSize: 11 } }
                                    Rectangle {
                                        anchors { right: parent.right; verticalCenter: parent.verticalCenter }
                                        width: 34; height: 18; radius: 9
                                        color: app.config.customLogoCircular ? app.style.primary : app.style.wash(0.20)
                                        Rectangle {
                                            width: 12; height: 12; radius: 6; anchors.verticalCenter: parent.verticalCenter
                                            x: app.config.customLogoCircular ? parent.width - width - 3 : 3
                                            color: app.config.customLogoCircular ? app.style.accentFg : app.style.fg
                                            Behavior on x { enabled: !app.style.reduceMotion; NumberAnimation { duration: 140 } }
                                        }
                                        MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: { app.config.customLogoCircular = !app.config.customLogoCircular; app.config.save(); } }
                                    }
                                }
                            }
                        }

                        // Custom Symbol Input
                        Rectangle {
                            visible: app.config.logoPreset === "custom_symbol"
                            width: parent.width; implicitHeight: symBoxCol.implicitHeight + 24
                            radius: app.style.cardRadius; color: app.style.cardFill
                            border.width: 1; border.color: Qt.alpha(app.style.primary, 0.42)
                            Column {
                                id: symBoxCol
                                anchors { left: parent.left; right: parent.right; top: parent.top; margins: 12 }
                                spacing: 9
                                Text { text: "Custom Symbol, Glyph, or Initials (up to 3 chars)"; color: app.style.fg; font { family: app.style.fontSans; pixelSize: 12; weight: Font.Bold } }
                                Row {
                                    width: parent.width; spacing: 8
                                    Rectangle {
                                        width: 96; height: 34; radius: 8
                                        color: Qt.alpha(app.style.surface, 0.72)
                                        border.width: 1; border.color: symInput.activeFocus ? app.style.primary : app.style.frameBorder
                                        TextInput {
                                            id: symInput; anchors.fill: parent
                                            horizontalAlignment: TextInput.AlignHCenter; verticalAlignment: TextInput.AlignVCenter
                                            maximumLength: 3; color: app.style.primary; font { pixelSize: 16; weight: Font.Bold }
                                            text: app.config.customLogoSymbol
                                            onTextEdited: { app.config.customLogoSymbol = text.length > 0 ? text : "λ"; app.config.save(); }
                                        }
                                    }
                                    Repeater {
                                        model: ["λ", "★", "❖", "⌘", "◉", "▲", "S"]
                                        Rectangle {
                                            id: qSym; required property var modelData
                                            readonly property bool act: app.config.customLogoSymbol === modelData
                                            width: 34; height: 34; radius: 8
                                            color: act ? app.style.accentWash(0.24) : Qt.alpha(app.style.surface, 0.50)
                                            border.width: act ? 1 : 0; border.color: app.style.primary
                                            Text { anchors.centerIn: parent; text: qSym.modelData; color: qSym.act ? app.style.primary : app.style.fg; font { pixelSize: 15; weight: Font.Bold } }
                                            MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: { app.config.customLogoSymbol = qSym.modelData; app.config.save(); } }
                                        }
                                    }
                                }
                            }
                        }
                    }

                    // SIZE + CLICK ACTIONS
                    Rectangle {
                        width: parent.width; implicitHeight: actAllCol.implicitHeight + 24
                        radius: app.style.cardRadius; color: app.style.cardFill
                        border.width: app.highlightedSection === "actions" ? 1.5 : app.style.cardBorderWidth
                        border.color: app.highlightedSection === "actions" ? app.style.primary : app.style.cardBorder

                        Column {
                            id: actAllCol
                            anchors { left: parent.left; right: parent.right; top: parent.top; margins: 12 }
                            spacing: 12

                            Column {
                                width: parent.width; spacing: 5
                                Item {
                                    width: parent.width; height: 15
                                    Text { anchors.left: parent.left; text: "Logo Size"; color: app.style.fg; font { family: app.style.fontSans; pixelSize: 12; weight: Font.DemiBold } }
                                    Text { anchors.right: parent.right; text: app.config.logoSize + " px"; color: app.style.primary; font { family: app.style.fontMono; pixelSize: 11; weight: Font.Bold } }
                                }
                                StrataSlider {
                                    style: app.style
                                    value: (app.config.logoSize - 16) / 12
                                    onMoved: r => { app.config.logoSize = Math.round(16 + r * 12); }
                                    onReleased: app.config.save()
                                }
                            }

                            Item {
                                width: parent.width; height: 28
                                Text { anchors { left: parent.left; verticalCenter: parent.verticalCenter } text: "Left-click logo"; color: app.style.fg; font { family: app.style.fontSans; pixelSize: 12; weight: Font.DemiBold } }
                                Row {
                                    anchors { right: parent.right; verticalCenter: parent.verticalCenter }
                                    spacing: 6
                                    Repeater {
                                        model: [{ id: "launcher", lbl: "Launcher" }, { id: "overview", lbl: "Overview" }, { id: "settings", lbl: "Settings" }]
                                        Rectangle {
                                            id: lbBtn; required property var modelData
                                            readonly property bool sel: app.config.logoLeftAction === modelData.id
                                            height: 26; width: lbTxt.implicitWidth + 16; radius: 13
                                            color: sel ? app.style.primary : Qt.alpha(app.style.surface, 0.55)
                                            Text { id: lbTxt; anchors.centerIn: parent; text: lbBtn.modelData.lbl; color: lbBtn.sel ? app.style.accentFg : app.style.fgMuted; font { family: app.style.fontSans; pixelSize: 11; weight: lbBtn.sel ? Font.Bold : Font.Medium } }
                                            MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: { app.config.logoLeftAction = lbBtn.modelData.id; app.config.save(); } }
                                        }
                                    }
                                }
                            }

                            Item {
                                width: parent.width; height: 28
                                Text { anchors { left: parent.left; verticalCenter: parent.verticalCenter } text: "Right-click logo"; color: app.style.fg; font { family: app.style.fontSans; pixelSize: 12; weight: Font.DemiBold } }
                                Row {
                                    anchors { right: parent.right; verticalCenter: parent.verticalCenter }
                                    spacing: 6
                                    Repeater {
                                        model: [{ id: "settings", lbl: "Settings" }, { id: "overview", lbl: "Overview" }, { id: "launcher", lbl: "Launcher" }]
                                        Rectangle {
                                            id: rbBtn; required property var modelData
                                            readonly property bool sel: app.config.logoRightAction === modelData.id
                                            height: 26; width: rbTxt.implicitWidth + 16; radius: 13
                                            color: sel ? app.style.primary : Qt.alpha(app.style.surface, 0.55)
                                            Text { id: rbTxt; anchors.centerIn: parent; text: rbBtn.modelData.lbl; color: rbBtn.sel ? app.style.accentFg : app.style.fgMuted; font { family: app.style.fontSans; pixelSize: 11; weight: rbBtn.sel ? Font.Bold : Font.Medium } }
                                            MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: { app.config.logoRightAction = rbBtn.modelData.id; app.config.save(); } }
                                        }
                                    }
                                }
                            }
                        }
                    }
                }

                // =============================================================
                // PAGE 4: WIDGETS & STAGE CLOCK (Drawn Screen-Corner Placement!)
                // =============================================================
                Column {
                    id: pageWidgets
                    visible: app.currentPage === 4
                    width: parent.width
                    spacing: 16

                    Column {
                        width: parent.width; spacing: 10
                        Column {
                            spacing: 4
                            Text { text: "Desktop Stage Clock"; color: app.style.fg; font { family: app.style.fontSans; pixelSize: 14; weight: Font.Bold } }
                            Rectangle { width: app.highlightedSection === "stage" ? 48 : 22; height: 2; radius: 1; color: app.style.primary }
                        }

                        // Enable Stage Clock toggle card
                        Rectangle {
                            width: parent.width; height: 56; radius: app.style.cardRadius
                            color: app.style.cardFill
                            border.width: app.style.cardBorderWidth; border.color: app.style.cardBorder
                            Item {
                                anchors { fill: parent; leftMargin: 14; rightMargin: 14 }
                                Column {
                                    anchors { left: parent.left; verticalCenter: parent.verticalCenter }
                                    spacing: 1
                                    Text { text: "Enable Stage Clock Widget"; color: app.style.fg; font { family: app.style.fontSans; pixelSize: 13; weight: Font.DemiBold } }
                                    Text { text: "100% click-through editorial clock on wallpaper layer (0 MB RAM when off)"; color: app.style.fgMuted; font { family: app.style.fontSans; pixelSize: 10 } }
                                }
                                Rectangle {
                                    anchors { right: parent.right; verticalCenter: parent.verticalCenter }
                                    width: 38; height: 20; radius: 10
                                    color: app.config.showStageClock ? app.style.primary : app.style.wash(0.20)
                                    Rectangle {
                                        width: 14; height: 14; radius: 7; anchors.verticalCenter: parent.verticalCenter
                                        x: app.config.showStageClock ? parent.width - width - 3 : 3
                                        color: app.config.showStageClock ? app.style.accentFg : app.style.fg
                                        Behavior on x { enabled: !app.style.reduceMotion; NumberAnimation { duration: 150; easing.type: Easing.OutCubic } }
                                    }
                                }
                            }
                            MouseArea {
                                anchors.fill: parent; cursorShape: Qt.PointingHandCursor
                                onClicked: { app.config.showStageClock = !app.config.showStageClock; app.config.save(); }
                            }
                        }

                        // Drawn Screen-Corner Placement Cards
                        Row {
                            width: parent.width; spacing: 10
                            opacity: app.config.showStageClock ? 1.0 : 0.45
                            Repeater {
                                model: [
                                    { id: "top-left",     lbl: "Top Left" },
                                    { id: "top-right",    lbl: "Top Right" },
                                    { id: "bottom-left",  lbl: "Bottom Left" },
                                    { id: "bottom-right", lbl: "Bottom Right" }
                                ]
                                Rectangle {
                                    id: posCard; required property var modelData
                                    readonly property bool sel: app.config.stageClockCorner === modelData.id
                                    width: Math.floor((pageWidgets.width - 30) / 4)
                                    height: 102; radius: app.style.cardRadius
                                    color: sel ? app.style.accentWash(0.20) : (posHov.containsMouse ? app.style.hoverFill : app.style.cardFill)
                                    border.width: sel ? 1.5 : app.style.cardBorderWidth
                                    border.color: sel ? app.style.primary : app.style.cardBorder

                                    // Drawn miniature screen showing exact clock corner!
                                    Rectangle {
                                        anchors { top: parent.top; left: parent.left; right: parent.right; margins: 10 }
                                        height: 54; radius: 7; color: Qt.alpha(app.style.surface, 0.86)
                                        border.width: 1; border.color: app.style.frameBorder
                                        // Mini rail on left
                                        Rectangle { x: 4; y: 4; width: 6; height: parent.height - 8; radius: 2; color: app.style.wash(0.28) }
                                        // Clock plate positioned in chosen corner
                                        Rectangle {
                                            width: 44; height: 18; radius: 4; color: app.style.primary
                                            anchors {
                                                right: (posCard.modelData.id === "bottom-right" || posCard.modelData.id === "top-right") ? parent.right : undefined
                                                left: (posCard.modelData.id === "bottom-left" || posCard.modelData.id === "top-left") ? parent.left : undefined
                                                bottom: (posCard.modelData.id === "bottom-right" || posCard.modelData.id === "bottom-left") ? parent.bottom : undefined
                                                top: (posCard.modelData.id === "top-right" || posCard.modelData.id === "top-left") ? parent.top : undefined
                                                rightMargin: 6; leftMargin: 16; bottomMargin: 6; topMargin: 6
                                            }
                                        }
                                    }

                                    Text {
                                        anchors { bottom: parent.bottom; bottomMargin: 10; horizontalCenter: parent.horizontalCenter }
                                        text: posCard.modelData.lbl
                                        color: posCard.sel ? app.style.primary : app.style.fg
                                        font { family: app.style.fontSans; pixelSize: 11; weight: posCard.sel ? Font.Bold : Font.Medium }
                                    }

                                    MouseArea {
                                        id: posHov; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor
                                        onClicked: {
                                            app.config.showStageClock = true;
                                            app.config.stageClockCorner = posCard.modelData.id;
                                            app.config.save();
                                        }
                                    }
                                }
                            }
                        }
                    }

                    // MEDIA PEEK & CLOCK SECONDS
                    Rectangle {
                        width: parent.width; implicitHeight: pkCol.implicitHeight + 12
                        radius: app.style.cardRadius; color: app.style.cardFill
                        border.width: app.highlightedSection === "peek" ? 1.5 : app.style.cardBorderWidth
                        border.color: app.highlightedSection === "peek" ? app.style.primary : app.style.cardBorder
                        Column {
                            id: pkCol; anchors { left: parent.left; right: parent.right; top: parent.top; margins: 6 }
                            spacing: 2
                            Repeater {
                                model: [
                                    { key: "showMediaPeek", label: "Media Hover Peek & Progress", hint: "Glide a track title pill when hovering the rail Media button", val: app.config.showMediaPeek },
                                    { key: "showSeconds",   label: "Show Clock Seconds",          hint: "Display live ticking seconds on both the rail and Stage Clock", val: app.config.showSeconds }
                                ]
                                Rectangle {
                                    id: pkRow; required property var modelData
                                    width: parent.width; height: 48; radius: Math.max(6, app.style.cardRadius - 4)
                                    color: pkHov.containsMouse ? app.style.hoverFill : "transparent"
                                    Column {
                                        anchors { left: parent.left; leftMargin: 10; right: pkSw.left; rightMargin: 10; verticalCenter: parent.verticalCenter }
                                        spacing: 1
                                        Text { text: pkRow.modelData.label; color: app.style.fg; font { family: app.style.fontSans; pixelSize: 13; weight: Font.DemiBold } }
                                        Text { text: pkRow.modelData.hint; color: app.style.fgMuted; font { family: app.style.fontSans; pixelSize: 10 } }
                                    }
                                    Rectangle {
                                        id: pkSw; anchors { right: parent.right; rightMargin: 10; verticalCenter: parent.verticalCenter }
                                        width: 38; height: 20; radius: 10
                                        color: pkRow.modelData.val ? app.style.primary : app.style.wash(0.20)
                                        Rectangle {
                                            width: 14; height: 14; radius: 7; anchors.verticalCenter: parent.verticalCenter
                                            x: pkRow.modelData.val ? parent.width - width - 3 : 3
                                            color: pkRow.modelData.val ? app.style.accentFg : app.style.fg
                                            Behavior on x { enabled: !app.style.reduceMotion; NumberAnimation { duration: 150; easing.type: Easing.OutCubic } }
                                        }
                                    }
                                    MouseArea {
                                        id: pkHov; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor
                                        onClicked: { app.config[pkRow.modelData.key] = !app.config[pkRow.modelData.key]; app.config.save(); }
                                    }
                                }
                            }
                        }
                    }
                }

                // =============================================================
                // PAGE 5: SYSTEM, GESTURES & IPC HOOKS
                // =============================================================
                Column {
                    id: pageSystem
                    visible: app.currentPage === 5
                    width: parent.width
                    spacing: 14

                    Rectangle {
                        width: parent.width; implicitHeight: tipsCol.implicitHeight + 24
                        radius: app.style.cardRadius; color: app.style.cardFill
                        border.width: app.style.cardBorderWidth; border.color: app.style.cardBorder
                        Column {
                            id: tipsCol; anchors { left: parent.left; right: parent.right; top: parent.top; margins: 12 }
                            spacing: 7
                            Text { text: "Strata 3.2.0 · Gestures & Shortcuts"; color: app.style.fg; font { family: app.style.fontSans; pixelSize: 13; weight: Font.Bold } }
                            Text { text: "• Press Ctrl+F inside Settings Studio to jump directly to any option"; color: app.style.fgMuted; font { family: app.style.fontSans; pixelSize: 12 } }
                            Text { text: "• Scroll over workspace spine to switch spaces · Scroll Media for volume"; color: app.style.fgMuted; font { family: app.style.fontSans; pixelSize: 12 } }
                            Text { text: "• Click any Daybar timeline block to jump straight back to that app"; color: app.style.fgMuted; font { family: app.style.fontSans; pixelSize: 12 } }
                            Text { text: "• Config stored cleanly at ~/.config/ryoku/strata.json"; color: app.style.primary; font { family: app.style.fontMono; pixelSize: 11 } }
                        }
                    }

                    Rectangle {
                        width: parent.width; implicitHeight: ipcCol.implicitHeight + 24
                        radius: app.style.cardRadius; color: app.style.cardFill
                        border.width: app.highlightedSection === "ipc" ? 1.5 : app.style.cardBorderWidth
                        border.color: app.highlightedSection === "ipc" ? app.style.primary : app.style.cardBorder
                        Column {
                            id: ipcCol; anchors { left: parent.left; right: parent.right; top: parent.top; margins: 12 }
                            spacing: 6
                            Text { text: "IPC Keybind Hooks (Hyprland · Niri · Umbriel)"; color: app.style.fg; font { family: app.style.fontSans; pixelSize: 13; weight: Font.Bold } }
                            Text { text: "qs ipc call strata toggleTray overview"; color: app.style.primary; font { family: app.style.fontMono; pixelSize: 11 } }
                            Text { text: "qs ipc call strata toggleSettings"; color: app.style.primary; font { family: app.style.fontMono; pixelSize: 11 } }
                            Text { text: "qs ipc call strata toggleAutoHide"; color: app.style.primary; font { family: app.style.fontMono; pixelSize: 11 } }
                            Text { text: "qs ipc call strata toggleFocusSprint"; color: app.style.primary; font { family: app.style.fontMono; pixelSize: 11 } }
                            Text { text: "qs ipc call strata setEdge top   # left | right | top | bottom"; color: app.style.primary; font { family: app.style.fontMono; pixelSize: 11 } }
                            Text { text: "qs ipc call strata setPalette live"; color: app.style.primary; font { family: app.style.fontMono; pixelSize: 11 } }
                        }
                    }

                    Rectangle {
                        width: parent.width; height: 52; radius: app.style.cardRadius
                        color: rstFullHov.containsMouse ? Qt.alpha(app.style.error, 0.18) : app.style.cardFill
                        border.width: app.highlightedSection === "reset" ? 1.5 : 1
                        border.color: app.highlightedSection === "reset" ? app.style.error : Qt.alpha(app.style.error, 0.35)
                        Text { anchors.centerIn: parent; text: "Reset All Strata Settings to Factory Defaults"; color: app.style.error; font { family: app.style.fontSans; pixelSize: 12; weight: Font.Bold } }
                        MouseArea { id: rstFullHov; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor; onClicked: app.config.resetDefaults() }
                    }
                }
            }
        }
    }
}
