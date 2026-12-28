import QtQuick
import inir.services
import inir.modules.iris.style
import inir.modules.iris.widgets

// Other cities: the one that leads as its time under its sky, the rest a line each. A tap on a line leads with it; small, a
// tap anywhere brings the next.
Print {
    id: sheet
    body: Item {
        id: page
        readonly property var face: sheet.face
        readonly property var cities: page.face.cities
        property int pick: 0
        readonly property int at: Math.min(page.pick, page.cities.length - 1)
        readonly property var first: page.cities[page.at] ?? null
        readonly property var rest: page.face.small ? [] : page.cities.map((city, index) => index).filter(index => index !== page.at)
        readonly property bool named: page.face.widget.showNames
        readonly property bool offsets: page.face.widget.showOffsets
        readonly property real line: page.face.dp(page.face.large ? 46 : 40)
        // Its day from midnight to midnight: how much of it has gone.
        function gone(index: int): real { const local = WorldClock.cityDisplayDate(index); return (local.getHours() + local.getMinutes() / 60) / 24 }
        Rest { visible: page.first === null; leaf: sheet; glyph: "public"; title: Translation.tr("Add a city") }
        Item {
            visible: page.first !== null
            width: page.face.medium && page.rest.length > 0 ? Math.round(page.width * 0.44) : page.width
            height: page.height - (page.face.large && page.rest.length > 0 ? page.rest.length * page.line + page.face.dp(12) : 0)
            Mark { leaf: sheet; flush: true; text: page.first?.isDay ? "light_mode" : "dark_mode"; size: page.face.large ? 44 : 28 }
            Rule { leaf: sheet; visible: page.face.large; y: lead.y - page.face.dp(22); width: parent.width; value: page.at >= 0 ? page.gone(page.at) : 0 }
            Lead {
                id: lead
                leaf: sheet
                y: parent.height - height
                width: parent.width
                parts: { const time = IrisFaceData.clockParts(page.first?.time ?? "0:00"); return [{ value: time.hours + ":" + time.minutes, unit: time.period }] }
                size: page.face.large ? 92 : page.face.small ? (page.first?.time ?? "").length > 5 ? 36 : 46 : 48
                title: page.named ? page.first?.name ?? "" : ""
                detail: page.offsets && page.at >= 0 ? page.face.shift(page.at) : ""
            }
        }
        Repeater {
            model: page.rest
            Item {
                id: row
                required property int modelData
                required property int index
                readonly property var city: page.cities[row.modelData] ?? null
                x: page.width - width
                y: page.height - (page.rest.length - row.index) * page.line
                width: page.face.medium ? Math.round(page.width * 0.48) : page.width
                height: page.line
                activeFocusOnTab: true
                Keys.onReturnPressed: page.pick = row.modelData
                Keys.onSpacePressed: page.pick = row.modelData
                Accessible.role: Accessible.Button
                Accessible.name: (row.city?.name ?? "") + ", " + (row.city?.time ?? "")
                Accessible.onPressAction: page.pick = row.modelData
                FaceText { face: page.face; width: parent.width - time.width - page.face.dp(8); y: parent.height - height - (away.visible ? away.height : 0); text: row.city?.name ?? ""; size: 14; weight: Font.DemiBold; color: over.hovered || row.activeFocus ? sheet.ink : row.city?.isDay ? sheet.ink : sheet.ink2 }
                FaceText { id: away; visible: page.offsets && page.face.large; face: page.face; width: parent.width - time.width - page.face.dp(8); y: parent.height - height; text: page.face.shift(row.modelData); size: 12; color: sheet.ink2 }
                Figure { id: time; leaf: sheet; anchors.right: parent.right; y: parent.height - height - page.face.dp(4); text: row.city?.time ?? ""; size: 22; tone: row.city?.isDay ? sheet.ink : sheet.ink2 }
                HoverHandler { id: over; cursorShape: Qt.PointingHandCursor }
                TapHandler { gesturePolicy: TapHandler.WithinBounds; onTapped: page.pick = row.modelData }
            }
        }
        TapHandler { enabled: page.face.small && page.cities.length > 1; gesturePolicy: TapHandler.WithinBounds; onTapped: page.pick = (page.at + 1) % page.cities.length }
    }
}
