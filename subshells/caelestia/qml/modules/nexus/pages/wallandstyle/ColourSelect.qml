pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Layouts
import Quickshell
import "../../../../config"
import "../../../../port/i18n"
import "../../../../components"
import "../../../../port/scheme"
import "../../../launcher/services" as LauncherServices
import "../../common"

// Upstream ships this page as "Page under construction". Ryoku fills it with
// what upstream's `>scheme` lists (the schemes, and `dynamic` for the wallpaper
// variants) and the wallpaper/Ryoku colour source, which Ryoku's Style page owns.
PageBase {
    id: root

    title: Tr.tr("Colours")
    isSubPage: true

    ColumnLayout {
        anchors.horizontalCenter: parent.horizontalCenter
        anchors.top: parent.top
        width: root.cappedWidth
        spacing: Tokens.spacing.extraSmall / 2

        SectionHeader {
            first: true
            text: Tr.tr("Colour source")
        }

        NavRow {
            first: true
            last: true
            icon: "wallpaper"
            text: Tr.tr("Wallpaper colours")
            subtext: Tr.tr("Ryoku's Style settings choose between wallpaper colours and Ryoku colours")
            onClicked: Quickshell.execDetached(["ryoku-shell", "hub", "open", "style"])
        }

        SectionHeader {
            text: Tr.tr("Scheme")
        }

        Repeater {
            id: schemes

            model: LauncherServices.Schemes.list

            RowButton {
                id: row

                required property var modelData
                required property int index
                readonly property bool current: modelData.name === Colours.scheme && modelData.flavour === Colours.flavour

                first: index === 0
                last: index === schemes.count - 1
                icon: "circle"
                text: modelData.name
                subtext: modelData.flavour
                trailingIcon: current ? "check" : ""
                iconLabel.color: "transparent"
                onClicked: Colours.setScheme(modelData.name, modelData.flavour)

                SchemeOpener {
                    id: opener

                    name: row.modelData.name
                    flavour: row.modelData.flavour
                }

                // The scheme's surface, outline and primary, drawn where the row's icon sits.
                StyledRect {
                    parent: row.iconLabel
                    anchors.centerIn: parent
                    implicitWidth: Math.min(parent.width, parent.height)
                    implicitHeight: implicitWidth
                    radius: Tokens.rounding.full
                    color: opener.palette.surface
                    border.width: 1
                    border.color: opener.palette.outline

                    StyledRect {
                        anchors.centerIn: parent
                        implicitWidth: parent.width / 2
                        implicitHeight: implicitWidth
                        radius: Tokens.rounding.full
                        color: opener.palette.primary
                    }
                }
            }
        }
    }
}
