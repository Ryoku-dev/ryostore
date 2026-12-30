import QtQuick
import Quickshell
import Ryoku.Ui.Singletons
import "../kit"

Column {
    id: root
    signal leave()
    function go(...cmd) { root.leave(); Quickshell.execDetached(cmd) }
    readonly property var themes: ["eridu-volt", "eridu-white", "Default"]
    Group {
        title: I18n.tr("Look")
        Option {
            width: parent.width; label: I18n.tr("The whole New Eridu look"); note: I18n.tr("Eridu's wallpaper with black and volt")
            Act { implicitHeight: Look.px(42); text: I18n.tr("Wear"); primary: true; onClicked: Stagehand.wear() }
        }
        Option {
            width: parent.width; label: I18n.tr("Colours")
            Tabs {
                anchors.verticalCenter: parent.verticalCenter
                width: Math.min(Look.px(130) * 3, root.width * 0.52); size: 14
                model: [I18n.tr("Volt"), I18n.tr("White"), I18n.tr("Wallpaper")]
                index: root.themes.indexOf(ShellSettings.get("theme.theme", "Default"))
                onChosen: i => ShellSettings.patch("theme.theme", root.themes[i])
            }
        }
        Option {
            width: parent.width; label: I18n.tr("Wallpaper")
            Act { implicitHeight: Look.px(42); icon: "wallpaper"; text: I18n.tr("Choose"); onClicked: root.go("ryogami", "wallpaper", "ui") }
        }
        Slider { key: "size"; label: I18n.tr("Size of everything"); from: 0.8; to: 1.3 }
    }
    Group {
        title: I18n.tr("Beyond Eridu")
        Option {
            width: parent.width; label: I18n.tr("Swap a part"); note: I18n.tr("Use another launcher, dock or lock screen with Eridu")
            Act { implicitHeight: Look.px(42); text: I18n.tr("Open"); onClicked: root.go("ryoku-shell", "hub", "open", "subshells") }
        }
    }
}
