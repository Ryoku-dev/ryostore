import QtQuick
import inir.services
import inir.modules.common
import inir.modules.common.widgets
import inir.modules.iris.pieces
import inir.modules.iris.widgets
import inir.modules.iris.album.kit

// Screen time: the hours of the day by how much of each was spent here, and what they went to.
Print {
    id: sheet
    body: Item {
        id: page
        readonly property var face: sheet.face
        readonly property int hours: Math.floor(page.face.total / 3600)
        readonly property var listed: page.face.on && !page.face.small ? page.face.apps.slice(0, page.face.large ? 3 : 3) : []
        readonly property real line: page.face.dp(36)
        readonly property real listTop: page.height - page.listed.length * page.line
        Pills {
            visible: page.face.on
            leaf: sheet
            width: page.face.medium && page.listed.length > 0 ? lead.width : page.width
            height: lead.y - page.face.dp(page.face.large ? 24 : 16)
            hour: page.face.hourNow
            levels: page.face.hourly.map(seconds => seconds / page.face.hourPeak)
        }
        Lead {
            id: lead
            visible: page.face.on
            leaf: sheet
            y: (page.face.large && page.listed.length > 0 ? page.listTop - page.face.dp(18) : page.height) - height
            width: page.face.medium ? Math.round(page.width * 0.46) : page.width
            parts: page.hours > 0 ? [{ value: page.hours, unit: Translation.tr("h") }, { value: Math.floor(page.face.total % 3600 / 60), unit: Translation.tr("min") }] : [{ value: Math.floor(page.face.total / 60), unit: Translation.tr("min") }]
            size: page.face.small ? 34 : page.face.medium ? 42 : 64
            title: Translation.tr("Screen Time")
            detail: page.face.idle ? Translation.tr("Nothing yet today") : page.face.small && page.face.topApps.length > 0 ? String(page.face.topApps[0].name ?? "") : Translation.tr("Today")
        }
        Mark { visible: !page.face.on; leaf: sheet; flush: true; text: "hourglass_empty"; size: page.face.large ? 40 : 28 }
        Foot { visible: !page.face.on; leaf: sheet; y: turnOn.y - height - page.face.dp(10); width: parent.width; title: Translation.tr("Screen Time"); detail: page.face.small ? "" : Translation.tr("See where your day goes") }
        AlbumButton { id: turnOn; visible: !page.face.on; y: page.height - height; text: Translation.tr("Turn on"); lead: true; onClicked: Config.setNestedValue("screenTime.enable", true) }
        Repeater {
            model: page.listed
            Item {
                id: app
                required property var modelData
                required property int index
                x: page.face.medium ? page.width - width : 0
                y: (page.face.medium ? page.height - page.listed.length * height : page.listTop) + index * height
                width: page.face.medium ? Math.round(page.width * 0.44) : page.width
                height: page.line
                SmartAppIcon { id: icon; implicitSize: page.face.dp(24); anchors.verticalCenter: parent.verticalCenter; icon: IrisPieces.appIcon(String(app.modelData.originalId ?? app.modelData.id ?? "")) }
                FaceText { face: page.face; x: icon.width + page.face.dp(10); width: parent.width - x - spent.width - page.face.dp(8); anchors.verticalCenter: parent.verticalCenter; text: String(app.modelData.name ?? ""); size: 13.5; weight: Font.DemiBold; color: sheet.ink }
                FaceText { id: spent; face: page.face; anchors.right: parent.right; anchors.verticalCenter: parent.verticalCenter; text: page.face.shortDuration(Number(app.modelData.seconds ?? app.modelData.totalSeconds ?? 0)); size: 13; font.features: ({ "tnum": 1 }); color: sheet.ink2 }
            }
        }
    }
}
