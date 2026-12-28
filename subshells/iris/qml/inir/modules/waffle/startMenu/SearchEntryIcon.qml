import QtQuick
import inir.modules.common
import inir.modules.common.models
import inir.modules.waffle.looks

Item {
    id: root
    property var entry
    property int iconSize: Config.options?.waffles?.bar?.searchIconSize ?? 24
    readonly property int kind: root.entry?.iconType ?? LauncherSearchResult.IconType.None
    readonly property string iconName: root.entry?.iconName ?? ""

    implicitWidth: Math.max(root.iconSize, textIcon.active ? textIcon.implicitWidth : 0)
    implicitHeight: root.iconSize

    Loader {
        anchors.centerIn: parent
        active: root.kind === LauncherSearchResult.IconType.System
        sourceComponent: LAppIcon {
            size: root.iconSize
            iconName: root.iconName
            appId: root.entry?.id ?? ""
            label: root.entry?.name ?? ""
        }
    }

    Loader {
        id: textIcon
        anchors.centerIn: parent
        active: root.kind === LauncherSearchResult.IconType.Text
        sourceComponent: LText {
            text: root.iconName
            font.pixelSize: root.iconSize
            horizontalAlignment: Text.AlignHCenter
        }
    }

    Loader {
        anchors.centerIn: parent
        active: root.kind === LauncherSearchResult.IconType.Material || root.kind === LauncherSearchResult.IconType.None
        sourceComponent: LGlyph {
            text: root.iconName.length > 0 ? root.iconName : "apps"
            size: root.iconSize
        }
    }
}
