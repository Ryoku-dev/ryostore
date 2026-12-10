import QtQuick
import Quickshell
import "styles"
import "styles/prefs.js" as Store
import "launcherlib/config.js" as Config
import "parts"
import "pages"

// Window content: the side menu and the page, all drawn in the active style. The
// theme is changed only from a click here: nothing watches it or applies it
// again, so a theme chosen later elsewhere stays.
Item {
    id: root

    // the theme id for "colours follow the wallpaper"
    readonly property string wallpaperTheme: "Wallpaper"
    readonly property string schemePrefix: "yu-"
    readonly property int sideWidth: 264
    // below this the page scrolls sideways instead of squeezing
    readonly property int pageMin: 720

    property string page: "estilo"        // estilo | launcher | dock | barra | notificacoes
    // the result of the last action, kept as a key so it follows the language:
    // {text, args} and, for a failed command, unstarted or code and detail
    property var note: null
    readonly property string message: root.note ? root.compose(root.note) : ""
    property bool failed: false

    readonly property alias background: appLook.surface
    readonly property alias imagePicker: picker

    // what the pages read
    readonly property var styleIds: YuStyle.ids
    readonly property string styleId: YuStyle.currentId
    readonly property var launcher: launcherStore.value
    readonly property var dock: dockStore.value
    readonly property var bar: barStore.value
    readonly property var osd: osdStore.value
    // the three workspace models of each style, "a" to "c"
    readonly property var workspaceModels: ({
        "oriental-brutalismo": [appLook.t("Red plate"), appLook.t("Stamped seal"), appLook.t("Type only")],
        "galdr": [appLook.t("Runes on plates"), appLook.t("Crystals"), appLook.t("Rune sight")],
        "shizuka": [appLook.t("Ink drops"), appLook.t("Ensō circles"), appLook.t("Brush numbers")]
    })
    function workspaceModel(styleId, key) {
        return (root.workspaceModels[styleId] || [])["abc".indexOf(key)] || "";
    }
    readonly property bool useStyleColors: settings.useStyleColors
    readonly property bool darkTerminal: terminal.on
    // the monitor the top bar page is editing; "" is all of them
    property string barMonitor: ""
    property var screenNames: Quickshell.screens.map(s => s.name)
    readonly property bool themeBusy: themeRunner.busy
    readonly property bool notifyBusy: notifyRunner.busy

    function styleObject(id) { return styles.byId(id); }
    function styleName(id) { return styles.byId(id).name; }

    function compose(note) {
        const text = appLook.t(note.text, note.args);
        if (note.unstarted)
            return appLook.t("%1: the required program could not be started.", [text]);
        if (note.code === undefined)
            return text;
        return appLook.t("%1 (code %2)", [text, note.code]) + (note.detail ? ": " + note.detail : ".");
    }

    // `note` null clears the line.
    function report(ok, note) {
        root.failed = !ok;
        root.note = note;
        if (ok && note)
            fade.restart();
        else
            fade.stop();
    }
    function saveFailed(path) {
        root.report(false, { text: appLook.mark("Could not save %1."), args: [path] });
    }

    function chooseStyle(id) {
        if (themeRunner.busy)
            return;
        YuStyle.setStyle(id);
        root.report(true, null);
        if (settings.useStyleColors)
            themeRunner.run(["ryoku-shell", "theme", root.schemePrefix + id],
                appLook.mark("Style colours applied."), appLook.mark("Could not apply the style colours"));
    }

    function setUseStyleColors(value) {
        root.report(true, null);
        settings.setUseStyleColors(value);
    }

    function setDarkTerminal(value) {
        root.report(true, null);
        terminal.set(value);
    }

    function restoreWallpaperColors() {
        root.report(true, null);
        themeRunner.run(["ryoku-shell", "theme", root.wallpaperTheme],
            appLook.mark("The theme is back to the wallpaper colours."),
            appLook.mark("Could not go back to the wallpaper colours"));
    }

    function sendTestNotification() {
        root.report(true, null);
        notifyRunner.run(["notify-send", "-a", "Yu Settings", appLook.t("Test notification"),
            appLook.t("Current style: %1", [YuStyle.current.name])],
            appLook.mark("Notification sent."), appLook.mark("Could not send the notification"));
    }

    function setLauncher(key, value) {
        root.report(true, null);
        launcherStore.set(key, value);
    }
    function resetLauncher() {
        root.report(true, null);
        launcherStore.reset();
    }
    function setDock(key, value) {
        root.report(true, null);
        dockStore.set(key, value);
    }
    function resetDock() {
        root.report(true, null);
        dockStore.reset();
    }
    function setBar(key, value) {
        root.report(true, null);
        barStore.set(key, value);
    }
    function resetBar() {
        root.report(true, null);
        barStore.reset();
    }
    function setOsd(key, value) {
        root.report(true, null);
        osdStore.set(key, value);
    }
    function pickImage() { picker.open(); }

    onPageChanged: {
        root.barMonitor = "";
        flick.contentX = 0;
        flick.contentY = 0;
    }

    Look { id: appLook }
    LanguageFollow {}
    StyleLoader { id: styles }

    AppSettings {
        id: settings
        onSaveError: root.saveFailed(settings.path)
    }

    StyleSettings {
        id: launcherStore
        name: "launcher.json"
        keys: Object.keys(Config.DEFAULTS)
        normalize: Config.normalize
        styleId: YuStyle.currentId
        onSaveError: root.saveFailed(launcherStore.path)
    }

    StyleSettings {
        id: dockStore
        name: "dock.json"
        keys: Store.DOCK_KEYS
        normalize: Store.dock
        styleId: YuStyle.currentId
        onSaveError: root.saveFailed(dockStore.path)
    }

    StyleSettings {
        id: barStore
        monitor: root.barMonitor
        name: "bar.json"
        keys: Store.BAR_KEYS
        normalize: Store.bar
        styleId: YuStyle.currentId
        onSaveError: root.saveFailed(barStore.path)
    }

    StyleSettings {
        id: osdStore
        name: "osd.json"
        keys: Store.OSD_KEYS
        normalize: Store.osd
        styleId: YuStyle.currentId
        onSaveError: root.saveFailed(osdStore.path)
    }

    TerminalDark {
        id: terminal
        styleId: YuStyle.currentId
        onSaveError: path => root.saveFailed(path)
    }

    CommandRunner {
        id: themeRunner
        onDone: (ok, note) => root.report(ok, note)
    }

    CommandRunner {
        id: notifyRunner
        onDone: (ok, note) => root.report(ok, note)
    }

    // success messages leave on their own; errors stay until the next action
    Timer {
        id: fade
        interval: 4000
        onTriggered: root.note = null
    }

    Rectangle { anchors.fill: parent; color: appLook.surface }

    // Shizuka's ink: rings in the top corner, a large character at the foot
    Item {
        anchors.fill: parent
        anchors.leftMargin: root.sideWidth
        visible: appLook.ink
        clip: true
        Repeater {
            model: [190, 140, 100, 55]
            Rectangle {
                required property int modelData
                x: parent.width - modelData
                y: -modelData
                width: 2 * modelData
                height: 2 * modelData
                radius: modelData
                color: appLook.alpha(appLook.text, 0.025)
            }
        }
        Text {
            anchors.right: parent.right
            anchors.bottom: parent.bottom
            anchors.rightMargin: 8
            anchors.bottomMargin: -40
            text: appLook.glyphs.charAt(1)
            color: appLook.alpha(appLook.text, 0.05)
            font.family: appLook.serif
            font.weight: Font.Bold
            font.pixelSize: 172
        }
    }

    Flickable {
        id: flick
        objectName: "page-scroll"
        x: root.sideWidth
        width: parent.width - x
        height: parent.height
        contentWidth: Math.max(width, sheet.width + 80)
        contentHeight: Math.max(height, sheet.height)
        boundsBehavior: Flickable.StopAtBounds
        flickableDirection: Flickable.HorizontalAndVerticalFlick
        clip: true

        Loader {
            id: sheet
            x: 40
            width: Math.max(root.pageMin, Math.min(1100, flick.width - 80))
            sourceComponent: root.page === "launcher" ? launcherPage
                : root.page === "dock" ? dockPage
                : root.page === "barra" ? barPage
                : root.page === "notificacoes" ? notifyPage : stylePage

            // a new page arrives: Brutalismo slides it in hard without a fade,
            // Galdr fades it up quickly, Shizuka lets it surface slowly
            property real arrive: 1
            opacity: appLook.brutal ? 1 : sheet.arrive
            transform: Translate {
                x: appLook.brutal ? Math.round(-18 * (1 - sheet.arrive)) : 0
                y: appLook.brutal ? 0 : Math.round(14 * (1 - sheet.arrive))
            }
            onLoaded: if (appLook.lively) arrival.restart()
            NumberAnimation {
                id: arrival
                target: sheet; property: "arrive"; from: 0; to: 1
                duration: appLook.brutal ? 140 : appLook.galdr ? 280 : 480
                easing.type: appLook.brutal ? Easing.OutQuart : appLook.galdr ? Easing.OutCubic : Easing.OutSine
            }
        }
    }

    // where you are in a page larger than the window
    Rectangle {
        visible: flick.contentHeight > flick.height + 1
        anchors.right: parent.right
        anchors.rightMargin: 3
        y: flick.visibleArea.yPosition * flick.height
        width: 4
        height: flick.visibleArea.heightRatio * flick.height
        radius: 2
        color: appLook.lineStrong
    }
    Rectangle {
        visible: flick.contentWidth > flick.width + 1
        anchors.bottom: parent.bottom
        anchors.bottomMargin: 3
        x: flick.x + flick.visibleArea.xPosition * flick.width
        width: flick.visibleArea.widthRatio * flick.width
        height: 4
        radius: 2
        color: appLook.lineStrong
    }

    Component { id: stylePage; StylePage { look: appLook; panel: root } }
    Component { id: launcherPage; LauncherPage { look: appLook; panel: root } }
    Component { id: dockPage; DockPage { look: appLook; panel: root } }
    Component { id: barPage; BarPage { look: appLook; panel: root } }
    Component { id: notifyPage; NotifyPage { look: appLook; panel: root } }

    SideBar {
        width: root.sideWidth
        height: parent.height
        look: appLook
        panel: root
    }

    // the result of the last action
    Plate {
        objectName: "status"
        visible: root.message !== ""
        anchors.horizontalCenter: flick.horizontalCenter
        anchors.bottom: parent.bottom
        anchors.bottomMargin: 12
        width: Math.min(flick.width - 48, status.implicitWidth + 36)
        height: status.height + 20
        look: appLook
        corner: appLook.controlRadius(height)
        facet: 8
        fill: appLook.surface
        stroke: root.failed ? appLook.alarm : appLook.lineStrong
        line: 1
        Label {
            id: status
            anchors.centerIn: parent
            width: Math.min(implicitWidth, flick.width - 84)
            wrapMode: Text.Wrap
            maximumLineCount: 3
            elide: Text.ElideRight
            look: appLook
            text: root.message
            color: root.failed ? appLook.alarm : appLook.text
            font.pixelSize: 13
        }
    }

    ImagePicker {
        id: picker
        anchors.fill: parent
        look: appLook
        onPicked: path => root.setLauncher("image", path)
    }
}
