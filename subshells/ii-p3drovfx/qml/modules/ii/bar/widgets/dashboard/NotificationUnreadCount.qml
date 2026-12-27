import QtQuick
import "../../../../../services"
import "../../../../common"
import "../../../../common/widgets"
import "icons"

/**
 * The default style's notification slot: the drawn bell every other style uses.
 * It was a MaterialSymbol, whose box is the font's line height, not the glyph: in a
 * row of square drawn icons the bell sat a few pixels low.
 */
BellWithBadge {
    iconSize: rightSidebarButton.iconPixelSize
    color: rightSidebarButton.colText
    silent: Notifications.silent
}
