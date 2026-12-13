pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Layouts
import Quickshell
import "../../../../config"
import "../../../../port/i18n"
import "../../../../components"
import "../../../../services"
import "../../../launcher/services" as LauncherServices
import "../../common"

// Upstream ships this page as "Page under construction". Ryoku fills it with
// what upstream's colour tools reach elsewhere: the schemes and M3 variants the
// launcher's `>scheme` and `>variant` actions apply, through the same seams
// (`ryoku-shell shells apply caelestia <preset>` and Ryoku's matugen writer),
// and the wallpaper/Ryoku colour source, which Ryoku's Style page owns.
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

            model: LauncherServices.Schemes.presetSchemes

            RowButton {
                id: row

                required property var modelData
                required property int index
                readonly property bool current: LauncherServices.Schemes.currentScheme === `${modelData.name} ${modelData.flavour}`

                first: index === 0
                last: index === schemes.count - 1
                icon: "circle"
                text: modelData.name
                subtext: modelData.flavour
                trailingIcon: current ? "check" : ""
                iconLabel.color: "transparent"
                onClicked: Quickshell.execDetached(["ryoku-shell", "shells", "apply", "caelestia", modelData.id])

                // The scheme's surface, outline and primary, drawn where the row's icon sits.
                StyledRect {
                    parent: row.iconLabel
                    anchors.centerIn: parent
                    implicitWidth: Math.min(parent.width, parent.height)
                    implicitHeight: implicitWidth
                    radius: Tokens.rounding.full
                    color: `#${row.modelData.colours.surface}`
                    border.width: 1
                    border.color: `#${row.modelData.colours.outline}`

                    StyledRect {
                        anchors.centerIn: parent
                        implicitWidth: parent.width / 2
                        implicitHeight: implicitWidth
                        radius: Tokens.rounding.full
                        color: `#${row.modelData.colours.primary}`
                    }
                }
            }
        }

        StyledText {
            Layout.fillWidth: true
            Layout.leftMargin: Tokens.padding.small
            visible: schemes.count === 0
            text: Tr.tr("No Caelestia schemes are installed")
            color: Colours.palette.m3outline
            font: Tokens.font.body.small
        }

        SectionHeader {
            text: Tr.tr("Variant")
        }

        Repeater {
            id: variants

            model: LauncherServices.M3Variants.list

            RowButton {
                required property var modelData
                required property int index

                first: index === 0
                last: index === variants.count - 1
                icon: modelData.icon
                text: modelData.name
                subtext: modelData.description
                onClicked: {
                    const variant = modelData.variant;
                    const suffix = variant === "tonalspot" ? "tonal-spot" : variant === "fruitsalad" ? "fruit-salad" : variant;
                    Quickshell.execDetached(["ryoku-hub", "desktop", "matugen", "set", JSON.stringify({ schemeType: `scheme-${suffix}` })]);
                }
            }
        }
    }
}
