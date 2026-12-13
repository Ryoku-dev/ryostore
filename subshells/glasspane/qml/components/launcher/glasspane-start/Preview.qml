import QtQuick
import "../../../shared" as S
Item {
    implicitWidth: 640
    implicitHeight: 690
    S.Preferences { id: settingsStore }
    S.Palette { id: scheme }
    S.StartMenu { anchors.fill: parent; prefs: settingsStore; colors: scheme; preview: true }
}
