import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Io
import "../../"
import "../../reusables"
import "../../reusables/guide"

// Ryoku: upstream ships these fonts with its shell. Ryoku fetches them from the
// maker only when asked, and shows each one's licence.
ColumnLayout {
    id: makerFonts
    required property var tab
    readonly property var rootObj: tab.rootObj
    property var listed: []
    property string from: ""
    property bool expanded: false
    property string problem: ""
    readonly property bool complete: listed.length > 0 && ThemeBackend.makerFileCount >= listed.length
    Layout.fillWidth: true
    spacing: rootObj.s(6)

    FileView {
        path: Qt.resolvedUrl("../../assets/fonts.json")
        onLoaded: {
            let pinned = JSON.parse(text());
            makerFonts.from = pinned.from;
            makerFonts.listed = pinned.fonts;
        }
    }

    Process {
        id: fetcher
        command: ["python3", "-B", Caching.scriptsPath + "/get_fonts.py"]
        onStarted: makerFonts.problem = ""
        stderr: StdioCollector {
            onStreamFinished: makerFonts.problem = text.trim()
        }
        onExited: ThemeBackend.rescanMakerFonts()
    }

    Connections {
        target: ThemeBackend
        function onMakerFamiliesChanged() {
            makerFonts.tab.availableFonts = [];
            makerFonts.tab.loadAvailableFonts();
        }
    }

    SettingsRow {
        rootObj: makerFonts.rootObj
        settingId: "maker_fonts"
        icon: "󰛖"
        title: "Serpantinum's fonts"
        description: fetcher.running ? "Getting them from the maker: " + ThemeBackend.makerFileCount + " of " + makerFonts.listed.length
            : makerFonts.problem !== "" ? makerFonts.problem
            : makerFonts.complete ? "All here. Pick one in the Font list."
            : "36 fonts, 99 MB, fetched from the maker when you press Get them. Each one's licence is in the list."
        searchKeywords: "font download maker nerd licence"

        ClickButton {
            implicitHeight: makerFonts.rootObj.s(32)
            horizontalPadding: makerFonts.rootObj.s(12)
            buttonText: makerFonts.expanded ? "Hide list" : "Show list"
            textFontSize: makerFonts.rootObj.s(11)
            accentColor: ThemeBackend.surface0
            textColor: ThemeBackend.text
            cornerRadius: ThemeBackend.borderRadius
            onClicked: makerFonts.expanded = !makerFonts.expanded
        }

        ClickButton {
            visible: !makerFonts.complete && !fetcher.running
            implicitHeight: makerFonts.rootObj.s(32)
            horizontalPadding: makerFonts.rootObj.s(12)
            buttonText: "Get them"
            textFontSize: makerFonts.rootObj.s(11)
            accentColor: ThemeBackend.mauve
            textColor: ThemeBackend.crust
            cornerRadius: ThemeBackend.borderRadius
            onClicked: fetcher.running = true
        }
    }

    Text {
        visible: makerFonts.expanded
        Layout.fillWidth: true
        Layout.leftMargin: makerFonts.rootObj.s(48)
        wrapMode: Text.WordWrap
        text: "SF Pro Display, SF Mono and the TT Commons Pro demo are left out: their licences do not allow it. Apple's two are on Apple's own site for whoever may use them."
        color: ThemeBackend.text
        font.family: ThemeBackend.fontFamily
        font.pixelSize: makerFonts.rootObj.s(10)
    }

    Repeater {
        model: makerFonts.expanded ? makerFonts.listed : []

        Text {
            required property var modelData
            Layout.fillWidth: true
            Layout.leftMargin: makerFonts.rootObj.s(48)
            wrapMode: Text.WordWrap
            text: modelData.family + "  (" + modelData.file + ")  " + modelData.licence
            color: ThemeBackend.subtext0
            font.family: ThemeBackend.fontFamily
            font.pixelSize: makerFonts.rootObj.s(10)
        }
    }
}
