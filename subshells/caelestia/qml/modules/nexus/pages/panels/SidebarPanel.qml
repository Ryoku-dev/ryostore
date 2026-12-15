pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Layouts
import "../../../../config"
import "../../../../port/i18n"
import "../../common"

PageBase {
    id: root

    title: Tr.tr("Sidebar")
    isSubPage: true

    ColumnLayout {
        anchors.horizontalCenter: parent.horizontalCenter
        anchors.top: parent.top
        width: root.cappedWidth
        spacing: Tokens.spacing.extraSmall / 2

        SectionHeader {
            first: true
            text: Tr.tr("General")
        }

        ToggleRow {
            first: true
            text: Tr.trCtx("Enabled", "toggle label")
            checked: Config.sidebar.enabled
            onToggled: GlobalConfig.sidebar.enabled = checked
        }

        ToggleRow {
            text: Tr.tr("Show on hover")
            subtext: Tr.tr("Reveal when the cursor reaches the screen edge")
            checked: Config.sidebar.showOnHover
            onToggled: GlobalConfig.sidebar.showOnHover = checked
        }

        StepperRow {
            last: true
            label: Tr.tr("Drag threshold")
            subtext: Tr.tr("Pixels dragged before the sidebar opens")
            value: Config.sidebar.dragThreshold
            from: 0
            to: 200
            stepSize: 5
            onMoved: v => GlobalConfig.sidebar.dragThreshold = v
        }

        SectionHeader {
            text: Tr.tr("Power panel")
        }

        ToggleRow {
            first: true
            text: Tr.tr("Show on hover")
            subtext: Tr.tr("Reveal when the cursor reaches the screen edge")
            checked: Config.session.showOnHover
            onToggled: GlobalConfig.session.showOnHover = checked
        }

        StepperRow {
            last: true
            label: Tr.tr("Button size")
            value: TokenConfig.sizes.session.button
            from: 40
            to: 96
            stepSize: 4
            onMoved: v => TokenConfig.sizes.session.button = v
        }
    }
}
