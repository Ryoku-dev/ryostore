import QtQuick
import inir.services
import inir.modules.iris.widgets

// The machine: the reading that leads as its figure under how it went, the rest a line each.
Print {
    id: sheet
    body: Item {
        id: page
        readonly property var face: sheet.face
        readonly property var first: page.face.leadEntry
        readonly property var rest: page.face.small ? [] : page.face.rest.slice(0, 4)
        readonly property real line: page.face.dp(page.face.medium ? 30 : 34)
        function tint(key: string): color { return page.face.level(key) >= 0.85 ? sheet.danger : sheet.ink } // iris-literal: where a reading asks for attention
        Rest { visible: page.first === null; leaf: sheet; glyph: "monitor_heart"; title: Translation.tr("Choose what to watch") }
        Trace {
            visible: page.first !== null
            leaf: sheet
            width: lead.width
            height: lead.y - page.face.dp(page.face.large ? 20 : 14)
            values: page.first ? page.face.history(page.first.key) : []
            tint: page.tint(page.first?.key ?? "cpu")
        }
        Lead {
            id: lead
            visible: page.first !== null
            leaf: sheet
            width: page.face.medium ? Math.round(page.width * 0.42) : page.width
            y: (page.face.large ? page.height - page.rest.length * page.line - page.face.dp(16) : page.height) - height
            parts: page.first ? [{ value: page.face.figure(page.first.key), unit: page.face.unit(page.first.key) }] : []
            size: page.face.large ? 72 : 46
            rolls: false
            tone: page.tint(page.first?.key ?? "cpu")
            title: page.first ? page.face.name(page.first) : ""
            detail: page.face.small ? page.face.rest.slice(0, 1).map(entry => page.face.short(entry) + " " + page.face.figure(entry.key) + page.face.unit(entry.key)).join("") : ""
        }
        Repeater {
            model: page.rest
            Item {
                id: row
                required property var modelData
                required property int index
                x: page.width - width
                y: page.height - (page.rest.length - row.index) * page.line
                width: page.face.medium ? Math.round(page.width * 0.5) : page.width
                height: page.line
                FaceText { face: page.face; width: parent.width - value.width - page.face.dp(8); y: rule.y - height - page.face.dp(4); text: page.face.large ? page.face.name(row.modelData) : page.face.short(row.modelData); size: 13; color: sheet.ink2 }
                FaceText { id: value; face: page.face; anchors.right: parent.right; y: rule.y - height - page.face.dp(4); text: page.face.figure(row.modelData.key) + page.face.unit(row.modelData.key); size: 13.5; weight: Font.DemiBold; font.features: ({ "tnum": 1 }); color: page.tint(row.modelData.key) }
                Rule { id: rule; leaf: sheet; y: parent.height - height; width: parent.width; value: page.face.level(row.modelData.key); tint: page.tint(row.modelData.key) }
            }
        }
    }
}
