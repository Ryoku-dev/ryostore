import QtQuick
import Quickshell
import inir
import inir.services
import inir.modules.common
import inir.modules.common.functions
import inir.modules.common.widgets

QuickToggleModel {
    property bool auto: Config.options?.light?.night?.automatic ?? false

    name: Translation.tr("Night Light")
    statusText: {
        const stateText = toggled ? Translation.tr("Active") : Translation.tr("Inactive")
        return auto ? Translation.tr("Auto, %1").arg(stateText) : stateText
    }

    toggled: Hyprsunset.active
    icon: auto ? "night_sight_auto" : "bedtime"
    
    mainAction: () => {
        Hyprsunset.toggle()
    }
    hasMenu: true

    Component.onCompleted: {
        Hyprsunset.fetchState()
    }
    
    tooltipText: Translation.tr("Night Light | Right-click to configure")
}
