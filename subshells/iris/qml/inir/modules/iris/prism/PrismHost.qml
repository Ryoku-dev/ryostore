import QtQuick
import inir.modules.iris.style
import inir.modules.iris.album.settings

// Settings' body for the window around it: Prism's, or Album's when iRiS wears that face.
FocusScope {
    id: root
    property bool active: true
    property bool windowed: false
    property Item backdrop: null
    property point screenAt: Qt.point(0, 0)
    signal closeRequested()
    signal minimizeRequested()
    signal growRequested()

    Loader {
        id: body
        anchors.fill: parent
        focus: true
        sourceComponent: IrisDesign.wears("settings") ? folio : prism
    }
    Component {
        id: prism
        PrismPanel {
            focus: true
            active: root.active
            windowed: root.windowed
            backdrop: root.backdrop
            screenAt: root.screenAt
            visible: root.active || !root.windowed && root.opacity > 0
            onCloseRequested: root.closeRequested()
            onMinimizeRequested: root.minimizeRequested()
            onGrowRequested: root.growRequested()
        }
    }
    Component {
        id: folio
        FolioPanel {
            focus: true
            active: root.active
            windowed: root.windowed
            backdrop: root.backdrop
            screenAt: root.screenAt
            visible: root.active || !root.windowed && root.opacity > 0
            onCloseRequested: root.closeRequested()
            onMinimizeRequested: root.minimizeRequested()
            onGrowRequested: root.growRequested()
        }
    }
}
