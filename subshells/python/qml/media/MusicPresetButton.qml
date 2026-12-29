import QtQuick
import QtQuick.Window
import QtQuick.Layouts
import "../"
import "../reusables"

ClickButton {
    required property var root
    property string name: ""
    property var entry: null
    bgOpacity: ThemeBackend.elementOpacity
    Layout.fillWidth: true
    Layout.preferredWidth: 1
    implicitHeight: root.s(28)
    cornerRadius: ThemeBackend.borderRadius
    buttonText: entry ? entry.name : I18n.t("music.presets." + name.toLowerCase())
    textFontSize: root.s(11.5)
    horizontalPadding: 0
    property bool isActivePreset: entry ? root.pluginPreset === entry : (root.eqData && root.eqData.preset === name)
    accentColor: isActivePreset
        ? (Festive.decorations ? Festive.green : (ThemeBackend.mauve))
        : (ThemeBackend.surface0)
    textColor: isActivePreset
        ? (Festive.decorations ? Festive.cream : (ThemeBackend.base))
        : (ThemeBackend.subtext0)
    onClicked: {
        if (entry) root.applyPluginPreset(entry);
        else root.applyPresetOptimistically(name);
    }
}
