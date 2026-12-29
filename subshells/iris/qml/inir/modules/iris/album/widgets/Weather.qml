import QtQuick
import inir.services
import inir.modules.common
import inir.modules.common.widgets
import inir.modules.iris.widgets

// The sky: its drawing at the head, how warm it is at the foot; wide, the hours ahead; large, the days too.
Print {
    id: sheet
    body: Item {
        id: page
        readonly property var face: sheet.face
        readonly property var coming: page.face.small ? [] : page.face.hours.slice(0, page.face.medium ? 4 : 6)
        readonly property var ahead: page.face.large ? page.face.days : []
        readonly property real dayLine: page.face.dp(26)
        Rest { visible: !page.face.ready; leaf: sheet; glyph: "cloud_off"; title: Weather.enabled ? Translation.tr("Set up weather") : Translation.tr("Weather is off"); detail: page.face.small ? "" : Translation.tr("Enable weather in Settings to see your forecast.") }
        Item {
            id: words
            visible: page.face.ready
            width: page.face.medium ? Math.round(page.width * 0.4) : page.width
            height: page.face.large ? hours.y - page.face.dp(18) : page.height
            Mark { id: sky; leaf: sheet; flush: !page.face.large; text: page.face.glyph; size: page.face.large ? 48 : 34; x: page.face.large ? parent.width - width : 0 }
            Lead {
                leaf: sheet
                y: parent.height - height
                width: parent.width
                text: page.face.figure + "°"
                size: page.face.large ? 72 : 48
                title: page.face.small && page.face.city.length > 0 ? page.face.city : page.face.condition
                detail: page.face.small ? [page.face.city.length > 0 ? page.face.condition : page.face.range, page.face.city.length > 0 ? "" : Weather.rainChance].filter(part => part.length > 0).join(" · ")
                    : [page.face.range, page.face.large ? page.face.city : ""].filter(part => part.length > 0).join(" · ")
            }
        }
        Row {
            id: hours
            visible: page.face.ready && !page.face.small
            readonly property real cell: Math.floor(width / Math.max(1, page.coming.length))
            width: page.face.large ? page.width + page.face.dp(20) : Math.round(page.width * 0.56)
            x: page.face.large ? -page.face.dp(10) : page.width - width + page.face.dp(6)
            y: page.height - height - (page.face.large ? page.ahead.length * page.dayLine + page.face.dp(14) : 0)
            Repeater {
                model: page.coming
                Column {
                    id: hour
                    required property var modelData
                    required property int index
                    width: hours.cell
                    spacing: page.face.dp(6)
                    FaceText { face: page.face; width: parent.width; horizontalAlignment: Text.AlignHCenter; text: page.face.degrees(hour.modelData.temp); size: 14.5; weight: Font.DemiBold; color: sheet.ink }
                    Mark { leaf: sheet; width: parent.width; horizontalAlignment: Text.AlignHCenter; text: Icons.getWeatherIcon(hour.modelData.code, Boolean(hour.modelData.isNight)) ?? "cloud"; size: 20 }
                    FaceText { face: page.face; width: parent.width; horizontalAlignment: Text.AlignHCenter; text: hour.index === 0 ? Translation.tr("Now") : String(hour.modelData.label).slice(0, 2); size: 12; color: sheet.ink2 }
                }
            }
        }
        // The days ahead, each its span within the week's.
        Repeater {
            model: page.face.ready ? page.ahead : []
            Item {
                id: day
                required property var modelData
                required property int index
                readonly property real week: Math.max(1, page.face.weekHigh - page.face.weekLow)
                y: page.height - (page.ahead.length - day.index) * page.dayLine + page.face.dp(4)
                width: page.width
                height: page.dayLine
                FaceText { face: page.face; anchors.verticalCenter: parent.verticalCenter; width: page.face.dp(74); text: IrisFaceData.capitalized(String(day.modelData.dayName ?? "")); size: 13.5; weight: Font.DemiBold; color: sheet.ink }
                Mark { leaf: sheet; x: page.face.dp(82); anchors.verticalCenter: parent.verticalCenter; text: Icons.getWeatherIcon(day.modelData.code, false) ?? "cloud"; size: 19 }
                FaceText { id: low; face: page.face; x: page.face.dp(116); anchors.verticalCenter: parent.verticalCenter; width: page.face.dp(34); horizontalAlignment: Text.AlignRight; text: page.face.degrees(day.modelData.lo); size: 13; color: sheet.ink2 }
                Rule { leaf: sheet; x: low.x + low.width + page.face.dp(12); width: parent.width - x - page.face.dp(44); anchors.verticalCenter: parent.verticalCenter; from: (Number(day.modelData.loVal) - page.face.weekLow) / day.week; value: (Number(day.modelData.hiVal) - page.face.weekLow) / day.week }
                FaceText { face: page.face; anchors.right: parent.right; anchors.verticalCenter: parent.verticalCenter; text: page.face.degrees(day.modelData.hi); size: 13; weight: Font.DemiBold; color: sheet.ink }
            }
        }
    }
}
