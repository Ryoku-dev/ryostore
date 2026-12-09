import QtQuick
import "items"
import "parts"

// The bar itself, in one strip or as islands.
Item {
    id: root

    property var look
    property var backend
    property var desk
    property var options

    readonly property bool islands: root.options.format === "islands"
    // the full bar's height; islands are a little shorter and float
    property int barHeight: 48
    readonly property int band: root.islands ? root.barHeight - root.look.px(4) : root.barHeight
    readonly property int lift: root.islands ? root.look.px(8) : 0
    // the screen space the bar keeps for itself
    readonly property int reserve: root.islands ? root.barHeight + root.look.px(4) : root.barHeight
    readonly property alias leftCluster: leftSide
    readonly property alias beforeCluster: beforeSide
    readonly property alias centerCluster: middle
    readonly property alias mediaCluster: afterSide
    readonly property alias statusCluster: statusSide

    implicitHeight: root.lift + root.band + (root.islands ? root.look.px(5) : 0)

    // the clock holds the middle; what stands before and after it goes around
    readonly property var layout: root.options.layout
    readonly property int pivot: root.layout.middle.indexOf("clock")
    readonly property var beforeIds: root.pivot < 0 ? [] : root.layout.middle.slice(0, root.pivot)
    readonly property var coreIds: root.pivot < 0 ? root.layout.middle : ["clock"]
    readonly property var afterIds: root.pivot < 0 ? [] : root.layout.middle.slice(root.pivot + 1)

    // whether an item has something to show
    function wanted(id) {
        const facts = root.backend;
        switch (id) {
        case "battery": return facts.batteries.length > 0;
        case "window": return !root.islands && facts.activeWindow !== null;
        case "media": return facts.mediaPresent;
        case "tray": return facts.trayItems.length > 0;
        case "phone": return facts.phoneDevice !== null || facts.phoneRequest !== null;
        case "bluetooth": return facts.bluetoothAvailable;
        case "volume": return facts.hasOutput;
        case "settings": return facts.hasSettings;
        default: return true;
        }
    }
    function factory(id) {
        return ({
            menu: root.options.leftButton === "launcher" ? launcherPart : menuPart,
            battery: batteryPart, workspaces: workspacesPart, window: windowPart, clock: clockPart, media: mediaPart,
            stats: statsPart, tray: trayPart, phone: phonePart, bluetooth: bluetoothPart, network: networkPart,
            volume: volumePart, notifications: notificationsPart, settings: settingsPart, power: powerPart
        })[id] || null;
    }
    // the room one flexible item may take in the zone it stands in
    function room(id) {
        const zones = [leftSide, beforeSide, afterSide, statusSide];
        const zone = zones.find(z => z.ids.indexOf(id) >= 0);
        if (zone === leftSide)
            return (beforeSide.width > 0 ? beforeSide.x : middle.width > 0 ? middle.x : root.width / 2)
                - leftSide.x - zone.others(id) - root.look.px(24);
        if (zone === statusSide)
            return root.width - (afterSide.width > 0 ? afterSide.x + afterSide.width
                : middle.x + middle.width) - zone.others(id) - root.look.px(24);
        if (zone === afterSide)
            return statusSide.x - middle.x - middle.width - zone.others(id) - root.look.px(24);
        if (zone === beforeSide)
            return middle.x - leftSide.x - leftSide.width - zone.others(id) - root.look.px(24);
        return root.look.px(360);
    }

    Rectangle {
        visible: !root.islands
        width: parent.width
        height: root.band
        color: root.look.surface
        Rectangle {
            anchors.bottom: parent.bottom
            width: parent.width
            height: 1
            color: root.look.line
        }
        // clicks on the empty strip stay on the bar
        MouseArea { anchors.fill: parent }
    }

    // asked for as long as the option is on: the item itself only exists once
    // there is a paired device to show
    Claim {
        backend: root.backend
        topic: "phone"
        wanted: root.visible && root.options.phone
    }

    Zone {
        id: leftSide
        look: root.look
        island: root.islands
        ids: root.layout.left
        wanted: id => root.wanted(id)
        factory: id => root.factory(id)
        x: root.look.px(root.islands ? 16 : 8)
        y: root.lift
        height: root.band
    }
    Zone {
        id: beforeSide
        look: root.look
        island: root.islands
        ids: root.beforeIds
        wanted: id => root.wanted(id)
        factory: id => root.factory(id)
        trails: true
        x: middle.x - width - (root.islands ? root.look.px(12) : 0)
        y: root.lift
        height: root.band
    }
    Zone {
        id: middle
        look: root.look
        island: root.islands
        ids: root.coreIds
        wanted: id => root.wanted(id)
        factory: id => root.factory(id)
        x: Math.round((root.width - width) / 2)
        y: root.lift
        height: root.band
    }
    Zone {
        id: afterSide
        look: root.look
        island: root.islands
        ids: root.afterIds
        wanted: id => root.wanted(id)
        factory: id => root.factory(id)
        leads: true
        x: middle.x + middle.width + (root.islands && middle.width > 0 ? root.look.px(12) : 0)
        y: root.lift
        height: root.band
    }
    Zone {
        id: statusSide
        look: root.look
        island: root.islands
        ids: root.layout.right
        wanted: id => root.wanted(id)
        factory: id => root.factory(id)
        x: root.width - width - (root.islands ? root.look.px(16) : 1)
        y: root.lift
        height: root.band
    }

    // ── the items ───────────────────────────────────────────────────────
    Component {
        id: menuPart
        MenuItem { look: root.look; backend: root.backend; desk: root.desk }
    }
    Component {
        id: launcherPart
        LauncherItem { look: root.look; backend: root.backend; desk: root.desk }
    }
    Component {
        id: batteryPart
        BatteryItem { look: root.look; backend: root.backend; desk: root.desk; percentShown: root.options.batteryPercent }
    }
    Component {
        id: workspacesPart
        WorkspaceRow {
            look: root.look; backend: root.backend; desk: root.desk
            model: root.options.workspaces
            marks: root.options.workspaceDot
        }
    }
    Component {
        id: windowPart
        WindowTitle {
            look: root.look; backend: root.backend; desk: root.desk
            readonly property real cap: root.look.px(root.options.windowWidth === "small" ? 190
                : root.options.windowWidth === "medium" ? 300 : 4000)
            maxWidth: Math.max(0, Math.min(cap, root.room("window") - root.look.px(16)))
        }
    }
    Component {
        id: clockPart
        ClockItem {
            date: root.options.date
            look: root.look; backend: root.backend; desk: root.desk
            weather: root.options.weather
            ruler: !root.islands
        }
    }
    Component {
        id: mediaPart
        MediaItem {
            readonly property real wish: root.look.px(root.options.mediaWidth === "small" ? 96
                : root.options.mediaWidth === "large" ? 220 : 144)
            // the title gives way before the music reaches its neighbours
            titleWidth: Math.max(root.look.px(60), Math.min(wish, root.room("media") - root.look.px(104)))
            look: root.look; backend: root.backend; desk: root.desk
        }
    }
    Component {
        id: statsPart
        StatsItem { look: root.look; backend: root.backend; desk: root.desk; shows: root.options.statsShow }
    }
    Component {
        id: trayPart
        TrayRow {
            objectName: "trayRow"
            height: parent ? parent.height : 0
            look: root.look; backend: root.backend; desk: root.desk
            onVisibleChanged: if (!visible) root.desk.controller.remove("traymenu")
            Component.onDestruction: root.desk.controller.remove("traymenu")
        }
    }
    Component {
        id: phonePart
        StatusItem {
            readonly property var device: root.backend.phoneDevice
            readonly property bool near: device !== null && device.reachable
            objectName: "phone"
            look: root.look; backend: root.backend; desk: root.desk
            panel: "phone"
            icon: near ? "phone" : "phoneOff"
            tone: near ? root.look.text : root.look.muted
            value: root.options.phoneBattery && near && device.charge >= 0 ? device.charge + "%" : ""
            badge: root.backend.phoneRequest !== null || (near && root.backend.phone.notifications.length > 0)
        }
    }
    Component {
        id: bluetoothPart
        StatusItem {
            objectName: "bluetooth"
            look: root.look; backend: root.backend; desk: root.desk
            panel: "bluetooth"
            icon: "bluetooth"
            tone: root.backend.bluetoothEnabled ? root.look.text : root.look.muted
        }
    }
    Component {
        id: networkPart
        StatusItem {
            objectName: "network"
            look: root.look; backend: root.backend; desk: root.desk
            panel: "network"
            icon: root.backend.networkKind === "ethernet" ? "ethernet"
                : root.backend.networkKind === "wifi" ? "wifi" : "wifiOff"
            tone: root.backend.networkKind ? root.look.text : root.look.muted
        }
    }
    Component {
        id: volumePart
        StatusItem {
            objectName: "volume"
            look: root.look; backend: root.backend; desk: root.desk
            panel: "sound"
            icon: root.backend.muted ? "speakerOff" : "speaker"
            value: root.options.volumePercent ? String(Math.round(root.backend.volume * 100)) : ""
            onWheeled: direction => root.backend.setVolume(root.backend.volume + direction * 0.05)
        }
    }
    Component {
        id: notificationsPart
        StatusItem {
            objectName: "notifications"
            look: root.look; backend: root.backend; desk: root.desk
            panel: "notifications"
            icon: root.backend.dnd ? "bellOff" : "bell"
            badge: root.backend.notifications.length > 0
        }
    }
    Component {
        id: settingsPart
        StatusItem {
            objectName: "settings"
            look: root.look; backend: root.backend; desk: root.desk
            icon: "settings"
            acts: true
            onActivated: {
                root.desk.controller.close();
                root.backend.openSettings();
            }
        }
    }
    Component {
        id: powerPart
        StatusItem {
            objectName: "power"
            look: root.look; backend: root.backend; desk: root.desk
            panel: "power"
            icon: "power"
            tone: root.look.brutal ? root.look.accentText : root.look.text
        }
    }
}
