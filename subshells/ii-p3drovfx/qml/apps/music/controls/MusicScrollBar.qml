import QtQuick
import "../../modules/common"
import "../../../modules/common/widgets"
import ".."

// The shell's scroll bar in the app's colours.
StyledScrollBar {
    thumbColor: Config.options?.appearance?.colorfulScrollbar ? MusicStyle.colPrimary : MusicStyle.colOnSurfaceVariant
}
