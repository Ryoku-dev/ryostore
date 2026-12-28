import QtQuick
import inir.services
import inir.modules.common
import inir.modules.waffle.looks
import inir.modules.waffle.state

BarButton {
    id: root

    readonly property string description: Weather.describeWeather(Weather.data?.wCode ?? "113")

    checked: WaffleState.widgetsOpen
    contentWidth: row.implicitWidth
    tip: Weather.withRain(Weather.visibleCity || root.description)
    onClicked: {
        Weather.getData()
        WaffleState.widgetsOpen = !WaffleState.widgetsOpen
    }

    Row {
        id: row
        anchors.centerIn: parent
        spacing: Lattice.space3

        LGlyph {
            anchors.verticalCenter: parent.verticalCenter
            text: Icons.getWeatherIcon(Weather.data?.wCode, Weather.isNightNow()) ?? "cloud"
            size: Lattice.s(24)
            color: Lattice.text
        }
        Column {
            anchors.verticalCenter: parent.verticalCenter
            LText {
                width: Math.min(implicitWidth, Lattice.s(120))
                text: Weather.withRain(Weather.data?.temp ?? "--°", true)
                strong: true
                tabular: true
            }
            LText {
                width: Math.min(implicitWidth, Lattice.s(120))
                text: Weather.visibleCity || root.description
                kind: "caption"
                color: Lattice.textSecondary
            }
        }
    }
}
