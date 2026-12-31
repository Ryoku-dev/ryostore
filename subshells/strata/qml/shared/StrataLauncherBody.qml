import QtQuick
import Quickshell
import Quickshell.Io
import shell.services as Ryoku

// Animated Strata Shutter Launcher: tonal layering (zero wireframe clutter),
// clean system UI sans-serif, gliding selection highlight, typing pulse,
// and cascading filter reveal across Rest Plate, Search, Calculator, and Commands.
Rectangle {
    id: root
    property string query: ""
    property var entries: []
    property bool gridMode: false
    property bool actionSheetOpen: false
    property int typePulse: 0
    signal queryEdited(string value)
    signal launchRequested(var entry)
    signal closeRequested()

    property string colorPalette: "live"
    property string surfaceStyle: "auto"
    property string logoPreset: "strata"
    property string customLogoPath: ""
    property string customLogoSymbol: "λ"
    property bool customLogoCircular: false
    property var rawConfig: ({})

    readonly property var paletteTable: ({
        glacier:   { surface: "#101620", container: "#182130", containerHigh: "#222f44", primary: "#8ab4f8", tertiary: "#81d4c4", fg: "#eef4fc", fgMuted: "#97a9c2" },
        obsidian:  { surface: "#0e1014", container: "#171b22", containerHigh: "#222731", primary: "#d6dee9", tertiary: "#9aa8bc", fg: "#f2f5f9", fgMuted: "#949eab" },
        botanical: { surface: "#0f1714", container: "#16231e", containerHigh: "#20322b", primary: "#7dd3a8", tertiary: "#a7f3d0", fg: "#edf7f2", fgMuted: "#93b0a3" },
        amber:     { surface: "#171310", container: "#221c17", containerHigh: "#302720", primary: "#f0a96b", tertiary: "#e5c78f", fg: "#f8f1ea", fgMuted: "#b6a391" },
        sakura:    { surface: "#17121a", container: "#221b27", containerHigh: "#302537", primary: "#e89cb8", tertiary: "#b9a7f5", fg: "#f7eff4", fgMuted: "#b09dad" },
        alabaster: { surface: "#f3f5f8", container: "#e7ebf1", containerHigh: "#dbe1ea", primary: "#2563eb", tertiary: "#0f766e", fg: "#131822", fgMuted: "#556275" }
    })

    readonly property bool isLivePal: colorPalette === "live" || !paletteTable[colorPalette]
    readonly property var curPal: isLivePal ? null : paletteTable[colorPalette]

    readonly property string effectiveStyle: {
        if (surfaceStyle !== "auto") return surfaceStyle;
        const d = String((Ryoku.Theme && Ryoku.Theme["design"]) || "").toLowerCase();
        return ["lithic", "material", "adwaita", "fluent"].indexOf(d) >= 0 ? d : "glass";
    }

    // Native Ryoku Live or chosen built-in palette tokens
    readonly property color cSurface:       isLivePal ? Ryoku.Theme.surface                 : Qt.color(curPal.surface)
    readonly property color cContainer:     isLivePal ? Ryoku.Theme.surfaceContainerHigh    : Qt.color(curPal.container)
    readonly property color cContainerHigh: isLivePal ? Ryoku.Theme.surfaceContainerHighest : Qt.color(curPal.containerHigh)
    readonly property color cPrimary:       isLivePal ? Ryoku.Theme.primary                 : Qt.color(curPal.primary)
    readonly property color cTertiary:      isLivePal ? Ryoku.Theme.tertiary                : Qt.color(curPal.tertiary)
    readonly property color cText:          isLivePal ? Ryoku.Theme.onSurface               : Qt.color(curPal.fg)
    readonly property color cSub:           isLivePal ? Ryoku.Theme.onSurfaceVariant        : Qt.color(curPal.fgMuted)
    readonly property bool isLight: (0.2126 * cSurface.r + 0.7152 * cSurface.g + 0.0722 * cSurface.b) > 0.50
    readonly property color cCardFill: Qt.alpha(cText, isLight ? 0.06 : 0.055)
    readonly property color cHoverFill: Qt.alpha(cText, isLight ? 0.11 : 0.095)
    readonly property color cFrameLine: Qt.alpha(cText, isLight ? 0.14 : 0.10)
    readonly property int rFrame: effectiveStyle === "lithic" ? 6 : (effectiveStyle === "material" ? 24 : (effectiveStyle === "adwaita" ? 14 : (effectiveStyle === "fluent" ? 10 : 22)))
    readonly property int rCard: effectiveStyle === "lithic" ? 4 : (effectiveStyle === "material" ? 16 : (effectiveStyle === "adwaita" ? 10 : (effectiveStyle === "fluent" ? 8 : 14)))
    readonly property string fontDisplay: "Barlow Condensed"
    readonly property string fontSans: ""
    readonly property string fontMono: "JetBrainsMono Nerd Font"

    FileView {
        id: cfgSync
        path: Quickshell.env("HOME") + "/.config/ryoku/strata.json"
        blockLoading: false
        watchChanges: true
        onFileChanged: reload()
        onLoaded: {
            try {
                const txt = text();
                if (!txt || !txt.trim()) return;
                const d = JSON.parse(txt);
                root.rawConfig = d;
                if (typeof d.colorPalette === "string") root.colorPalette = d.colorPalette;
                if (typeof d.surfaceStyle === "string") root.surfaceStyle = d.surfaceStyle;
                if (typeof d.logoPreset === "string") root.logoPreset = d.logoPreset;
                if (typeof d.customLogoPath === "string") root.customLogoPath = d.customLogoPath;
                if (typeof d.customLogoSymbol === "string") root.customLogoSymbol = d.customLogoSymbol;
                if (typeof d.customLogoCircular === "boolean") root.customLogoCircular = d.customLogoCircular;
            } catch (e) {}
        }
    }

    SystemClock { id: clk; precision: SystemClock.Minutes }

    function safeCalc(expr) {
        const clean = String(expr || "").replace(/\s+/g, "");
        if (!clean || !/^[0-9.+\-*/()%^]+$/.test(clean)) return "";
        let pos = 0;
        function peek() { return clean[pos] || ""; }
        function parseExpr() {
            let v = parseTerm();
            while (peek() === "+" || peek() === "-") {
                const op = clean[pos++];
                const r = parseTerm();
                v = op === "+" ? v + r : v - r;
            }
            return v;
        }
        function parseTerm() {
            let v = parsePow();
            while (peek() === "*" || peek() === "/" || peek() === "%") {
                const op = clean[pos++];
                const r = parsePow();
                if (op === "*") v = v * r;
                else if (op === "/") v = r === 0 ? NaN : v / r;
                else v = r === 0 ? NaN : v % r;
            }
            return v;
        }
        function parsePow() {
            let v = parseUnary();
            if (peek() === "^") { pos++; v = Math.pow(v, parsePow()); }
            return v;
        }
        function parseUnary() {
            if (peek() === "-") { pos++; return -parseUnary(); }
            if (peek() === "+") { pos++; return parseUnary(); }
            return parseAtom();
        }
        function parseAtom() {
            if (peek() === "(") {
                pos++;
                const v = parseExpr();
                if (peek() === ")") pos++;
                return v;
            }
            const start = pos;
            while (pos < clean.length && /[0-9.]/.test(clean[pos])) pos++;
            if (pos === start) return NaN;
            return parseFloat(clean.slice(start, pos));
        }
        const res = parseExpr();
        if (pos !== clean.length || !isFinite(res)) return "";
        return Number(res.toFixed(6)).toString();
    }

    readonly property string trimmedQuery: query.trim()
    readonly property bool isCalcMode: trimmedQuery.startsWith("=")
    readonly property bool isCmdMode: trimmedQuery.startsWith(">")
    readonly property bool isRestMode: trimmedQuery.length === 0 && !gridMode
    readonly property bool compactPreview: height < 320
    readonly property string calcResult: isCalcMode ? safeCalc(trimmedQuery.slice(1)) : ""

    readonly property var shellCommands: [
        { cmd: "style auto",     desc: "Follow Ryoku's active desktop style",  action: "style",   val: "auto" },
        { cmd: "style glass",    desc: "Surface finish: Specimen Glass",       action: "style",   val: "glass" },
        { cmd: "style lithic",   desc: "Surface finish: Lithic + tick rulers", action: "style",   val: "lithic" },
        { cmd: "style material", desc: "Surface finish: Material 3",           action: "style",   val: "material" },
        { cmd: "style adwaita",  desc: "Surface finish: Adwaita",              action: "style",   val: "adwaita" },
        { cmd: "style fluent",   desc: "Surface finish: Fluent",               action: "style",   val: "fluent" },
        { cmd: "logo strata",    desc: "Rail emblem: Strata 3-layer mark",     action: "logo",    val: "strata" },
        { cmd: "logo ryoku",     desc: "Rail emblem: Ryoku wave crest",        action: "logo",    val: "ryoku" },
        { cmd: "logo arch",      desc: "Rail emblem: Arch Linux",              action: "logo",    val: "arch" },
        { cmd: "logo cachyos",   desc: "Rail emblem: CachyOS",                 action: "logo",    val: "cachyos" },
        { cmd: "controls disc",  desc: "Quick controls: Radial Specimen Disc", action: "qc",      val: "disc" },
        { cmd: "controls cards", desc: "Quick controls: Compact Toggle Cards", action: "qc",      val: "cards" },
        { cmd: "palette live",   desc: "Color palette: Ryoku Live wallpaper",  action: "pal",     val: "live" },
        { cmd: "palette glacier",desc: "Color palette: Glacier frost slate",   action: "pal",     val: "glacier" },
        { cmd: "palette obsidian",desc:"Color palette: Obsidian monochrome",   action: "pal",     val: "obsidian" },
        { cmd: "palette botanical",desc:"Color palette: Botanical forest",     action: "pal",     val: "botanical" },
        { cmd: "palette amber",  desc: "Color palette: Amber bronze",          action: "pal",     val: "amber" },
        { cmd: "palette sakura", desc: "Color palette: Sakura twilight",       action: "pal",     val: "sakura" },
        { cmd: "palette alabaster",desc:"Color palette: Alabaster light",      action: "pal",     val: "alabaster" },
        { cmd: "edge left",      desc: "Move rail to Left screen edge",        action: "edge",    val: "left" },
        { cmd: "edge right",     desc: "Move rail to Right screen edge",       action: "edge",    val: "right" },
        { cmd: "edge top",       desc: "Move rail to Top screen edge",         action: "edge",    val: "top" },
        { cmd: "edge bottom",    desc: "Move rail to Bottom screen edge",      action: "edge",    val: "bottom" },
        { cmd: "lock",           desc: "Lock screen immediately",              action: "session", val: "lock" },
        { cmd: "suspend",        desc: "Suspend system",                       action: "session", val: "suspend" }
    ]

    readonly property var filteredCommands: {
        if (!isCmdMode) return [];
        const needle = trimmedQuery.slice(1).trim().toLowerCase();
        return shellCommands.filter(c => !needle || c.cmd.indexOf(needle) >= 0 || c.desc.toLowerCase().indexOf(needle) >= 0);
    }

    function runShellCommand(item) {
        if (!item) return;
        if (item.action === "session") {
            if (Ryoku.SessionActions?.run) Ryoku.SessionActions.run(item.val);
            root.closeRequested();
            return;
        }
        const next = Object.assign({
            surfaceStyle: root.surfaceStyle, floating: true, glassOpacity: 0.78,
            autoRetract: true, showSeconds: false, showWindowTab: true, showMediaTab: true
        }, root.rawConfig || {});
        if (item.action === "style") next.surfaceStyle = item.val;
        else if (item.action === "logo") next.logoPreset = item.val;
        else if (item.action === "qc") next.quickControlStyle = item.val;
        else if (item.action === "pal") next.colorPalette = item.val;
        else if (item.action === "edge") next.barEdge = item.val;
        cfgSync.setText(JSON.stringify(next, null, 2) + "\n");
        root.closeRequested();
    }

    readonly property var activeEntry: {
        if (gridMode) return (appGrid.currentIndex >= 0 && appGrid.currentIndex < entries.length) ? entries[appGrid.currentIndex] : null;
        return (appList.currentIndex >= 0 && appList.currentIndex < entries.length) ? entries[appList.currentIndex] : null;
    }

    color: Qt.alpha(cSurface, effectiveStyle === "glass" ? 0.90 : 0.96)
    border.width: 1
    border.color: cFrameLine
    radius: rFrame
    clip: true

    // Soft ambient top glow (makes the launcher feel atmospheric, never flat black)
    Rectangle {
        anchors { top: parent.top; left: parent.left; right: parent.right }
        height: 120
        gradient: Gradient {
            orientation: Gradient.Vertical
            GradientStop { position: 0.0; color: Qt.alpha(root.cPrimary, root.isLight ? 0.07 : 0.09) }
            GradientStop { position: 1.0; color: "transparent" }
        }
    }

    // Specular top edge hairline
    Rectangle {
        anchors { top: parent.top; topMargin: 1; horizontalCenter: parent.horizontalCenter }
        width: parent.width * 0.50; height: 1
        gradient: Gradient {
            orientation: Gradient.Horizontal
            GradientStop { position: 0.0; color: "transparent" }
            GradientStop { position: 0.5; color: Qt.alpha(root.cPrimary, 0.55) }
            GradientStop { position: 1.0; color: "transparent" }
        }
    }

    // TOP SEARCH BAR (with live typing pulse & animated match count pill!)
    Rectangle {
        id: searchBar
        anchors { top: parent.top; left: parent.left; right: parent.right; margins: 20 }
        height: 52
        radius: rCard
        color: root.cCardFill
        border.width: 1
        border.color: search.activeFocus ? Qt.alpha(root.cPrimary, 0.52) : "transparent"
        Behavior on border.color { ColorAnimation { duration: 160 } }

        // Shared StrataLogo synced live with Strata Settings (pulses gently on keystrokes)
        StrataLogo {
            id: emblem
            anchors { left: parent.left; leftMargin: 15; verticalCenter: parent.verticalCenter }
            width: 22; height: 22
            preset: root.logoPreset
            customPath: root.customLogoPath
            customSymbol: root.customLogoSymbol
            circularMask: root.customLogoCircular
            hovered: (root.typePulse % 2) === 1
            primaryColor: root.cPrimary
            tertiaryColor: root.cTertiary
            textColor: root.cText
        }

        // Smooth fading placeholder
        Text {
            anchors {
                left: emblem.right
                leftMargin: search.text.length === 0 ? 14 : 22
                verticalCenter: parent.verticalCenter
            }
            text: "Search apps,  = math,  > commands"
            color: Qt.alpha(root.cSub, 0.65)
            opacity: search.text.length === 0 ? 1.0 : 0.0
            Behavior on anchors.leftMargin { NumberAnimation { duration: 160; easing.type: Easing.OutCubic } }
            Behavior on opacity { NumberAnimation { duration: 140 } }
            font { family: root.fontSans; pixelSize: 15 }
        }

        TextInput {
            id: search
            anchors {
                left: emblem.right; leftMargin: 14
                right: countPill.left; rightMargin: 10
                top: parent.top; bottom: parent.bottom
            }
            verticalAlignment: TextInput.AlignVCenter
            color: root.cText
            selectionColor: Qt.alpha(root.cPrimary, 0.30)
            selectedTextColor: root.cText
            font { family: root.fontSans; pixelSize: 15; weight: Font.Medium }
            text: root.query
            onTextEdited: {
                root.typePulse += 1;
                root.actionSheetOpen = false;
                root.queryEdited(text);
                appList.currentIndex = 0;
                appGrid.currentIndex = 0;
                cmdList.currentIndex = 0;
                pulseAnim.restart();
            }
            Keys.onPressed: event => {
                if ((event.modifiers & Qt.ControlModifier) && event.key === Qt.Key_A) {
                    root.gridMode = !root.gridMode;
                    event.accepted = true;
                } else if ((event.modifiers & Qt.ControlModifier) && event.key === Qt.Key_K) {
                    root.actionSheetOpen = !root.actionSheetOpen;
                    event.accepted = true;
                }
            }
            Keys.onReturnPressed: {
                if (root.isCmdMode && root.filteredCommands[cmdList.currentIndex])
                    root.runShellCommand(root.filteredCommands[cmdList.currentIndex]);
                else if (!root.isCalcMode && root.activeEntry)
                    root.launchRequested(root.activeEntry);
            }
            Keys.onUpPressed: {
                if (root.isCmdMode) cmdList.decrementCurrentIndex();
                else if (root.gridMode) appGrid.moveCurrentIndexUp();
                else appList.decrementCurrentIndex();
            }
            Keys.onDownPressed: {
                if (root.isCmdMode) cmdList.incrementCurrentIndex();
                else if (root.gridMode) appGrid.moveCurrentIndexDown();
                else appList.incrementCurrentIndex();
            }
            Keys.onLeftPressed: if (root.gridMode) appGrid.moveCurrentIndexLeft()
            Keys.onRightPressed: if (root.gridMode) appGrid.moveCurrentIndexRight()
        }

        // Animated live match-count badge on typing
        Rectangle {
            id: countPill
            anchors { right: modePill.left; rightMargin: 8; verticalCenter: parent.verticalCenter }
            height: 22
            width: root.trimmedQuery.length > 0 ? (cntTxt.implicitWidth + 14) : 0
            opacity: root.trimmedQuery.length > 0 ? 1.0 : 0.0
            radius: 11
            clip: true
            color: Qt.alpha(root.cPrimary, 0.18)
            Behavior on width { NumberAnimation { duration: 150; easing.type: Easing.OutCubic } }
            Behavior on opacity { NumberAnimation { duration: 140 } }

            SequentialAnimation {
                id: pulseAnim
                NumberAnimation { target: countPill; property: "scale"; to: 1.12; duration: 70; easing.type: Easing.OutCubic }
                NumberAnimation { target: countPill; property: "scale"; to: 1.0; duration: 130; easing.type: Easing.OutCubic }
            }

            Text {
                id: cntTxt; anchors.centerIn: parent
                text: root.isCalcMode ? "=" : (root.isCmdMode ? String(root.filteredCommands.length) : String(root.entries.length))
                color: root.cPrimary
                font { family: root.fontMono; pixelSize: 10; weight: Font.Bold }
            }
        }

        // Grid / Index toggle pill
        Rectangle {
            id: modePill
            anchors { right: parent.right; rightMargin: 10; verticalCenter: parent.verticalCenter }
            height: 28; width: modeTxt.implicitWidth + 18; radius: 14
            color: root.gridMode ? Qt.alpha(root.cPrimary, 0.22) : root.cHoverFill
            scale: modeHov.pressed ? 0.92 : 1.0
            Behavior on scale { NumberAnimation { duration: 90 } }
            Text {
                id: modeTxt; anchors.centerIn: parent
                text: root.gridMode ? "Grid" : "Index"
                color: root.gridMode ? root.cPrimary : root.cSub
                font { family: root.fontSans; pixelSize: 11; weight: Font.DemiBold }
            }
            MouseArea { id: modeHov; anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: root.gridMode = !root.gridMode }
        }

        // Typing energy line along bottom of search bar
        Rectangle {
            anchors { bottom: parent.bottom; left: parent.left; leftMargin: 14 }
            height: 2; radius: 1
            width: root.trimmedQuery.length > 0 ? Math.min(parent.width - 28, 40 + root.trimmedQuery.length * 26) : 0
            opacity: root.trimmedQuery.length > 0 ? 0.85 : 0.0
            color: root.cPrimary
            Behavior on width { NumberAnimation { duration: 180; easing.type: Easing.OutExpo } }
            Behavior on opacity { NumberAnimation { duration: 160 } }
        }
    }

    // MAIN VIEWPORT (Smooth cross-fade between Rest Plate, Search, Calc, Commands, Grid)
    Item {
        anchors {
            top: searchBar.bottom; topMargin: 14
            left: parent.left; leftMargin: 20
            right: parent.right; rightMargin: 20
            bottom: footer.top; bottomMargin: 12
        }

        // 1. EDITORIAL REST PLATE (Empty Query)
        Column {
            anchors.fill: parent
            spacing: 14
            opacity: root.isRestMode ? 1.0 : 0.0
            visible: opacity > 0.01
            transform: Translate {
                y: root.isRestMode ? 0 : -10
                Behavior on y { NumberAnimation { duration: 200; easing.type: Easing.OutExpo } }
            }
            Behavior on opacity { NumberAnimation { duration: 170; easing.type: Easing.OutCubic } }

            // Clean borderless atmospheric hero plate
            Rectangle {
                width: parent.width; height: root.compactPreview ? 96 : 128; radius: rCard + 2
                clip: true
                color: root.cCardFill

                Rectangle {
                    anchors.fill: parent
                    gradient: Gradient {
                        orientation: Gradient.Horizontal
                        GradientStop { position: 0.0; color: Qt.alpha(root.cPrimary, 0.14) }
                        GradientStop { position: 0.6; color: "transparent" }
                        GradientStop { position: 1.0; color: Qt.alpha(root.cTertiary, 0.10) }
                    }
                }

                Column {
                    anchors { left: parent.left; leftMargin: 22; verticalCenter: parent.verticalCenter }
                    spacing: 2
                    Text {
                        text: Qt.formatDateTime(clk.date, "HH:mm")
                        color: root.cText
                        font { family: root.fontDisplay; pixelSize: root.compactPreview ? 38 : 52; weight: Font.Black; letterSpacing: 1.0 }
                    }
                    Text {
                        text: Qt.formatDateTime(clk.date, "dddd, d MMMM")
                        color: root.cPrimary
                        font { family: root.fontSans; pixelSize: 13; weight: Font.DemiBold }
                    }
                }

                // Right Now Playing / Quick Hint Card (borderless tonal glass)
                Rectangle {
                    anchors { right: parent.right; rightMargin: 16; verticalCenter: parent.verticalCenter }
                    width: 262; height: root.compactPreview ? 72 : 84; radius: rCard
                    color: Qt.alpha(root.cSurface, 0.58)
                    scale: npArea.pressed ? 0.97 : (npArea.containsMouse ? 1.02 : 1.0)
                    Behavior on scale { NumberAnimation { duration: 130; easing.type: Easing.OutCubic } }

                    Column {
                        anchors { fill: parent; margins: 13 }
                        spacing: 4
                        Text {
                            text: Ryoku.Media?.present ? (Ryoku.Media.playing ? "Now Playing" : "Paused") : "Quick Shortcuts"
                            color: Ryoku.Media?.present ? root.cTertiary : root.cSub
                            font { family: root.fontSans; pixelSize: 10; weight: Font.Bold }
                        }
                        Text {
                            width: parent.width; elide: Text.ElideRight
                            text: Ryoku.Media?.present ? (Ryoku.Media.player?.trackTitle || "Active Media") : "= 1920 / 16   Calculator"
                            color: root.cText
                            font { family: root.fontSans; pixelSize: 13; weight: Font.Bold }
                        }
                        Text {
                            width: parent.width; elide: Text.ElideRight
                            text: Ryoku.Media?.present ? (Ryoku.Media.player?.trackArtist || "Click to play or pause") : "> style lithic  ·  > lock"
                            color: root.cSub
                            font { family: root.fontSans; pixelSize: 11 }
                        }
                    }

                    MouseArea {
                        id: npArea; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor
                        onClicked: {
                            if (Ryoku.Media?.present && Ryoku.Media?.toggle) Ryoku.Media.toggle();
                            else root.queryEdited("> ");
                        }
                    }
                }
            }

            // 4x2 Quick App Shelf (hidden in compact 250px Appearance preview so nothing clips)
            Grid {
                visible: !root.compactPreview
                width: parent.width
                columns: 4
                spacing: 10
                Repeater {
                    model: Math.min(8, root.entries.length)
                    Rectangle {
                        id: shelfCard
                        required property int index
                        readonly property var entry: root.entries[index]
                        width: Math.floor((parent.width - 30) / 4)
                        height: 98
                        radius: rCard
                        color: shArea.containsMouse ? Qt.alpha(root.cPrimary, 0.16) : root.cCardFill
                        scale: shArea.pressed ? 0.95 : (shArea.containsMouse ? 1.03 : 1.0)
                        Behavior on color { ColorAnimation { duration: 130 } }
                        Behavior on scale { NumberAnimation { duration: 140; easing.type: Easing.OutBack } }

                        Column {
                            anchors.centerIn: parent; spacing: 8; width: parent.width - 16
                            Image {
                                anchors.horizontalCenter: parent.horizontalCenter
                                width: 40; height: 40; sourceSize: Qt.size(48, 48)
                                source: Quickshell.iconPath(shelfCard.entry?.icon || "", "application-x-executable")
                            }
                            Text {
                                width: parent.width; horizontalAlignment: Text.AlignHCenter; elide: Text.ElideRight
                                text: shelfCard.entry?.name || "App"
                                color: root.cText
                                font { family: root.fontSans; pixelSize: 12; weight: Font.Medium }
                            }
                        }
                        MouseArea {
                            id: shArea; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor
                            onClicked: if (shelfCard.entry) root.launchRequested(shelfCard.entry)
                        }
                    }
                }
            }
        }

        // 2. CALCULATOR (`= ...`)
        Rectangle {
            anchors { top: parent.top; left: parent.left; right: parent.right }
            height: 112; radius: rCard + 2
            color: root.cCardFill
            opacity: root.isCalcMode ? 1.0 : 0.0
            visible: opacity > 0.01
            transform: Translate {
                y: root.isCalcMode ? 0 : 12
                Behavior on y { NumberAnimation { duration: 180; easing.type: Easing.OutExpo } }
            }
            Behavior on opacity { NumberAnimation { duration: 160 } }

            Column {
                anchors { left: parent.left; leftMargin: 22; verticalCenter: parent.verticalCenter }
                spacing: 4
                Text { text: "Calculator · " + root.trimmedQuery.slice(1).trim(); color: root.cSub; font { family: root.fontSans; pixelSize: 12; weight: Font.Medium } }
                Text { text: root.calcResult.length > 0 ? ("= " + root.calcResult) : "Type an expression like = 1920 / 16"; color: root.calcResult.length > 0 ? root.cPrimary : root.cSub; font { family: root.fontMono; pixelSize: root.calcResult.length > 0 ? 34 : 14; weight: Font.Bold } }
            }
        }

        // 3. COMMANDS (`> ...`) with gliding highlight
        ListView {
            id: cmdList
            anchors.fill: parent; spacing: 6; clip: true
            opacity: root.isCmdMode ? 1.0 : 0.0
            visible: opacity > 0.01
            Behavior on opacity { NumberAnimation { duration: 160 } }
            model: root.filteredCommands
            highlightFollowsCurrentItem: true
            highlightMoveDuration: 150
            highlight: Rectangle {
                radius: rCard
                color: Qt.alpha(root.cPrimary, 0.18)
                border.width: 1; border.color: Qt.alpha(root.cPrimary, 0.45)
            }
            delegate: Item {
                id: cmdRow
                required property var modelData
                required property int index
                readonly property bool sel: ListView.isCurrentItem
                width: cmdList.width; height: 46
                Row {
                    anchors { left: parent.left; leftMargin: 16; right: parent.right; rightMargin: 16; verticalCenter: parent.verticalCenter }
                    spacing: 12
                    Text { text: "> " + cmdRow.modelData.cmd; color: cmdRow.sel ? root.cPrimary : root.cText; font { family: root.fontMono; pixelSize: 12; weight: Font.Bold } }
                    Text { text: cmdRow.modelData.desc; color: root.cSub; font { family: root.fontSans; pixelSize: 12 } }
                }
                MouseArea { anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor; onEntered: cmdList.currentIndex = cmdRow.index; onClicked: root.runShellCommand(cmdRow.modelData) }
            }
        }

        // 4. ANIMATED SEARCH RESULTS (Gliding Highlight + Smooth Row Entry + Empty State!)
        Item {
            id: searchPane
            anchors.fill: parent
            readonly property bool showSearch: !root.isRestMode && !root.isCalcMode && !root.isCmdMode && !root.gridMode
            opacity: showSearch ? 1.0 : 0.0
            visible: opacity > 0.01
            transform: Translate {
                y: searchPane.showSearch ? 0 : 10
                Behavior on y { NumberAnimation { duration: 190; easing.type: Easing.OutExpo } }
            }
            Behavior on opacity { NumberAnimation { duration: 160; easing.type: Easing.OutCubic } }

            ListView {
                id: appList
                anchors.fill: parent
                spacing: 4
                clip: true
                model: root.entries
                highlightFollowsCurrentItem: true
                highlightMoveDuration: 150
                highlightMoveVelocity: -1
                highlight: Rectangle {
                    radius: rCard
                    color: Qt.alpha(root.cPrimary, 0.18)
                    border.width: 1
                    border.color: Qt.alpha(root.cPrimary, 0.42)
                }

                delegate: Item {
                    id: lstRow
                    required property var modelData
                    required property int index
                    readonly property bool sel: ListView.isCurrentItem
                    width: appList.width
                    height: 54

                    // Smooth reveal animation on every filtered item as you type!
                    Item {
                        id: rowAnim
                        anchors.fill: parent
                        property real slideOffset: 6
                        opacity: 0
                        Component.onCompleted: { opacity = 1; slideOffset = 0; }
                        transform: Translate {
                            y: rowAnim.slideOffset
                            Behavior on y { NumberAnimation { duration: 170; easing.type: Easing.OutExpo } }
                        }
                        Behavior on opacity { NumberAnimation { duration: 150; easing.type: Easing.OutCubic } }

                        Row {
                            anchors { left: parent.left; leftMargin: 14; right: parent.right; rightMargin: 14; verticalCenter: parent.verticalCenter }
                            spacing: 14
                            Image {
                                width: 34; height: 34; anchors.verticalCenter: parent.verticalCenter
                                sourceSize: Qt.size(44, 44)
                                source: Quickshell.iconPath(lstRow.modelData.icon || "", "application-x-executable")
                            }
                            Column {
                                anchors.verticalCenter: parent.verticalCenter; spacing: 2; width: parent.width - 56
                                Text { width: parent.width; elide: Text.ElideRight; text: lstRow.modelData.name || "App"; color: root.cText; font { family: root.fontSans; pixelSize: 14; weight: lstRow.sel ? Font.Bold : Font.Medium } }
                                Text { visible: Boolean(lstRow.modelData.comment); width: parent.width; elide: Text.ElideRight; text: lstRow.modelData.comment || ""; color: root.cSub; font { family: root.fontSans; pixelSize: 11 } }
                            }
                        }
                    }

                    MouseArea {
                        anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor
                        onEntered: appList.currentIndex = lstRow.index
                        onClicked: root.launchRequested(lstRow.modelData)
                    }
                }
            }

            // Friendly animated empty state (never a black void!)
            Column {
                anchors.centerIn: parent
                spacing: 6
                visible: root.entries.length === 0
                Text { anchors.horizontalCenter: parent.horizontalCenter; text: "No matching apps for “" + root.trimmedQuery + "”"; color: root.cText; font { family: root.fontSans; pixelSize: 14; weight: Font.DemiBold } }
                Text { anchors.horizontalCenter: parent.horizontalCenter; text: "Try = for math or > for Strata commands"; color: root.cSub; font { family: root.fontSans; pixelSize: 12 } }
            }
        }

        // 5. ALL-APPS 4-COLUMN GRID (`Ctrl+A`) with gliding highlight
        GridView {
            id: appGrid
            anchors.fill: parent
            cellWidth: Math.floor(width / 4)
            cellHeight: 106
            clip: true
            readonly property bool showGrid: root.gridMode && !root.isCalcMode && !root.isCmdMode
            opacity: showGrid ? 1.0 : 0.0
            visible: opacity > 0.01
            Behavior on opacity { NumberAnimation { duration: 160 } }
            model: root.entries
            highlightFollowsCurrentItem: true
            highlightMoveDuration: 150
            highlight: Item {
                Rectangle {
                    anchors { fill: parent; margins: 5 }
                    radius: rCard
                    color: Qt.alpha(root.cPrimary, 0.18)
                    border.width: 1; border.color: Qt.alpha(root.cPrimary, 0.45)
                }
            }
            delegate: Item {
                id: gCell
                required property var modelData
                required property int index
                readonly property bool sel: GridView.isCurrentItem
                width: appGrid.cellWidth; height: appGrid.cellHeight

                Rectangle {
                    anchors { fill: parent; margins: 5 }
                    radius: rCard
                    color: gCell.sel ? "transparent" : (gArea.containsMouse ? root.cHoverFill : "transparent")
                    scale: gArea.pressed ? 0.95 : 1.0
                    Behavior on scale { NumberAnimation { duration: 90 } }

                    Column {
                        anchors.centerIn: parent; spacing: 8; width: parent.width - 16
                        Image { anchors.horizontalCenter: parent.horizontalCenter; width: 40; height: 40; sourceSize: Qt.size(48, 48); source: Quickshell.iconPath(gCell.modelData.icon || "", "application-x-executable") }
                        Text { width: parent.width; horizontalAlignment: Text.AlignHCenter; elide: Text.ElideRight; text: gCell.modelData.name || "App"; color: root.cText; font { family: root.fontSans; pixelSize: 12; weight: gCell.sel ? Font.Bold : Font.Medium } }
                    }
                    MouseArea { id: gArea; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor; onEntered: appGrid.currentIndex = gCell.index; onClicked: root.launchRequested(gCell.modelData) }
                }
            }
        }
    }

    // FOOTER + INLINE Ctrl+K ACTIONS
    Rectangle {
        id: footer
        anchors { left: parent.left; right: parent.right; bottom: parent.bottom }
        height: root.actionSheetOpen ? 76 : 38
        color: Qt.alpha(root.cText, root.isLight ? 0.04 : 0.03)
        Behavior on height { NumberAnimation { duration: 170; easing.type: Easing.OutExpo } }

        Rectangle { anchors { top: parent.top; left: parent.left; right: parent.right } height: 1; color: root.cFrameLine }

        Row {
            visible: root.actionSheetOpen
            anchors { top: parent.top; topMargin: 8; left: parent.left; leftMargin: 20 }
            spacing: 8
            Rectangle {
                height: 26; width: a1.implicitWidth + 18; radius: 13
                color: Qt.alpha(cPrimary, 0.22)
                Text { id: a1; anchors.centerIn: parent; text: "Launch"; color: root.cPrimary; font { family: root.fontSans; pixelSize: 11; weight: Font.Bold } }
                MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: if (root.activeEntry) root.launchRequested(root.activeEntry) }
            }
            Rectangle {
                height: 26; width: a2.implicitWidth + 18; radius: 13
                color: root.cCardFill
                Text { id: a2; anchors.centerIn: parent; text: root.gridMode ? "Rest Plate" : "All Apps"; color: root.cText; font { family: root.fontSans; pixelSize: 11; weight: Font.Medium } }
                MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: { root.gridMode = !root.gridMode; root.actionSheetOpen = false; } }
            }
            Rectangle {
                height: 26; width: a3.implicitWidth + 18; radius: 13
                color: root.cCardFill
                Text { id: a3; anchors.centerIn: parent; text: "> Commands"; color: root.cText; font { family: root.fontSans; pixelSize: 11; weight: Font.Medium } }
                MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: { root.queryEdited("> "); root.actionSheetOpen = false; } }
            }
        }

        Item {
            anchors { bottom: parent.bottom; left: parent.left; right: parent.right }
            height: 38
            Text {
                anchors { left: parent.left; leftMargin: 20; right: hints.left; rightMargin: 12; verticalCenter: parent.verticalCenter }
                elide: Text.ElideRight
                text: root.activeEntry ? (root.activeEntry.name + (root.activeEntry.comment ? (" · " + root.activeEntry.comment) : "")) : "Strata Shutter"
                color: root.cSub
                font { family: root.fontSans; pixelSize: 11 }
            }
            Row {
                id: hints
                anchors { right: parent.right; rightMargin: 20; verticalCenter: parent.verticalCenter }
                spacing: 14
                Text { text: "Enter Open"; color: root.cPrimary; font { family: root.fontSans; pixelSize: 11; weight: Font.DemiBold } }
                Text { text: "Ctrl+A Grid"; color: root.cSub; font { family: root.fontSans; pixelSize: 11 } }
                Text { text: "Ctrl+K Actions"; color: root.cSub; font { family: root.fontSans; pixelSize: 11 } }
                Text { text: "Esc Close"; color: root.cSub; font { family: root.fontSans; pixelSize: 11 } }
            }
        }
    }

    function focusSearch() { search.forceActiveFocus(); }
}
