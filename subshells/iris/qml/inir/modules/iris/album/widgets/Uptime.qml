import QtQuick
import inir.services
import inir.modules.iris.widgets

// How long the machine has been on, and the hours of today it was.
Print {
    id: sheet
    body: Item {
        id: page
        readonly property var face: sheet.face
        Pills {
            leaf: sheet
            x: page.face.medium ? page.width - width : 0
            width: page.face.medium ? Math.round(page.width * 0.5) : page.width
            y: page.face.small ? 0 : page.face.medium ? page.height - height : page.face.dp(4)
            height: page.face.medium ? page.face.dp(56) : Math.min(lead.y - page.face.dp(page.face.small ? 16 : 28), page.face.dp(170))
            hour: page.face.now.getHours()
            levels: Array.from({ length: 24 }, (_, hour) => hour / 24 + 1 / 24 > page.face.bootAt && hour / 24 <= page.face.nowAt ? 1 : 0)
        }
        Lead {
            id: lead
            leaf: sheet
            y: page.height - height
            width: page.face.medium ? Math.round(page.width * 0.5) : page.width
            parts: page.face.parts
            size: page.face.small ? 34 : page.face.medium ? 44 : 72
            title: Translation.tr("Uptime")
            detail: page.face.widget.showSince ? (page.face.sinceYesterday ? page.face.bootDay + " " : Translation.tr("Since") + " ") + IrisFaceData.clockText(page.face.boot) : ""
        }
    }
}
