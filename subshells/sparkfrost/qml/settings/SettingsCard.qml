pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Shapes
import Quickshell
import Quickshell.Io
import "../common"
import "../services"

// The settings card itself: navigation, the current page and the footer.
// Opens like the game's menus: a single star blooms, then the rows rise in.
Crystal {
    id: win

    // The string of stars would run through the words at the foot.
    constellation: Theme.ryoku
    property bool open: false
    property bool fromOpen: true

    // The search over every page (FindPage.qml).
    property bool finding: false
    property string findTag: ""
    function endFind() {
        win.finding = false;
        win.findTag = "";
        find.text = "";
    }
    function search(text, tag) {
        win.fromOpen = false;
        find.text = text;
        win.findTag = tag;
        win.finding = true;
    }
    Keys.onPressed: event => {
        if (event.key === Qt.Key_F && (event.modifiers & Qt.ControlModifier)) {
            find.forceActiveFocus();
            event.accepted = true;
        }
    }

    function start() {
        win.endFind();
        win.fromOpen = true;
        win.bloom();
        if (Theme.k > 0 && Settings.o.openingStar)
            bloomStar.restart();
    }

    // What it looks like, its parts, what you do every day, and the rest.
    readonly property var tabs: [
        {
            group: "grpLook",
            key: "appearance",
            icon: "appearance"
        },
        {
            group: "",
            key: "motion",
            icon: "star"
        },
        {
            group: "grpParts",
            key: "bar",
            icon: "layout"
        },
        {
            group: "",
            key: "dock",
            icon: "tray"
        },
        {
            group: "",
            key: "launcher",
            icon: "search"
        },
        {
            group: "grpDaily",
            key: "identity",
            icon: "user"
        },
        {
            group: "",
            key: "sound",
            icon: "wave"
        },
        {
            group: "",
            key: "game",
            icon: "gamepad"
        },
        {
            group: "grpSystem",
            key: "region",
            icon: "globe"
        },
        {
            group: "",
            key: "system",
            icon: "terminal"
        }
    ]
    readonly property int tabIndex: Math.max(0, win.tabs.findIndex(t => t.key === ShellState.settingsTab))

    // A picture chosen (or kept) for the profile: arrange it first; it is
    // used only once applied. An emptied field goes back to the default.
    property string framing: ""
    property string framingPath: ""
    // What the volume lock last had to say (a wrong or short PIN).
    property string pinNote: ""
    // A volume in dB and as the percent pavucontrol shows: "−12 dB · 63%".
    function db(v) {
        if (!isFinite(v))
            return "—";
        const pct = Math.round(Math.pow(10, v / 60) * 100);
        return (v < 0 ? "−" : "") + Math.abs(v).toFixed(1).replace(/\.0$/, "") + " dB · " + pct + "%";
    }
    // The picture browser, for every "Choose" button in these pages
    // (ImagePick finds it here): cb gets the chosen file's path.
    function browsePictures(cb) {
        browser.open(cb);
    }
    function arrange(kind, path) {
        const p = String(path ?? "").trim();
        if (p === "") {
            if (kind === "avatar")
                Settings.o.avatar = "";
            else
                Settings.o.banner = "";
            return;
        }
        win.framing = kind;
        win.framingPath = p;
        const current = kind === "avatar" ? Settings.o.avatar : Settings.o.banner;
        const same = p === current || (kind === "avatar" && current === "" && p === "~/.face");
        framer.open(kind, Profile.expand(p), same ? (kind === "avatar" ? Settings.o.avatarFrame : Settings.o.bannerFrame) : null);
    }
    readonly property bool hasSky: Settings.o.barScene !== "sound"
    readonly property real rowDelay: win.fromOpen ? (Settings.o.openingStar ? 320 : 80) * Theme.k : 0

    cut: 16
    tint: Theme.panel
    tintTop: Theme.panelTop
    scene: true
    sceneSeed: 0.62
    sceneRunning: win.open
    // Nothing crosses the words, except where the beam itself is set.
    sweep: ShellState.settingsTab === "motion" && Settings.o.lightSweep && Theme.live

    // The scene stays at the foot of the window; behind the words it is quiet.
    Shape {
        anchors.fill: parent
        visible: win.staged
        ShapePath {
            strokeColor: "transparent"
            fillGradient: LinearGradient {
                y2: win.height
                GradientStop {
                    position: 0
                    color: Theme.alpha(Theme.panel, 0.9)
                }
                GradientStop {
                    position: 0.62
                    color: Theme.alpha(Theme.panel, 0.84)
                }
                GradientStop {
                    position: 0.92
                    color: Theme.alpha(Theme.panel, 0)
                }
            }
            startX: win.cut
            startY: 1
            PathLine { x: win.width - 1; y: 1 }
            PathLine { x: win.width - 1; y: win.height - win.cut }
            PathLine { x: win.width - win.cut; y: win.height - 1 }
            PathLine { x: 1; y: win.height - 1 }
            PathLine { x: 1; y: win.cut }
            PathLine { x: win.cut; y: 1 }
        }
    }

    // Swallow clicks so they don't reach the scrim.
    MouseArea {
        anchors.fill: parent
    }

    // ── Navigation
    Item {
        id: nav
        anchors.left: parent.left
        anchors.top: parent.top
        anchors.bottom: parent.bottom
        width: 248

        Rectangle {
            anchors.right: parent.right
            anchors.top: parent.top
            anchors.bottom: parent.bottom
            width: 1
            color: Theme.hairline
        }

        Item {
            id: brand
            x: 22
            y: 24
            width: parent.width - 44
            height: 40

            RyokuMark {
                visible: Theme.ryoku
                x: 9
                anchors.verticalCenter: parent.verticalCenter
                size: 26
                tip: Theme.accent
            }
            Star {
                visible: !Theme.ryoku
                x: 11
                anchors.verticalCenter: parent.verticalCenter
                size: 19
                stretchY: 1.35
                color: Theme.light ? Theme.gold : "#F7E3A3"
                glow: 0.6
            }
            Txt {
                x: 46
                anchors.verticalCenter: parent.verticalCenter
                text: "SparkFrost"
                weight: Font.DemiBold
                font.pixelSize: 19
            }
        }

        Field {
            id: find
            x: 22
            y: brand.y + brand.height + 14
            width: parent.width - 44
            implicitHeight: 38
            leftPadding: 38
            rightPadding: 34
            placeholderText: I18n.t("findTitle")
            Accessible.name: I18n.t("findTitle")
            onActiveFocusChanged: if (find.activeFocus) {
                win.fromOpen = false;
                win.finding = true;
            }
            onTextEdited: win.finding = true
            // The first Escape leaves the search, the next one the settings.
            Keys.onEscapePressed: {
                win.endFind();
                win.forceActiveFocus();
            }

            Icon {
                x: 12
                anchors.verticalCenter: parent.verticalCenter
                name: "search"
                size: 15
                color: find.activeFocus ? Theme.select : Theme.text3
            }
            IconBtn {
                anchors.right: parent.right
                anchors.rightMargin: 5
                anchors.verticalCenter: parent.verticalCenter
                visible: win.finding
                width: 26
                height: 26
                iconSize: 13
                icon: "x"
                label: I18n.t("findEnd")
                onClicked: {
                    win.endFind();
                    win.forceActiveFocus();
                }
            }
        }

        Column {
            id: tabCol
            x: 22
            y: find.y + find.height + 10
            width: parent.width - 44
            spacing: 3
            // On a low screen the rows come closer, so all of them fit.
            readonly property int row: Math.max(24, Math.min(34, Math.floor((parent.height - tabCol.y - 18 - 135) / Math.max(1, win.tabs.length))))

            Repeater {
                model: win.tabs

                delegate: Column {
                    id: place
                    required property var modelData
                    required property int index
                    width: tabCol.width

                    Item {
                        visible: place.modelData.group !== ""
                        width: parent.width
                        height: 27

                        Txt {
                            x: 12
                            y: 7
                            text: visible ? I18n.t(place.modelData.group) : ""
                            font.pixelSize: 12
                            color: Theme.text3
                        }
                    }
                    Item {
                        id: tab
                        readonly property var modelData: place.modelData
                        readonly property bool current: place.index === win.tabIndex && !win.finding

                        width: parent.width
                        height: tabCol.row
                        activeFocusOnTab: true
                        Accessible.role: Accessible.PageTab
                        Accessible.name: I18n.t("tab_" + tab.modelData.key)
                        Accessible.selected: tab.current
                        Keys.onReturnPressed: tab.pick()
                        Keys.onSpacePressed: tab.pick()

                        function pick() {
                            win.fromOpen = false;
                            win.endFind();
                            win.forceActiveFocus();
                            ShellState.settingsTab = tab.modelData.key;
                        }

                        Rectangle {
                            anchors.fill: parent
                            color: tab.current ? Theme.alpha(Theme.lift, 0.9) : (tabMouse.containsMouse ? Theme.hover : "transparent")
                            border.width: tab.current ? 1 : (tabMouse.containsMouse || tab.activeFocus ? 1 : 0)
                            border.color: tab.current ? Theme.khaki : Theme.hoverEdge
                        }
                        Blade {
                            x: -width / 2
                            anchors.verticalCenter: parent.verticalCenter
                            height: parent.height * 1.5
                            lit: tab.current
                        }
                        Row {
                            x: 12
                            anchors.verticalCenter: parent.verticalCenter
                            spacing: 10

                            Icon {
                                anchors.verticalCenter: parent.verticalCenter
                                name: tab.modelData.icon
                                size: 16
                                color: tab.current ? Theme.select : Theme.text3
                            }
                            Txt {
                                anchors.verticalCenter: parent.verticalCenter
                                text: I18n.t("tab_" + tab.modelData.key)
                                weight: Font.Medium
                                color: tab.current ? Theme.select : Theme.text1
                            }
                        }
                        MouseArea {
                            id: tabMouse
                            anchors.fill: parent
                            hoverEnabled: true
                            cursorShape: Qt.PointingHandCursor
                            onClicked: tab.pick()
                        }
                    }
                }
            }
        }
    }

    // ── Page (a fresh instance per tab, so its rows replay their entrance)
    Loader {
        id: page
        anchors.left: nav.right
        anchors.right: parent.right
        anchors.top: parent.top
        anchors.bottom: footer.top
        anchors.leftMargin: Theme.s8
        anchors.rightMargin: Theme.s8
        anchors.topMargin: Theme.s8
        active: win.visible
        sourceComponent: {
            if (win.finding)
                return findPage;
            switch (ShellState.settingsTab) {
            case "bar":
                return barPage;
            case "launcher":
                return launcherPage;
            case "identity":
                return identityPage;
            case "sound":
                return soundPage;
            case "game":
                return gamePage;
            case "dock":
                return dockPage;
            case "motion":
                return motionPage;
            case "region":
                return regionPage;
            case "system":
                return systemPage;
            }
            return appearancePage;
        }
    }

    Item {
        id: footer
        anchors.left: nav.right
        anchors.right: parent.right
        anchors.bottom: parent.bottom
        anchors.leftMargin: Theme.s8
        anchors.rightMargin: Theme.s8
        height: 72

        Txt {
            anchors.left: parent.left
            anchors.verticalCenter: parent.verticalCenter
            text: I18n.t("appliesNow")
            font.pixelSize: Theme.fsMeta
            color: Theme.text3
        }
        Btn {
            anchors.right: parent.right
            anchors.verticalCenter: parent.verticalCenter
            size: 40
            primary: true
            ends: false
            text: I18n.t("done")
            onClicked: ShellState.settingsOpen = false
        }
    }

    // The opening star: blooms in the centre before the rows arrive.
    Star {
        id: star
        anchors.centerIn: parent
        size: 64
        color: Theme.text1
        opacity: 0
        scale: 0.2

        ParallelAnimation {
            id: bloomStar
            SequentialAnimation {
                NumberAnimation {
                    target: star
                    property: "opacity"
                    from: 0
                    to: 1
                    duration: 220 * Theme.k
                    easing.type: Easing.OutCubic
                }
                NumberAnimation {
                    target: star
                    property: "opacity"
                    to: 0
                    duration: 300 * Theme.k
                    easing.type: Easing.InCubic
                }
            }
            NumberAnimation {
                target: star
                property: "scale"
                from: 0.2
                to: 1.6
                duration: 520 * Theme.k
                easing.type: Easing.BezierSpline
                easing.bezierCurve: Theme.curve
            }
        }
    }

    // ───────────────────────── Pages ─────────────────────────

    Component {
        id: findPage

        FindPage {
            asked: find.text
            tag: win.findTag
            first: ShellState.settingsTab
            pages: ({
                    appearance: appearancePage,
                    bar: barPage,
                    dock: dockPage,
                    launcher: launcherPage,
                    identity: identityPage,
                    sound: soundPage,
                    game: gamePage,
                    motion: motionPage,
                    region: regionPage,
                    system: systemPage
                })
            onTagPicked: t => win.findTag = t
            onOpened: p => {
                win.endFind();
                win.forceActiveFocus();
                ShellState.settingsTab = p;
            }
        }
    }

    Component {
        id: appearancePage

        SettingsPage {
            pageKey: "appearance"
            title: I18n.t("tab_appearance")
            desc: I18n.t("appearanceDesc")
            kana: "外観"

            SettingsSection {
                key: "secEdition"

                EditionCards {
                    width: parent.width
                }
            }

            SettingsSection {
                key: "secThemes"

                ThemeCards {
                    width: parent.width
                }
                SettingRow {
                    index: 0
                    baseDelay: win.rowDelay
                    key: "themeKeep"
                    desc: I18n.t("themeKeepDesc")
                    OnOff {
                        current: Settings.o.themeKeep
                        onPicked: v => Settings.o.themeKeep = v
                    }
                }
                SettingRow {
                    index: 0
                    baseDelay: win.rowDelay
                    key: "themeSave"
                    desc: I18n.t("themeSaveDesc")
                    Row {
                        spacing: Theme.s2
                        Btn {
                            ends: false
                            anchors.verticalCenter: parent.verticalCenter
                            visible: Themes.canUndo
                            text: I18n.t("themeUndo")
                            onClicked: Themes.undo()
                        }
                        Field {
                            id: themeName
                            width: 170
                            placeholderText: I18n.t("themeName")
                            onAccepted: themeKeep.clicked()
                        }
                        Btn {
                            ends: false
                            id: themeKeep
                            text: I18n.t("save")
                            onClicked: {
                                Themes.save(themeName.text);
                                themeName.text = "";
                            }
                        }
                    }
                }
                SettingRow {
                    last: true
                    index: 1
                    baseDelay: win.rowDelay
                    key: "themeFetch"
                    desc: Themes.note !== "" ? Themes.note : I18n.t("themeFetchDesc")
                    Row {
                        spacing: Theme.s2
                        Field {
                            id: themeFile
                            width: 260
                            placeholderText: "~/sparkfrost-….json"
                        }
                        Btn {
                            ends: false
                            text: I18n.t("import")
                            enabledState: themeFile.text.trim() !== ""
                            onClicked: Themes.fetch(themeFile.text)
                        }
                    }
                }
            }

            SettingsSection {
                key: "secColor"

                ColourCards {
                    width: parent.width
                }
                SettingRow {
                    index: 2
                    baseDelay: win.rowDelay
                    key: "lightMode"
                    desc: I18n.t("lightModeDesc")
                    Seg {
                        label: I18n.t("lightMode")
                        options: [["dark", "lightNight"], ["light", "lightDay"], ["custom", "lightMine"], ["auto", "lightAuto"]].map(o => ({
                                    label: I18n.t(o[1]),
                                    value: o[0]
                                }))
                        current: Settings.o.lightMode
                        onPicked: v => Settings.o.lightMode = v
                    }
                }
                SettingRow {
                    visible: Settings.o.lightMode === "custom"
                    index: 3
                    baseDelay: win.rowDelay
                    key: "lookDay"
                    desc: I18n.t("lookDayDesc")
                    Row {
                        spacing: Theme.s3
                        Btn {
                            ends: false
                            anchors.verticalCenter: parent.verticalCenter
                            visible: Settings.o.lookBright !== 0 || Settings.o.lookWarm !== 0 || Settings.o.lookContrast !== 0
                            text: I18n.t("reset")
                            size: 28
                            onClicked: {
                                Settings.o.lookBright = 0;
                                Settings.o.lookWarm = 0;
                                Settings.o.lookContrast = 0;
                            }
                        }
                        Seg {
                            anchors.verticalCenter: parent.verticalCenter
                            label: I18n.t("lookDay")
                            options: [[false, "lookDark"], [true, "lookLight"]].map(o => ({
                                        label: I18n.t(o[1]),
                                        value: o[0]
                                    }))
                            current: Settings.o.lookDay
                            onPicked: v => Settings.o.lookDay = v
                        }
                    }
                }
                SettingRow {
                    visible: Settings.o.lightMode === "custom"
                    index: 3
                    baseDelay: win.rowDelay
                    key: "lookBright"
                    desc: I18n.t("lookBrightDesc")
                    ValueSlider {
                        from: -100
                        to: 100
                        step: 5
                        value: Settings.o.lookBright
                        label: I18n.t("lookBright")
                        onMoved: v => Settings.o.lookBright = v
                    }
                }
                SettingRow {
                    visible: Settings.o.lightMode === "custom"
                    index: 3
                    baseDelay: win.rowDelay
                    key: "lookWarm"
                    desc: I18n.t("lookWarmDesc")
                    ValueSlider {
                        from: -100
                        to: 100
                        step: 5
                        value: Settings.o.lookWarm
                        label: I18n.t("lookWarm")
                        onMoved: v => Settings.o.lookWarm = v
                    }
                }
                SettingRow {
                    visible: Settings.o.lightMode === "custom"
                    index: 3
                    baseDelay: win.rowDelay
                    key: "lookContrast"
                    desc: I18n.t("lookContrastDesc")
                    ValueSlider {
                        from: -100
                        to: 100
                        step: 5
                        value: Settings.o.lookContrast
                        label: I18n.t("lookContrast")
                        onMoved: v => Settings.o.lookContrast = v
                    }
                }
                SettingRow {
                    visible: Theme.colourMode === "theme"
                    index: 3
                    baseDelay: win.rowDelay
                    key: "accent"
                    desc: I18n.t("accentDesc")
                    Row {
                        spacing: Theme.s3
                        Rectangle {
                            anchors.verticalCenter: parent.verticalCenter
                            width: 12
                            height: 12
                            radius: 6
                            color: Theme.accent
                        }
                        Stepper {
                            label: I18n.t("accent")
                            options: [
                                {
                                    label: I18n.t("acc_ice"),
                                    value: "ice"
                                },
                                {
                                    label: I18n.t("acc_aurora"),
                                    value: "aurora"
                                },
                                {
                                    label: I18n.t("acc_amethyst"),
                                    value: "amethyst"
                                },
                                {
                                    label: I18n.t("acc_ember"),
                                    value: "ember"
                                },
                                {
                                    label: I18n.t("acc_sun"),
                                    value: "sun"
                                },
                                {
                                    label: I18n.t("acc_custom"),
                                    value: "custom"
                                }
                            ]
                            current: Settings.o.accent
                            onPicked: v => Settings.o.accent = v
                        }
                    }
                }

                SettingRow {
                    visible: Theme.colourMode === "mine"
                    index: 1
                    baseDelay: win.rowDelay
                    key: "myMain"
                    desc: I18n.t(Theme.ryoku ? "myMainRyokuDesc" : "myMainIceDesc")
                    ColourPick {
                        label: I18n.t("myMain")
                        value: Theme.ryoku ? Settings.o.myRyoku : Settings.o.myIce
                        onPicked: hex => Settings.o[Theme.ryoku ? "myRyoku" : "myIce"] = hex
                    }
                }

                SettingRow {
                    visible: Theme.colourMode === "mine"
                    index: 2
                    baseDelay: win.rowDelay
                    key: "myMetal"
                    desc: I18n.t(Theme.ryoku ? "myMetalRyokuDesc" : "myMetalIceDesc")
                    ColourPick {
                        label: I18n.t("myMetal")
                        value: Theme.ryoku ? Settings.o.myRyokuMetal : Settings.o.myIceMetal
                        onPicked: hex => Settings.o[Theme.ryoku ? "myRyokuMetal" : "myIceMetal"] = hex
                    }
                }

                SettingRow {
                    visible: Theme.colourMode === "mine"
                    index: 3
                    baseDelay: win.rowDelay
                    key: "myPlate"
                    desc: I18n.t(Theme.ryoku ? "myPlateRyokuDesc" : "myPlateIceDesc")
                    ColourPick {
                        label: I18n.t("myPlate")
                        flat: true
                        value: Theme.ryoku ? Settings.o.myRyokuPlate : Settings.o.myIcePlate
                        onPicked: hex => Settings.o[Theme.ryoku ? "myRyokuPlate" : "myIcePlate"] = hex
                    }
                }

                SettingRow {
                    visible: Theme.colourMode === "mine"
                    index: 4
                    baseDelay: win.rowDelay
                    key: "myReset"
                    desc: I18n.t("myResetDesc")
                    Btn {
                        ends: false
                        text: I18n.t("myResetDo")
                        onClicked: {
                            const u = Theme.usual[Theme.ryoku ? "ryoku" : "sparkfrost"], at = Theme.ryoku ? "myRyoku" : "myIce";
                            Settings.o[at] = String(u.main);
                            Settings.o[at + "Metal"] = String(u.metal);
                            Settings.o[at + "Plate"] = String(u.plate);
                        }
                    }
                }

                SettingRow {
                    visible: Theme.colourMode === "wallpaper"
                    index: 3
                    baseDelay: win.rowDelay
                    key: "wallPick"
                    desc: I18n.t("wallPickDesc")
                    Row {
                        spacing: Theme.s2
                        Btn {
                            ends: false
                            visible: Object.keys(WallAccent.picks).length > 0
                            text: I18n.t("wallPickAuto")
                            onClicked: WallAccent.forget()
                        }
                        Btn {
                            ends: false
                            visible: dropper.screenToo
                            text: I18n.t("wallPickScreen")
                            onClicked: dropper.fromScreen()
                        }
                    }
                }
                WallDropper {
                    id: dropper
                    visible: Theme.colourMode === "wallpaper"
                    width: parent.width
                }

                SettingRow {
                    visible: Theme.colourMode === "wallpaper"
                    index: 4
                    baseDelay: win.rowDelay
                    key: "paletteFollow"
                    desc: WallAccent.ready ? I18n.t("paletteFollowDesc") : I18n.t("paletteWaiting")
                    ValueSlider {
                        from: 0
                        to: 100
                        step: 5
                        value: Settings.o.paletteFollow
                        unit: "%"
                        label: I18n.t("paletteFollow")
                        onMoved: v => Settings.o.paletteFollow = v
                    }
                }

                SettingRow {
                    visible: Theme.colourMode === "theme" && Settings.o.accent === "custom"
                    index: 4
                    baseDelay: win.rowDelay
                    key: "accentCustom"
                    desc: I18n.t("accentCustomDesc")
                    HuePick {
                        value: Settings.o.accentCustom
                        onPicked: hex => Settings.o.accentCustom = hex
                    }
                }

                SettingRow {
                    last: true
                    index: 5
                    baseDelay: win.rowDelay
                    key: "wallpaper"
                    desc: I18n.t("wallpaperDesc")
                    Field {
                        width: 320
                        secret: true
                        text: Settings.o.wallpaper
                        placeholderText: "~/Imagini/wallpaper.png"
                        onEditingFinished: Settings.o.wallpaper = text.replace(/^~/, Quickshell.env("HOME"))
                    }
                }
            }

            SettingsSection {
                key: "secSurface"

                SettingRow {
                    index: 0
                    baseDelay: win.rowDelay
                    key: "transparency"
                    desc: I18n.t("transparencyDesc")
                    ValueSlider {
                        from: 0
                        to: 100
                        value: Settings.o.transparency
                        unit: "%"
                        label: I18n.t("transparency")
                        onMoved: v => Settings.o.transparency = v
                    }
                }

                SettingRow {
                    index: 1
                    baseDelay: win.rowDelay
                    key: "solidPanels"
                    desc: I18n.t("solidPanelsDesc")
                    OnOff {
                        current: Settings.o.solidPanels
                        onPicked: v => Settings.o.solidPanels = v
                    }
                }

                // Inside Ryoku the compositor blur is Ryoku's setting: hand over.
                SettingRow {
                    visible: !ShellState.standalone
                    index: 1
                    baseDelay: win.rowDelay
                    key: "blur"
                    desc: I18n.t("blurRyokuDesc")
                    Btn {
                        ends: false
                        text: I18n.t("openInRyoku")
                        onClicked: {
                            ShellState.settingsOpen = false;
                            Quickshell.execDetached(Session.clean(["ryoku-shell", "hub", "open", "windowmanager"]));
                        }
                    }
                }

                SettingRow {
                    visible: Compositor.kind === "hyprland"
                    index: 1
                    baseDelay: win.rowDelay
                    key: "blur"
                    desc: I18n.t("blurDesc")
                    ValueSlider {
                        from: 0
                        to: 40
                        value: Settings.o.blur
                        unit: " px"
                        label: I18n.t("blur")
                        onMoved: v => Settings.o.blur = v
                    }
                }

                SettingRow {
                    index: 2
                    baseDelay: win.rowDelay
                    key: "frost"
                    desc: I18n.t("frostDesc")
                    ValueSlider {
                        from: 0
                        to: 100
                        value: Settings.o.frost
                        unit: "%"
                        label: I18n.t("frost")
                        onMoved: v => Settings.o.frost = v
                    }
                }

                SettingRow {
                    visible: Compositor.kind === "hyprland" || Compositor.blurs
                    index: 4
                    baseDelay: win.rowDelay
                    key: "hyprBlur"
                    label: I18n.t(Compositor.blurs ? "askBlur" : "hyprBlur")
                    desc: I18n.t(Compositor.blurs ? "askBlurDesc" : "hyprBlurDesc")
                    OnOff {
                        current: Settings.o.hyprBlur
                        onPicked: v => Settings.o.hyprBlur = v
                    }
                }

                SettingRow {
                    last: true
                    index: 5
                    baseDelay: win.rowDelay
                    key: "lightSweep"
                    desc: I18n.t("lightSweepDesc")
                    OnOff {
                        current: Settings.o.lightSweep
                        onPicked: v => Settings.o.lightSweep = v
                    }
                }
            }

            SettingsSection {
                key: "secType"

                SettingRow {
                    index: 0
                    baseDelay: win.rowDelay
                    key: "uiScale"
                    desc: I18n.t("uiScaleDesc")
                    Seg {
                        label: I18n.t("uiScale")
                        options: [80, 90, 100, 110, 125, 150, 175, 200].filter(n => n <= 100 * Theme.zoomMost).map(n => ({
                                    label: n + "%",
                                    value: n
                                }))
                        current: Settings.o.uiScale
                        onPicked: v => Settings.o.uiScale = v
                    }
                }
                SettingRow {
                    index: 0
                    baseDelay: win.rowDelay
                    key: "highContrast"
                    desc: I18n.t("highContrastDesc")
                    OnOff {
                        current: Settings.o.highContrast
                        onPicked: v => Settings.o.highContrast = v
                    }
                }
                SettingRow {
                    last: true
                    index: 6
                    baseDelay: win.rowDelay
                    key: "font"
                    desc: I18n.t("fontDesc")
                    Field {
                        width: 320
                        text: Settings.o.font
                        placeholderText: "IBM Plex Sans"
                        onEditingFinished: Settings.o.font = text.trim()
                    }
                }
            }

            SettingsSection {
                key: "secBackdrop"

                SettingRow {
                    index: 7
                    baseDelay: win.rowDelay
                    key: "wallMotion"
                    desc: I18n.t("wallMotionDesc")
                    OnOff {
                        current: Settings.o.wallMotion
                        onPicked: v => Settings.o.wallMotion = v
                    }
                }
                SettingRow {
                    visible: Settings.o.wallMotion
                    index: 8
                    baseDelay: win.rowDelay
                    key: "wallMotionPath"
                    desc: I18n.t("wallMotionPathDesc")
                    Row {
                        spacing: 8
                        ImagePick {
                            value: Settings.o.wallMotionPath
                            placeholder: I18n.t("pickGif")
                            onPicked: path => Settings.o.wallMotionPath = path
                        }
                        Seg {
                            label: I18n.t("wallMotionFit")
                            options: [
                                {
                                    label: I18n.t("fitCover"),
                                    value: "cover"
                                },
                                {
                                    label: I18n.t("fitContain"),
                                    value: "contain"
                                }
                            ]
                            current: Settings.o.wallMotionFit
                            onPicked: v => Settings.o.wallMotionFit = v
                        }
                    }
                }
                SettingRow {
                    index: 9
                    baseDelay: win.rowDelay
                    key: "panelArt"
                    desc: I18n.t("panelArtDesc")
                    Row {
                        spacing: 8
                        ImagePick {
                            value: Settings.o.panelArt
                            placeholder: I18n.t("none")
                            onPicked: path => Settings.o.panelArt = path
                        }
                        Btn {
                            ends: false
                            visible: Settings.o.panelArt !== ""
                            text: I18n.t("remove")
                            icon: "trash"
                            onClicked: Settings.o.panelArt = ""
                        }
                    }
                }
                SettingRow {
                    last: true
                    visible: Settings.o.panelArt !== ""
                    index: 10
                    baseDelay: win.rowDelay
                    key: "panelArtOpacity"
                    desc: I18n.t("panelArtOpacityDesc")
                    ValueSlider {
                        from: 5
                        to: 80
                        step: 5
                        value: Settings.o.panelArtOpacity
                        unit: "%"
                        label: I18n.t("panelArtOpacity")
                        onMoved: v => Settings.o.panelArtOpacity = v
                    }
                }
            }
        }
    }

    Component {
        id: barPage

        SettingsPage {
            pageKey: "bar"
            title: I18n.t("tab_bar")
            desc: I18n.t("barDesc")
            kana: "帯"
            preview: Component {
                BarPreview {}
            }

            SettingsSection {
                key: "secForm"

                FormCards {
                    width: parent.width
                }
                PictureRow {
                    visible: win.hasSky
                    index: 1
                    baseDelay: win.rowDelay
                    key: "sky"
                    desc: I18n.t("skyDesc")
                    of: "hour"
                    options: [
                        {
                            label: I18n.t("skyAuto"),
                            value: "auto"
                        },
                        {
                            label: I18n.t("skySun"),
                            value: "sun"
                        },
                        {
                            label: I18n.t("skyMoon"),
                            value: "moon"
                        }
                    ]
                    current: Settings.o.skyMode
                    onPicked: v => Settings.o.skyMode = v
                }
                SettingRow {
                    visible: win.hasSky
                    index: 2
                    baseDelay: win.rowDelay
                    key: "skyShow"
                    desc: I18n.t("skyShowDesc")
                    Pill {
                        value: I18n.t("skyPlay")
                        icon: "play"
                        onClicked: ShellState.skyShow++
                    }
                }
                PictureRow {
                    visible: win.hasSky
                    index: 3
                    baseDelay: win.rowDelay
                    key: "skySeason"
                    desc: I18n.t("skySeasonDesc")
                    of: "season"
                    options: [
                        {
                            label: I18n.t("seasonAuto"),
                            value: "auto"
                        },
                        {
                            label: I18n.t("seasonSpring"),
                            value: "spring"
                        },
                        {
                            label: I18n.t("seasonSummer"),
                            value: "summer"
                        },
                        {
                            label: I18n.t("seasonAutumn"),
                            value: "autumn"
                        },
                        {
                            label: I18n.t("seasonWinter"),
                            value: "winter"
                        },
                        {
                            label: I18n.t("off"),
                            value: "off"
                        }
                    ]
                    current: Settings.o.skySeason
                    onPicked: v => Settings.o.skySeason = v
                }
                SettingRow {
                    visible: win.hasSky
                    index: 3
                    baseDelay: win.rowDelay
                    key: "skyBranch"
                    desc: I18n.t("skyBranchDesc")
                    Seg {
                        label: I18n.t("skyBranch")
                        options: [
                            {
                                label: I18n.t("branchTheme"),
                                value: "theme"
                            },
                            {
                                label: I18n.t("branchWall"),
                                value: "wallpaper"
                            }
                        ]
                        current: Settings.o.skyBranch
                        onPicked: v => Settings.o.skyBranch = v
                    }
                }
                SettingRow {
                    visible: win.hasSky
                    index: 3
                    baseDelay: win.rowDelay
                    key: "yearShow"
                    desc: I18n.t("yearShowDesc")
                    Pill {
                        value: I18n.t("skyPlay")
                        icon: "play"
                        onClicked: ShellState.yearShow++
                    }
                }
                SettingRow {
                    visible: win.hasSky
                    index: 3
                    baseDelay: win.rowDelay
                    key: "skySize"
                    desc: I18n.t("skySizeDesc")
                    ValueSlider {
                        from: 80
                        to: 150
                        step: 5
                        value: Settings.o.skySize
                        unit: "%"
                        label: I18n.t("skySize")
                        onMoved: v => Settings.o.skySize = v
                    }
                }
                SettingRow {
                    visible: win.hasSky
                    index: 3
                    baseDelay: win.rowDelay
                    key: "skyScene"
                    desc: I18n.t("skySceneDesc")
                    OnOff {
                        current: Settings.o.skyScene
                        onPicked: v => Settings.o.skyScene = v
                    }
                }
                SettingRow {
                    visible: win.hasSky
                    index: 3
                    baseDelay: win.rowDelay
                    key: "skyFill"
                    desc: I18n.t("skyFillDesc")
                    OnOff {
                        current: Settings.o.skyFill
                        onPicked: v => Settings.o.skyFill = v
                    }
                }
                SettingRow {
                    visible: win.hasSky
                    index: 4
                    baseDelay: win.rowDelay
                    key: "barJoin"
                    desc: I18n.t("barJoinDesc")
                    OnOff {
                        current: Settings.o.barJoin
                        onPicked: v => Settings.o.barJoin = v
                    }
                }
                SettingRow {
                    visible: win.hasSky
                    index: 3
                    baseDelay: win.rowDelay
                    key: "skyWeather"
                    desc: I18n.t("skyWeatherDesc")
                    OnOff {
                        current: Settings.o.skyWeather
                        onPicked: v => Settings.o.skyWeather = v
                    }
                }
                PictureRow {
                    visible: win.hasSky
                    index: 4
                    baseDelay: win.rowDelay
                    key: "skyMoon"
                    desc: I18n.t("skyMoonDesc")
                    of: "moon"
                    options: [
                        {
                            label: I18n.t("moonReal"),
                            value: "auto"
                        },
                        {
                            label: I18n.t("moonCrescent"),
                            value: "crescent"
                        }
                    ]
                    current: Settings.o.skyMoon
                    onPicked: v => Settings.o.skyMoon = v
                }
                SettingRow {
                    visible: win.hasSky
                    index: 4
                    baseDelay: win.rowDelay
                    key: "skyMist"
                    desc: I18n.t("skyMistDesc")
                    OnOff {
                        current: Settings.o.skyMist
                        onPicked: v => Settings.o.skyMist = v
                    }
                }
                SettingRow {
                    visible: win.hasSky
                    index: 4
                    baseDelay: win.rowDelay
                    key: "skyDays"
                    desc: I18n.t("skyDaysDesc")
                    OnOff {
                        current: Settings.o.skyDays
                        onPicked: v => Settings.o.skyDays = v
                    }
                }
                SettingRow {
                    visible: win.hasSky
                    index: 4
                    baseDelay: win.rowDelay
                    key: "skyBirthday"
                    desc: I18n.t(birthday.wrong ? "skyBirthdayBad" : "skyBirthdayDesc")
                    Field {
                        id: birthday
                        property bool wrong: false
                        secret: true
                        width: 120
                        placeholderText: Privacy.mask(Settings.o.skyBirthday.split("-").reverse().join(".")) || "24.12"
                        onTextChanged: birthday.wrong = false
                        onAccepted: {
                            const m = text.trim().match(/^(\d{1,2})\s*[.\/ -]\s*(\d{1,2})\.?$/);
                            const d = Number(m?.[1] ?? 0), mo = Number(m?.[2] ?? 0);
                            if (text.trim() === "") {
                                Settings.o.skyBirthday = "";
                                return;
                            }
                            // The 29th of February is a day too.
                            if (mo < 1 || mo > 12 || d < 1 || d > new Date(2024, mo, 0).getDate()) {
                                birthday.wrong = true;
                                return;
                            }
                            Settings.o.skyBirthday = String(mo).padStart(2, "0") + "-" + String(d).padStart(2, "0");
                            birthday.text = "";
                        }
                    }
                }
                PictureRow {
                    visible: win.hasSky
                    index: 4
                    baseDelay: win.rowDelay
                    key: "skyDayTry"
                    desc: I18n.t("skyDayTryDesc")
                    of: "day"
                    options: ["midnight", "christmas", "valentine", "tanabata", "halloween", "birthday"].map(k => ({
                                label: I18n.t("day_" + k),
                                value: k
                            }))
                    current: ShellState.skyDay
                    onPicked: v => ShellState.tryDay(v)
                }
                PictureRow {
                    visible: win.hasSky
                    index: 4
                    baseDelay: win.rowDelay
                    key: "skyTry"
                    desc: I18n.t("skyTryDesc")
                    of: "weather"
                    // Clear, overcast, rain, storm, snow, fog (WMO codes).
                    options: [0, 3, 63, 95, 73, 45].map(c => ({
                                label: I18n.t(Weather.conditionKey(c)),
                                value: String(c)
                            }))
                    current: String(ShellState.skyTry)
                    onPicked: v => ShellState.trySky(Number(v))
                }
            }

            SettingsSection {
                key: "secMiddle"

                DemoSound {
                    id: demo
                }
                PictureRow {
                    index: 0
                    baseDelay: win.rowDelay
                    key: "middle"
                    desc: Cava.available ? I18n.t("middleDesc") : I18n.t("noCava")
                    sound: demo
                    options: ["stars", "waves", "ice", "land"].map(k => ({
                                label: I18n.t("middle_" + k),
                                value: k
                            }))
                    current: Scenery.choice
                    onPicked: v => Scenery.choose(v)
                }
                PictureRow {
                    visible: Scenery.choice === "stars"
                    index: 1
                    baseDelay: win.rowDelay
                    key: "starMode"
                    desc: I18n.t("starModeDesc")
                    sound: demo
                    options: ["constellation", "stardust", "rings", "rays", "crystals", "spectrum"].map(k => ({
                                label: I18n.t("mode_" + k),
                                value: k
                            }))
                    current: Settings.o.reaction
                    onPicked: v => Scenery.chooseStars(v)
                }
                PictureRow {
                    visible: Scenery.choice === "waves"
                    index: 1
                    baseDelay: win.rowDelay
                    key: "waveLook"
                    desc: I18n.t("waveLookDesc")
                    sound: demo
                    options: ["tacet", "print", "aurora", "ember", "astral"].map(k => ({
                                label: I18n.t("wave_" + k),
                                value: k
                            }))
                    current: Scenery.look
                    onPicked: v => Scenery.chooseWave(v)
                }
                SettingRow {
                    visible: ["waves", "ice"].includes(Scenery.choice)
                    index: 2
                    baseDelay: win.rowDelay
                    key: "waveColor"
                    desc: I18n.t("waveColorDesc")
                    Stepper {
                        label: I18n.t("waveColor")
                        options: [["theme", ""], ["gold", "#f0c869"], ["ice", "#7cd4f0"], ["jade", "#5fe0b0"], ["violet", "#a98bff"], ["rose", "#ff8fb0"], ["red", "#ff4a3d"], ["white", "#f4f1ea"]].map(c => ({
                                    label: I18n.t("hue_" + c[0]),
                                    value: c[1]
                                }))
                        current: Settings.o.waveColor
                        onPicked: v => Settings.o.waveColor = v
                    }
                }
                SettingRow {
                    visible: ["waves", "ice"].includes(Scenery.choice)
                    index: 3
                    baseDelay: win.rowDelay
                    key: "waveSize"
                    desc: I18n.t("waveSizeDesc")
                    ValueSlider {
                        from: 40
                        to: 100
                        step: 5
                        value: Settings.o.waveSize
                        unit: "%"
                        label: I18n.t("waveSize")
                        onMoved: v => Settings.o.waveSize = v
                    }
                }
                SettingRow {
                    visible: Scenery.choice === "ice"
                    index: 4
                    baseDelay: win.rowDelay
                    key: "iceCold"
                    desc: I18n.t("iceColdDesc")
                    OnOff {
                        current: Settings.o.iceCold
                        onPicked: v => Settings.o.iceCold = v
                    }
                }
                SettingRow {
                    visible: Scenery.choice !== "land"
                    index: 5
                    baseDelay: win.rowDelay
                    key: "barScene"
                    desc: I18n.t("barSceneDesc")
                    Seg {
                        label: I18n.t("barScene")
                        options: ["auto", "sound", "both"].map(k => ({
                                    label: I18n.t("scene_" + k),
                                    value: k
                                }))
                        current: Scenery.mode
                        onPicked: v => Settings.o.barScene = v
                    }
                }
                SettingRow {
                    index: 3
                    last: true
                    baseDelay: win.rowDelay
                    key: "barTitle"
                    desc: I18n.t("barTitleDesc")
                    OnOff {
                        current: Settings.o.barTitle
                        onPicked: v => Settings.o.barTitle = v
                    }
                }
            }

            SettingsSection {
                key: "secFigures"

                SettingRow {
                    index: 1
                    baseDelay: win.rowDelay
                    key: "statSize"
                    desc: I18n.t("statSizeDesc")
                    ValueSlider {
                        from: 60
                        to: 130
                        step: 5
                        value: Settings.o.statSize
                        unit: "%"
                        label: I18n.t("statSize")
                        onMoved: v => Settings.o.statSize = v
                    }
                }
                SettingRow {
                    index: 2
                    baseDelay: win.rowDelay
                    key: "statusSize"
                    desc: I18n.t("statusSizeDesc")
                    ValueSlider {
                        from: 60
                        to: 130
                        step: 5
                        value: Settings.o.statusSize
                        unit: "%"
                        label: I18n.t("statusSize")
                        onMoved: v => Settings.o.statusSize = v
                    }
                }
                SettingRow {
                    index: 3
                    baseDelay: win.rowDelay
                    key: "statDials"
                    desc: I18n.t("statDialsDesc")
                    OnOff {
                        current: Settings.o.statDials
                        onPicked: v => Settings.o.statDials = v
                    }
                }
                SettingRow {
                    index: 1
                    baseDelay: win.rowDelay
                    key: "inBar"
                    desc: I18n.t("inBarDesc")
                    // Two lines: with a battery there are seven.
                    Flow {
                        width: 420
                        spacing: Theme.s2
                        Repeater {
                            model: [
                                {
                                    key: "statCpu",
                                    label: I18n.t("cpu")
                                },
                                {
                                    key: "statTemp",
                                    label: I18n.t("temp")
                                },
                                {
                                    key: "statRam",
                                    label: I18n.t("ram")
                                },
                                {
                                    key: "statDrives",
                                    label: I18n.t("drivesBtn")
                                },
                                {
                                    key: "statGpu",
                                    label: I18n.t("gpu")
                                },
                                {
                                    key: "statNet",
                                    label: I18n.t("net")
                                }
                            ].concat(Battery.present ? [
                                {
                                    key: "statBattery",
                                    label: I18n.t("battery")
                                }
                            ] : [])
                            delegate: Btn {
                                ends: false
                                required property var modelData
                                text: modelData.label
                                selected: Settings.o[modelData.key]
                                icon: Settings.o[modelData.key] ? "check" : "plus"
                                onClicked: Settings.o[modelData.key] = !Settings.o[modelData.key]
                            }
                        }
                    }
                }

                SettingRow {
                    visible: Settings.o.statDrives
                    index: 2
                    baseDelay: win.rowDelay
                    key: "barDrives"
                    desc: I18n.t("barDrivesDesc")
                    Column {
                        spacing: 8

                        Flow {
                            width: 420
                            spacing: 6
                            Repeater {
                                model: Storage.drives.filter(d => d.total > 0)
                                delegate: Btn {
                                    ends: false
                                    required property var modelData
                                    readonly property bool shown: !(Settings.o.hiddenDrives ?? []).includes(modelData.name)
                                    text: (modelData.isRoot ? I18n.t("sysDrive") + " · " : (modelData.label ? modelData.label + " · " : "")) + modelData.short + " " + Math.round(modelData.percent) + "%"
                                    selected: shown
                                    icon: shown ? "check" : "plus"
                                    onClicked: {
                                        const list = (Settings.o.hiddenDrives ?? []).filter(n => n !== modelData.name);
                                        if (shown)
                                            list.push(modelData.name);
                                        Settings.o.hiddenDrives = list;
                                    }
                                }
                            }
                        }
                        Seg {
                            label: I18n.t("barDrives")
                            options: [
                                {
                                    label: I18n.t("labelKind"),
                                    value: "kind"
                                },
                                {
                                    label: I18n.t("labelName"),
                                    value: "name"
                                }
                            ]
                            current: Settings.o.driveLabel
                            onPicked: v => Settings.o.driveLabel = v
                        }
                    }
                }

                SettingRow {
                    last: true
                    index: 3
                    baseDelay: win.rowDelay
                    key: "tempSensor"
                    desc: I18n.t("tempSensorDesc")
                    Seg {
                        label: I18n.t("tempSensor")
                        options: [
                            {
                                label: I18n.t("cpu"),
                                value: "cpu"
                            },
                            {
                                label: I18n.t("gpu"),
                                value: "gpu"
                            },
                            {
                                label: "NVMe",
                                value: "nvme"
                            }
                        ]
                        current: Settings.o.tempSensor
                        onPicked: v => Settings.o.tempSensor = v
                    }
                }
            }

            SettingsSection {
                key: "secClock"

                SettingRow {
                    index: 1
                    baseDelay: win.rowDelay
                    key: "clockFormat"
                    desc: I18n.t("clockFormatDesc")
                    Seg {
                        label: I18n.t("clockFormat")
                        options: [
                            {
                                label: "24 h",
                                value: true
                            },
                            {
                                label: "12 h",
                                value: false
                            }
                        ]
                        current: Settings.o.clock24
                        onPicked: v => Settings.o.clock24 = v
                    }
                }

                SettingRow {
                    index: 4
                    baseDelay: win.rowDelay
                    key: "seconds"
                    desc: I18n.t("secondsDesc")
                    OnOff {
                        current: Settings.o.showSeconds
                        onPicked: v => Settings.o.showSeconds = v
                    }
                }
                SettingRow {
                    index: 4
                    baseDelay: win.rowDelay
                    key: "barSky"
                    desc: I18n.t("barSkyDesc")
                    ValueSlider {
                        from: 0
                        to: 150
                        step: 10
                        value: Settings.o.barSky
                        unit: "%"
                        label: I18n.t("barSky")
                        onMoved: v => Settings.o.barSky = v
                    }
                }
                SettingRow {
                    index: 4
                    baseDelay: win.rowDelay
                    key: "barThreads"
                    desc: I18n.t("barThreadsDesc")
                    ValueSlider {
                        from: 0
                        to: 150
                        step: 10
                        value: Settings.o.barThreads
                        unit: "%"
                        label: I18n.t("barThreads")
                        onMoved: v => Settings.o.barThreads = v
                    }
                }
                SettingRow {
                    visible: !Theme.ryoku
                    index: 4
                    baseDelay: win.rowDelay
                    key: "barIce"
                    desc: I18n.t("barIceDesc")
                    OnOff {
                        current: Settings.o.barIce
                        onPicked: v => Settings.o.barIce = v
                    }
                }
                SettingRow {
                    visible: !Theme.ryoku && Settings.o.barIce
                    index: 4
                    baseDelay: win.rowDelay
                    key: "barIceParts"
                    desc: I18n.t("barIcePartsDesc")
                    Flow {
                        width: 420
                        spacing: 6
                        Repeater {
                            model: ["barIceSheet", "barIcicles", "barCrystals"]
                            delegate: Btn {
                                required property string modelData
                                ends: false
                                text: I18n.t(modelData)
                                selected: Settings.o[modelData] === true
                                icon: selected ? "check" : "plus"
                                onClicked: Settings.o[modelData] = !selected
                            }
                        }
                    }
                }
                SettingRow {
                    visible: !Theme.ryoku && Settings.o.barIce
                    index: 4
                    baseDelay: win.rowDelay
                    key: "barEnds"
                    desc: I18n.t("barEndsDesc")
                    ValueSlider {
                        from: 0
                        to: 150
                        step: 10
                        value: Settings.o.barEnds
                        unit: "%"
                        label: I18n.t("barEnds")
                        onMoved: v => Settings.o.barEnds = v
                    }
                }
                SettingRow {
                    last: true
                    index: 5
                    baseDelay: win.rowDelay
                    key: "clockFlourish"
                    desc: I18n.t("clockFlourishDesc")
                    OnOff {
                        current: Settings.o.clockFlourish
                        onPicked: v => Settings.o.clockFlourish = v
                    }
                }
            }

            SettingsSection {
                key: "secTray"

                SettingRow {
                    index: 1
                    baseDelay: win.rowDelay
                    key: "trayButton"
                    desc: I18n.t("trayButtonDesc")
                    OnOff {
                        current: Settings.o.trayButton
                        onPicked: v => Settings.o.trayButton = v
                    }
                }

                SettingRow {
                    last: true
                    visible: Settings.o.trayButton
                    index: 2
                    baseDelay: win.rowDelay
                    key: "trayPassive"
                    desc: I18n.t("trayPassiveDesc")
                    OnOff {
                        current: Settings.o.trayPassive
                        onPicked: v => Settings.o.trayPassive = v
                    }
                }
            }

            SettingsSection {
                key: "secStar"

                StarPreview {}

                SettingRow {
                    index: 1
                    baseDelay: win.rowDelay
                    key: "lively"
                    desc: I18n.t("livelyDesc")
                    Seg {
                        label: I18n.t("lively")
                        options: [
                            {
                                label: I18n.t("lvCalm"),
                                value: "calm"
                            },
                            {
                                label: I18n.t("lvLively"),
                                value: "lively"
                            },
                            {
                                label: I18n.t("lvVivid"),
                                value: "vivid"
                            },
                            {
                                label: I18n.t("lvCustom"),
                                value: "custom"
                            }
                        ]
                        current: Lively.current
                        onPicked: v => Lively.apply(v)
                    }
                }

                PictureRow {
                    index: 2
                    baseDelay: win.rowDelay
                    key: "starLook"
                    desc: I18n.t("starLookDesc")
                    of: "star"
                    columns: 6
                    options: [
                        {
                            label: I18n.t(Theme.colours === "wallpaper" ? "lookWall" : Theme.colours === "mine" ? "lookMine" : "lookAuto"),
                            value: "auto"
                        },
                        {
                            label: I18n.t("lookGold"),
                            value: "gold"
                        },
                        {
                            label: I18n.t("lookIce"),
                            value: "ice"
                        },
                        {
                            label: I18n.t("lookSilver"),
                            value: "silver"
                        },
                        {
                            label: I18n.t("lookAccent"),
                            value: "accent"
                        },
                        {
                            label: I18n.t("lookAurora"),
                            value: "aurora"
                        }
                    ]
                    current: Settings.o.starLook
                    onPicked: v => Settings.o.starLook = v
                }

                SettingRow {
                    index: 3
                    baseDelay: win.rowDelay
                    key: "starSize"
                    desc: I18n.t("starSizeDesc")
                    ValueSlider {
                        from: 30
                        to: 46
                        step: 1
                        value: Settings.o.starSize
                        unit: " px"
                        label: I18n.t("starSize")
                        onMoved: v => Settings.o.starSize = Math.round(v)
                    }
                }

                PictureRow {
                    index: 4
                    baseDelay: win.rowDelay
                    key: "starRings"
                    desc: I18n.t("starRingsDesc")
                    of: "rings"
                    columns: 4
                    options: [
                        {
                            label: I18n.t("ringsBoth"),
                            value: "both"
                        },
                        {
                            label: I18n.t("ringsDots"),
                            value: "dots"
                        },
                        {
                            label: I18n.t("ringsLine"),
                            value: "line"
                        },
                        {
                            label: I18n.t("ringsNone"),
                            value: "none"
                        }
                    ]
                    current: Settings.o.starRings
                    onPicked: v => Settings.o.starRings = v
                }

                SettingRow {
                    index: 5
                    baseDelay: win.rowDelay
                    key: "starDisc"
                    desc: I18n.t("starDiscDesc")
                    OnOff {
                        current: Settings.o.starDisc
                        onPicked: v => Settings.o.starDisc = v
                    }
                }

                SettingRow {
                    index: 6
                    baseDelay: win.rowDelay
                    key: "starTails"
                    desc: I18n.t("starTailsDesc")
                    OnOff {
                        current: Settings.o.starTails
                        onPicked: v => Settings.o.starTails = v
                    }
                }

                SettingRow {
                    index: 7
                    baseDelay: win.rowDelay
                    key: "starMotes"
                    desc: I18n.t("starMotesDesc")
                    ValueSlider {
                        from: 0
                        to: 8
                        step: 1
                        value: Settings.o.starMotes
                        unit: ""
                        label: I18n.t("starMotes")
                        onMoved: v => Settings.o.starMotes = Math.round(v)
                    }
                }

                SettingRow {
                    index: 8
                    baseDelay: win.rowDelay
                    key: "starGlow"
                    desc: I18n.t("starGlowDesc")
                    ValueSlider {
                        from: 0
                        to: 100
                        step: 5
                        value: Settings.o.starGlow
                        unit: "%"
                        label: I18n.t("starGlow")
                        onMoved: v => Settings.o.starGlow = Math.round(v)
                    }
                }

                SettingRow {
                    index: 9
                    baseDelay: win.rowDelay
                    key: "starSpeed"
                    desc: I18n.t("starSpeedDesc")
                    ValueSlider {
                        from: 25
                        to: 300
                        step: 5
                        value: Settings.o.starSpeed
                        unit: "%"
                        label: I18n.t("starSpeed")
                        onMoved: v => Settings.o.starSpeed = Math.round(v)
                    }
                }

                SettingRow {
                    index: 10
                    baseDelay: win.rowDelay
                    key: "starGlint"
                    desc: I18n.t("starGlintDesc")
                    OnOff {
                        current: Settings.o.starGlint
                        onPicked: v => Settings.o.starGlint = v
                    }
                }

                SettingRow {
                    last: true
                    index: 11
                    baseDelay: win.rowDelay
                    key: "starMusic"
                    desc: I18n.t("starMusicDesc")
                    OnOff {
                        current: Settings.o.starMusic
                        onPicked: v => Settings.o.starMusic = v
                    }
                }
            }

            SettingsSection {
                key: "secSpaces"

                SettingRow {
                    index: 1
                    baseDelay: win.rowDelay
                    key: "wsLook"
                    desc: I18n.t("wsLookDesc")
                    Seg {
                        label: I18n.t("wsLook")
                        options: [
                            {
                                label: I18n.t("wsAuto"),
                                value: "auto"
                            },
                            {
                                label: I18n.t("wsStars"),
                                value: "stars"
                            },
                            {
                                label: I18n.t("wsTabs"),
                                value: "tabs"
                            }
                        ]
                        current: Settings.o.wsLook
                        onPicked: v => Settings.o.wsLook = v
                    }
                }

                SettingRow {
                    index: 2
                    baseDelay: win.rowDelay
                    key: "wsMin"
                    desc: I18n.t("wsMinDesc")
                    ValueSlider {
                        from: 1
                        to: 10
                        step: 1
                        value: Settings.o.wsMin
                        unit: ""
                        label: I18n.t("wsMin")
                        onMoved: v => Settings.o.wsMin = Math.round(v)
                    }
                }

                SettingRow {
                    index: 3
                    baseDelay: win.rowDelay
                    key: "wsNumerals"
                    desc: I18n.t("wsNumeralsDesc")
                    Seg {
                        label: I18n.t("wsNumerals")
                        options: [
                            {
                                label: "1 2 3",
                                value: "arabic"
                            },
                            {
                                label: "I II III",
                                value: "roman"
                            },
                            ...(Theme.cjk ? [{
                                label: "一 二 三",
                                value: "kanji"
                            }] : []),
                            {
                                label: I18n.t("ringsNone"),
                                value: "none"
                            }
                        ]
                        current: Settings.o.wsNumbers ? Settings.o.wsNumerals : "none"
                        onPicked: v => { Settings.o.wsNumerals = v; Settings.o.wsNumbers = v !== "none"; }
                    }
                }

                SettingRow {
                    index: 4
                    baseDelay: win.rowDelay
                    key: "wsWindows"
                    desc: I18n.t("wsWindowsDesc")
                    OnOff {
                        current: Settings.o.wsWindows
                        onPicked: v => Settings.o.wsWindows = v
                    }
                }

                SettingRow {
                    index: 5
                    baseDelay: win.rowDelay
                    key: "wsApps"
                    desc: I18n.t("wsAppsDesc")
                    OnOff {
                        current: Settings.o.wsApps
                        onPicked: v => Settings.o.wsApps = v
                    }
                }

                SettingRow {
                    index: 6
                    baseDelay: win.rowDelay
                    key: "wsTrail"
                    desc: I18n.t("wsTrailDesc")
                    OnOff {
                        current: Settings.o.wsTrail
                        onPicked: v => Settings.o.wsTrail = v
                    }
                }

                SettingRow {
                    index: 7
                    baseDelay: win.rowDelay
                    key: "wsFlow"
                    desc: I18n.t("wsFlowDesc")
                    OnOff {
                        current: Settings.o.wsFlow
                        onPicked: v => Settings.o.wsFlow = v
                    }
                }

                SettingRow {
                    index: 8
                    baseDelay: win.rowDelay
                    key: "wsTwinkle"
                    desc: I18n.t("wsTwinkleDesc")
                    OnOff {
                        current: Settings.o.wsTwinkle
                        onPicked: v => Settings.o.wsTwinkle = v
                    }
                }

                SettingRow {
                    last: true
                    index: 9
                    baseDelay: win.rowDelay
                    key: "wsMusic"
                    desc: I18n.t("wsMusicDesc")
                    OnOff {
                        current: Settings.o.wsMusic
                        onPicked: v => Settings.o.wsMusic = v
                    }
                }
            }
        }
    }

    Component {
        id: identityPage

        SettingsPage {
            pageKey: "identity"
            title: I18n.t("tab_identity")
            desc: I18n.t("identityDesc")
            kana: "印"
            preview: Component {
                IdentityPreview {}
            }

            SettingsSection {
                key: "secProfile"

                SettingRow {
                    visible: RyokuCard.offered
                    index: 0
                    baseDelay: win.rowDelay
                    key: "ryokuCard"
                    desc: I18n.t("ryokuCardDesc")
                    OnOff {
                        current: Settings.o.ryokuCard
                        onPicked: v => Settings.o.ryokuCard = v
                    }
                }
                SettingRow {
                    index: 0
                    baseDelay: win.rowDelay
                    key: "profileName"
                    desc: I18n.t("profileNameDesc")
                    Field {
                        width: 250
                        text: Settings.o.profileName
                        placeholderText: Profile.name
                        live: true
                        onEditingFinished: Settings.o.profileName = text
                    }
                }
                SettingRow {
                    index: 1
                    baseDelay: win.rowDelay
                    key: "avatar"
                    desc: I18n.t("avatarDesc")
                    Row {
                        spacing: 8

                        ImagePick {
                            value: Settings.o.avatar
                            placeholder: "~/.face"
                            onPicked: path => win.arrange("avatar", path)
                        }
                        Btn {
                            ends: false
                            visible: Profile.avatarUrl !== ""
                            text: I18n.t("arrange")
                            onClicked: win.arrange("avatar", Settings.o.avatar !== "" ? Settings.o.avatar : "~/.face")
                        }
                    }
                }
                SettingRow {
                    index: 2
                    baseDelay: win.rowDelay
                    key: "banner"
                    desc: I18n.t("bannerDesc")
                    Row {
                        spacing: 8

                        ImagePick {
                            value: Settings.o.banner
                            placeholder: I18n.t("generated")
                            onPicked: path => win.arrange("banner", path)
                        }
                        Btn {
                            ends: false
                            visible: Settings.o.banner !== ""
                            text: I18n.t("arrange")
                            onClicked: win.arrange("banner", Settings.o.banner)
                        }
                    }
                }
                SettingRow {
                    index: 2
                    baseDelay: win.rowDelay
                    key: "avatarSize"
                    desc: I18n.t("avatarSizeDesc")
                    ValueSlider {
                        from: 64
                        to: 120
                        step: 2
                        value: Settings.o.avatarSize
                        unit: "px"
                        label: I18n.t("avatarSize")
                        onMoved: v => Settings.o.avatarSize = v
                    }
                }
                SettingRow {
                    index: 3
                    baseDelay: win.rowDelay
                    key: "weFolder"
                    desc: I18n.t("weFolderDesc")
                    Field {
                        width: 250
                        secret: true
                        text: Settings.o.weFolder
                        placeholderText: "~/.local/share/Steam"
                        onEditingFinished: Settings.o.weFolder = text.trim()
                    }
                }
                SettingRow {
                    index: 3
                    baseDelay: win.rowDelay
                    key: "bannerFx"
                    desc: I18n.t("bannerFxDesc")
                    Stepper {
                        label: I18n.t("bannerFx")
                        options: Profile.veils.map(k => ({
                                    label: I18n.t("veil_" + k),
                                    value: k
                                }))
                        current: Settings.o.bannerFx
                        onPicked: v => Settings.o.bannerFx = v
                    }
                }
                SettingRow {
                    index: 3
                    baseDelay: win.rowDelay
                    key: "bannerFxAmount"
                    desc: I18n.t("bannerFxAmountDesc")
                    ValueSlider {
                        from: 10
                        to: 100
                        step: 5
                        value: Settings.o.bannerFxAmount
                        unit: "%"
                        label: I18n.t("bannerFxAmount")
                        onMoved: v => Settings.o.bannerFxAmount = v
                    }
                }
                SettingRow {
                    index: 3
                    baseDelay: win.rowDelay
                    key: "bannerShade"
                    desc: I18n.t("bannerShadeDesc")
                    ValueSlider {
                        from: 0
                        to: 100
                        step: 5
                        value: Settings.o.bannerShade
                        unit: "%"
                        label: I18n.t("bannerShade")
                        onMoved: v => Settings.o.bannerShade = v
                    }
                }
                SettingRow {
                    index: 3
                    baseDelay: win.rowDelay
                    last: true
                    key: "profileId"
                    desc: I18n.t("profileIdDesc")
                    Field {
                        width: 250
                        text: Settings.o.profileId
                        placeholderText: Profile.id
                        live: true
                        onEditingFinished: Settings.o.profileId = text
                    }
                }
            }

            SettingsSection {
                key: "secFrame"

                FrameWorkshop {
                    baseDelay: win.rowDelay
                }
            }

            SettingsSection {
                key: "secTags"

                SettingRow {
                    index: 4
                    baseDelay: win.rowDelay
                    key: "titleTag"
                    desc: I18n.t("titleTagDesc")
                    // One of your tags has its own words; the edition's says
                    // the profile's title.
                    Field {
                        id: tagWords
                        live: true
                        width: 250
                        text: Tags.custom ? Tags.current.text : Settings.o.titleTag
                        placeholderText: Tags.custom ? Profile.titleTag : I18n.t("defaultTag")
                        onEditingFinished: {
                            if (!Tags.custom)
                                Settings.o.titleTag = text;
                            else if (text !== Tags.current.text)
                                Tags.edit({
                                    text: text
                                });
                        }
                    }
                }
                TagWorkshop {
                    onWordsAsked: {
                        ShellState.settingsAt = "secTags";
                        tagWords.forceActiveFocus();
                        tagWords.selectAll();
                    }
                    baseDelay: win.rowDelay
                }
                SettingRow {
                    index: 5
                    baseDelay: win.rowDelay
                    key: "tagCentre"
                    desc: I18n.t("tagCentreDesc")
                    OnOff {
                        current: Settings.o.tagCentre
                        onPicked: v => Settings.o.tagCentre = v
                    }
                }
                SettingRow {
                    index: 5
                    baseDelay: win.rowDelay
                    key: "tagLock"
                    desc: I18n.t("tagLockDesc")
                    OnOff {
                        current: Settings.o.tagLock
                        onPicked: v => Settings.o.tagLock = v
                    }
                }
                SettingRow {
                    index: 5
                    baseDelay: win.rowDelay
                    key: "ribbon"
                    desc: I18n.t("ribbonDesc")
                    Field {
                        width: 250
                        text: Settings.o.ribbon
                        placeholderText: Profile.system
                        live: true
                        onEditingFinished: Settings.o.ribbon = text
                    }
                }
                SettingRow {
                    last: true
                    index: 5
                    baseDelay: win.rowDelay
                    key: "tagFile"
                    desc: TagFiles.note !== "" ? TagFiles.note : I18n.t("tagFileDesc")
                    Row {
                        spacing: Theme.s2
                        Btn {
                            ends: false
                            visible: TagFiles.before !== null
                            text: I18n.t("themeUndo")
                            onClicked: TagFiles.undo()
                        }
                        Btn {
                            ends: false
                            text: I18n.t("save")
                            onClicked: TagFiles.save()
                        }
                        Btn {
                            ends: false
                            text: I18n.t("tagFileLoad")
                            primary: tagShelf.open
                            onClicked: {
                                tagShelf.open = !tagShelf.open;
                                if (tagShelf.open)
                                    TagFiles.look();
                            }
                        }
                    }
                }
                TagShelf {
                    id: tagShelf
                }
            }

            SettingsSection {
                key: "secAbout"

                SettingRow {
                    index: 6
                    baseDelay: win.rowDelay
                    key: "bio"
                    desc: I18n.t("bioDesc")
                    Field {
                        width: 320
                        text: Settings.o.bio
                        placeholderText: I18n.t("noBio")
                        live: true
                        onEditingFinished: Settings.o.bio = text
                    }
                }
                Item {
                    width: parent.width
                    height: rowsEditor.implicitHeight + 32

                    Txt {
                        x: 20
                        y: 10
                        text: I18n.t("profileRows")
                        weight: Font.Medium
                    }
                    RowsEditor {
                        id: rowsEditor
                        x: 20
                        y: 34
                    }
                }
            }

            SettingsSection {
                key: "shortcuts"

                Item {
                    width: parent.width
                    height: shortcutsEditor.implicitHeight + 28

                    ShortcutsEditor {
                        id: shortcutsEditor
                        x: 20
                        y: 14
                    }
                }
            }
        }
    }

    Component {
        id: soundPage

        SettingsPage {
            pageKey: "sound"
            title: I18n.t("tab_sound")
            desc: I18n.t("soundDesc")
            kana: "音"

            SettingsSection {
                key: "secReaction"

                SettingRow {
                    index: 1
                    baseDelay: win.rowDelay
                    key: "ambience"
                    desc: I18n.t("ambienceDesc")
                    ValueSlider {
                        from: 0
                        to: 100
                        step: 5
                        value: Settings.o.ambience
                        unit: "%"
                        label: I18n.t("ambience")
                        onMoved: v => Settings.o.ambience = v
                    }
                }

                SettingRow {
                    index: 1
                    baseDelay: win.rowDelay
                    key: "sensitivity"
                    desc: I18n.t("sensitivityDesc")
                    ValueSlider {
                        from: 0
                        to: 200
                        step: 5
                        value: Settings.o.sensitivity
                        unit: "%"
                        label: I18n.t("sensitivity")
                        onMoved: v => Settings.o.sensitivity = v
                    }
                }

                SettingRow {
                    last: true
                    index: 2
                    baseDelay: win.rowDelay
                    key: "smoothing"
                    desc: I18n.t("smoothingDesc")
                    ValueSlider {
                        from: 0
                        to: 95
                        step: 5
                        value: Settings.o.smoothing
                        unit: "%"
                        label: I18n.t("smoothing")
                        onMoved: v => Settings.o.smoothing = v
                    }
                }
            }

            SettingsSection {
                key: "secEq"

                SettingRow {
                    index: 3
                    baseDelay: win.rowDelay
                    key: "equalizer"
                    desc: Eq.failed ? I18n.t("eqFailed") : I18n.t("equalizerDesc")
                    OnOff {
                        current: Settings.o.eqEnabled
                        onPicked: v => Eq.setEnabled(v)
                    }
                }
                SettingRow {
                    index: 4
                    baseDelay: win.rowDelay
                    key: "eqGameAuto"
                    desc: I18n.t("eqGameAutoDesc")
                    OnOff {
                        current: Settings.o.eqGameAuto
                        onPicked: v => Settings.o.eqGameAuto = v
                    }
                }

                SettingRow {
                    index: 4
                    baseDelay: win.rowDelay
                    key: "peakMeters"
                    desc: I18n.t("peakMetersDesc")
                    OnOff {
                        current: Settings.o.peakMeters
                        onPicked: v => Settings.o.peakMeters = v
                    }
                }
                DemoSound {
                    id: edgeDemo
                }
                PictureRow {
                    index: 4
                    baseDelay: win.rowDelay
                    key: "artEdge"
                    desc: I18n.t("artEdgeDesc")
                    sound: edgeDemo
                    of: "edge"
                    options: ["auto", "frame", "wave", "print", "ice", "aurora", "ember", "astral", "none"].map(k => ({
                                label: I18n.t((["auto", "frame", "wave", "none"].includes(k) ? "edge_" : "wave_") + k),
                                value: k
                            }))
                    current: Settings.o.artEdge
                    onPicked: v => Settings.o.artEdge = v
                }
                SettingRow {
                    index: 4
                    baseDelay: win.rowDelay
                    key: "webCovers"
                    desc: I18n.t("webCoversDesc")
                    OnOff {
                        current: Settings.o.webCovers
                        onPicked: v => Settings.o.webCovers = v
                    }
                }
                SettingRow {
                    index: 5
                    baseDelay: win.rowDelay
                    key: "osd"
                    desc: I18n.t(ShellState.standalone ? "osdDesc" : "osdRyokuDesc")
                    Seg {
                        label: I18n.t("osd")
                        options: [
                            {
                                label: I18n.t("on"),
                                value: "on"
                            },
                            {
                                label: I18n.t("off"),
                                value: "off"
                            }
                        ]
                        current: Settings.o.osd === "auto" ? (ShellState.standalone ? "on" : "off") : Settings.o.osd
                        onPicked: v => Settings.o.osd = v
                    }
                }
                SettingRow {
                    visible: Settings.o.osd === "on" || (Settings.o.osd === "auto" && ShellState.standalone)
                    index: 5
                    baseDelay: win.rowDelay
                    key: "osdPlace"
                    desc: I18n.t("osdPlaceDesc")
                    Seg {
                        label: I18n.t("osdPlace")
                        options: [
                            {
                                label: I18n.t("osdTop"),
                                value: "top"
                            },
                            {
                                label: I18n.t("osdBottom"),
                                value: "bottom"
                            }
                        ]
                        current: Settings.o.osdPlace
                        onPicked: v => Settings.o.osdPlace = v
                    }
                }
                SettingRow {
                    index: 5
                    baseDelay: win.rowDelay
                    key: "mediaHideTitles"
                    desc: I18n.t("mediaHideTitlesDesc")
                    OnOff {
                        current: Settings.o.mediaHideTitles
                        onPicked: v => Settings.o.mediaHideTitles = v
                    }
                }
                SettingRow {
                    index: 5
                    baseDelay: win.rowDelay
                    key: "mixer"
                    desc: I18n.t("mixerDesc")
                    Btn {
                        ends: false
                        text: I18n.t("open")
                        icon: "equalizer"
                        onClicked: {
                            ShellState.settingsOpen = false;
                            ShellState.openSound("mix", ShellState.focusedScreen(), -1);
                        }
                    }
                }
                SettingRow {
                    last: true
                    index: 5
                    baseDelay: win.rowDelay
                    key: "programArt"
                    label: I18n.t("programArt") + (Object.keys(Settings.o.programArt ?? {}).length > 0 ? " · " + Object.keys(Settings.o.programArt).length : "")
                    desc: I18n.t("programArtDesc")
                    Btn {
                        ends: false
                        visible: Object.keys(Settings.o.programArt ?? {}).length > 0
                        text: I18n.t("clearAllArt")
                        icon: "trash"
                        onClicked: Settings.o.programArt = ({})
                    }
                }
            }

            SettingsSection {
                key: "secOutput"

                SettingRow {
                    index: 6
                    baseDelay: win.rowDelay
                    key: "eqLayer"
                    desc: (Eq.device?.description || Eq.deviceName || I18n.t("noDevice")) + " · " + (Eq.layerChosen ? I18n.t("eqLayerChosen") : I18n.t("eqLayerAuto") + " " + I18n.t("layer_" + Eq.autoLayer))
                    Stepper {
                        label: I18n.t("eqLayer")
                        options: ["auto", "off", "headphones", "nova7", "speakers"].map(k => ({
                                    label: k === "auto" ? I18n.t("layer_auto") : I18n.t("layer_" + k),
                                    value: k
                                }))
                        current: Eq.layerChosen ? Eq.deviceLayer : "auto"
                        onPicked: v => Eq.setLayer(v)
                    }
                }
                SettingRow {
                    visible: Eq.deviceLayer === "nova7"
                    index: 7
                    baseDelay: win.rowDelay
                    key: "eqNovaFix"
                    desc: I18n.t("eqNovaFixDesc")
                    OnOff {
                        current: Settings.o.eqNovaFix
                        onPicked: v => Settings.o.eqNovaFix = v
                    }
                }
                SettingRow {
                    last: true
                    visible: Eq.deviceLayer === "speakers"
                    index: 7
                    baseDelay: win.rowDelay
                    key: "eqDeskDip"
                    desc: I18n.t("eqDeskDipDesc")
                    OnOff {
                        current: Settings.o.eqDeskDip
                        onPicked: v => Settings.o.eqDeskDip = v
                    }
                }
            }

            SettingsSection {
                key: "secLoud"

                SettingRow {
                    index: 8
                    baseDelay: win.rowDelay
                    key: "eqLoudness"
                    desc: I18n.t("eqLoudnessDesc")
                    OnOff {
                        current: Settings.o.eqLoudness
                        onPicked: v => Settings.o.eqLoudness = v
                    }
                }
                SettingRow {
                    last: true
                    visible: Settings.o.eqLoudness
                    index: 9
                    baseDelay: win.rowDelay
                    key: "eqLoudRef"
                    desc: I18n.t("eqLoudRefDesc").replace("%1", win.db(Settings.o.eqLoudRef)).replace("%2", win.db(Eq.volumeDb)).replace("%3", "+" + Eq.loudDb.toFixed(1))
                    Btn {
                        ends: false
                        text: I18n.t("eqLoudHere")
                        icon: "check"
                        onClicked: Eq.setLoudReference()
                    }
                }
            }

            SettingsSection {
                key: "secHearing"

                SettingRow {
                    index: 10
                    baseDelay: win.rowDelay
                    key: "hearOn"
                    desc: I18n.t("hearOnDesc")
                    OnOff {
                        current: Settings.o.hearOn
                        onPicked: v => Settings.o.hearOn = v
                    }
                }
                SettingRow {
                    visible: Settings.o.hearOn
                    index: 11
                    baseDelay: win.rowDelay
                    key: "hearDose"
                    desc: Hearing.measuring ? I18n.t("hearDoseDesc") : I18n.t("hearNoMeter")
                    Row {
                        spacing: 10
                        // No "safe" colour: the estimate cannot promise that.
                        Meter {
                            anchors.verticalCenter: parent.verticalCenter
                            width: 160
                            ratio: Math.min(1, Hearing.percent / 100)
                            level: Hearing.over ? 2 : (Hearing.percent >= 80 ? 1 : 0)
                        }
                        Txt {
                            anchors.verticalCenter: parent.verticalCenter
                            text: Math.round(Hearing.percent) + "%"
                            mono: true
                            color: Hearing.over ? Theme.badge : Theme.text1
                        }
                        Btn {
                            ends: false
                            visible: Hearing.over
                            text: I18n.t("hearLower")
                            onClicked: Hearing.lower()
                        }
                    }
                }
                SettingRow {
                    visible: Settings.o.hearOn
                    index: 12
                    baseDelay: win.rowDelay
                    key: "hearMode"
                    desc: I18n.t("hearModeDesc")
                    Seg {
                        label: I18n.t("hearMode")
                        options: [
                            {
                                label: I18n.t("hearAdult"),
                                value: "adult"
                            },
                            {
                                label: I18n.t("hearSensitive"),
                                value: "sensitive"
                            }
                        ]
                        current: Settings.o.hearMode
                        onPicked: v => Settings.o.hearMode = v
                    }
                }
                SettingRow {
                    visible: Settings.o.hearOn
                    index: 13
                    baseDelay: win.rowDelay
                    key: "hearMaxSpl"
                    desc: I18n.t("hearMaxSplDesc")
                    ValueSlider {
                        from: 80
                        to: 120
                        step: 1
                        value: Settings.o.hearMaxSpl
                        unit: " dB"
                        label: I18n.t("hearMaxSpl")
                        onMoved: v => Settings.o.hearMaxSpl = v
                    }
                }
                SettingRow {
                    index: 14
                    baseDelay: win.rowDelay
                    key: "volCap"
                    desc: Hearing.locked ? I18n.t("volCapLocked") : I18n.t("volCapDesc")
                    ValueSlider {
                        enabled: !Hearing.locked
                        opacity: Hearing.locked ? 0.5 : 1
                        from: 10
                        to: 100
                        step: 5
                        value: Math.round(Settings.o.volCap * 100)
                        unit: "%"
                        label: I18n.t("volCap")
                        onMoved: v => Hearing.setCap(v / 100)
                    }
                }
                SettingRow {
                    last: true
                    index: 15
                    baseDelay: win.rowDelay
                    key: "volUnlock"
                    label: Hearing.locked ? I18n.t("volUnlock") : I18n.t("volLock")
                    desc: win.pinNote !== "" ? win.pinNote : I18n.t("volLockDesc")
                    Row {
                        spacing: 8
                        Field {
                            id: pin
                            width: 120
                            echoMode: TextInput.Password
                            inputMethodHints: Qt.ImhDigitsOnly
                            placeholderText: "PIN"
                            onAccepted: lockBtn.clicked()
                        }
                        Btn {
                            ends: false
                            id: lockBtn
                            text: Hearing.locked ? I18n.t("unlock") : I18n.t("lock")
                            icon: "lock"
                            onClicked: {
                                const ok = Hearing.locked ? Hearing.unlock(pin.text) : Hearing.lock(pin.text);
                                win.pinNote = ok ? "" : (Hearing.locked ? I18n.t("pinWrong") : I18n.t("pinShort"));
                                pin.text = "";
                            }
                        }
                    }
                }
            }

            SettingsSection {
                key: "secLyrics"

                SettingRow {
                    index: 8
                    baseDelay: win.rowDelay
                    key: "lyrics"
                    desc: I18n.t("lyricsDesc")
                    OnOff {
                        current: Settings.o.lyrics
                        onPicked: v => Settings.o.lyrics = v
                    }
                }
                SettingRow {
                    index: 9
                    baseDelay: win.rowDelay
                    key: "lyricsWeb"
                    desc: I18n.t("lyricsWebDesc")
                    OnOff {
                        current: Settings.o.lyricsWeb
                        onPicked: v => Settings.o.lyricsWeb = v
                    }
                }
                SettingRow {
                    index: 10
                    baseDelay: win.rowDelay
                    key: "lyricsRead"
                    desc: I18n.t("lyricsReadDesc")
                    OnOff {
                        current: Settings.o.lyricsRead
                        onPicked: v => Settings.o.lyricsRead = v
                    }
                }
                SettingRow {
                    index: 10
                    baseDelay: win.rowDelay
                    key: "lyricsLine"
                    desc: I18n.t("lyricsLineDesc")
                    Seg {
                        label: I18n.t("lyricsLine")
                        options: [["off", "lyLineOff"], ["desktop", "lyLineDesk"], ["top", "lyLineTop"]].map(o => ({
                                    label: I18n.t(o[1]),
                                    value: o[0]
                                }))
                        current: Settings.o.lyricsLine
                        onPicked: v => Settings.o.lyricsLine = v
                    }
                }
                SettingRow {
                    index: 11
                    baseDelay: win.rowDelay
                    key: "lyricsSize"
                    desc: I18n.t("lyricsSizeDesc")
                    ValueSlider {
                        from: 18
                        to: 56
                        step: 2
                        value: Settings.o.lyricsSize
                        unit: " px"
                        label: I18n.t("lyricsSize")
                        onMoved: v => Settings.o.lyricsSize = v
                    }
                }
                SettingRow {
                    index: 12
                    baseDelay: win.rowDelay
                    last: true
                    key: "lyricsShift"
                    desc: I18n.t("lyricsShiftDesc")
                    ValueSlider {
                        from: -3000
                        to: 3000
                        step: 100
                        value: Settings.o.lyricsShift
                        unit: " ms"
                        label: I18n.t("lyricsShift")
                        onMoved: v => Settings.o.lyricsShift = v
                    }
                }
            }
        }
    }

    Component {
        id: launcherPage

        SettingsPage {
            pageKey: "launcher"
            title: I18n.t("tab_launcher")
            desc: I18n.t("launcherDesc")
            kana: "起動"

            SettingsSection {
                key: "secLnOpen"

                SettingRow {
                    index: 0
                    baseDelay: win.rowDelay
                    key: "lnKey"
                    desc: ShellState.standalone ? I18n.t("lnKeyAlone") : I18n.t("lnKeyRyoku")
                    Btn {
                        ends: false
                        visible: !ShellState.standalone
                        text: Apps.kept.variant === "sparkfrost" ? I18n.t("lnKeyDone") : I18n.t("lnKeySet")
                        selected: Apps.kept.variant === "sparkfrost"
                        onClicked: Quickshell.execDetached(Session.clean(["ryoku-shell", "shells", "apply", "sparkfrost", "sparkfrost-default"]))
                    }
                }
                SettingRow {
                    index: 1
                    baseDelay: win.rowDelay
                    key: "launcherPlace"
                    desc: I18n.t("launcherPlaceDesc")
                    Seg {
                        label: I18n.t("launcherPlace")
                        options: [
                            {
                                label: I18n.t("lnMiddle"),
                                value: "middle"
                            },
                            {
                                label: I18n.t("lnTop"),
                                value: "top"
                            }
                        ]
                        current: Settings.o.launcherPlace
                        onPicked: v => Settings.o.launcherPlace = v
                    }
                }
                SettingRow {
                    // Kept in its place, or the style chosen below would jump.
                    off: Settings.o.launcherStyle === "simple"
                    index: 3
                    baseDelay: win.rowDelay
                    key: "launcherOpening"
                    desc: I18n.t("launcherOpeningDesc")
                    Column {
                        spacing: 6
                        Seg {
                            anchors.right: parent.right
                            label: I18n.t("launcherOpening")
                            options: ["flow", "run", "curtain", "sides"].map(v => ({
                                        label: I18n.t("lnIn_" + v),
                                        value: v
                                    }))
                            current: Settings.o.launcherOpening
                            onPicked: v => Settings.o.launcherOpening = v
                        }
                        Seg {
                            anchors.right: parent.right
                            label: I18n.t("launcherOpening")
                            options: ["strokes", "drops", "fade"].map(v => ({
                                        label: I18n.t("lnIn_" + v),
                                        value: v
                                    }))
                            current: Settings.o.launcherOpening
                            onPicked: v => Settings.o.launcherOpening = v
                        }
                    }
                }
                SettingRow {
                    index: 3
                    baseDelay: win.rowDelay
                    key: "launcherOpenSpeed"
                    desc: I18n.t("launcherOpenSpeedDesc")
                    ValueSlider {
                        from: 50
                        to: 200
                        step: 10
                        value: Settings.o.launcherOpenSpeed
                        unit: "%"
                        label: I18n.t("launcherOpenSpeed")
                        onMoved: v => Settings.o.launcherOpenSpeed = v
                    }
                }
                SettingRow {
                    last: true
                    index: 2
                    baseDelay: win.rowDelay
                    key: "launcherDim"
                    desc: I18n.t("launcherDimDesc")
                    ValueSlider {
                        from: 0
                        to: 80
                        step: 5
                        value: Settings.o.launcherDim
                        unit: "%"
                        label: I18n.t("launcherDim")
                        onMoved: v => Settings.o.launcherDim = v
                    }
                }
            }

            SettingsSection {
                key: "secLnLook"

                SettingRow {
                    index: 3
                    baseDelay: win.rowDelay
                    key: "launcherStyle"
                    desc: I18n.t("launcherStyleDesc")
                    Seg {
                        label: I18n.t("launcherStyle")
                        options: [
                            {
                                label: I18n.t("lnFull"),
                                value: "full"
                            },
                            {
                                label: I18n.t("lnSimple"),
                                value: "simple"
                            }
                        ]
                        current: Settings.o.launcherStyle
                        onPicked: v => Settings.o.launcherStyle = v
                    }
                }
                SettingRow {
                    visible: Settings.o.launcherStyle !== "simple"
                    index: 3
                    baseDelay: win.rowDelay
                    key: "launcherSky"
                    desc: I18n.t("launcherSkyDesc")
                    OnOff {
                        current: Settings.o.launcherSky
                        onPicked: v => Settings.o.launcherSky = v
                    }
                }
                SettingRow {
                    visible: Settings.o.launcherStyle !== "simple"
                    index: 3
                    baseDelay: win.rowDelay
                    key: "launcherFall"
                    desc: I18n.t("launcherFallDesc")
                    ValueSlider {
                        from: 0
                        to: 100
                        step: 5
                        value: Settings.o.launcherFall
                        unit: "%"
                        label: I18n.t("launcherFall")
                        onMoved: v => Settings.o.launcherFall = v
                    }
                }
                SettingRow {
                    index: 3
                    baseDelay: win.rowDelay
                    key: "launcherHome"
                    desc: I18n.t("launcherHomeDesc")
                    Seg {
                        label: I18n.t("launcherHome")
                        options: [
                            {
                                label: I18n.t("lnTiles"),
                                value: "tiles"
                            },
                            {
                                label: I18n.t("lnRows"),
                                value: "rows"
                            }
                        ]
                        current: Settings.o.launcherHome
                        onPicked: v => Settings.o.launcherHome = v
                    }
                }
                SettingRow {
                    visible: Settings.o.launcherGames
                    index: 3
                    baseDelay: win.rowDelay
                    key: "launcherShelf"
                    desc: I18n.t("launcherShelfDesc")
                    OnOff {
                        current: Settings.o.launcherShelf
                        onPicked: v => Settings.o.launcherShelf = v
                    }
                }
                SettingRow {
                    index: 3
                    baseDelay: win.rowDelay
                    key: "launcherSize"
                    desc: I18n.t("launcherSizeDesc")
                    Seg {
                        label: I18n.t("launcherSize")
                        options: [
                            {
                                label: I18n.t("lnCompact"),
                                value: "compact"
                            },
                            {
                                label: I18n.t("lnNormal"),
                                value: "normal"
                            },
                            {
                                label: I18n.t("lnLarge"),
                                value: "large"
                            }
                        ]
                        current: Settings.o.launcherSize
                        onPicked: v => Settings.o.launcherSize = v
                    }
                }
                SettingRow {
                    index: 4
                    baseDelay: win.rowDelay
                    key: "launcherIcons"
                    desc: I18n.t("launcherIconsDesc")
                    Seg {
                        label: I18n.t("launcherIcons")
                        options: [
                            {
                                label: I18n.t("lnMedal"),
                                value: "medal"
                            },
                            {
                                label: I18n.t("lnBox"),
                                value: "box"
                            },
                            {
                                label: I18n.t("lnPlain"),
                                value: "plain"
                            }
                        ]
                        current: Settings.o.launcherIcons
                        onPicked: v => Settings.o.launcherIcons = v
                    }
                }
                SettingRow {
                    last: true
                    index: 5
                    baseDelay: win.rowDelay
                    key: "launcherLead"
                    desc: I18n.t("launcherLeadDesc")
                    OnOff {
                        current: Settings.o.launcherLead
                        onPicked: v => Settings.o.launcherLead = v
                    }
                }
            }

            SettingsSection {
                key: "secLnFind"

                SettingRow {
                    index: 6
                    baseDelay: win.rowDelay
                    key: "launcherGames"
                    desc: I18n.t("launcherGamesDesc")
                    OnOff {
                        current: Settings.o.launcherGames
                        onPicked: v => Settings.o.launcherGames = v
                    }
                }
                SettingRow {
                    index: 2
                    baseDelay: win.rowDelay
                    key: "hikari"
                    desc: Hikari.on ? I18n.t("hikariOn").replace("%1", Object.keys(Hikari.games).length) : I18n.t("hikariDesc")
                    OnOff {
                        current: Settings.o.hikari
                        onPicked: v => Settings.o.hikari = v
                    }
                }
                SettingRow {
                    index: 7
                    baseDelay: win.rowDelay
                    key: "launcherWeb"
                    desc: I18n.t("launcherWebDesc")
                    Seg {
                        label: I18n.t("launcherWeb")
                        options: [
                            {
                                label: "DuckDuckGo",
                                value: "duckduckgo"
                            },
                            {
                                label: "Google",
                                value: "google"
                            },
                            {
                                label: "Brave",
                                value: "brave"
                            },
                            {
                                label: "Startpage",
                                value: "startpage"
                            },
                            {
                                label: "Ecosia",
                                value: "ecosia"
                            },
                            {
                                label: I18n.t("lnNone"),
                                value: "none"
                            }
                        ]
                        current: Settings.o.launcherWeb
                        onPicked: v => Settings.o.launcherWeb = v
                    }
                }
                SettingRow {
                    index: 3
                    baseDelay: win.rowDelay
                    key: "launcherWays"
                    desc: I18n.t("launcherWaysDesc")
                    Row {
                        spacing: 12
                        Txt {
                            anchors.verticalCenter: parent.verticalCenter
                            readonly property int many: Object.keys(Settings.o.launcherWays ?? {}).length
                            text: many > 0 ? String(many) : I18n.t("lnWaysNone")
                            color: Theme.gold
                        }
                        Btn {
                            anchors.verticalCenter: parent.verticalCenter
                            visible: Object.keys(Settings.o.launcherWays ?? {}).length > 0
                            ends: false
                            text: I18n.t("lnForget")
                            onClicked: Settings.o.launcherWays = ({})
                        }
                    }
                }
                SettingRow {
                    index: 8
                    baseDelay: win.rowDelay
                    key: "clipKeep"
                    desc: I18n.t(Copied.missing ? "clipMissing" : "clipKeepDesc")
                    OnOff {
                        current: Settings.o.clipKeep
                        onPicked: v => Settings.o.clipKeep = v
                    }
                }
                SettingRow {
                    index: 8
                    baseDelay: win.rowDelay
                    key: "launcherHideTitles"
                    desc: I18n.t("launcherHideTitlesDesc")
                    OnOff {
                        current: Settings.o.launcherHideTitles
                        onPicked: v => Settings.o.launcherHideTitles = v
                    }
                }
                SettingRow {
                    last: true
                    index: 8
                    baseDelay: win.rowDelay
                    key: "launcherLearn"
                    desc: I18n.t("launcherLearnDesc")
                    Row {
                        spacing: 12
                        Btn {
                            anchors.verticalCenter: parent.verticalCenter
                            visible: Object.keys(Settings.o.launcherUses ?? {}).length > 0
                            ends: false
                            text: I18n.t("lnForget")
                            onClicked: Settings.o.launcherUses = ({})
                        }
                        OnOff {
                            current: Settings.o.launcherLearn
                            onPicked: v => Settings.o.launcherLearn = v
                        }
                    }
                }
            }
        }
    }

    Component {
        id: gamePage

        SettingsPage {
            pageKey: "game"
            title: I18n.t("tab_game")
            desc: I18n.t("gameDesc")
            kana: "遊"

            SettingsSection {
                key: "secGameWhen"

                SettingRow {
                    index: 0
                    baseDelay: win.rowDelay
                    key: "gameNow"
                    desc: GameMode.auto ? I18n.t("gameNowAuto").replace("%1", GameMode.gameWindow?.name || "") : (GameMode.manual ? I18n.t("gameNowManual") : I18n.t("gameNowOff"))
                    OnOff {
                        current: GameMode.active
                        onPicked: v => GameMode.set(v)
                    }
                }
                SettingRow {
                    last: true
                    index: 1
                    baseDelay: win.rowDelay
                    key: "gameAuto"
                    desc: I18n.t("gameAutoDesc")
                    OnOff {
                        current: Settings.o.gameAuto
                        onPicked: v => Settings.o.gameAuto = v
                    }
                }
            }

            SettingsSection {
                key: "secGameWhat"

                SettingRow {
                    index: 2
                    baseDelay: win.rowDelay
                    key: "gameShell"
                    desc: I18n.t("gameShellDesc")
                    Txt {
                        text: I18n.t("always")
                        mono: true
                        font.pixelSize: Theme.fsMeta
                        color: Theme.gold
                    }
                }
                SettingRow {
                    visible: Host.inRyoku || Compositor.kind === "hyprland"
                    index: 3
                    baseDelay: win.rowDelay
                    key: "gameHyprFx"
                    desc: Host.inRyoku ? I18n.t("gameHyprFxRyoku") : I18n.t("gameHyprFxDesc")
                    OnOff {
                        current: Settings.o.gameHyprFx
                        onPicked: v => Settings.o.gameHyprFx = v
                    }
                }
                SettingRow {
                    index: 4
                    baseDelay: win.rowDelay
                    key: "gameDnd"
                    desc: I18n.t("gameDndDesc")
                    OnOff {
                        current: Settings.o.gameDnd
                        onPicked: v => Settings.o.gameDnd = v
                    }
                }
                SettingRow {
                    visible: win.hasSky
                    index: 5
                    baseDelay: win.rowDelay
                    key: "gameSky"
                    desc: I18n.t("gameSkyDesc")
                    OnOff {
                        current: Settings.o.gameSky
                        onPicked: v => Settings.o.gameSky = v
                    }
                }
                SettingRow {
                    index: 5
                    baseDelay: win.rowDelay
                    key: "gameHideBar"
                    desc: I18n.t("gameHideBarDesc")
                    OnOff {
                        current: Settings.o.gameHideBar
                        onPicked: v => Settings.o.gameHideBar = v
                    }
                }
                SettingRow {
                    last: true
                    index: 6
                    baseDelay: win.rowDelay
                    key: "gameStats"
                    desc: I18n.t("gameStatsDesc")
                    Seg {
                        label: I18n.t("gameStats")
                        options: [
                            {
                                label: I18n.t("gameStatsSlow"),
                                value: "slow"
                            },
                            {
                                label: I18n.t("gameStatsOff"),
                                value: "off"
                            }
                        ]
                        current: Settings.o.gameStats
                        onPicked: v => Settings.o.gameStats = v
                    }
                }
            }

            SettingsSection {
                key: "secGameLog"

                PlayedList {
                    width: parent.width
                    visible: Settings.o.gameLog
                }
                SettingRow {
                    last: true
                    index: 6
                    baseDelay: win.rowDelay
                    key: "gameLog"
                    desc: I18n.t("gameLogDesc")
                    Row {
                        spacing: 12
                        Btn {
                            ends: false
                            property bool sure: false
                            anchors.verticalCenter: parent.verticalCenter
                            visible: Played.list.length > 0
                            text: I18n.t(sure ? "confirm" : "gameLogClear")
                            onClicked: {
                                if (sure)
                                    Played.clear();
                                sure = !sure;
                            }
                        }
                        OnOff {
                            anchors.verticalCenter: parent.verticalCenter
                            current: Settings.o.gameLog
                            onPicked: v => Settings.o.gameLog = v
                        }
                    }
                }
            }

            SettingsSection {
                key: "secGameCost"

                SettingRow {
                    last: true
                    index: 7
                    baseDelay: win.rowDelay
                    key: "gameCost"
                    desc: I18n.t("gameCostDesc")
                    CpuNow {}
                }
            }
        }
    }

    // SparkFrost's own share of one CPU core, from /proc/self/stat (utime and
    // stime, in ticks of 1/100 s), every 2 s while it is on screen.
    component CpuNow: Txt {
        id: cpu

        property real ticks: -1
        property real at: 0
        property real share: -1

        text: cpu.share < 0 ? "…" : cpu.share.toFixed(1) + "% · " + I18n.t("ofCore")
        mono: true
        color: Theme.text1

        FileView {
            id: selfStat
            path: "/proc/self/stat"
        }
        Timer {
            interval: 2000
            repeat: true
            running: cpu.visible
            triggeredOnStart: true
            onTriggered: {
                selfStat.reload();
                const f = (selfStat.text().split(") ")[1] ?? "").split(" ");
                const t = Number(f[11]) + Number(f[12]);
                const now = Date.now();
                if (cpu.ticks >= 0 && isFinite(t) && now > cpu.at)
                    cpu.share = (t - cpu.ticks) / 100 / ((now - cpu.at) / 1000) * 100;
                cpu.ticks = t;
                cpu.at = now;
            }
        }
    }

    Component {
        id: dockPage

        SettingsPage {
            pageKey: "dock"
            title: I18n.t("tab_dock")
            desc: I18n.t("dockPageDesc")
            kana: "棚"

            SettingsSection {
                key: "secDock"

                SettingRow {
                    index: 0
                    baseDelay: win.rowDelay
                    key: "dock"
                    desc: I18n.t("dockDesc")
                    OnOff {
                        current: Docked.on
                        onPicked: v => Docked.turn(v)
                    }
                }
                SettingRow {
                    visible: Docked.on
                    index: 1
                    baseDelay: win.rowDelay
                    key: "dockEdge"
                    desc: I18n.t("dockEdgeDesc")
                    Seg {
                        label: I18n.t("dockEdge")
                        // Inside Ryoku it can also keep off the bar by itself.
                        options: (Docked.ryoku ? [["auto", "dkAuto"], ["bottom", "dkBottom"], ["top", "dkTop"], ["left", "dkLeft"], ["right", "dkRight"]] : [["bottom", "dkBottom"], ["left", "dkLeft"], ["right", "dkRight"]]).map(o => ({
                                    label: I18n.t(o[1]),
                                    value: o[0]
                                }))
                        current: Docked.edgeSet
                        onPicked: v => Docked.set("edge", "dockEdge", v)
                    }
                }
                SettingRow {
                    visible: Docked.on
                    index: 2
                    baseDelay: win.rowDelay
                    key: "dockSize"
                    desc: I18n.t("dockSizeDesc")
                    ValueSlider {
                        from: 28
                        to: 64
                        step: 1
                        value: Docked.size
                        unit: "px"
                        label: I18n.t("dockSize")
                        onMoved: v => Docked.set("size", "dockSize", v)
                    }
                }
                SettingRow {
                    visible: Docked.on
                    index: 3
                    baseDelay: win.rowDelay
                    key: "dockHide"
                    desc: I18n.t("dockHideDesc")
                    Seg {
                        label: I18n.t("dockHide")
                        options: [["never", "dkNever"], ["windows", "dkWindows"], ["always", "dkAlways"]].map(o => ({
                                    label: I18n.t(o[1]),
                                    value: o[0]
                                }))
                        current: Docked.hiding
                        onPicked: v => Docked.setHiding(v)
                    }
                }
                SettingRow {
                    visible: Docked.on
                    index: 4
                    baseDelay: win.rowDelay
                    last: true
                    key: "dockMagnify"
                    desc: I18n.t("dockMagnifyDesc")
                    OnOff {
                        current: Docked.magnify
                        onPicked: v => Docked.set("magnify", "dockMagnify", v)
                    }
                }
            }

            SettingsSection {
                key: "secWindows"

                SettingRow {
                    index: 12
                    baseDelay: win.rowDelay
                    key: "winEffect"
                    desc: I18n.t("winEffectDesc")
                    OnOff {
                        current: Settings.o.winEffect
                        onPicked: v => Settings.o.winEffect = v
                    }
                }
                SettingRow {
                    index: 13
                    baseDelay: win.rowDelay
                    key: "winShots"
                    desc: I18n.t("winShotsDesc")
                    OnOff {
                        current: Settings.o.winShots
                        onPicked: v => Settings.o.winShots = v
                    }
                }
                SettingRow {
                    index: 14
                    baseDelay: win.rowDelay
                    key: "winLive"
                    desc: I18n.t("winLiveDesc")
                    OnOff {
                        current: Settings.o.winLive
                        onPicked: v => Settings.o.winLive = v
                    }
                }
                SettingRow {
                    index: 15
                    baseDelay: win.rowDelay
                    last: true
                    key: "winDim"
                    desc: I18n.t("winDimDesc")
                    ValueSlider {
                        from: 40
                        to: 95
                        step: 1
                        value: Settings.o.winDim
                        unit: "%"
                        label: I18n.t("winDim")
                        onMoved: v => Settings.o.winDim = v
                    }
                }
            }
        }
    }

    Component {
        id: motionPage

        SettingsPage {
            pageKey: "motion"
            title: I18n.t("tab_motion")
            desc: I18n.t("motionDesc")
            kana: "動き"

            SettingsSection {
                key: "secMotion"

                SettingRow {
                    index: 0
                    baseDelay: win.rowDelay
                    key: "speed"
                    desc: I18n.t("speedDesc")
                    ValueSlider {
                        from: 25
                        to: 200
                        step: 5
                        value: Settings.o.animSpeed
                        unit: "%"
                        label: I18n.t("speed")
                        onMoved: v => Settings.o.animSpeed = v
                    }
                }

                SettingRow {
                    index: 1
                    baseDelay: win.rowDelay
                    key: "openingStar"
                    desc: I18n.t("openingStarDesc")
                    OnOff {
                        current: Settings.o.openingStar
                        onPicked: v => Settings.o.openingStar = v
                    }
                }

                SettingRow {
                    last: true
                    index: 2
                    baseDelay: win.rowDelay
                    key: "animations"
                    desc: I18n.t("animationsDesc")
                    OnOff {
                        current: Settings.o.motion
                        onPicked: v => Settings.o.motion = v
                    }
                }
            }

            SettingsSection {
                key: "secSmooth"

                SettingRow {
                    index: 3
                    baseDelay: win.rowDelay
                    key: "ambientFps"
                    desc: I18n.t("ambientFpsDesc")
                    Seg {
                        label: I18n.t("ambientFps")
                        options: [20, 30, 60].map(v => ({
                                    label: v + " fps",
                                    value: v
                                }))
                        current: Settings.o.ambientFps
                        onPicked: v => Settings.o.ambientFps = v
                    }
                }

                SettingRow {
                    index: 4
                    baseDelay: win.rowDelay
                    key: "easeOff"
                    desc: I18n.t("easeOffDesc")
                    OnOff {
                        current: Settings.o.easeOff
                        onPicked: v => Settings.o.easeOff = v
                    }
                }
                SettingRow {
                    index: 4
                    baseDelay: win.rowDelay
                    last: true
                    key: "idleRest"
                    desc: I18n.t("idleRestDesc")
                    OnOff {
                        current: Settings.o.idleRest
                        onPicked: v => Settings.o.idleRest = v
                    }
                }
            }

            SettingsSection {
                key: "secPlates"

                SettingRow {
                    index: 5
                    baseDelay: win.rowDelay
                    key: "scenes"
                    desc: I18n.t("scenesDesc")
                    OnOff {
                        current: Settings.o.scenes
                        onPicked: v => Settings.o.scenes = v
                    }
                }
                SettingRow {
                    visible: Settings.o.scenes
                    index: 6
                    baseDelay: win.rowDelay
                    key: "sceneStars"
                    desc: I18n.t("sceneStarsDesc")
                    ValueSlider {
                        from: 0
                        to: 150
                        step: 5
                        value: Settings.o.sceneStars
                        unit: "%"
                        label: I18n.t("sceneStars")
                        onMoved: v => Settings.o.sceneStars = v
                    }
                }
                SettingRow {
                    visible: Settings.o.scenes
                    index: 7
                    baseDelay: win.rowDelay
                    key: "sceneOrbits"
                    desc: I18n.t("sceneOrbitsDesc")
                    ValueSlider {
                        from: 0
                        to: 150
                        step: 5
                        value: Settings.o.sceneOrbits
                        unit: "%"
                        label: I18n.t("sceneOrbits")
                        onMoved: v => Settings.o.sceneOrbits = v
                    }
                }
                SettingRow {
                    visible: Settings.o.scenes
                    index: 8
                    baseDelay: win.rowDelay
                    key: "sceneHaze"
                    desc: I18n.t("sceneHazeDesc")
                    ValueSlider {
                        from: 0
                        to: 150
                        step: 5
                        value: Settings.o.sceneHaze
                        unit: "%"
                        label: I18n.t("sceneHaze")
                        onMoved: v => Settings.o.sceneHaze = v
                    }
                }

                SettingRow {
                    index: 5
                    baseDelay: win.rowDelay
                    key: "plateFlare"
                    desc: I18n.t("plateFlareDesc")
                    OnOff {
                        current: Settings.o.plateFlare
                        onPicked: v => Settings.o.plateFlare = v
                    }
                }
                SettingRow {
                    index: 6
                    baseDelay: win.rowDelay
                    key: "plateGrow"
                    desc: I18n.t("plateGrowDesc")
                    OnOff {
                        current: Settings.o.plateGrow
                        onPicked: v => Settings.o.plateGrow = v
                    }
                }
                SettingRow {
                    index: 7
                    baseDelay: win.rowDelay
                    key: "plateRunners"
                    desc: I18n.t("plateRunnersDesc")
                    OnOff {
                        current: Settings.o.plateRunners
                        onPicked: v => Settings.o.plateRunners = v
                    }
                }
                SettingRow {
                    index: 8
                    baseDelay: win.rowDelay
                    key: "plateOpenSpeed"
                    desc: I18n.t("plateOpenSpeedDesc")
                    ValueSlider {
                        from: 50
                        to: 200
                        step: 5
                        value: Settings.o.plateOpenSpeed
                        unit: "%"
                        label: I18n.t("plateOpenSpeed")
                        onMoved: v => Settings.o.plateOpenSpeed = v
                    }
                }
                SettingRow {
                    index: 9
                    baseDelay: win.rowDelay
                    key: "lightSweep"
                    desc: I18n.t("lightSweepDesc")
                    OnOff {
                        current: Settings.o.lightSweep
                        onPicked: v => Settings.o.lightSweep = v
                    }
                }
                SettingRow {
                    visible: Settings.o.lightSweep
                    index: 10
                    baseDelay: win.rowDelay
                    key: "sweepEvery"
                    desc: I18n.t("sweepEveryDesc")
                    ValueSlider {
                        from: 6
                        to: 60
                        value: Settings.o.sweepEvery
                        unit: " s"
                        label: I18n.t("sweepEvery")
                        onMoved: v => Settings.o.sweepEvery = v
                    }
                }
                SettingRow {
                    visible: Settings.o.lightSweep
                    index: 11
                    baseDelay: win.rowDelay
                    key: "sweepStrength"
                    desc: I18n.t("sweepStrengthDesc")
                    ValueSlider {
                        from: 20
                        to: 200
                        step: 5
                        value: Settings.o.sweepStrength
                        unit: "%"
                        label: I18n.t("sweepStrength")
                        onMoved: v => Settings.o.sweepStrength = v
                    }
                }
                SettingRow {
                    visible: Settings.o.lightSweep
                    index: 12
                    baseDelay: win.rowDelay
                    key: "sweepColor"
                    desc: I18n.t("sweepColorDesc")
                    Row {
                        spacing: Theme.s2
                        HuePick {
                            anchors.verticalCenter: parent.verticalCenter
                            value: Settings.o.sweepColor !== "" ? Settings.o.sweepColor : "#ffffff"
                            onPicked: hex => Settings.o.sweepColor = hex
                        }
                        Btn {
                            ends: false
                            anchors.verticalCenter: parent.verticalCenter
                            text: I18n.t("white")
                            selected: Settings.o.sweepColor === ""
                            onClicked: Settings.o.sweepColor = ""
                        }
                    }
                }
                SettingRow {
                    last: true
                    index: 13
                    baseDelay: win.rowDelay
                    key: "plateRim"
                    desc: I18n.t("plateRimDesc")
                    ValueSlider {
                        from: 0
                        to: 200
                        step: 5
                        value: Settings.o.plateRim
                        unit: "%"
                        label: I18n.t("plateRim")
                        onMoved: v => Settings.o.plateRim = v
                    }
                }
            }
        }
    }

    Component {
        id: regionPage

        SettingsPage {
            pageKey: "region"
            title: I18n.t("tab_region")
            desc: I18n.t("regionDesc")
            kana: "地域"

            SettingsSection {
                key: "tab_language"

                SettingRow {
                    last: true
                    index: 0
                    baseDelay: win.rowDelay
                    key: "interfaceLanguage"
                    desc: I18n.t("interfaceLanguageDesc")
                    Seg {
                        label: I18n.t("interfaceLanguage")
                        options: [
                            {
                                label: I18n.t("langAuto"),
                                value: "auto"
                            },
                            {
                                label: "Română",
                                value: "ro"
                            },
                            {
                                label: "English",
                                value: "en"
                            },
                            {
                                label: Theme.cjk ? "日本語" : "Japanese",
                                value: "ja"
                            }
                        ]
                        current: Settings.o.language
                        onPicked: v => Settings.o.language = v
                    }
                }
            }

            SettingsSection {
                key: "secPlace"

                SettingRow {
                    index: 0
                    baseDelay: win.rowDelay
                    key: "city"
                    desc: Privacy.on ? Privacy.dots : Settings.o.city + " · " + Settings.o.latitude.toFixed(2) + ", " + Settings.o.longitude.toFixed(2)
                    Row {
                        spacing: Theme.s2
                        Field {
                            id: cityField
                            secret: true
                            width: 220
                            placeholderText: Privacy.mask(Settings.o.city)
                            onAccepted: Weather.locate(text)
                        }
                        Btn {
                            ends: false
                            text: I18n.t("search")
                            onClicked: Weather.locate(cityField.text)
                        }
                    }
                }

                SettingRow {
                    last: true
                    index: 1
                    baseDelay: win.rowDelay
                    key: "units"
                    desc: I18n.t("unitsDesc")
                    Seg {
                        label: I18n.t("units")
                        options: [
                            {
                                label: "°C",
                                value: "c"
                            },
                            {
                                label: "°F",
                                value: "f"
                            }
                        ]
                        current: Settings.o.units
                        onPicked: v => Settings.o.units = v
                    }
                }
            }
        }
    }

    Component {
        id: systemPage

        SettingsPage {
            pageKey: "system"
            id: sys
            property bool armReset: false
            title: I18n.t("tab_system")
            desc: I18n.t("systemDesc")
            kana: "系"

            SettingsSection {
                key: "secNotifs"

                SettingRow {
                    index: 0
                    visible: ShellState.standalone
                    baseDelay: win.rowDelay
                    key: "notifDaemon"
                    desc: I18n.t("notifDaemonDesc")
                    OnOff {
                        current: Settings.o.notifServer
                        onPicked: v => Settings.o.notifServer = v
                    }
                }

                SettingRow {
                    index: 1
                    baseDelay: win.rowDelay
                    key: "dnd"
                    desc: I18n.t("dndDesc")
                    OnOff {
                        current: Notifs.dnd
                        onPicked: v => Notifs.setDnd(v)
                    }
                }
                SettingRow {
                    index: 2
                    baseDelay: win.rowDelay
                    key: "popSide"
                    desc: I18n.t("popSideDesc")
                    Seg {
                        label: I18n.t("popSide")
                        options: [["left", "sideLeft"], ["center", "sideCenter"], ["right", "sideRight"]].map(o => ({
                                    value: o[0],
                                    label: I18n.t(o[1])
                                }))
                        current: Settings.o.popSide
                        onPicked: v => Settings.o.popSide = v
                    }
                }
                SettingRow {
                    index: 3
                    baseDelay: win.rowDelay
                    key: "popStay"
                    desc: I18n.t("popStayDesc")
                    ValueSlider {
                        from: 3
                        to: 15
                        step: 1
                        value: Settings.o.popStay
                        unit: " s"
                        label: I18n.t("popStay")
                        onMoved: v => Settings.o.popStay = v
                    }
                }
                SettingRow {
                    index: 4
                    baseDelay: win.rowDelay
                    last: true
                    key: "popEffect"
                    desc: I18n.t("popEffectDesc")
                    OnOff {
                        current: Settings.o.popEffect
                        onPicked: v => Settings.o.popEffect = v
                    }
                }
            }

            SettingsSection {
                key: "secAlarms"

                AlarmList {
                    x: 20
                    width: parent.width - 40
                }
                SettingRow {
                    index: 5
                    baseDelay: win.rowDelay
                    key: "alarmSound"
                    desc: Settings.o.alarmSound === "custom" && Settings.o.alarmFile !== "" && !Privacy.on ? Settings.o.alarmFile.split("/").pop() : I18n.t("alarmSoundDesc")
                    Row {
                        spacing: 8

                        Stepper {
                            anchors.verticalCenter: parent.verticalCenter
                            label: I18n.t("alarmSound")
                            options: ["auto", "ice", "bell", "soft", "custom", "none"].map(n => ({
                                        value: n,
                                        label: I18n.t("snd_" + n)
                                    }))
                            current: Settings.o.alarmSound
                            onPicked: v => {
                                Settings.o.alarmSound = v;
                                if (v === "custom" && Settings.o.alarmFile === "")
                                    soundPick.ask();
                            }
                        }
                        Btn {
                            ends: false
                            visible: Settings.o.alarmSound === "custom"
                            text: I18n.t("alPick")
                            icon: "music"
                            onClicked: soundPick.ask()
                        }
                        Btn {
                            ends: false
                            visible: Settings.o.alarmSound !== "none"
                            text: I18n.t(Alarms.trying || Alarms.playing ? "alStop" : "alTry")
                            icon: "play"
                            onClicked: Alarms.attempt()
                        }
                        Cmd {
                            id: soundPick
                            function ask() {
                                ShellState.settingsAside = true;
                                soundPick.run(["sh", "-c", 'dir=$(xdg-user-dir MUSIC 2>/dev/null); [ -d "$dir" ] || dir="$HOME"; ' + 'if command -v zenity >/dev/null; then zenity --file-selection --title="$1" --filename="$dir/" --file-filter="Audio | *.mp3 *.ogg *.oga *.opus *.wav *.flac *.m4a *.aac *.MP3 *.WAV *.FLAC"; ' + 'elif command -v kdialog >/dev/null; then kdialog --title "$1" --getopenfilename "$dir" "audio/mpeg audio/ogg audio/x-wav audio/flac audio/mp4"; fi', "sh", I18n.t("alPick")], out => {
                                    ShellState.settingsAside = false;
                                    const path = String(out).trim();
                                    if (path !== "") {
                                        Settings.o.alarmFile = path;
                                        Settings.o.alarmSound = "custom";
                                    }
                                });
                            }
                        }
                    }
                }
                SettingRow {
                    index: 6
                    baseDelay: win.rowDelay
                    last: true
                    key: "alarmVolume"
                    desc: I18n.t("alarmVolumeDesc")
                    ValueSlider {
                        from: 10
                        to: 100
                        step: 5
                        value: Settings.o.alarmVolume
                        unit: "%"
                        label: I18n.t("alarmVolume")
                        onMoved: v => Settings.o.alarmVolume = v
                    }
                }
            }

            SettingsSection {
                key: "secPrivacy"

                SettingRow {
                    index: 2
                    baseDelay: win.rowDelay
                    key: "streaming"
                    desc: I18n.t("streamingDesc")
                    OnOff {
                        current: Settings.o.streaming
                        onPicked: v => Privacy.set(v)
                    }
                }
                SettingRow {
                    index: 0
                    baseDelay: win.rowDelay
                    key: "lockOwn"
                    desc: I18n.t(ShellState.standalone ? "lockOwnDesc" : "lockRyokuDesc")
                    OnOff {
                        visible: ShellState.standalone
                        current: Settings.o.lockOwn
                        onPicked: v => Settings.o.lockOwn = v
                    }
                }
                SettingRow {
                    index: 1
                    baseDelay: win.rowDelay
                    key: "lockBreak"
                    desc: I18n.t("lockBreakDesc")
                    Row {
                        spacing: 10
                        Btn {
                            ends: false
                            anchors.verticalCenter: parent.verticalCenter
                            visible: Settings.o.lockBreak
                            text: I18n.t("lockTry")
                            onClicked: ShellState.welcomeShow++
                        }
                        OnOff {
                            anchors.verticalCenter: parent.verticalCenter
                            current: Settings.o.lockBreak
                            onPicked: v => Settings.o.lockBreak = v
                        }
                    }
                }
                SettingRow {
                    index: 2
                    baseDelay: win.rowDelay
                    key: "lockName"
                    desc: I18n.t("lockNameDesc")
                    OnOff {
                        current: Settings.o.lockName
                        onPicked: v => Settings.o.lockName = v
                    }
                }
                SettingRow {
                    last: true
                    index: 3
                    baseDelay: win.rowDelay
                    key: "streamAuto"
                    desc: I18n.t("streamAutoDesc")
                    OnOff {
                        current: Settings.o.streamAuto
                        onPicked: v => Settings.o.streamAuto = v
                    }
                }
            }

            SettingsSection {
                key: "secUpdates"

                SettingRow {
                    index: 1
                    baseDelay: win.rowDelay
                    key: "updates"
                    desc: I18n.t(!Updates.able ? "updatesStore" : Updates.test ? "updatesDesc" : "updatesTell")
                    Seg {
                        visible: Updates.able
                        label: I18n.t("updates")
                        options: [["auto", "upAuto"], ["tell", "upTell"], ["off", "upOff"]].filter(o => Updates.test || o[0] !== "auto").map(o => ({
                                    value: o[0],
                                    label: I18n.t(o[1])
                                }))
                        current: Updates.mode
                        onPicked: v => Settings.o.updates = v
                    }
                }
                SettingRow {
                    last: true
                    index: 2
                    baseDelay: win.rowDelay
                    key: "upRow"
                    label: "SparkFrost " + Updates.version
                    desc: !Updates.able ? "" : Updates.applying ? I18n.t("upBusy") : Updates.checking ? I18n.t("healthChecking") : Updates.held !== "" ? I18n.t("upHeld_" + Updates.held) : Updates.there ? I18n.t("upThere").arg(Updates.next) + (Updates.title !== "" ? ": " + Updates.title : "") : Updates.looked ? I18n.t("upNone") : I18n.t("upNotYet")
                    Row {
                        visible: Updates.able
                        spacing: Theme.s2
                        Btn {
                            ends: false
                            visible: Updates.there
                            enabledState: !Updates.applying
                            primary: true
                            text: I18n.t("upGo")
                            onClicked: Updates.apply()
                        }
                        Btn {
                            ends: false
                            enabledState: !Updates.checking && !Updates.applying
                            text: I18n.t("healthCheck")
                            onClicked: Updates.check()
                        }
                    }
                }
            }

            SettingsSection {
                key: "secHealth"

                SettingRow {
                    index: 2
                    baseDelay: win.rowDelay
                    key: "healthRow"
                    desc: !Health.known ? I18n.t("healthChecking") : Health.broken !== "" ? I18n.t("healthBrokenBody") : Health.mismatch ? I18n.t("healthQtBody").arg(Health.builtQt).arg(Health.systemQt) : Health.stale ? I18n.t("healthStaleBody") : I18n.t("healthOk")
                    Row {
                        spacing: Theme.s2
                        Btn {
                            ends: false
                            visible: Health.stale && Health.canRestart
                            primary: true
                            text: I18n.t("healthRestart")
                            onClicked: Health.restart()
                        }
                        Btn {
                            ends: false
                            text: Health.checking ? I18n.t("healthChecking") : I18n.t("healthCheck")
                            onClicked: Health.check()
                        }
                    }
                }
                SettingRow {
                    last: true
                    index: 3
                    baseDelay: win.rowDelay
                    key: "crashRow"
                    desc: !Health.known ? I18n.t("healthChecking") : (Health.lastCrash === null ? I18n.t("crashNone") : I18n.t("crashLast").arg(Health.crashes.length).arg(I18n.cap(I18n.shortDate(new Date(Health.lastCrash.time))) + " " + I18n.time(new Date(Health.lastCrash.time), false)).arg((Health.lastCrash.signal || "?") + (Health.lastCrash.where !== "" ? " · " + Health.lastCrash.where : "")))
                    Txt {
                        text: Health.crashes.length
                        mono: true
                        font.pixelSize: 18
                        color: Health.crashes.length > 0 ? Theme.critical : Theme.text2
                    }
                }
            }

            SettingsSection {
                key: "secPower"

                SettingRow {
                    index: 16
                    baseDelay: win.rowDelay
                    key: "powerTry"
                    desc: I18n.t("powerTryDesc")
                    Btn {
                        ends: false
                        text: I18n.t("powerTry")
                        onClicked: {
                            const on = ShellState.settingsScreen?.name ?? "";
                            ShellState.settingsOpen = false;
                            Session.ask(on);
                        }
                    }
                }
                SettingRow {
                    index: 17
                    baseDelay: win.rowDelay
                    key: "powerEffect"
                    desc: I18n.t("powerEffectDesc")
                    OnOff {
                        current: Settings.o.powerEffect
                        onPicked: v => Settings.o.powerEffect = v
                    }
                }
                SettingRow {
                    index: 18
                    baseDelay: win.rowDelay
                    key: "powerAsk"
                    desc: I18n.t("powerAskDesc")
                    OnOff {
                        current: Settings.o.powerAsk
                        onPicked: v => Settings.o.powerAsk = v
                    }
                }
                SettingRow {
                    index: 19
                    baseDelay: win.rowDelay
                    key: "powerSkip"
                    desc: I18n.t("powerSkipDesc")
                    Row {
                        spacing: 6
                        Repeater {
                            model: [["lock", "lock", "lock"], ["suspend", "moon", "lnSleep"], ["logout", "logout", "logout"], ["reboot", "reboot", "reboot"], ["shutdown", "power", "shutdown"]]
                            delegate: IconBtn {
                                id: choice
                                required property var modelData
                                readonly property bool kept: !Array.from(Settings.o.powerSkip).includes(choice.modelData[0])
                                icon: choice.modelData[1]
                                label: I18n.t(choice.modelData[2])
                                active: choice.kept
                                opacity: choice.kept ? 1 : 0.45
                                onClicked: {
                                    const rest = Array.from(Settings.o.powerSkip).filter(k => k !== choice.modelData[0]);
                                    // One at least stays.
                                    if (choice.kept && rest.length < 4)
                                        rest.push(choice.modelData[0]);
                                    Settings.o.powerSkip = rest;
                                }
                            }
                        }
                    }
                }
                SettingRow {
                    index: 20
                    baseDelay: win.rowDelay
                    last: true
                    key: "powerDim"
                    desc: I18n.t("powerDimDesc")
                    ValueSlider {
                        from: 40
                        to: 95
                        step: 1
                        value: Settings.o.powerDim
                        unit: "%"
                        label: I18n.t("powerDim")
                        onMoved: v => Settings.o.powerDim = v
                    }
                }
            }

            SettingsSection {
                key: "secPresets"

                SettingRow {
                    index: 1
                    baseDelay: win.rowDelay
                    key: "guide"
                    desc: I18n.t("guideDesc")
                    Btn {
                        ends: false
                        text: I18n.t("guideOpenIt")
                        onClicked: {
                            ShellState.settingsOpen = false;
                            ShellState.guideOpen = true;
                        }
                    }
                }
                SettingRow {
                    index: 2
                    baseDelay: win.rowDelay
                    key: "bkSave"
                    desc: I18n.t("bkSaveDesc")
                    Btn {
                        ends: false
                        text: I18n.t("bkNow")
                        primary: true
                        onClicked: Backups.save("mine", null)
                    }
                }
                BackupList {
                    x: 20
                    width: parent.width - 40
                }

                SettingRow {
                    index: 3
                    baseDelay: win.rowDelay
                    key: "exportPreset"
                    desc: I18n.t("exportPresetDesc")
                    Row {
                        spacing: Theme.s2
                        Btn {
                            ends: false
                            text: I18n.t("exportAll")
                            onClicked: Backups.write("~/sparkfrost-settings.json", true)
                        }
                        Btn {
                            ends: false
                            text: I18n.t("exportShare")
                            onClicked: Backups.write("~/sparkfrost-preset.json", false)
                        }
                    }
                }

                SettingRow {
                    index: 4
                    baseDelay: win.rowDelay
                    key: "importPreset"
                    desc: I18n.t("importPresetDesc")
                    Row {
                        spacing: Theme.s2
                        Field {
                            id: importField
                            width: 220
                            placeholderText: "~/sparkfrost-settings.json"
                            onAccepted: Backups.open(importField.text || importField.placeholderText)
                        }
                        Btn {
                            ends: false
                            text: I18n.t("import")
                            onClicked: Backups.open(importField.text || importField.placeholderText)
                        }
                    }
                }

                SettingRow {
                    last: true
                    index: 5
                    baseDelay: win.rowDelay
                    key: "resetAll"
                    desc: I18n.t("resetAllDesc")
                    Btn {
                        ends: false
                        text: sys.armReset ? I18n.t("confirm") : I18n.t("reset")
                        primary: sys.armReset
                        onClicked: {
                            if (sys.armReset) {
                                Backups.reset();
                                sys.armReset = false;
                            } else {
                                sys.armReset = true;
                            }
                        }
                    }
                }
            }
        }
    }

    PictureBrowser {
        id: browser
        anchors.fill: parent
        z: 99
    }

    ImageFramer {
        id: framer
        anchors.fill: parent
        z: 100
        onApplied: frame => {
            if (win.framing === "avatar") {
                Settings.o.avatar = win.framingPath;
                Settings.o.avatarFrame = frame;
            } else {
                Settings.o.banner = win.framingPath;
                Settings.o.bannerFrame = frame;
            }
        }
    }

    component OnOff: Seg {
        label: ""
        options: [
            {
                label: I18n.t("on"),
                value: true
            },
            {
                label: I18n.t("off"),
                value: false
            }
        ]
    }

    component ValueSlider: Row {
        id: vs
        property real from: 0
        property real to: 100
        property real step: 1
        property real value: 0
        property string unit: ""
        property string label: ""
        signal moved(real value)

        spacing: Theme.s4

        Slider {
            wheels: false
            anchors.verticalCenter: parent.verticalCenter
            width: 264
            from: vs.from
            to: vs.to
            step: vs.step
            value: vs.value
            label: vs.label
            onMoved: v => vs.moved(v)
        }
        Txt {
            anchors.verticalCenter: parent.verticalCenter
            width: 56
            horizontalAlignment: Text.AlignRight
            text: Math.round(vs.value) + vs.unit
            mono: true
            color: Theme.text2
        }
    }
}
