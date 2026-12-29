pragma ComponentBehavior: Bound

import QtQuick
import inir
import inir.services
import inir.modules.common
import inir.modules.common.functions
import inir.modules.common.widgets
import inir.modules.iris.style
import inir.modules.iris.components
import inir.modules.iris.pieces
import inir.modules.iris.state
import inir.modules.iris.bar
import inir.modules.iris.prism.controls
import inir.modules.iris.bar.island
import inir.modules.iris.album.kit

// The desktop's page in Album's Island: the picture on the desktop melting under its head (`Air`), the hour written where it is gone,
// and what the person chose to see under it, a line each on the page itself. Arranging the blocks is the engine's page.
Column {
    id: page

    property var island: null
    readonly property real d: IrisStyle.density
    readonly property bool open: page.island?.effectivePage === "desktop" && (page.island?.visualExpanded ?? false)
    readonly property bool pictured: String(page.island?.options?.desktopBanner ?? "wallpaper") === "wallpaper"
    spacing: 0

    Loader {
        id: factsLoader
        active: page.island !== null
        visible: false
        sourceComponent: Item { readonly property DesktopFacts facts: DesktopFacts { island: page.island } }
    }
    readonly property var facts: factsLoader.item?.facts ?? null
    readonly property var blocks: Array.from(page.island?.desktopBlocks ?? []).filter(kind => page.facts?.blockAvailable(kind) ?? false)

    component Key: AlbumMark { size: Math.round(17 * page.d); implicitWidth: Math.round(30 * page.d) }

    Item {
        id: sleeve
        width: parent.width
        height: Math.round((page.pictured ? 112 : 72) * page.d)
        Column {
            anchors.left: parent.left
            anchors.bottom: parent.bottom
            anchors.bottomMargin: Math.round(10 * page.d)
            AlbumWords {
                text: Translation.locale.toString(DateTime.clock.date, "dddd d MMMM")
                voice: "detail"
                color: IrisTone.ink2
            }
            IrisClock {
                id: clock
                pixelSize: Math.round(40 * page.d)
                color: IrisTone.ink
                separatorColor: IrisTone.ink2
                opacity: page.island?.clockFlightItem?.hides(clock) ? 0 : 1
                Component.onCompleted: if (page.island) page.island.heroClock = clock
                Connections { target: page; function onIslandChanged(): void { if (page.island) page.island.heroClock = clock } }
            }
        }
        Column {
            visible: page.facts?.weatherReady ?? false
            anchors.right: parent.right
            anchors.bottom: parent.bottom
            anchors.bottomMargin: Math.round(14 * page.d)
            Row {
                anchors.right: parent.right
                spacing: Math.round(6 * page.d)
                MaterialSymbol {
                    anchors.verticalCenter: parent.verticalCenter
                    text: Icons.getWeatherIcon(Weather.data?.wCode, Weather.isNightNow()) ?? "cloud"
                    fill: 1
                    iconSize: Math.round(18 * page.d)
                    color: IrisTone.ink
                }
                AlbumWords {
                    text: String(Weather.data?.temp ?? "")
                    color: IrisTone.ink
                    font.pixelSize: IrisStyle.typeTitle
                }
            }
            AlbumWords {
                anchors.right: parent.right
                width: Math.min(implicitWidth, Math.round(150 * page.d))
                text: Weather.withRain(Weather.data?.description, true)
                voice: "small"
                color: IrisTone.ink2
            }
        }
        Row {
            anchors.right: parent.right
            anchors.top: parent.top
            anchors.topMargin: Math.round(4 * page.d)
            spacing: Math.round(2 * page.d)
            Key {
                visible: page.pictured
                ink: IrisTone.ink
                glyph: "wallpaper"
                label: Translation.tr("Change wallpaper")
                onClicked: {
                    GlobalStates.wallpaperSelectorTargetMonitor = page.island.targetScreen?.name ?? ""
                    GlobalStates.wallpaperSelectorOpen = true
                }
            }
            Key {
                ink: IrisTone.ink
                glyph: "edit"
                label: Translation.tr("Arrange this page")
                onClicked: { page.island.pinned = true; IrisState.arrange = true }
            }
        }
    }

    Repeater {
        model: page.blocks
        Loader {
            required property string modelData
            required property int index
            width: page.width
            onLoaded: item.ruled = Qt.binding(() => index > 0)
            sourceComponent: ({ profile: profile, context: context, workspaces: workspaces, forecast: forecast, agenda: agenda, vitals: vitals, modules: modules })[modelData] ?? null
        }
    }

    // A line of a page: its picture, its name with what goes under it, and what it does at the end.
    component Line: AlbumSlab {
        id: line
        property alias picture: pictureSlot.data
        property alias keys: keySlot.data
        property string name: ""
        property string detail: ""
        Item { id: pictureSlot; width: Math.round(34 * page.d); height: width }
        Column {
            x: pictureSlot.width + Math.round(12 * page.d)
            anchors.verticalCenter: pictureSlot.verticalCenter
            width: line.width - x - keySlot.width - Math.round(8 * page.d)
            AlbumWords { width: parent.width; text: line.name }
            AlbumWords { width: parent.width; visible: text.length > 0; text: line.detail; voice: "small" }
        }
        Row { id: keySlot; anchors.right: parent.right; anchors.rightMargin: -(children[0]?.air ?? 0); anchors.verticalCenter: pictureSlot.verticalCenter; spacing: Math.round(2 * page.d) }
    }

    Component {
        id: profile
        Line {
            name: SystemInfo.displayName || SystemInfo.username || "user"
            detail: {
                const distro = String(SystemInfo.distroId ?? "").trim()
                return (SystemInfo.username || "user") + (distro.length > 0 && distro !== "unknown" ? "@" + distro : "")
                    + " · " + Translation.tr("Up %1").arg(DateTime.uptimeDisplay ?? DateTime.uptime)
            }
            picture: PrismAvatar {
                anchors.fill: parent
                TapHandler { gesturePolicy: TapHandler.WithinBounds; onTapped: page.island.chooseAvatar() }
            }
            keys: [
                Key { glyph: "lock"; label: Translation.tr("Lock"); onClicked: { page.island.expanded = false; ShellExec.ipc("lock", "activate") } },
                Key { glyph: "power_settings_new"; label: Translation.tr("Session"); onClicked: { page.island.expanded = false; GlobalStates.sessionOpen = true } }
            ]
        }
    }
    Component {
        id: context
        Line {
            id: front
            readonly property var win: page.facts?.focusedWindow ?? null
            readonly property var space: page.facts?.activeWorkspace ?? null
            readonly property string appId: String(front.win?.app_id ?? "")
            readonly property string app: AppSearch.lookupDesktopEntry(front.appId)?.name ?? front.appId
            readonly property string where: front.space ? (String(front.space.name ?? "").length > 0 ? front.space.name
                : Translation.tr("Workspace %1").arg(front.space.idx)) : CompositorService.isJay ? String(front.win?.workspace ?? "") : ""
            name: front.win ? String(front.win.title ?? "") : front.where
            detail: front.win ? [front.app, front.where].filter(part => part.length > 0).join(" · ") : Translation.tr("No windows are open")
            picture: [
                AlbumAppIcon { visible: front.win !== null; size: parent.width; icon: IrisPieces.appIcon(front.appId); name: front.app },
                AlbumPlate { visible: front.win === null; anchors.fill: parent; glyph: "desktop_windows"; share: 0.27 }
            ]
        }
    }
    Component {
        id: workspaces
        AlbumSlab {
            IslandWorkspaces {
                width: parent.width
                workspaces: page.facts?.workspaces ?? []
                outputName: page.island?.targetScreen?.name ?? ""
                plateRadius: IrisStyle.radiusChip
            }
        }
    }
    Component {
        id: forecast
        AlbumSlab {
            Row {
                width: parent.width
                Repeater {
                    model: page.facts?.hours ?? []
                    Column {
                        id: hour
                        required property var modelData
                        required property int index
                        readonly property string glyph: Icons.getWeatherIcon(hour.modelData.code, hour.modelData.isNight) ?? "cloud"
                        width: parent.width / Math.max(1, page.facts?.hours.length ?? 1)
                        spacing: Math.round(2 * page.d)
                        Accessible.name: hour.modelData.label + ", " + hour.modelData.temp
                        AlbumWords { anchors.horizontalCenter: parent.horizontalCenter; voice: "small"; level: hour.index === 0 ? 1 : 3; text: hour.index === 0 ? Translation.tr("Now") : String(hour.modelData.label).slice(0, 2); font.features: ({ "tnum": 1 }) }
                        MaterialSymbol { anchors.horizontalCenter: parent.horizontalCenter; text: hour.glyph; fill: 1; iconSize: Math.round(18 * page.d); color: hour.index === 0 ? IrisTone.ink : IrisTone.ink2 }
                        AlbumWords { anchors.horizontalCenter: parent.horizontalCenter; text: String(hour.modelData.temp); font.features: ({ "tnum": 1 }) }
                    }
                }
            }
        }
    }
    Component {
        id: agenda
        Line {
            name: page.facts?.nextEvent ? String(page.facts.nextEvent.title || Translation.tr("Event")) : Translation.tr("Nothing scheduled")
            detail: page.facts?.nextEvent ? page.facts.nextText : Translation.tr("This week is clear")
            picture: Rectangle {
                anchors.fill: parent
                radius: Math.round(width * 0.27) // iris-literal: an app icon's corner
                color: IrisTone.voice
                Column {
                    anchors.centerIn: parent
                    spacing: -Math.round(2 * page.d)
                    AlbumWords { anchors.horizontalCenter: parent.horizontalCenter; voice: "small"; font.pixelSize: IrisStyle.typeCaption; color: IrisTone.voiceInk; text: Translation.locale.toString(page.facts?.nextWhen ?? new Date(), "ddd") }
                    AlbumWords { anchors.horizontalCenter: parent.horizontalCenter; color: IrisTone.voiceInk; text: (page.facts?.nextWhen ?? new Date()).getDate() }
                }
            }
            keys: [
                AlbumButton {
                    visible: (page.facts?.pendingTasks ?? 0) > 0
                    implicitHeight: Math.round(28 * page.d)
                    text: Translation.tr("%1 open tasks").arg(page.facts?.pendingTasks ?? 0)
                    implicitWidth: Math.round(100 * page.d)
                    onClicked: { page.island.expanded = false; GlobalStates.sidebarRightOpen = true }
                },
                Key { glyph: "chevron_right"; label: Translation.tr("Open Today"); onClicked: { page.island.expanded = false; GlobalStates.sidebarRightOpen = true } }
            ]
        }
    }
    Component {
        id: vitals
        AlbumSlab {
            id: vital
            property bool holding: false
            readonly property bool polling: page.open
            onPollingChanged: vital.hold(vital.polling)
            Component.onCompleted: vital.hold(vital.polling)
            Component.onDestruction: vital.hold(false)
            function hold(on: bool): void {
                if (on === vital.holding) return
                vital.holding = on
                if (on) ResourceUsage.keepAlive(vital)
                else ResourceUsage.releaseKeepAlive(vital)
            }
            Row {
                width: parent.width
                spacing: Math.round(14 * page.d)
                Repeater {
                    // The kinds alone: a reading rebuilt each tick would rebuild its bar, and it would jump.
                    model: ["cpu", "memory", "heat", "disk"]
                    Column {
                        id: one
                        required property string modelData
                        readonly property var reading: one.modelData === "cpu" ? { label: Translation.tr("CPU"), level: ResourceUsage.cpuUsage, value: Math.round(ResourceUsage.cpuUsage * 100) + "%", warn: 0.9 }
                            : one.modelData === "memory" ? { label: Translation.tr("Memory"), level: ResourceUsage.memoryUsedPercentage, value: Math.round(ResourceUsage.memoryUsedPercentage * 100) + "%", warn: 0.9 }
                            : one.modelData === "heat" ? { label: Translation.tr("Heat"), level: ResourceUsage.tempPercentage, value: ResourceUsage.maxTemp + "°", warn: ResourceUsage.tempWarningThreshold / 100 }
                            : { label: Translation.tr("Disk"), level: ResourceUsage.diskUsedPercentage, value: Math.round(ResourceUsage.diskUsedPercentage * 100) + "%", warn: 0.9 }
                        readonly property real level: Math.max(0, Math.min(1, Number(one.reading.level) || 0))
                        width: (parent.width - 3 * parent.spacing) / 4
                        spacing: Math.round(4 * page.d)
                        Accessible.name: one.reading.label + ", " + one.reading.value
                        AlbumWords { width: parent.width; voice: "small"; text: one.reading.label }
                        AlbumWords { text: one.reading.value; font.features: ({ "tnum": 1 }) }
                        Rectangle {
                            width: parent.width
                            height: Math.max(2, Math.round(2 * page.d))
                            color: IrisTone.line
                            Rectangle {
                                width: Math.max(height, Math.round(parent.width * one.level))
                                height: parent.height
                                color: one.level >= one.reading.warn ? IrisStyle.danger : IrisTone.ink
                                Behavior on width { enabled: page.open; NumberAnimation { duration: IrisStyle.morphDuration; easing.type: Easing.OutCubic } }
                            }
                        }
                    }
                }
            }
        }
    }
    Component {
        id: modules
        AlbumSlab {
            Flow {
                id: flow
                width: parent.width
                spacing: Math.round(6 * page.d)
                Repeater {
                    model: page.facts?.customModules ?? []
                    IrisCustomModule {
                        required property string modelData
                        widgetId: modelData.slice("custom:".length)
                        targetScreen: page.island.targetScreen
                        slot: "island.desktop"
                        availableWidth: flow.width
                    }
                }
            }
        }
    }
}
