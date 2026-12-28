pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import inir.services
import inir.modules.common
import inir.modules.iris.components
import inir.modules.iris.style

Column {
    id: root

    property var spec: ({})
    readonly property real d: IrisStyle.settingsDensity
    readonly property var facts: CompositorConfig.displayFacts(CompositorConfig.output)

    spacing: Math.round(10 * root.d)

    Timer {
        interval: CompositorConfig.watchEvery
        repeat: true
        triggeredOnStart: true
        running: root.visible
        onTriggered: CompositorConfig.watchDisplays()
    }

    Grid {
        id: grid
        width: parent.width
        columns: Math.max(1, Math.min(root.facts.length, Math.floor((grid.width + grid.columnSpacing) / Math.round(150 * root.d))))
        columnSpacing: Math.round(18 * root.d)
        rowSpacing: Math.round(12 * root.d)

        Repeater {
            model: ScriptModel { values: root.facts; objectProp: "key" }
            Column {
                id: fact
                required property var modelData
                width: Math.floor((grid.width - (grid.columns - 1) * grid.columnSpacing) / Math.max(1, grid.columns))
                spacing: Math.round(2 * root.d)
                Accessible.role: Accessible.StaticText
                Accessible.name: [fact.modelData.label, fact.modelData.value, fact.modelData.status].filter(part => part.length > 0).join(", ")
                IrisText {
                    width: parent.width
                    text: fact.modelData.label
                    color: IrisStyle.subtext
                    font.pixelSize: IrisStyle.typeMeta
                    wrapMode: Text.WordWrap
                }
                IrisText {
                    width: parent.width
                    text: fact.modelData.value
                    font.pixelSize: IrisStyle.typeBody
                    font.weight: IrisStyle.weight(Font.DemiBold)
                    font.features: ({ "tnum": 1 })
                    wrapMode: Text.WordWrap
                }
                IrisText {
                    width: parent.width
                    visible: text.length > 0
                    text: fact.modelData.status
                    color: fact.modelData.state === "active" ? IrisStyle.accent : IrisStyle.subtext
                    font.pixelSize: IrisStyle.typeMeta
                    wrapMode: Text.WordWrap
                }
            }
        }
    }

    Repeater {
        model: ScriptModel { values: root.facts.filter(fact => fact.note.length > 0); objectProp: "key" }
        IrisText {
            required property var modelData
            width: root.width
            text: modelData.note
            color: IrisStyle.subtext
            font.pixelSize: IrisStyle.typeMeta
            wrapMode: Text.WordWrap
        }
    }
}
