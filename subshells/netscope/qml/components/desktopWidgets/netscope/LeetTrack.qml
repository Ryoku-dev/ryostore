
import QtQuick
import Quickshell
import Quickshell.Io
import shell.services as Ryoku
import Lithic

Item {
    id: root

    property bool editing: usernameInput.activeFocus
    property string faceId: ""
    property string kind: ""
    property string prefix: ""
    property var screen: null
    property real hostX: 0
    property real hostY: 0
    property real scaleCfg: 1
    property real radiusCfg: -1
    property string sizeCfg: ""
    property string inkColorA: ""
    property bool ryokuStyle: false
    property var optionOverrides: ({})

    readonly property real s: scaleCfg > 0 ? scaleCfg : 1
    readonly property real cardRadius: radiusCfg >= 0 ? radiusCfg : 20
    readonly property bool compact: sizeCfg === "compact"

    readonly property color easyColor: Qt.lighter(Ryoku.Theme.primary, 1.35)
    readonly property color mediumColor: Ryoku.Theme.primary
    readonly property color hardColor: Qt.darker(Ryoku.Theme.primary, 1.35)

    property bool hasStats: false
    property bool usernameLoaded: false

    readonly property bool showCompact: compact && hasStats

    implicitWidth: (showCompact ? 120 : 280) * s
    implicitHeight: (showCompact ? 72 : 190) * s

    function loadSavedUsername() {
        if (usernameLoaded)
            return;

        const diskUsername = String(usernameFile.text() || "").trim();
        const oldUsername = String(optionOverrides.username || "").trim();
        const savedUsername = diskUsername || oldUsername;

        usernameLoaded = true;

        if (savedUsername === "")
            return;

        usernameInput.text = savedUsername;
        api.username = savedUsername;

        // Migrate an existing options-based username to the dedicated file.
        if (diskUsername === "")
            usernameFile.setText(savedUsername);

        api.fetchStats();
    }

    function submitUsername() {
        const entered = usernameInput.text.trim();

        if (entered === "")
            return;

        usernameInput.text = entered;
        api.username = entered;

        // Persist the username before requesting statistics.
        usernameFile.setText(entered);
        api.fetchStats();
    }

    LeetCodeApi {
        id: api

        onStatsUpdated: root.hasStats = true
    }

    // Persistent username storage, following Ryoku Notes.
    FileView {
        id: usernameFile

        path: (Quickshell.env("XDG_STATE_HOME")
               || (Quickshell.env("HOME") + "/.local/state"))
              + "/ryoku/leettrack-username.txt"

        blockLoading: true
        watchChanges: true
        printErrors: false
        atomicWrites: true

        onLoaded: Qt.callLater(root.loadSavedUsername)
        onLoadFailed: root.usernameLoaded = true
    }

    // Full layout
    Rectangle {
        id: card

        visible: !root.showCompact

        width: 280
        height: 190
        radius: root.cardRadius
        color: Ryoku.Theme.surfaceContainer
        border.width: 1
        border.color: Ryoku.Theme.outlineVariant

        scale: root.s
        transformOrigin: Item.TopLeft

        Column {
            anchors.fill: parent
            anchors.margins: 18
            spacing: 12

            Column {
                width: parent.width
                spacing: 2
                visible: root.hasStats

                Row {
                    width: parent.width
                    spacing: 8

                    Label {
                        id: totalLabel
                        text: "TOTAL SOLVED"
                        typeRole: "label"
                        color: Ryoku.Theme.onSurfaceVariant
                    }

                    Item {
                        width: Math.max(
                            0,
                            parent.width - totalLabel.implicitWidth
                            - refreshLabel.implicitWidth - parent.spacing
                        )
                        height: 1
                    }

                    Label {
                        id: refreshLabel
                        text: "↻"
                        color: Ryoku.Theme.primary
                        typeRole: "title"

                        MouseArea {
                            anchors.fill: parent
                            anchors.margins: -8
                            enabled: !api.loading
                            onClicked: api.fetchStats()
                        }
                    }
                }

                Text {
                    text: api.totalSolved.toString()
                    color: Ryoku.Theme.primary
                    font.pixelSize: 36
                    font.weight: Font.Bold
                    font.family: "Sans Serif"
                }
            }

            Rectangle {
                id: progressTrack

                width: parent.width
                height: 7
                radius: 4
                color: Ryoku.Theme.surface
                clip: true
                visible: root.hasStats && api.totalSolved > 0

                Row {
                    anchors.fill: parent
                    spacing: 0

                    Rectangle {
                        width: progressTrack.width * api.easySolved
                               / Math.max(1, api.totalSolved)
                        height: parent.height
                        radius: 4
                        color: root.easyColor
                    }

                    Rectangle {
                        width: progressTrack.width * api.mediumSolved
                               / Math.max(1, api.totalSolved)
                        height: parent.height
                        radius: 4
                        color: root.mediumColor
                    }

                    Rectangle {
                        width: progressTrack.width * api.hardSolved
                               / Math.max(1, api.totalSolved)
                        height: parent.height
                        radius: 4
                        color: root.hardColor
                    }
                }
            }

            Row {
                width: parent.width
                spacing: 7
                visible: root.hasStats

                Repeater {
                    model: [
                        { name: "Easy", count: api.easySolved, accent: root.easyColor },
                        { name: "Medium", count: api.mediumSolved, accent: root.mediumColor },
                        { name: "Hard", count: api.hardSolved, accent: root.hardColor }
                    ]

                    delegate: Rectangle {
                        width: (parent.width - 14) / 3
                        height: 59
                        radius: 10
                        color: Ryoku.Theme.surface
                        border.width: 1
                        border.color: Ryoku.Theme.primary

                        Column {
                            anchors.fill: parent
                            anchors.margins: 10
                            spacing: 4

                            Label {
                                text: modelData.name
                                color: modelData.accent
                                typeRole: "label"
                            }

                            Label {
                                text: modelData.count.toString()
                                color: Ryoku.Theme.onSurface
                                typeRole: "title"
                                numeric: true
                            }
                        }
                    }
                }
            }

            Column {
                width: parent.width
                spacing: 8
                visible: !root.hasStats

                Label {
                    text: "Enter LeetCode username"
                    color: Ryoku.Theme.onSurface
                    typeRole: "label"
                }

                Rectangle {
                    width: parent.width
                    height: 36
                    radius: 10
                    color: Ryoku.Theme.surface
                    border.width: 1
                    border.color: Ryoku.Theme.outlineVariant

                    TextInput {
                        id: usernameInput

                        anchors.fill: parent
                        anchors.leftMargin: 10
                        anchors.rightMargin: 10

                        text: ""
                        color: Ryoku.Theme.onSurface
                        verticalAlignment: TextInput.AlignVCenter
                        selectByMouse: true
                        cursorVisible: true
                        activeFocusOnTab: true

                        Keys.onReturnPressed: root.submitUsername()
                    }
                }

                Rectangle {
                    width: parent.width
                    height: 34
                    radius: 10
                    color: Ryoku.Theme.primary

                    Label {
                        anchors.centerIn: parent
                        text: api.loading ? "Loading..." : "Fetch stats"
                        color: Ryoku.Theme.onPrimary
                        typeRole: "label"
                    }

                    MouseArea {
                        anchors.fill: parent
                        enabled: !api.loading
                        onClicked: root.submitUsername()
                    }
                }

                Label {
                    width: parent.width
                    text: api.errorMessage
                    color: Ryoku.Theme.error
                    wrapMode: Text.WordWrap
                    visible: api.errorMessage !== ""
                }
            }
        }
    }

    // Compact total-only layout
    Rectangle {
        id: compactCard

        visible: root.showCompact

        width: 120
        height: 72
        radius: root.cardRadius
        color: Ryoku.Theme.surfaceContainer
        border.width: 1
        border.color: Ryoku.Theme.outlineVariant

        scale: root.s
        transformOrigin: Item.TopLeft

        Column {
            anchors.centerIn: parent
            spacing: 2

            Label {
                anchors.horizontalCenter: parent.horizontalCenter
                text: "LEETCODE"
                color: Ryoku.Theme.onSurfaceVariant
                typeRole: "label"
            }

            Label {
                anchors.horizontalCenter: parent.horizontalCenter
                text: api.totalSolved.toString()
                color: Ryoku.Theme.primary
                font.pixelSize: 24
                typeRole: "title"
                numeric: true
            }
        }
    }
}
