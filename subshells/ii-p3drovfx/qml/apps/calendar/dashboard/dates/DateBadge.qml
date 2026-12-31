import QtQuick
import "../../../services"
import "../../../modules/common"
import "../../../../modules/common/widgets"
import ".."
import "../components"
import "../../../../services" as Shell

/** What stands for a date: the linked contact's face, or its kind's shape and icon. */
Item {
    id: badge

    required property var entry
    required property var dash
    property real size: DashboardStyle.rowShape
    property color color: DashboardStyle.tc
    property color iconColor: DashboardStyle.ontc
    readonly property var contact: Shell.SpecialDates.contactOf(badge.entry)

    implicitWidth: badge.size
    implicitHeight: badge.size

    ShapeIcon {
        anchors.fill: parent
        visible: badge.contact === null
        size: badge.size
        shape: DashboardStyle.shapeDate(badge.entry?.kind ?? "")
        color: badge.color
        symbol: badge.dash.dateIcon(badge.entry?.kind ?? "")
        iconColor: badge.iconColor
    }

    Loader {
        anchors.fill: parent
        active: badge.contact !== null
        sourceComponent: PersonFace {
            size: badge.size
            name: String(badge.contact?.displayName ?? "")
            photo: String(badge.contact?.avatarPath ?? "")
        }
    }
}
