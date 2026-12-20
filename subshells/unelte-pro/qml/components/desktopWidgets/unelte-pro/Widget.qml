import QtQuick
import Quickshell
import Lithic
import shell.services as Ryoku
import shell.barkit as Style

// Widget original pentru Magazinul Ryoku (ryostore): Ryoku Unelte Pro.
// Folosește exclusiv tokenii, culorile și razele dinamice Ryoku (Litic, Material, Adwaita, Fluent).
Item {
    id: root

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

    readonly property real s: root.scaleCfg > 0 ? root.scaleCfg : 1
    readonly property bool compact: root.sizeCfg === "compact"
    readonly property string ownerId: "widget-unelte-pro-" + (root.screen && root.screen.name ? root.screen.name : "main")
    readonly property bool statsWanted: root.visible

    onStatsWantedChanged: {
        Ryoku.StatsFeed.setActive(root.ownerId, root.statsWanted);
    }
    Component.onCompleted: {
        Ryoku.StatsFeed.setActive(root.ownerId, root.statsWanted);
    }
    Component.onDestruction: {
        Ryoku.StatsFeed.setActive(root.ownerId, false);
    }

    readonly property real cpuRatio: Math.max(0, Math.min(1, Ryoku.Sysinfo.cpu || 0))
    readonly property real memRatio: Math.max(0, Math.min(1, Ryoku.Sysinfo.mem || 0))
    readonly property real gpuRatio: Math.max(0, Math.min(1, (Ryoku.StatsFeed.gpuPct || 0) / 100))
    readonly property int cpuPct: Math.round(root.cpuRatio * 100)
    readonly property int memPct: Math.round(root.memRatio * 100)
    readonly property int gpuPct: Math.round(root.gpuRatio * 100)
    readonly property int cpuTemp: Math.round(Ryoku.Sysinfo.tempC || 0)
    readonly property int gpuTemp: Math.round(Ryoku.StatsFeed.gpuTempC || 0)
    readonly property int fanRpm: Math.round(Ryoku.StatsFeed.fanRpm || 0)
    readonly property color inkMain: root.inkColorA !== "" ? root.inkColorA : Ryoku.Theme.primary
    readonly property bool useLithic: Ryoku.Theme.design === "lithic"
    readonly property real cardRadius: root.radiusCfg >= 0
        ? root.radiusCfg
        : Ryoku.Theme.designRadius(16, (Ryoku.Theme.cuts && Ryoku.Theme.cuts.small !== undefined) ? Ryoku.Theme.cuts.small : 12)

    implicitWidth: card.width * root.s
    implicitHeight: card.height * root.s

    component QuickTile: Style.StyleRect {
        id: tile
        property string titleText: ""
        property bool activeState: false
        signal clicked()

        height: 30
        radius: Ryoku.Theme.designRadius(8, Ryoku.Theme.cuts.small)
        color: tile.activeState
            ? Ryoku.Theme.primaryContainer
            : Ryoku.Theme.surfaceContainerLow
        border.width: 1
        border.color: tile.activeState
            ? root.inkMain
            : Ryoku.Theme.outlineVariant

        Label {
            anchors.centerIn: parent
            width: Math.max(0, parent.width - LithicTokens.space.s2)
            horizontalAlignment: Text.AlignHCenter
            elide: Text.ElideRight
            text: tile.titleText
            typeRole: "caption"
            inkRole: tile.activeState ? "fg" : "fg2"
        }

        MouseArea {
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: tile.clicked()
        }
    }

    Style.StyleRect {
        id: card
        width: root.compact ? 304 : 356
        height: column.implicitHeight + LithicTokens.space.s4 * 2
        scale: root.s
        transformOrigin: Item.TopLeft
        color: root.ryokuStyle ? "transparent" : Ryoku.Theme.surface
        radius: root.cardRadius
        border.width: root.ryokuStyle ? 0 : (root.useLithic ? 1 : 0)
        border.color: Ryoku.Theme.outlineVariant

        Column {
            id: column
            anchors {
                left: parent.left
                right: parent.right
                top: parent.top
                margins: LithicTokens.space.s4
            }
            spacing: LithicTokens.space.s2

            Item {
                width: parent.width
                height: Math.max(hdrLeft.implicitHeight, hdrRight.implicitHeight)

                Label {
                    id: hdrLeft
                    anchors.left: parent.left
                    anchors.verticalCenter: parent.verticalCenter
                    text: "RYOKU UNELTE PRO"
                    typeRole: "overline"
                    inkRole: "fg"
                }
                Label {
                    id: hdrRight
                    anchors.right: parent.right
                    anchors.verticalCenter: parent.verticalCenter
                    text: root.fanRpm > 0 ? (root.fanRpm + " RPM") : "ACTIV"
                    typeRole: "caption"
                    inkRole: "fg2"
                    numeric: true
                }
            }

            // CPU
            Row {
                width: parent.width
                Label {
                    width: parent.width * 0.55
                    text: "Procesor (CPU)"
                    typeRole: "caption"
                    inkRole: "fg2"
                }
                Label {
                    width: parent.width * 0.45
                    horizontalAlignment: Text.AlignRight
                    text: root.cpuPct + "%" + (Ryoku.Sysinfo.hasTemp ? (" · " + root.cpuTemp + " °C") : "")
                    typeRole: "caption"
                    inkRole: "fg"
                    numeric: true
                }
            }
            BladeProgress {
                width: parent.width
                value: root.cpuRatio
            }

            // GPU
            Row {
                width: parent.width
                Label {
                    width: parent.width * 0.55
                    text: "Grafică (GPU)"
                    typeRole: "caption"
                    inkRole: "fg2"
                }
                Label {
                    width: parent.width * 0.45
                    horizontalAlignment: Text.AlignRight
                    text: root.gpuPct + "%" + (root.gpuTemp > 0 ? (" · " + root.gpuTemp + " °C") : "")
                    typeRole: "caption"
                    inkRole: "fg"
                    numeric: true
                }
            }
            BladeProgress {
                width: parent.width
                value: root.gpuRatio
            }

            // RAM
            Row {
                width: parent.width
                Label {
                    width: parent.width * 0.55
                    text: "Memorie RAM"
                    typeRole: "caption"
                    inkRole: "fg2"
                }
                Label {
                    width: parent.width * 0.45
                    horizontalAlignment: Text.AlignRight
                    text: (Ryoku.Sysinfo.memUsedGiB || 0).toFixed(1) + " / "
                        + (Ryoku.Sysinfo.memTotalGiB || 0).toFixed(1) + " GiB"
                    typeRole: "caption"
                    inkRole: "fg"
                    numeric: true
                }
            }
            BladeProgress {
                width: parent.width
                value: root.memRatio
            }

            // Discuri
            Label {
                visible: !root.compact && (Ryoku.StatsFeed.diskTotalGiB || 0) > 0
                width: parent.width
                text: "Stocare: " + Math.round(Ryoku.StatsFeed.diskUsedGiB || 0) + " / "
                    + Math.round(Ryoku.StatsFeed.diskTotalGiB || 0) + " GiB"
                typeRole: "caption"
                inkRole: "fg2"
                numeric: true
            }

            // Comutatoare rapide
            Row {
                width: parent.width
                spacing: LithicTokens.space.s2

                QuickTile {
                    width: (parent.width - LithicTokens.space.s2 * 2) / 3
                    titleText: Ryoku.Toggles.gameMode ? "Mod Joc: ON" : "Mod Joc"
                    activeState: Ryoku.Toggles.gameMode
                    onClicked: Ryoku.Toggles.toggleGame()
                }
                QuickTile {
                    width: (parent.width - LithicTokens.space.s2 * 2) / 3
                    titleText: Ryoku.Toggles.keepAwake ? "Treaz: DA" : "Rămâi treaz"
                    activeState: Ryoku.Toggles.keepAwake
                    onClicked: Ryoku.Toggles.toggleCaffeine()
                }
                QuickTile {
                    width: (parent.width - LithicTokens.space.s2 * 2) / 3
                    titleText: Ryoku.Toggles.nightOn ? "Noapte: DA" : "Noapte"
                    activeState: Ryoku.Toggles.nightOn
                    onClicked: Ryoku.Toggles.toggleNight()
                }
            }

            // Butoane lansare unelte (doar în modul extins)
            Row {
                visible: !root.compact
                width: parent.width
                spacing: LithicTokens.space.s2

                QuickTile {
                    width: (parent.width - LithicTokens.space.s2) / 2
                    titleText: "Setări GPU (LACT / AMD)"
                    activeState: false
                    onClicked: Quickshell.execDetached(["ryoku-open", "ryoku-amd"])
                }
                QuickTile {
                    width: (parent.width - LithicTokens.space.s2) / 2
                    titleText: "Agent RyokuCode"
                    activeState: false
                    onClicked: Quickshell.execDetached(["ryoku-open", "ryokucode"])
                }
            }
        }
    }
}
