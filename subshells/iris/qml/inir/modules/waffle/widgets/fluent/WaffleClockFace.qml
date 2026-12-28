import QtQuick
import inir.services
import inir.modules.common
import inir.modules.waffle.looks

// The hour, tight and large, with the weekday over it in the accent and the date, and the weather with room, under it.
WaffleWidgetFace {
    id: root

    readonly property string format: root.widget.timeFormat ?? "system"
    readonly property string pattern: root.format === "24h" ? "HH:mm" : root.format === "12h" ? "hh:mm AP"
        : (Config.options?.time?.format ?? "hh:mm")
    readonly property date now: DateTime.clock.date
    readonly property string written: Qt.locale().toString(root.now, root.pattern)
    readonly property string hour: root.written.replace(/\s*[AaPp][Mm]$/, "")
    readonly property string period: root.written.slice(root.hour.length).trim()
    readonly property bool weatherShown: root.large && Weather.enabled && !String(Weather.data?.temp ?? "--").startsWith("--")

    FaceText {
        anchors.left: parent.left
        anchors.top: parent.top
        width: parent.width
        text: Translation.locale.toString(root.now, "dddd")
        font.pixelSize: root.dp(13)
        font.weight: Font.DemiBold
        color: root.accent
    }

    Row {
        anchors.left: parent.left
        anchors.verticalCenter: parent.verticalCenter
        anchors.verticalCenterOffset: root.dp(2)
        spacing: root.dp(6)
        FaceDisplay {
            color: root.foreground
            id: figure
            text: root.hour
            size: root.figureSize(root.hour, root.contentWidth - (root.period.length ? periodText.implicitWidth + root.dp(6) : 0), root.contentHeight * (root.large ? 0.43 : 0.55))
        }
        FaceText {
            id: periodText
            anchors.baseline: figure.baseline
            visible: root.period.length > 0
            text: root.period
            font.pixelSize: root.dp(14)
            font.weight: Font.DemiBold
            color: root.foregroundSecondary
        }
    }

    FaceText {
        anchors.left: parent.left
        anchors.bottom: parent.bottom
        width: parent.width - (root.weatherShown ? root.dp(72) : 0)
        text: Translation.locale.toString(root.now, root.small ? "d MMM" : "d MMMM")
        font.pixelSize: root.dp(root.large ? 18 : 13)
        color: root.foregroundSecondary
    }
    Row {
        anchors.right: parent.right
        anchors.bottom: parent.bottom
        visible: root.weatherShown
        spacing: root.dp(4)
        FaceText {
            anchors.verticalCenter: parent.verticalCenter
            text: Weather.withRain(Weather.data?.temp, true)
            font.pixelSize: root.dp(13)
            color: root.foregroundSecondary
        }
    }
}
