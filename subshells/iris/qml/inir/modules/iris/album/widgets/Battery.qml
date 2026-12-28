import QtQuick
import inir.services
import inir.modules.iris.widgets

// What runs on a charge: one as its figure over its line, several a line each.
Print {
    id: sheet
    body: Item {
        id: page
        readonly property var face: sheet.face
        readonly property var devices: page.face.devices
        readonly property var first: page.devices[0] ?? null
        readonly property var rest: page.devices.slice(1)
        readonly property real line: page.face.dp(38)
        function tint(device: var): color { return device?.low && !device.charging ? sheet.danger : sheet.ink }
        function state(device: var): string { return device?.charging ? Translation.tr("Charging") : Translation.tr("On battery") }
        Rest { visible: page.first === null; leaf: sheet; glyph: "power"; title: Translation.tr("On power"); detail: page.face.small ? "" : Translation.tr("Devices you pair show up here") }
        Item {
            visible: page.first !== null
            width: page.face.medium && page.rest.length > 0 ? Math.round(page.width * 0.42) : page.width
            height: page.face.large ? page.height - page.rest.length * page.line - (page.rest.length > 0 ? page.face.dp(18) : 0) : page.height
            Mark { leaf: sheet; flush: true; text: page.first?.charging ? "bolt" : page.first?.glyph ?? "battery_full"; size: page.face.large ? 44 : 28 }
            Rule { leaf: sheet; y: lead.y + lead.figureTop - height - page.face.dp(14); width: parent.width; value: page.first?.level ?? 0; tint: page.tint(page.first) }
            Lead { id: lead; leaf: sheet; y: parent.height - height; width: parent.width; parts: [{ value: Math.round((page.first?.level ?? 0) * 100), unit: "%" }]; size: page.face.large ? 84 : 46; tone: page.tint(page.first); title: page.first?.name ?? ""; detail: page.face.small && page.rest.length > 0 ? page.rest[0].name + " " + Math.round(page.rest[0].level * 100) + "%" : page.state(page.first) }
        }
        Repeater {
            model: page.face.small ? 0 : page.rest.length
            Item {
                id: row
                required property int index
                readonly property var modelData: page.rest[row.index] ?? page.first
                x: page.width - width
                y: page.height - (page.rest.length - row.index) * page.line
                width: page.face.medium ? Math.round(page.width * 0.5) : page.width
                height: page.line
                Mark { id: glyph; leaf: sheet; text: row.modelData.charging ? "bolt" : row.modelData.glyph; size: 18; y: rule.y - height - page.face.dp(5) }
                FaceText { face: page.face; x: glyph.width + page.face.dp(8); width: parent.width - x - value.width - page.face.dp(8); y: rule.y - height - page.face.dp(6); text: row.modelData.name; size: 13; color: sheet.ink2 }
                FaceText { id: value; face: page.face; anchors.right: parent.right; y: rule.y - height - page.face.dp(6); text: Math.round(row.modelData.level * 100) + "%"; size: 13.5; weight: Font.DemiBold; font.features: ({ "tnum": 1 }); color: page.tint(row.modelData) }
                Rule { id: rule; leaf: sheet; y: parent.height - height; width: parent.width; value: row.modelData.level; tint: page.tint(row.modelData) }
            }
        }
    }
}
