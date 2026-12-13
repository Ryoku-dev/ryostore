import QtQuick
import Quickshell
import "../../../.."
import "../../../common"
import "../../../common/functions"
import "../../../common/widgets/widgetCanvas"

// The base of every end-4-PC desktop widget, as a face inside Ryoku's widget
// slot. Upstream places and drags widgets on its own wallpaper canvas and finds
// free space with a python script; in Ryoku the desktop owns placement, drag,
// lock visibility and removal, so those members stay (the faces read them) but
// do nothing, and unhandled clicks fall through to the slot.
AbstractWidget {
    id: root

    required property string configEntryName
    required property int screenWidth
    required property int screenHeight
    required property int scaledScreenWidth
    required property int scaledScreenHeight
    required property real wallpaperScale

    property Item wallpaperItem: null

    property bool visibleWhenLocked: true
    property var configEntry: Config.options.background.widgets[configEntryName]
    property string placementStrategy: "free"
    property real targetX: 0
    property real targetY: 0
    property real targetZ: 0

    acceptedButtons: Qt.NoButton
    draggable: false
    showSelectionBorder: false
    animateXPos: false
    animateYPos: false

    function requestDelete() {
    }
    function restoreXYBinding() {
    }
    function commitPosition() {
    }

    property bool needsColText: false
    property color dominantColor: Appearance.colors.colPrimary
    property bool dominantColorIsDark: dominantColor.hslLightness < 0.5
    property color colText: {
        const onNormalBackground = (GlobalStates.screenLocked && Config.options.lock.blur.enable)
        const adaptiveColor = ColorUtils.colorWithLightness(Appearance.colors.colPrimary, (dominantColorIsDark ? 0.8 : 0.12))
        return onNormalBackground ? Appearance.colors.colOnLayer0 : adaptiveColor;
    }

    property bool wallpaperIsVideo: Config.options.background.wallpaperPath.endsWith(".mp4") || Config.options.background.wallpaperPath.endsWith(".webm") || Config.options.background.wallpaperPath.endsWith(".mkv") || Config.options.background.wallpaperPath.endsWith(".avi") || Config.options.background.wallpaperPath.endsWith(".mov")
    property string wallpaperPath: wallpaperIsVideo ? Config.options.background.thumbnailPath : Config.options.background.wallpaperPath
}
