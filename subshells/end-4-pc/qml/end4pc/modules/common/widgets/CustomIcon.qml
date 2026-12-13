import QtQuick
import Quickshell
import Quickshell.Widgets
import Qt5Compat.GraphicalEffects
import ".."
import "../functions"

Item {
    id: root
    
    property bool colorize: false
    property color color
    property string source: ""
    property string customFolder: ""
    property string iconFolder: FileUtils.folderUrl(root.customFolder) || Qt.resolvedUrl(Directories.payload("assets/icons"))
    // Ryoku: upstream's symlinked icon names (items ship no symlinks) resolve to the files they link to.
    readonly property string iconName: root.customFolder ? root.source : ({ "google-gemini-symbolic": "spark-symbolic", "ai-openai-symbolic": "openai-symbolic" })[root.source] ?? root.source
    width: 30
    height: 30
    
    IconImage {
        id: iconImage
        anchors.fill: parent
        source: {
            const fullPathWhenSourceIsIconName = iconFolder + "/" + root.iconName;
            if (iconFolder && fullPathWhenSourceIsIconName) {
                return fullPathWhenSourceIsIconName
            }
            return root.source
        }
        implicitSize: root.height
    }

    Loader {
        active: root.colorize
        anchors.fill: iconImage
        sourceComponent: ColorOverlay {
            source: iconImage
            color: root.color
        }
    }
}
