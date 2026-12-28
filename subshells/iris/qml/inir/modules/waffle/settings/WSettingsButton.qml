pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Layouts
import inir.modules.common
import inir.modules.waffle.looks

// Button setting row - Windows 11 style
WSettingsRow {
    id: root
    
    property string buttonText: ""
    property string buttonIcon: ""
    property bool accent: false
    
    signal buttonClicked()

    control: Component {
        LButton {
            text: root.buttonText
            icon: root.buttonIcon
            kind: root.accent ? "accent" : "standard"
            onClicked: { root.buttonClicked(); root.clicked() }
        }
    }
}
