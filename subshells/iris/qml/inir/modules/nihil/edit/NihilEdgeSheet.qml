pragma ComponentBehavior: Bound

import QtQuick
import inir
import inir.services
import inir.modules.common
import inir.modules.nihil.style

Item {
    id: root

    property bool open: false
    // The part asked for from the card ("bar", "dock", "notifications", "osd"): it comes into view, on a plate.
    property string focusPart: ""
    // The screen's height over its width, for the small screens.
    property real aspect: 0.5625
    signal closeAsked()

    readonly property var nihil: Config.options?.nihil ?? ({})
    function set(path: string, value: var): void { Config.setNestedValue("nihil." + path, value) }

    readonly property real pad: NihilStyle.s(16)
    onFocusPartChanged: bringTimer.restart()
    onOpenChanged: if (root.open) bringTimer.restart()
    Timer { id: bringTimer; interval: 0; onTriggered: root.bring() }
    function bring(): void {
        const part = ({ bar: barPart, dock: dockPart, notifications: notesPart, osd: osdPart })[root.focusPart]
        if (!part || scroller.contentHeight <= scroller.height)
            return
        scroller.contentY = NihilStyle.clamp(part.y - root.pad, 0, scroller.contentHeight - scroller.height)
    }

    // ── The small screens: marks in px, each one's hit reaching a little past it ──
    readonly property real miniWidth: NihilStyle.s(124)
    readonly property real miniHeight: Math.round(root.miniWidth * root.aspect)
    readonly property real inset: NihilStyle.s(6)
    readonly property real thick: NihilStyle.s(7)
    readonly property string barEdge: NihilStyle.barEdge
    readonly property bool barShown: (root.nihil.panel?.visibility ?? "always") !== "hidden"
    // What the bar takes from each side of a small screen, for the parts placed by it.
    function barRoom(edge: string): real { return root.barShown && root.barEdge === edge ? root.thick + root.inset : 0 }
    readonly property var barPlaces: {
        const w = root.miniWidth, h = root.miniHeight, i = root.inset, t = root.thick
        return [
            { value: "top", label: "Top", x: 2 * i + t, y: i, w: w - 4 * i - 2 * t, h: t },
            { value: "bottom", label: "Bottom", x: 2 * i + t, y: h - i - t, w: w - 4 * i - 2 * t, h: t },
            { value: "left", label: "Left", x: i, y: 2 * i + t, w: t, h: h - 4 * i - 2 * t },
            { value: "right", label: "Right", x: w - i - t, y: 2 * i + t, w: t, h: h - 4 * i - 2 * t }
        ]
    }
    readonly property var dockPlaces: {
        const w = root.miniWidth, h = root.miniHeight, i = root.inset, t = root.thick
        const along = Math.round(w * 0.4), down = Math.round(h * 0.46)
        return [
            { value: "bottom", label: "Bottom", x: (w - along) / 2, y: h - i - t - root.barRoom("bottom"), w: along, h: t },
            { value: "left", label: "Left", x: i + root.barRoom("left"), y: (h - down) / 2, w: t, h: down },
            { value: "right", label: "Right", x: w - i - t - root.barRoom("right"), y: (h - down) / 2, w: t, h: down }
        ]
    }
    function spots(centre: bool): var {
        const w = Math.round(root.miniWidth * 0.3), h = NihilStyle.s(8), i = root.inset
        const left = i + root.barRoom("left"), right = root.miniWidth - i - w - root.barRoom("right")
        const top = i + root.barRoom("top"), bottom = root.miniHeight - i - h - root.barRoom("bottom")
        const out = [
            { value: "topLeft", label: "Top left", x: left, y: top },
            { value: "top", label: "Top", x: (left + right) / 2, y: top },
            { value: "topRight", label: "Top right", x: right, y: top },
            { value: "bottomLeft", label: "Bottom left", x: left, y: bottom },
            { value: "bottom", label: "Bottom", x: (left + right) / 2, y: bottom },
            { value: "bottomRight", label: "Bottom right", x: right, y: bottom }
        ]
        if (centre)
            out.push({ value: "center", label: "Centre", x: (left + right) / 2, y: (top + bottom) / 2 })
        return out.map(spot => Object.assign(spot, { w: w, h: h }))
    }
    function placeName(places: var, value: string): string {
        const place = places.find(entry => entry.value === value)
        return place ? Translation.tr(place.label) : ""
    }

    component MiniScreen: Item {
        id: mini
        property var places: []
        property string current: ""
        property bool lit: true
        property bool showsBar: true
        property string accessibleName: ""
        signal picked(string value)
        width: root.miniWidth
        height: root.miniHeight
        opacity: mini.lit ? 1 : 0.55
        Accessible.role: Accessible.List
        Accessible.name: mini.accessibleName

        Rectangle {
            anchors.fill: parent
            radius: NihilStyle.r(10)
            color: Qt.alpha(NihilStyle.text, 0.05)
            border.width: 1
            border.color: NihilStyle.border
        }
        // The bar where it is, so the other parts are placed by it.
        Rectangle {
            readonly property var at: root.barPlaces.find(place => place.value === root.barEdge)
            visible: mini.showsBar && root.barShown && at !== undefined
            x: at?.x ?? 0
            y: at?.y ?? 0
            width: at?.w ?? 0
            height: at?.h ?? 0
            radius: Math.min(width, height) / 2
            color: Qt.alpha(NihilStyle.text, 0.3)
        }
        Repeater {
            model: mini.places
            delegate: MouseArea {
                id: place
                required property var modelData
                readonly property bool chosen: mini.lit && mini.current === place.modelData.value
                readonly property real reach: NihilStyle.s(5)
                x: place.modelData.x - place.reach
                y: place.modelData.y - place.reach
                width: place.modelData.w + 2 * place.reach
                height: place.modelData.h + 2 * place.reach
                hoverEnabled: true
                cursorShape: Qt.PointingHandCursor
                Accessible.role: Accessible.RadioButton
                Accessible.name: Translation.tr(place.modelData.label)
                Accessible.checked: place.chosen
                onClicked: mini.picked(place.modelData.value)
                Rectangle {
                    x: place.reach
                    y: place.reach
                    width: place.modelData.w
                    height: place.modelData.h
                    radius: Math.min(width, height) / 2
                    color: place.chosen ? NihilStyle.accent
                        : place.containsMouse ? Qt.alpha(NihilStyle.text, 0.42) : Qt.alpha(NihilStyle.text, 0.14)
                    Behavior on color { ColorAnimation { duration: NihilStyle.durationShort } }
                }
            }
        }
    }

    // One part: its name, a switch when it can be off, and what it holds; on a plate while it is the one asked for.
    component Part: Item {
        id: part
        required property string key
        required property string title
        required property string glyph
        property bool switchable: false
        property bool on: true
        signal switched()
        default property alias content: held.data
        readonly property bool asked: root.focusPart === part.key
        width: parent?.width ?? 0
        implicitHeight: held.y + held.implicitHeight + NihilStyle.s(12)

        Rectangle {
            x: -NihilStyle.s(8)
            y: -NihilStyle.s(8)
            width: part.width + NihilStyle.s(16)
            height: part.height + NihilStyle.s(4)
            radius: NihilStyle.radiusSmall
            color: NihilStyle.fill
            opacity: part.asked ? 1 : 0
            Behavior on opacity { NumberAnimation { duration: NihilStyle.durationMedium } }
        }
        Item {
            id: head
            width: part.width
            height: NihilStyle.s(30)
            NIcon {
                anchors.verticalCenter: parent.verticalCenter
                text: part.glyph
                size: NihilStyle.s(18)
                color: NihilStyle.textSecondary
            }
            NText {
                anchors.verticalCenter: parent.verticalCenter
                x: NihilStyle.s(28)
                width: parent.width - x - (toggle.visible ? toggle.width + NihilStyle.s(8) : 0)
                text: part.title
                elide: Text.ElideRight
                font.pixelSize: NihilStyle.textBody
                font.weight: Font.DemiBold
            }
            NSwitch {
                id: toggle
                anchors.right: parent.right
                anchors.verticalCenter: parent.verticalCenter
                visible: part.switchable
                on: part.on
                name: part.title
                onToggled: part.switched()
            }
        }
        Column {
            id: held
            y: head.height + NihilStyle.s(8)
            width: part.width
            spacing: NihilStyle.s(10)
        }
    }

    // A small screen and, beside it, the place it marks.
    component Placing: Row {
        id: placing
        property alias places: screen.places
        property alias current: screen.current
        property alias lit: screen.lit
        property alias showsBar: screen.showsBar
        property alias accessibleName: screen.accessibleName
        property string note: ""
        signal picked(string value)
        spacing: NihilStyle.s(14)
        MiniScreen {
            id: screen
            onPicked: value => placing.picked(value)
        }
        Column {
            anchors.verticalCenter: parent.verticalCenter
            width: (placing.parent?.width ?? 0) - root.miniWidth - placing.spacing
            spacing: NihilStyle.s(2)
            NText {
                width: parent.width
                text: screen.lit ? root.placeName(screen.places, screen.current) : Translation.tr("Off")
                elide: Text.ElideRight
                font.pixelSize: NihilStyle.textBody
                font.weight: Font.Medium
            }
            NText {
                width: parent.width
                visible: placing.note.length > 0
                text: placing.note
                wrapMode: Text.Wrap
                color: NihilStyle.textSecondary
                font.pixelSize: NihilStyle.textCaption
            }
        }
    }
    component Caption: NText {
        color: NihilStyle.textSecondary
        font.pixelSize: NihilStyle.textCaption
        font.weight: Font.Medium
    }

    Flickable {
        id: scroller
        anchors.fill: parent
        anchors.margins: root.pad
        contentWidth: width
        contentHeight: parts.implicitHeight
        interactive: contentHeight > height
        boundsBehavior: Flickable.StopAtBounds
        clip: true

        Column {
            id: parts
            width: scroller.width
            spacing: NihilStyle.s(14)

            Item {
                width: parent.width
                height: NihilStyle.s(32)
                NText {
                    anchors.verticalCenter: parent.verticalCenter
                    width: parent.width - closeKey.width - NihilStyle.s(8)
                    text: Translation.tr("Screen edges")
                    elide: Text.ElideRight
                    font.pixelSize: NihilStyle.textLarge
                    font.weight: Font.DemiBold
                }
                NButton {
                    id: closeKey
                    anchors.right: parent.right
                    anchors.verticalCenter: parent.verticalCenter
                    icon: "close"
                    tone: "transparent"
                    Accessible.name: Translation.tr("Close")
                    onClicked: root.closeAsked()
                }
            }

            Part {
                id: barPart
                key: "bar"
                title: Translation.tr("Bar")
                glyph: "bar"
                Placing {
                    places: root.barPlaces
                    current: root.barEdge
                    showsBar: false
                    accessibleName: Translation.tr("Edge")
                    onPicked: value => root.set("panel.position", value)
                }
                Caption { text: Translation.tr("Style") }
                NSegmented {
                    width: parent.width
                    options: [{ value: "float", label: "Floating" }, { value: "islands", label: "Islands" }, { value: "edge", label: "Attached" }]
                    current: ["edge", "islands"].includes(root.nihil.panel?.style) ? root.nihil.panel.style : "float"
                    accessibleName: Translation.tr("Style")
                    onPicked: value => root.set("panel.style", value)
                }
                Caption { text: Translation.tr("Shown") }
                NihilChips {
                    width: parent.width
                    options: [["always", "Always"], ["desktop", "On an empty desktop"], ["overview", "In the overview"], ["hidden", "Never"]]
                    current: root.nihil.panel?.visibility ?? "always"
                    onPicked: value => root.set("panel.visibility", value)
                }
            }

            Part {
                id: dockPart
                key: "dock"
                title: Translation.tr("Dock")
                glyph: "dock_to_bottom"
                switchable: true
                on: root.nihil.modules?.dock ?? true
                onSwitched: root.set("modules.dock", !dockPart.on)
                Placing {
                    places: root.dockPlaces
                    current: ["left", "right"].includes(root.nihil.dock?.position) ? root.nihil.dock.position : "bottom"
                    lit: dockPart.on
                    accessibleName: Translation.tr("Position")
                    onPicked: value => {
                        root.set("dock.position", value)
                        if (!dockPart.on) root.set("modules.dock", true)
                    }
                }
                Caption { visible: dockPart.on; text: Translation.tr("Shown") }
                NihilChips {
                    width: parent.width
                    visible: dockPart.on
                    options: [["always", "Always"], ["desktop", "On an empty desktop"], ["hover", "Only at the pointer"]]
                    current: root.nihil.dock?.visibility ?? "desktop"
                    onPicked: value => root.set("dock.visibility", value)
                }
                Caption { visible: dockPart.on; text: Translation.tr("Shape") }
                NSegmented {
                    width: parent.width
                    visible: dockPart.on
                    options: [{ value: "float", label: "Floating" }, { value: "attached", label: "On the edge" }, { value: "panel", label: "Whole side" }]
                    current: ["attached", "panel"].includes(root.nihil.dock?.style) ? root.nihil.dock.style : "float"
                    accessibleName: Translation.tr("Shape")
                    onPicked: value => root.set("dock.style", value)
                }
            }

            Part {
                id: notesPart
                key: "notifications"
                title: Translation.tr("Notifications")
                glyph: "bell"
                switchable: true
                on: root.nihil.modules?.notifications ?? true
                onSwitched: root.set("modules.notifications", !notesPart.on)
                Placing {
                    places: root.spots(false)
                    current: root.nihil.notifications?.position ?? "top"
                    lit: notesPart.on
                    accessibleName: Translation.tr("Position")
                    onPicked: value => {
                        root.set("notifications.position", value)
                        if (!notesPart.on) root.set("modules.notifications", true)
                    }
                }
            }

            Part {
                id: osdPart
                key: "osd"
                readonly property string position: root.nihil.osd?.position ?? "bottom"
                title: Translation.tr("Volume and brightness popup")
                glyph: "volume_up"
                switchable: true
                on: (root.nihil.modules?.osd ?? true) && osdPart.position !== "off"
                onSwitched: {
                    if (osdPart.on) {
                        root.set("modules.osd", false)
                        return
                    }
                    root.set("modules.osd", true)
                    if (osdPart.position === "off") root.set("osd.position", "bottom")
                }
                Placing {
                    places: root.spots(true)
                    current: osdPart.position
                    lit: osdPart.on
                    accessibleName: Translation.tr("Position")
                    onPicked: value => {
                        root.set("osd.position", value)
                        if (!(root.nihil.modules?.osd ?? true)) root.set("modules.osd", true)
                    }
                }
            }
        }
    }
}
