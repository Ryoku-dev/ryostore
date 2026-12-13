pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import Quickshell
import "../../../../config"
import "../../../components"
import "../../../services"
import "../../../theme"

// Ryoku adapter for Ambxst's ModsPanel. Upstream's mod manager composes
// downloaded source patches onto the installed Ambxst tree through its Go daemon
// (install, enable, update checks, rollback). In Ryoku an item's files belong to
// the package manager and Ryoku has no engine that patches them; what extends a
// desktop is RyoStore: add-ons for the desktop and this item's own selectable
// parts. So the section stays where upstream puts it, in upstream's look, and its
// actions open those two Ryoku pages. Nothing here downloads or patches anything.
Item {
    id: root

    property int maxContentWidth: 480
    readonly property int contentWidth: Math.min(width, maxContentWidth)

    component ActionButton: Button {
        id: action
        property bool primary: false

        implicitHeight: 34
        leftPadding: 14
        rightPadding: 14

        readonly property bool engaged: hovered || down || activeFocus
        readonly property string surface: action.primary
            ? (action.engaged ? "primaryfocus" : "primary")
            : (action.engaged ? "secondary" : "focus")

        background: StyledRect {
            variant: action.surface
            radius: Styling.radius(-2)
            enableShadow: false
        }

        contentItem: Text {
            text: action.text
            font.family: Config.theme.font
            font.pixelSize: Styling.fontSize(-1)
            font.weight: action.primary ? Font.DemiBold : Font.Medium
            color: action.primary || action.engaged ? Styling.srItem(action.surface) : Colors.overBackground
            horizontalAlignment: Text.AlignHCenter
            verticalAlignment: Text.AlignVCenter
            elide: Text.ElideRight
        }
    }

    Flickable {
        id: mainFlickable
        anchors.fill: parent
        contentHeight: mainColumn.implicitHeight + 8
        clip: true
        boundsBehavior: Flickable.StopAtBounds

        ColumnLayout {
            id: mainColumn
            width: root.contentWidth
            x: Math.max(0, (mainFlickable.width - width) / 2)
            spacing: 10

            PanelTitlebar {
                Layout.fillWidth: true
                title: I18n.t("mods.title")
                actions: [
                    {
                        icon: Icons.popOpen,
                        tooltip: "Desktop add-ons",
                        onClicked: function () {
                            Quickshell.execDetached(["ryoku-shell", "hub", "open", "add-ons"]);
                        }
                    }
                ]
            }

            StyledRect {
                Layout.fillWidth: true
                Layout.preferredHeight: body.implicitHeight + 32
                variant: "common"
                radius: Styling.radius(0)
                enableShadow: false

                ColumnLayout {
                    id: body
                    anchors.fill: parent
                    anchors.margins: 16
                    spacing: 12

                    Text {
                        Layout.fillWidth: true
                        text: "In Ryoku, 0xta grows through RyoStore: desktop add-ons, and the parts of 0xta you choose to use. Mods that patch 0xta's installed files are not supported."
                        font.family: Config.theme.font
                        font.pixelSize: Styling.fontSize(-1)
                        color: Colors.overBackground
                        wrapMode: Text.Wrap
                    }

                    RowLayout {
                        Layout.fillWidth: true
                        spacing: 8

                        ActionButton {
                            primary: true
                            text: "Desktop add-ons"
                            onClicked: Quickshell.execDetached(["ryoku-shell", "hub", "open", "add-ons"])
                        }

                        ActionButton {
                            text: "0xta parts"
                            onClicked: Quickshell.execDetached(["ryoku-shell", "hub", "open", "parts"])
                        }

                        Item {
                            Layout.fillWidth: true
                        }
                    }
                }
            }
        }
    }
}
