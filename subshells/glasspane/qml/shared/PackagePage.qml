pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import "Learn.js" as Learn

ColumnLayout {
    id: root
    required property var colors
    property string distro: ""
    property string selection: Learn.defaultEcosystem(distro)
    readonly property var systems: [
        {id:"nixos",name:"NixOS",tool:"Nix",description:"Declarative configuration and generations"},
        {id:"arch",name:"Arch Linux",tool:"Pacman",description:"Rolling-release repository packages"},
        {id:"fedora",name:"Fedora",tool:"DNF",description:"Conventional RPM-based installations"},
        {id:"void",name:"Void Linux",tool:"XBPS",description:"Native rolling-release packages"},
        {id:"flatpak",name:"Flatpak",tool:"Flatpak",description:"Sandboxed desktop applications"}
    ]
    readonly property var selected: systems.find(s=>s.id===selection)
    spacing: 8
    Text {
        Layout.fillWidth: true
        text: "Choose your installation method"
        color: root.colors.ink; font.pixelSize: 16; font.weight: Font.DemiBold
    }
    Text {
        Layout.fillWidth: true
        text: "Use the package manager for your distribution. Flatpak is a separate option for desktop apps."
        color: root.colors.muted; font.pixelSize: 13; wrapMode: Text.WordWrap
    }
    Rectangle {
        Layout.fillWidth: true
        implicitHeight: selector.implicitHeight+24
        color: root.colors.field; border.color: root.colors.border; radius: 6
        ColumnLayout {
            id: selector
            x: 12; y: 12; width: parent.width-24; spacing: 10
            Text { Layout.fillWidth: true; text: root.distro ? "Detected: "+(root.systems.find(s=>s.id===root.distro)?.name || root.distro) : "Select your distribution"; color: root.colors.muted; font.pixelSize: 12 }
            Flow {
                Layout.fillWidth: true
                spacing: 5
                Repeater {
                    model: root.systems
                    delegate: Button {
                        id: distroButton
                        required property var modelData
                        implicitWidth: label.implicitWidth+26; implicitHeight: 34
                        padding: 0; hoverEnabled: true
                        background: Rectangle {
                            color: root.selection===distroButton.modelData.id ? root.colors.selected : distroButton.hovered ? root.colors.hover : "transparent"
                            radius: 4
                            Rectangle { anchors.bottom: parent.bottom; anchors.horizontalCenter: parent.horizontalCenter; width: 18; height: 2; radius: 1; color: root.colors.accent; visible: root.selection===distroButton.modelData.id }
                        }
                        contentItem: Item {
                            Text { id: label; anchors.centerIn: parent; text: distroButton.modelData.name; color: root.colors.ink; font.pixelSize: 12 }
                        }
                        onClicked: root.selection=modelData.id
                    }
                }
            }
        }
    }
    Text {
        Layout.fillWidth: true; Layout.topMargin: 14
        text: root.selected ? root.selected.name+" · "+root.selected.tool : "Select a guide"
        font.pixelSize: 20; font.weight: Font.DemiBold; color: root.colors.ink
    }
    Text {
        Layout.fillWidth: true
        visible: root.selection!=="flatpak" && root.distro!=="" && root.selection!==root.distro
        text: "This guide is for a different distribution. Do not run these commands on your current system."
        color: root.colors.muted; font.pixelSize: 12; wrapMode: Text.WordWrap
    }
    LearningPage { Layout.fillWidth: true; colors: root.colors; page: "packages"; ecosystem: root.selection }
}
