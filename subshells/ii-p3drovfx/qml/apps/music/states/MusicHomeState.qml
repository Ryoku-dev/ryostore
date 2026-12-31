pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Layouts
import "../../../modules/common/widgets"
import "../../services"
import ".."

// What the home says instead of its blocks: the backend being installed, or why nothing loaded.
ColumnLayout {
    id: root
    property string status: ""
    readonly property var setup: MusicStore.backend.setup
    readonly property bool preparing: MusicStore.backend.preparing
    // Not built yet: the page says what that takes, and one button does it.
    readonly property bool needed: !preparing && ["needed", "failed"].includes(setup?.state)
    readonly property bool needsJava: needed && setup.reason === "java"
    readonly property string reason: {
        switch (MusicStore.homeError) {
        case "network": return Translation.tr("No connection. It tries again by itself when the network is back");
        case "server": return Translation.tr("The service is having trouble. Try again in a moment");
        default: return "";
        }
    }
    visible: preparing || needed || ["error", "expired", "empty"].includes(status)
    spacing: MusicStyle.gap

    MusicEmptyState {
        Layout.alignment: Qt.AlignHCenter
        kind: root.preparing || root.needed ? "empty" : root.status
        symbol: root.preparing || root.needed ? "download" : kind === "error" && MusicStore.homeError === "network" ? "wifi_off" : ""
        title: root.needsJava ? Translation.tr("The player needs Java, Node.js and mpv")
            : root.needed ? (root.setup.state === "failed" ? Translation.tr("The player was not built") : Translation.tr("Build the player first"))
            : root.preparing ? Translation.tr("Getting the player ready")
            : kind === "error" ? Translation.tr("Could not load")
            : kind === "expired" ? Translation.tr("Your session expired") : Translation.tr("Nothing here yet")
        text: root.needsJava ? Translation.tr("A Java development kit, version 21 or newer, builds and runs it, Node.js reads YouTube's addresses and mpv plays. Install what is missing in the terminal that opens, then build the player")
            : root.needed ? (root.setup.state === "failed"
                ? Translation.tr("Nothing else is affected. The log is in the player's data folder (build.log)")
                : Translation.tr("It is built on this computer from the maker's source, once. About 500 MB of downloads from services.gradle.org, Maven Central, jitpack.io and PyPI, checked against fixed checksums, and a few minutes. Nothing is installed into your system."))
            : root.preparing ? (root.setup?.state === "building"
                ? Translation.tr("Building the playback engine on this computer. It can take a few minutes")
                : Translation.tr("Downloading the build tool"))
            : kind === "empty" ? Translation.tr("The service sent no sections for this filter")
            : kind === "error" ? root.reason : ""
        actionLabel: root.preparing ? "" : root.needsJava ? Translation.tr("Install them") : root.needed ? Translation.tr("Build the player")
            : kind === "expired" ? Translation.tr("Reconnect") : Translation.tr("Try again")
        onAction: {
            if (root.needsJava) {
                MusicStore.backend.installJava();
                MusicStore.backend.setup = { state: "needed", percent: 0, reason: "" };
            } else if (root.needed) {
                MusicStore.backend.build();
            } else if (root.status === "expired") {
                MusicStore.signIn();
            } else {
                MusicStore.reload(MusicStore.homeFilter);
            }
        }
    }
    Connections {
        target: MusicStore.backend
        function onBuilt(): void { MusicStore.reload(MusicStore.homeFilter); }
    }
    StyledProgressBar {
        Layout.alignment: Qt.AlignHCenter
        Layout.preferredWidth: MusicStyle.toastWidth / 2
        visible: root.preparing && root.setup?.state === "downloading"
        value: (root.setup?.percent || 0) / 100
    }
}
