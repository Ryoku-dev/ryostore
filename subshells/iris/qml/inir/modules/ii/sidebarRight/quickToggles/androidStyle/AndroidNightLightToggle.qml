import inir.modules.common
import inir.modules.common.widgets
import inir.services
import QtQuick
import Quickshell

AndroidQuickToggleButton {
    id: root
    
    property bool auto: Config.options?.light?.night?.automatic ?? false

    name: Translation.tr("Night Light")
    statusText: {
        const stateText = toggled ? Translation.tr("Active") : Translation.tr("Inactive")
        return auto ? Translation.tr("Auto, %1").arg(stateText) : stateText
    }

    toggled: Hyprsunset.active
    buttonIcon: auto ? "night_sight_auto" : "bedtime"
    
    mainAction: () => {
        Hyprsunset.toggle()
    }

    altAction: () => {
        root.openMenu()
    }

    Component.onCompleted: {
        Hyprsunset.fetchState()
    }
    
    StyledToolTip {
        text: Translation.tr("Night Light | Right-click to configure")
    }
}

