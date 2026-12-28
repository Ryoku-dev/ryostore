import QtQuick
import inir.services
import inir.modules.iris.widgets

Print {
    id: sheet
    body: Item {
        id: page
        readonly property var face: sheet.face
        readonly property real night: 1 - (page.face.sunset - page.face.sunrise)
        readonly property real share: page.face.daytime ? (page.face.fraction - page.face.sunrise) / Math.max(0.01, page.face.sunset - page.face.sunrise)
            : ((page.face.fraction - page.face.sunset + 1) % 1) / Math.max(0.01, page.night)
        readonly property int until: Math.max(0, Math.round((page.face.daytime ? page.face.sunset - page.face.fraction : (page.face.sunrise - page.face.fraction + 1) % 1) * 1440))
        Sun {
            leaf: sheet
            share: page.share
            day: page.face.daytime
            width: page.face.medium ? Math.round(page.width * 0.5) : page.width
            height: page.face.medium ? Math.min(page.height, Math.round(width / 2) + page.face.dp(12)) : lead.y - page.face.dp(page.face.small ? 10 : 26)
            x: page.width - width
            y: page.face.medium ? page.height - height : 0
        }
        Lead {
            id: lead
            leaf: sheet
            y: page.height - height
            width: page.face.medium ? Math.round(page.width * 0.46) : page.width
            parts: [{ value: page.face.figureParts.main, unit: page.face.figureParts.suffix }]
            size: page.face.small ? (page.face.figureParts.suffix.length > 0 ? 34 : 42) : page.face.medium ? 48 : 76
            title: page.face.figureName
            detail: page.face.sunKnown ? Translation.tr("in %1").arg(page.face.span(page.until)) : ""
        }
        Foot {
            visible: page.face.large && page.face.sunKnown
            leaf: sheet
            trailing: true
            width: Math.round(page.width * 0.45)
            x: page.width - width
            y: page.height - height
            title: page.face.other.time
            detail: page.face.other.name
        }
    }
}
