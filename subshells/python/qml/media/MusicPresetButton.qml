import QtQuick
import QtQuick.Window
import QtQuick.Layouts
import "../"
import "../reusables"

ClickButton {
    required property var root
    property string name: ""
    bgOpacity: ThemeBackend.elementOpacity
    Layout.fillWidth: true
    Layout.preferredWidth: 1
    implicitHeight: root.s(28)
    cornerRadius: ThemeBackend.borderRadius
    buttonText: I18n.t("music.presets." + name.toLowerCase())
    textFontSize: root.s(11.5)
    horizontalPadding: 0
    property bool isActivePreset: root.eqData && root.eqData.preset === name
    accentColor: isActivePreset
        ? (Festive.decorations ? Festive.green : (ThemeBackend.mauve))
        : (ThemeBackend.surface0)
    textColor: isActivePreset
        ? (Festive.decorations ? Festive.cream : (ThemeBackend.base))
        : (ThemeBackend.subtext0)
    onClicked: root.applyPresetOptimistically(name)
}
