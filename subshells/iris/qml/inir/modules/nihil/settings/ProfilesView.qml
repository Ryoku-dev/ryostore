pragma ComponentBehavior: Bound

import QtQuick
import Quickshell.Widgets
import inir.services
import inir.modules.common
import inir.modules.nihil.style
import inir.modules.nihil.state
import "../state/NihilProfiles.js" as Profiles

// The four whole desktop layouts: wear one, keep the current desktop over it, or take it back to how it came. A profile
// holds the structure of the desktop and never its look.
NScroller {
    id: root

    readonly property var nihil: Config.options?.nihil
    readonly property string worn: root.nihil?.profile ?? "vertical"
    readonly property var saved: root.nihil?.savedProfiles ?? ({})
    readonly property real cardWidth: (root.innerWidth - NihilStyle.s(14)) / 2

    function valuesOf(id: string): var { return NihilState.profileValues(id, false) }
    function wear(id: string): void { NihilState.applyProfile(id) }
    function keep(id: string): void { NihilState.saveProfile(id) }
    function restore(id: string): void { NihilState.restoreProfile(id) }

    bottomPad: NihilStyle.s(32)

    // A pane of glass in a profile's picture.
    component Pane: Rectangle {
        radius: Math.min(width, height) / 2
        color: Qt.alpha(NihilStyle.pictureInk, 0.2)
        border.width: 1
        border.color: Qt.alpha(NihilStyle.pictureInk, 0.34)
    }

    // A profile drawn over the wallpaper as its overview stands: the bar and the dash at their edges, the workspace list,
    // the search line and the hot corner, each where the profile's own values put them, so a kept profile shows itself.
    component Plan: ClippingRectangle {
        id: plan
        property var values: ({})
        property bool worn: false
        readonly property string bar: plan.values["panel.position"] ?? "left"
        readonly property string dash: plan.values["dash.position"] ?? "left"
        readonly property bool list: plan.values["modules.thumbnails"] !== false
        readonly property bool line: plan.values["search.showEntry"] !== false
        readonly property string corner: plan.values["overview.hotCorner"] ?? "topLeft"
        readonly property real u: plan.width / 100
        readonly property real m: Math.round(plan.u * 2.4)
        readonly property real t: Math.round(plan.u * 3.6)
        readonly property real g: Math.round(plan.u * 1.8)
        readonly property bool vertical: plan.bar === "left" || plan.bar === "right"
        // What the bar leaves: the room the overview lays out in.
        readonly property rect room: Qt.rect(plan.m + (plan.bar === "left" ? plan.t + plan.g : 0),
            plan.m + (plan.bar === "top" ? plan.t + plan.g : 0),
            plan.width - plan.m * 2 - (plan.vertical ? plan.t + plan.g : 0),
            plan.height - plan.m * 2 - (plan.vertical ? 0 : plan.t + plan.g))
        // The workspace list stands on the side the bar and the dash leave free.
        readonly property bool listLeft: plan.bar === "right" || plan.dash === "right"
        readonly property real listWidth: Math.round(plan.u * 13)
        // Where the workspace itself shows, between the others.
        readonly property rect stage: {
            const room = plan.room
            const left = room.x + (plan.dash === "left" ? plan.t + plan.g : 0) + (plan.list && plan.listLeft ? plan.listWidth + plan.g : 0)
            const right = room.x + room.width - (plan.dash === "right" ? plan.t + plan.g : 0) - (plan.list && !plan.listLeft ? plan.listWidth + plan.g : 0)
            const top = room.y + (plan.line || plan.dash === "top" ? plan.t + plan.g : 0)
            const bottom = room.y + room.height - (plan.dash === "bottom" ? plan.t + plan.g : 0)
            return Qt.rect(left, top, right - left, bottom - top)
        }

        radius: NihilStyle.r(12)
        color: NihilStyle.inset

        NWallpaperPreview {
            anchors.fill: parent
        }
        // The overview's dim, which keeps the glass readable over any picture.
        Rectangle {
            anchors.fill: parent
            color: Qt.alpha(NihilStyle.pictureShade, 0.38)
        }

        // The hot corner: a quarter of light in its corner, or a line of it along its edge, under the glass.
        Rectangle {
            readonly property bool along: plan.corner.endsWith("Edge")
            readonly property real reach: Math.round(plan.u * (along ? 1.4 : 7))
            visible: plan.corner !== "none"
            x: along ? Math.round(plan.width * 0.3) : plan.corner.endsWith("Right") ? plan.width - reach : -reach
            y: plan.corner.startsWith("bottom") ? plan.height - reach : -reach
            width: along ? Math.round(plan.width * 0.4) : reach * 2
            height: reach * 2
            radius: reach
            color: Qt.alpha(NihilStyle.accent, 0.85)
        }
        // The bar, with the mark at its start.
        Pane {
            x: plan.bar === "right" ? plan.width - plan.m - plan.t : plan.m
            y: plan.bar === "bottom" ? plan.height - plan.m - plan.t : plan.m
            width: plan.vertical ? plan.t : plan.width - plan.m * 2
            height: plan.vertical ? plan.height - plan.m * 2 : plan.t
            Rectangle {
                x: Math.round((plan.t - width) / 2)
                y: x
                width: Math.round(plan.t * 0.5)
                height: width
                radius: width / 2
                color: NihilStyle.accent
            }
        }
        // The dash, a few apps in a row.
        Pane {
            readonly property bool upright: plan.dash === "left" || plan.dash === "right"
            x: plan.dash === "left" ? plan.room.x : plan.dash === "right" ? plan.room.x + plan.room.width - plan.t
                : Math.round(plan.stage.x + (plan.stage.width - width) / 2)
            y: plan.dash === "top" ? plan.room.y : plan.dash === "bottom" ? plan.room.y + plan.room.height - plan.t
                : Math.round(plan.stage.y + (plan.stage.height - height) / 2)
            width: upright ? plan.t : Math.round(plan.stage.width * 0.46)
            height: upright ? Math.round(plan.stage.height * 0.62) : plan.t
        }
        // The search line.
        Pane {
            visible: plan.line
            x: Math.round(plan.stage.x + (plan.stage.width - width) / 2)
            y: plan.room.y
            width: Math.round(plan.stage.width * 0.42)
            height: plan.t
        }
        // The workspace list: the one on show first, in the accent.
        Column {
            visible: plan.list
            x: plan.listLeft ? plan.room.x + (plan.bar === "left" || plan.dash !== "left" ? 0 : plan.t + plan.g) : plan.room.x + plan.room.width - plan.listWidth
                - (plan.dash === "right" ? plan.t + plan.g : 0)
            y: Math.round(plan.stage.y + (plan.stage.height - height) / 2)
            spacing: plan.g
            Repeater {
                model: 3
                delegate: Rectangle {
                    required property int index
                    width: plan.listWidth
                    height: Math.round(plan.listWidth * 0.6)
                    radius: Math.round(plan.u * 1.4)
                    color: Qt.alpha(NihilStyle.pictureInk, index === 0 ? 0.28 : 0.14)
                    border.width: index === 0 ? 2 : 1
                    border.color: index === 0 ? NihilStyle.accent : Qt.alpha(NihilStyle.pictureInk, 0.3)
                }
            }
        }
        // The workspace on show, its windows in columns that run past its edge.
        ClippingRectangle {
            x: plan.stage.x
            y: plan.stage.y
            width: plan.stage.width
            height: plan.stage.height
            radius: Math.round(plan.u * 1.8)
            color: Qt.alpha(NihilStyle.pictureShade, 0.3)
            border.width: 1
            border.color: Qt.alpha(NihilStyle.pictureInk, 0.22)

            Repeater {
                model: [0.06, 0.58, 0.9]
                delegate: Rectangle {
                    required property real modelData
                    required property int index
                    x: Math.round(parent.width * modelData)
                    y: Math.round(plan.u * 2)
                    width: Math.round(parent.width * (index === 0 ? 0.48 : 0.28))
                    height: Math.round(parent.height - plan.u * 4)
                    radius: Math.round(plan.u * 1.4)
                    color: Qt.alpha(NihilStyle.pictureInk, index === 0 ? 0.3 : 0.18)
                    border.width: 1
                    border.color: Qt.alpha(NihilStyle.pictureInk, 0.4)
                }
            }
        }

        // The profile worn wears the accent along its edge.
        Rectangle {
            anchors.fill: parent
            radius: plan.radius
            color: "transparent"
            border.width: plan.worn ? 2 : 1
            border.color: plan.worn ? NihilStyle.accent : NihilStyle.border
        }
    }

    NText {
        x: NihilStyle.s(6)
        width: root.innerWidth - NihilStyle.s(12)
        bottomPadding: NihilStyle.s(12)
        text: root.worn === "custom" ? Translation.tr("You changed this desktop by hand. Keep it over a profile to have it back later.")
            : Translation.tr("Each profile is a whole desktop layout, and your colours stay as they are.")
        wrapMode: Text.Wrap
        color: NihilStyle.textSecondary
    }

    Flow {
        width: root.innerWidth
        spacing: NihilStyle.s(14)

        Repeater {
            model: Profiles.list

            delegate: NInset {
                id: card

                required property var modelData
                readonly property bool isWorn: root.worn === card.modelData.id
                readonly property bool isSaved: root.saved[card.modelData.id] !== undefined

                width: root.cardWidth
                height: NihilStyle.s(14) * 2 + plan.height + about.height + NihilStyle.s(70)
                radius: NihilStyle.r(22)
                highlighted: card.isWorn ? 0.8 : 0

                Plan {
                    id: plan
                    x: NihilStyle.s(14)
                    y: NihilStyle.s(14)
                    width: card.width - NihilStyle.s(28)
                    height: Math.round(width * 0.5)
                    values: root.valuesOf(card.modelData.id) ?? ({})
                    worn: card.isWorn
                }

                Column {
                    id: about
                    x: NihilStyle.s(18)
                    anchors.top: plan.bottom
                    anchors.topMargin: NihilStyle.s(14)
                    width: card.width - NihilStyle.s(36)
                    spacing: NihilStyle.s(3)

                    NText {
                        width: parent.width
                        text: Translation.tr(card.modelData.name)
                        font.pixelSize: NihilStyle.textLarge
                        font.weight: Font.DemiBold
                    }
                    NText {
                        width: parent.width
                        // Two whole lines: at 34 px only one fit, and every description was cut after a few words.
                        height: Math.ceil(fontMetrics.lineSpacing * 2) + NihilStyle.s(2)
                        FontMetrics { id: fontMetrics; font.family: NihilStyle.fontFamily; font.pixelSize: NihilStyle.textBody }
                        text: Translation.tr(card.modelData.description)
                        wrapMode: Text.Wrap
                        maximumLineCount: 2
                        elide: Text.ElideRight
                        verticalAlignment: Text.AlignTop
                        color: NihilStyle.textSecondary
                    }
                }

                Row {
                    x: NihilStyle.s(14)
                    anchors.bottom: parent.bottom
                    anchors.bottomMargin: NihilStyle.s(12)
                    spacing: NihilStyle.s(4)

                    NButton {
                        icon: card.isWorn ? "check" : ""
                        label: card.isWorn ? Translation.tr("In use") : Translation.tr("Use")
                        highlighted: card.isWorn
                        onClicked: root.wear(card.modelData.id)
                    }
                    NButton {
                        label: Translation.tr("Keep current")
                        onClicked: root.keep(card.modelData.id)
                    }
                    NButton {
                        visible: card.isSaved
                        icon: "undo"
                        label: Translation.tr("Restore")
                        onClicked: root.restore(card.modelData.id)
                    }
                }
            }
        }
    }
}
