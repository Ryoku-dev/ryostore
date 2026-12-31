import QtQuick
import Quickshell
import "../../common"
import "../../common/widgets"
import "../../../services"
import "../../common/functions/PluginRepos.js" as PR

// About > Get plugins: SekaiPop's plugin list (plugins.json in the maker's repository),
// searchable, one key to install. Ryoku: installing waits for the person to accept that the
// plugins are made by others, and only the maker's list installs (no From a URL).
//
// An install shows git's progress, then what's next (turn the bar entry on, place the widget,
// its settings), or what went wrong. Offline, the list is the last copy and installs wait.
SectionCard {
    id: card

    // The SettingsPage it is on (its host opens Edit Desktop).
    property var settingsPage: null

    title: "Get plugins"
    icon: "storefront"

    readonly property string version: UpdateService.version
    readonly property bool offline: PluginRepoService.listStatus === "offline" || PluginRepoService.listStatus === "error"
    readonly property var results: PR.search(PluginRepoService.entries, search.text)

    property double now: Date.now()
    Timer {
        interval: 60000
        running: card.visible
        repeat: true
        triggeredOnStart: true
        onTriggered: card.now = Date.now()
    }

    // The list is fetched when the card is first shown (not at start-up: nothing here touches
    // the network until someone opens About / Update).
    onVisibleChanged: {
        if (visible && PluginRepoService.listStatus === "idle")
            PluginRepoService.fetchList()
    }

    function installedKey(repo) {
        return !!PluginRepoService.lock.repos[repo]
    }

    function placeIt() {
        if (card.settingsPage && card.settingsPage.host)
            card.settingsPage.host.desktopEditRequested()
    }

    function screenName() {
        return QsWindow.window && QsWindow.window.screen ? QsWindow.window.screen.name : ""
    }

    PluginNote {
        visible: !PluginRepoService.agreed
        width: card.innerWidth
        kind: "warn"
        icon: "gpp_maybe"
        text: "These plugins are made by others and not checked by Ryoku. A plugin runs with your rights and can reach your files and the network. Nothing is installed until you say so. The first install also downloads the rest of the maker's icons."

        SettingChip {
            capH: 36
            fontSize: 14
            label: "I understand, show them"
            icon: "check"
            onClicked: PluginRepoService.agree()
        }
    }

    // ===== where the list comes from =====
    Item {
        visible: PluginRepoService.agreed
        width: card.innerWidth
        height: 30

        Row {
            spacing: 8
            anchors.verticalCenter: parent.verticalCenter

            MaterialIcon {
                anchors.verticalCenter: parent.verticalCenter
                size: 17
                name: "link"
                color: mt.pInkSub
            }

            Text {
                anchors.verticalCenter: parent.verticalCenter
                text: PluginRepoService.listStatus === "fetching" && PluginRepoService.entries.length === 0
                    ? "Fetching the list…"
                    : (PluginRepoService.entries.length === 1 ? "1 plugin" : PluginRepoService.entries.length + " plugins")
                        + " on SekaiPop's list, by their makers, not checked by Ryoku"
                color: mt.pInkSub
                font.family: mt.fontFamily
                font.pixelSize: 14
                font.weight: Font.DemiBold
            }
        }

        // the maker's list itself
        MouseArea {
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: Qt.openUrlExternally("https://github.com/Blapples/SekaiPop/blob/main/plugins.json")
        }
    }

    // ===== the list =====
    Column {
        visible: PluginRepoService.agreed
        width: card.innerWidth
        spacing: 10

        PluginField {
            id: search
            width: parent.width
            icon: "search"
            placeholder: "Search " + PluginRepoService.entries.length + " plugins: a name, a word, a tag like “bar”"
        }

        PluginNote {
            visible: card.offline
            width: parent.width
            icon: "cloud_off"
            text: PluginRepoService.listAt > 0
                ? "Can't fetch the list: " + (PluginRepoService.listStatus === "offline" ? "you're offline" : PluginRepoService.listReason || "it didn't answer")
                    + ". This is the copy from " + PR.ageText(PluginRepoService.listAt, card.now) + "; installing waits until you're back."
                : "Can't fetch the list: " + (PluginRepoService.listStatus === "offline" ? "you're offline" : PluginRepoService.listReason || "it didn't answer") + ", and there is no copy of it yet."

            SettingChip {
                capH: 36
                fontSize: 14
                label: "Try again"
                icon: "refresh"
                onClicked: PluginRepoService.fetchList()
            }
        }

        Text {
            visible: PluginRepoService.entries.length > 0 && card.results.length === 0
            text: "Nothing on the list matches “" + search.text + "”."
            color: mt.pInkSub
            font.family: mt.fontFamily
            font.pixelSize: 15
            font.weight: Font.DemiBold
        }

        Repeater {
            model: card.results

            delegate: PluginListEntry {
                required property var modelData
                width: card.innerWidth
                entry: modelData.entry
                hits: modelData.hits
                shellVersion: card.version
                installed: card.installedKey(modelData.entry.repo)
                waiting: card.offline
                onPlaceRequested: card.placeIt()
                onSettingsRequested: id => PluginService.askSettings(id, card.screenName())
            }
        }
    }
}
