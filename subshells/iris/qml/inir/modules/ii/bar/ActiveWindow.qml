import inir.services
import inir.modules.common
import inir.modules.common.widgets
import QtQuick
import Quickshell.Wayland

Item {
    id: root

    readonly property var focusedWindow: CompositorService.isNiri
        ? (NiriService.windows ?? []).find(window => window?.is_focused) ?? null
        : ToplevelManager.activeToplevel
    readonly property string focusedAppId: String(root.focusedWindow?.app_id ?? root.focusedWindow?.appId ?? "")

    function shortenText(str, maxLen) {
        if (!str)
            return ""
        const s = str.toString()
        if (s.length <= maxLen)
            return s
        return s.slice(0, maxLen - 3) + "..."
    }

    property string displayAppName: shortenText(root.focusedAppId || Translation.tr("Desktop"), 40)
    property string displayTitle: shortenText(root.focusedWindow?.title ||
        (CompositorService.isJay ? Translation.tr("Desktop") : `${Translation.tr("Workspace")} ${CompositorService.isNiri ? NiriService.getCurrentWorkspaceNumber() : 1}`), 80)

    // Terminal spinners and browser progress titles can change many times per
    // second. Keep the app identity reactive, but only repaint the title after
    // a short quiet period so those updates do not continuously dirty the bar.
    property string stableDisplayTitle: displayTitle
    Component.onCompleted: stableDisplayTitle = displayTitle
    onDisplayTitleChanged: titleSettleTimer.restart()
    Timer {
        id: titleSettleTimer
        interval: 180
        repeat: false
        onTriggered: root.stableDisplayTitle = root.displayTitle
    }

    // Intentionally NOT binding implicitWidth to colLayout.implicitWidth:
    // the bar wrapper assigns this item its width via Layout.fillWidth, and the
    // texts elide to fit. Binding to content width would let a long title push
    // the whole bar around on every title change.
    implicitWidth: 0
    clip: true
    // Natural content width, exposed so a content-sized host (e.g. a centre
    // pill, which gives no fill slack) can grant a sensible, clamped width.
    readonly property real contentImplicitWidth: Math.max(
        appNameText.implicitWidth,
        titleText.visible ? titleText.implicitWidth : 0
    )

    readonly property bool showTitle: Config.options?.material?.bar?.activeWindow?.showTitle ?? true

    property color titleColor: Appearance.inirEverywhere ? Appearance.inir.colText : Appearance.colors.colOnLayer0
    property color appNameColor: Appearance.regaliaEverywhere ? Appearance.regalia.onMuted
        : Appearance.inirEverywhere ? Appearance.inir.colTextSecondary : Appearance.colors.colSubtext

    // Lock both rows to baselines derived from the configured UI font. Emoji,
    // Nerd Font symbols and other fallback glyphs may report taller bounds, but
    // they can no longer move either row or change the gap between them.
    readonly property real rowOverlap: root.showTitle ? 2 : 0
    readonly property real textBlockHeight: root.showTitle
        ? appNameMetrics.height + titleMetrics.height - root.rowOverlap
        : appNameMetrics.height
    readonly property real textBlockTop: Math.round((root.height - root.textBlockHeight) / 2)
    readonly property real appNameBaseline: root.textBlockTop + appNameMetrics.ascent
    readonly property real titleBaseline: root.appNameBaseline
        + appNameMetrics.descent
        - root.rowOverlap
        + titleMetrics.ascent

    FontMetrics {
        id: appNameMetrics
        font: appNameText.font
    }

    FontMetrics {
        id: titleMetrics
        font: titleText.font
    }

    StyledText {
        id: appNameText
        width: root.width
        y: root.appNameBaseline - baselineOffset
        maximumLineCount: 1
        wrapMode: Text.NoWrap
        font.pixelSize: Appearance.font.pixelSize.smaller
        color: root.appNameColor
        elide: Text.ElideRight
        text: root.displayAppName
    }

    StyledText {
        id: titleText
        width: root.width
        y: root.titleBaseline - baselineOffset
        visible: root.showTitle
        maximumLineCount: 1
        wrapMode: Text.NoWrap
        font.pixelSize: Appearance.font.pixelSize.small
        color: root.titleColor
        elide: Text.ElideRight
        text: root.stableDisplayTitle
    }

}
