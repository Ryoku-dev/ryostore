import QtQuick
import "../parts"
import "../styles/prefs.js" as Store

// Top bar: the items are dragged to where they should stand; the options of the
// clicked item, or of the bar itself, show below.
Item {
    id: page

    property var look
    property var panel

    readonly property var value: page.panel.bar
    // an item's id, or "bar"
    property string selected: "bar"
    readonly property bool hidden: page.value.layout.hidden.indexOf(page.selected) >= 0

    implicitHeight: card.y + card.height + 20

    function set(key, value) { page.panel.setBar(key, value); }
    function move(id, zone, index) { page.set("layout", Store.barMove(page.value.layout, id, zone, index)); }

    readonly property var names: ({
        menu: page.look.t("Menu button"), battery: page.look.t("Battery"), workspaces: page.look.t("Workspaces"),
        window: page.look.t("Active window"), clock: page.look.t("Clock"), media: page.look.t("Music"),
        stats: page.look.t("CPU and memory"), tray: page.look.t("Tray"), phone: page.look.t("Phone"),
        bluetooth: page.look.t("Bluetooth"), network: page.look.t("Network"), volume: page.look.t("Volume"),
        notifications: page.look.t("Notifications"), settings: page.look.t("Settings button"),
        power: page.look.t("Power button")
    })

    // with more than one monitor: which one is being edited
    readonly property bool monitors: page.panel.screenNames.length > 1

    PageHeader {
        width: parent.width
        look: page.look
        title: page.look.t("Top bar")
        subtitle: page.look.t("Drag to move. Click an item, or the bar, to see its options. Style: %1.",
            [page.look.style.name])
        resettable: true
        onReset: page.panel.resetBar()
    }

    Choice {
        visible: page.monitors
        y: 150
        width: Math.min(parent.width, 130 * (page.panel.screenNames.length + 1))
        spacing: 6
        buttonHeight: 30
        look: page.look
        prefix: "monitor-"
        options: [{ key: "", label: page.look.t("All monitors") }]
            .concat(page.panel.screenNames.map(name => ({ key: name, label: name })))
        current: page.panel.barMonitor
        onChose: key => page.panel.barMonitor = key
    }

    BarPreview {
        id: preview
        y: page.monitors ? 190 : 150
        width: parent.width
        look: page.look
        layout: page.value.layout
        islands: page.value.format === "islands"
        chosen: page.selected === "bar"
        onPicked: page.selected = "bar"
    }

    ZoneBoard {
        id: board
        objectName: "board"
        y: preview.y + preview.height + 10
        z: 2
        width: parent.width
        look: page.look
        layout: page.value.layout
        names: page.names
        selected: page.selected
        onPicked: id => page.selected = id
        onMoved: (id, zone, index) => {
            page.selected = id;
            page.move(id, zone, index);
        }
    }

    // ── the options of what was picked ──────────────────────────────────
    Card {
        id: card
        y: board.y + board.height + 10
        width: parent.width
        height: Math.max(304, options.y + options.height + 8)
        look: page.look

        Heading {
            objectName: "options-title"
            x: 20
            y: 14
            look: page.look
            text: page.selected === "bar" ? page.look.t("The bar") : page.names[page.selected] || ""
        }
        PushButton {
            objectName: page.hidden ? "item-show" : "item-hide"
            visible: page.selected !== "bar"
            anchors.right: parent.right
            anchors.rightMargin: 16
            y: 10
            width: 160
            height: 30
            look: page.look
            text: page.hidden ? page.look.t("Show on the bar") : page.look.t("Hide item")
            onAct: {
                const home = Store.BAR_ZONES.find(zone => Store.BAR_LAYOUT[zone].indexOf(page.selected) >= 0);
                page.move(page.selected, page.hidden ? home : "hidden", -1);
            }
        }
        Divider {
            x: 20
            y: 46
            width: parent.width - 40
            look: page.look
        }
        Loader {
            id: options
            x: 20
            y: 52
            width: parent.width - 40
            sourceComponent: ({
                bar: barOptions, menu: menuOptions, battery: batteryOptions, workspaces: workspaceOptions,
                window: windowOptions, clock: clockOptions, media: mediaOptions, stats: statsOptions,
                tray: trayOptions, phone: phoneOptions, volume: volumeOptions
            })[page.selected] || plainOptions
        }
    }

    component Flip: Toggle {
        property string key
        objectName: "bar-" + key
        look: page.look
        checked: page.value[key] === true
        onToggled: on => page.set(key, on)
    }
    function sizes() {
        return [{ key: "small", label: page.look.t("Small") }, { key: "medium", label: page.look.t("Medium") },
            { key: "large", label: page.look.t("Large") }];
    }

    Component {
        id: barOptions
        Column {
            Setting {
                look: page.look
                title: page.look.t("Format")
                note: page.look.t("One strip, or loose islands.")
                Choice {
                    width: Math.min(parent.width, 340)
                    spacing: 6
                    buttonHeight: 30
                    look: page.look
                    prefix: "format-"
                    options: [{ key: "full", label: page.look.t("Full bar") }, { key: "islands", label: page.look.t("Islands") }]
                    current: page.value.format
                    onChose: key => page.set("format", key)
                }
            }
            Setting {
                look: page.look
                title: page.look.t("Height")
                note: page.look.t("The text stays sharp at every one.")
                Choice {
                    width: parent.width
                    spacing: 4
                    buttonHeight: 30
                    look: page.look
                    prefix: "height-"
                    options: Store.BAR_HEIGHTS.map(n => ({ key: String(n), label: String(n) }))
                    current: String(page.value.height)
                    onChose: key => page.set("height", Number(key))
                }
            }
            Item { width: 1; height: 14 }
            Label {
                look: page.look
                text: page.look.t("Click an item in the zones to see its options here.")
                color: page.look.muted
                font.pixelSize: 12
            }
        }
    }
    Component {
        id: menuOptions
        Column {
            Setting {
                look: page.look
                title: page.look.t("What the button does")
                note: page.look.t("The quick menu, or the launcher.")
                Choice {
                    width: Math.min(parent.width, 340)
                    spacing: 6
                    buttonHeight: 30
                    look: page.look
                    prefix: "left-"
                    options: [{ key: "menu", label: page.look.t("Quick menu") }, { key: "launcher", label: page.look.t("Launcher") }]
                    current: page.value.leftButton
                    onChose: key => page.set("leftButton", key)
                }
            }
        }
    }
    Component {
        id: workspaceOptions
        Column {
            spacing: 6
            Row {
                spacing: 10
                Repeater {
                    model: ["a", "b", "c"]
                    ChoiceCard {
                        id: model
                        required property string modelData
                        objectName: "workspaces-" + modelData
                        width: (options.width - 20) / 3
                        height: 100
                        screenHeight: 48
                        look: page.look
                        text: page.panel.workspaceModel(page.panel.styleId, modelData)
                        chosen: page.value.workspaces === modelData
                        onAct: page.set("workspaces", model.modelData)
                        WorkspaceDrawing {
                            anchors.fill: parent
                            look: page.look
                            model: model.modelData
                        }
                    }
                }
            }
            Setting {
                look: page.look
                title: page.look.t("How many to show")
                note: page.look.t("Empty places up to this number.")
                Choice {
                    width: Math.min(parent.width, 240)
                    spacing: 6
                    buttonHeight: 30
                    look: page.look
                    prefix: "count-"
                    options: Store.BAR_WORKSPACE_COUNTS.map(n => ({ key: String(n), label: String(n) }))
                    current: String(page.value.workspaceCount)
                    onChose: key => page.set("workspaceCount", Number(key))
                }
            }
            Setting {
                look: page.look
                title: page.look.t("Mark open windows")
                note: page.look.t("Tells the workspaces in use apart.")
                Flip { key: "workspaceDot" }
            }
        }
    }
    Component {
        id: windowOptions
        Column {
            Setting {
                look: page.look
                title: page.look.t("Largest width")
                note: page.look.t("Only on the full bar.")
                Choice {
                    width: Math.min(parent.width, 340)
                    spacing: 6
                    buttonHeight: 30
                    look: page.look
                    prefix: "window-"
                    options: [{ key: "small", label: page.look.t("Short") }, { key: "medium", label: page.look.t("Medium") },
                        { key: "full", label: page.look.t("All the room") }]
                    current: page.value.windowWidth
                    onChose: key => page.set("windowWidth", key)
                }
            }
        }
    }
    Component {
        id: clockOptions
        Column {
            Setting {
                look: page.look
                title: page.look.t("Date")
                note: page.look.t("The day beside the time.")
                Flip { key: "date" }
            }
            Setting {
                look: page.look
                title: page.look.t("Weather")
                note: page.look.t("The temperature now.")
                Flip { key: "weather" }
            }
        }
    }
    Component {
        id: mediaOptions
        Column {
            Setting {
                look: page.look
                title: page.look.t("Title width")
                note: page.look.t("It gives way when the bar is full.")
                Choice {
                    width: Math.min(parent.width, 340)
                    spacing: 6
                    buttonHeight: 30
                    look: page.look
                    prefix: "media-"
                    options: page.sizes()
                    current: page.value.mediaWidth
                    onChose: key => page.set("mediaWidth", key)
                }
            }
        }
    }
    Component {
        id: batteryOptions
        Column {
            Setting {
                look: page.look
                title: page.look.t("Percentage")
                note: page.look.t("The number above the level.")
                Flip { key: "batteryPercent" }
            }
            Setting {
                look: page.look
                title: page.look.t("Which devices")
                note: page.look.t("The one that runs out first shows.")
                Choice {
                    width: Math.min(parent.width, 340)
                    spacing: 6
                    buttonHeight: 30
                    look: page.look
                    prefix: "scope-"
                    options: [{ key: "all", label: page.look.t("All") }, { key: "laptop", label: page.look.t("Laptop") },
                        { key: "wireless", label: page.look.t("Wireless") }]
                    current: page.value.batteryScope
                    onChose: key => page.set("batteryScope", key)
                }
            }
        }
    }
    Component {
        id: statsOptions
        Column {
            Setting {
                look: page.look
                title: page.look.t("What to measure")
                note: page.look.t("The panel shows both either way.")
                Choice {
                    width: Math.min(parent.width, 340)
                    spacing: 6
                    buttonHeight: 30
                    look: page.look
                    prefix: "stats-"
                    options: [{ key: "both", label: page.look.t("Both") }, { key: "cpu", label: page.look.t("Processor") },
                        { key: "memory", label: page.look.t("Memory") }]
                    current: page.value.statsShow
                    onChose: key => page.set("statsShow", key)
                }
            }
        }
    }
    Component {
        id: trayOptions
        Column {
            Setting {
                look: page.look
                title: page.look.t("Most icons on the bar")
                note: page.look.t("The rest stay behind the arrow. Zero: the arrow alone.")
                Row {
                    spacing: 6
                    PushButton {
                        objectName: "tray-less"
                        width: 36
                        height: 30
                        look: page.look
                        text: "−"
                        armed: page.value.trayMax > 0
                        onAct: page.set("trayMax", Math.max(0, page.value.trayMax - 1))
                    }
                    Label {
                        objectName: "tray-max"
                        width: 48
                        height: 30
                        horizontalAlignment: Text.AlignHCenter
                        verticalAlignment: Text.AlignVCenter
                        look: page.look
                        text: String(page.value.trayMax)
                        font.pixelSize: 17
                    }
                    PushButton {
                        objectName: "tray-more"
                        width: 36
                        height: 30
                        look: page.look
                        text: "+"
                        armed: page.value.trayMax < 10
                        onAct: page.set("trayMax", Math.min(10, page.value.trayMax + 1))
                    }
                }
            }
            Setting {
                look: page.look
                title: page.look.t("Icon colour")
                note: page.look.t("The style's, or as each app draws them.")
                Choice {
                    width: Math.min(parent.width, 340)
                    spacing: 6
                    buttonHeight: 30
                    look: page.look
                    prefix: "tray-color-"
                    options: [{ key: "style", label: page.look.t("Style colour") }, { key: "original", label: page.look.t("App colours") }]
                    current: page.value.trayColor
                    onChose: key => page.set("trayColor", key)
                }
            }
            Setting {
                look: page.look
                title: page.look.t("Icon size")
                note: page.look.t("Within the height of the bar.")
                Choice {
                    width: Math.min(parent.width, 340)
                    spacing: 6
                    buttonHeight: 30
                    look: page.look
                    prefix: "tray-size-"
                    options: page.sizes()
                    current: page.value.traySize
                    onChose: key => page.set("traySize", key)
                }
            }
            Setting {
                look: page.look
                title: page.look.t("Signal an app that asks for attention")
                note: page.look.t("Its icon pulses and the arrow is marked.")
                Flip { key: "trayAlert" }
            }
        }
    }
    Component {
        id: phoneOptions
        Column {
            Setting {
                look: page.look
                title: page.look.t("Phone battery")
                note: page.look.t("Its percentage beside the icon.")
                Flip { key: "phoneBattery" }
            }
        }
    }
    Component {
        id: volumeOptions
        Column {
            Setting {
                look: page.look
                title: page.look.t("Percentage")
                note: page.look.t("The number beside the speaker.")
                Flip { key: "volumePercent" }
            }
        }
    }
    Component {
        id: plainOptions
        Column {
            Item { width: 1; height: 10 }
            Label {
                look: page.look
                text: page.look.t("This item can only be moved or hidden.")
                color: page.look.muted
                font.pixelSize: 12
            }
        }
    }
}
