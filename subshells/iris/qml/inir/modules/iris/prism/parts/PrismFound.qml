pragma ComponentBehavior: Bound
import QtQuick
import inir.modules.iris.components
import Quickshell
import inir.services
import inir.modules.iris.prism.core
import inir.modules.iris.prism.model
import inir.modules.iris.prism.controls
import inir.modules.iris.prism.fx

Column {
    id: root
    property string asked: ""
    signal open(var place)
    signal reach(var row)
    signal cleared()
    spacing: PrismTheme.dp(14)

    readonly property var hits: PrismModel.search(root.asked)
    readonly property var places: PrismModel.places(root.asked)
    property int built: 12
    onAskedChanged: { root.built = 12; grow.restart() }
    Component.onCompleted: if (root.built < root.hits.length) grow.restart()
    Timer {
        id: grow
        interval: 16
        repeat: true
        onTriggered: { root.built += 8; if (root.built >= root.hits.length) grow.stop() }
    }
    function same(a: string, b: string): bool { return String(a ?? "").trim().toLowerCase() === String(b ?? "").trim().toLowerCase() }
    readonly property var pages: {
        const out = []
        const at = ({})
        for (const row of root.hits.slice(0, root.built)) {
            const id = String(row.page)
            if (at[id] === undefined) { at[id] = out.length; out.push({ key: id, sections: [] }) }
            const page = out[at[id]]
            const title = String(row.section ?? "")
            let section = page.sections.find(entry => entry.title === title)
            if (!section) { section = { key: id + "|" + title, title: title, rows: [] }; page.sections.push(section) }
            section.rows.push(row)
        }
        return out
    }
    readonly property real markSize: PrismTheme.dp(30)
    readonly property real indent: root.markSize + PrismTheme.dp(14)

    PrismPlaces {
        visible: root.places.length > 0
        width: root.width
        places: root.places
        onOpen: place => root.open(place)
    }
    Column {
        visible: root.hits.length === 0 && root.places.length === 0
        width: root.width
        topPadding: PrismTheme.dp(36)
        spacing: PrismTheme.dp(8)

        // Nothing found: the search itself as a body of light, one line, and the way back (the language's empty state).
        PrismLight {
            anchors.horizontalCenter: parent.horizontalCenter
            width: PrismTheme.dp(220)
            height: PrismTheme.dp(150)
            glyph: "search_off"
            bare: true
            reach: 0.86
            centre: Qt.point(0.5, 0.5)
            seed: 0.41
        }
        PrismText {
            width: parent.width
            horizontalAlignment: Text.AlignHCenter
            text: Translation.tr("No setting matches that.")
            prose: true
            color: PrismTheme.ink
            font.pixelSize: PrismTheme.head
            font.weight: Font.DemiBold
        }
        Item { width: 1; height: PrismTheme.dp(4) }
        PrismPill {
            anchors.horizontalCenter: parent.horizontalCenter
            glyph: "close"
            text: Translation.tr("Clear search")
            onClicked: root.cleared()
        }
    }
    Column {
        width: root.width
        spacing: 0
        Repeater {
            model: ScriptModel { objectProp: "key"; values: root.pages }
            delegate: Column {
                id: hitPage
                required property var modelData
                required property int index
                readonly property var page: PrismModel.page(hitPage.modelData.key)
                readonly property color hue: PrismModel.hueOf(hitPage.modelData.key)
                width: root.width
                spacing: 0
                IrisHairline {
                    visible: hitPage.index > 0 || root.places.length > 0
                    width: parent.width
                    tone: PrismTheme.line
                }
                Item {
                    width: parent.width
                    height: root.markSize + PrismTheme.dp(hitPage.index > 0 || root.places.length > 0 ? 40 : 16)
                    Rectangle {
                        x: -PrismTheme.dp(12)
                        y: parent.height - root.markSize - PrismTheme.dp(8) - PrismTheme.dp(6)
                        width: parent.width + PrismTheme.dp(24)
                        height: root.markSize + PrismTheme.dp(12)
                        radius: PrismTheme.dp(12)
                        color: pageArea.pressed ? PrismTheme.fillPress : pageArea.containsMouse ? PrismTheme.fill : "transparent"
                        Behavior on color { enabled: !Recolour.moving; ColorAnimation { duration: PrismTheme.ms(120); easing.type: Easing.OutCubic } }
                    }
                    // The page's mark in its chapter's voice, as the sidebar lights the page you are on: no plate.
                    PrismGlyph {
                        id: pageMark
                        y: parent.height - root.markSize - PrismTheme.dp(8)
                        width: root.markSize
                        height: width
                        horizontalAlignment: Text.AlignHCenter
                        verticalAlignment: Text.AlignVCenter
                        text: String(hitPage.page?.glyph ?? "tune")
                        iconSize: PrismTheme.dp(22)
                        color: PrismTheme.voiceOf(hitPage.hue)
                    }
                    Row {
                        x: root.indent
                        anchors.verticalCenter: pageMark.verticalCenter
                        spacing: PrismTheme.dp(8)
                        PrismText {
                            text: Translation.tr(String(hitPage.page?.name ?? ""))
                            font.pixelSize: PrismTheme.head
                            font.weight: Font.DemiBold
                            font.letterSpacing: -PrismTheme.head * 0.012
                        }
                        PrismText {
                            anchors.baseline: parent.children[0].baseline
                            visible: text.length > 0
                            text: Translation.tr(String(hitPage.page?.group ?? ""))
                            color: PrismTheme.ink2
                            font.pixelSize: PrismTheme.small
                        }
                    }
                    PrismGlyph {
                        anchors.right: parent.right
                        anchors.verticalCenter: pageMark.verticalCenter
                        text: "arrow_forward"
                        iconSize: PrismTheme.dp(16)
                        color: pageArea.containsMouse ? PrismTheme.ink : PrismTheme.ink2
                        opacity: pageArea.containsMouse ? 1 : 0
                        Behavior on opacity { NumberAnimation { duration: PrismTheme.ms(160); easing.type: Easing.OutCubic } }
                    }
                    MouseArea {
                        id: pageArea
                        x: -PrismTheme.dp(12)
                        y: pageMark.y - PrismTheme.dp(6)
                        width: parent.width + PrismTheme.dp(24)
                        height: root.markSize + PrismTheme.dp(12)
                        hoverEnabled: true
                        cursorShape: Qt.PointingHandCursor
                        Accessible.role: Accessible.Link
                        Accessible.name: Translation.tr(String(hitPage.page?.name ?? ""))
                        onClicked: root.open({ page: hitPage.modelData.key, group: "" })
                    }
                }
                Repeater {
                    model: ScriptModel { objectProp: "key"; values: hitPage.modelData.sections }
                    delegate: Column {
                        id: hitSection
                        required property var modelData
                        readonly property bool named: !(hitSection.modelData.rows.length === 1 && root.same(hitSection.modelData.rows[0].label, hitSection.modelData.title))
                        x: root.indent
                        width: root.width - root.indent
                        spacing: 0
                        PrismText {
                            id: caption
                            visible: hitSection.named && hitSection.modelData.title.length > 0
                            topPadding: PrismTheme.dp(10)
                            bottomPadding: PrismTheme.dp(2)
                            text: Translation.tr(hitSection.modelData.title)
                            color: captionArea.containsMouse ? PrismTheme.ink : PrismTheme.voiceOf(hitPage.hue)
                            font.pixelSize: PrismTheme.small
                            font.weight: Font.Bold
                            font.letterSpacing: PrismTheme.small * 0.02
                            Behavior on color { enabled: !Recolour.moving; ColorAnimation { duration: PrismTheme.ms(120); easing.type: Easing.OutCubic } }
                            MouseArea {
                                id: captionArea
                                anchors.fill: parent
                                hoverEnabled: true
                                cursorShape: Qt.PointingHandCursor
                                Accessible.role: Accessible.Link
                                Accessible.name: caption.text
                                onClicked: root.open({ page: hitPage.modelData.key, group: hitSection.modelData.title })
                            }
                        }
                        PrismSection {
                            width: parent.width
                            title: hitSection.modelData.title
                            rows: hitSection.modelData.rows
                            searchResults: true
                            compact: width < PrismTheme.dp(520)
                            onReach: row => root.reach(row)
                        }
                    }
                }
                Item { width: 1; height: PrismTheme.dp(18) }
            }
        }
    }
}
