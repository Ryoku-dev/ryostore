pragma ComponentBehavior: Bound

import QtQuick
import Quickshell.Io
import inir.services
import inir.modules.common.functions
import inir.modules.ansi.style

// What ANSi is, everything that differs from how it came, and the way back.
FocusScope {
    id: root

    required property var host
    property string version: ""
    property bool armed: false
    readonly property var option: list.option
    readonly property string help: list.help
    readonly property var changed: root.host.changed()
    FileView {
        id: manifest
        path: FileUtils.trimFileProtocol(Qt.resolvedUrl("../plugin.json").toString())
        onLoaded: { try { root.version = JSON.parse(manifest.text()).version ?? "" } catch (error) {} }
    }
    Timer { interval: 4000; running: root.armed; onTriggered: root.armed = false }

    TBig { id: mark; x: Tui.cw * 2; text: "ANSi"; size: 1 }
    TText { x: mark.x + mark.width + Tui.cw * 3; y: Tui.ch; say: root.version; color: Tui.soft }
    TText { id: words; x: Tui.cw * 2; y: Tui.ch * 3; width: Math.min(root.width - x - Tui.cw, Tui.cw * 90); wrapMode: Text.Wrap; color: Tui.soft
        say: Translation.tr("The whole desktop on one grid of characters, in the colours of your terminal.") }
    TText { id: nod; x: words.x; y: words.y + words.height; width: words.width; wrapMode: Text.Wrap; color: Tui.soft
        text: Translation.tr("Based on iNiR by snowarch (https://github.com/snowarch/inir)") + "\n" + Translation.tr("A nod to %1: %2 drew a whole desktop in characters first.").arg("Evoker Shell").arg("Imperiumjervi") }
    Row {
        id: deeds
        x: Tui.cw * 2
        y: nod.y + nod.height + Tui.ch
        spacing: Tui.cw
        TButton { focus: true; label: Translation.tr("Support iNiR"); onClicked: Qt.openUrlExternally("https://github.com/sponsors/snowarch") }
        TButton { label: "Evoker Shell"; onClicked: Qt.openUrlExternally("https://github.com/Imperiumjervi/evoker-shell") }
        TButton {
            danger: root.armed
            enabled: root.changed.length > 0
            label: root.armed ? Translation.tr("Press again to restore everything") : Translation.tr("Restore every option")
            onClicked: { if (!root.armed) { root.armed = true; return } root.armed = false; root.host.restoreAll() }
        }
    }
    TText { id: title; x: Tui.cw * 2; y: deeds.y + Tui.ch * 2; label: true; say: root.changed.length > 0 ? Translation.tr("What you changed") : Translation.tr("Every option is as ANSi came"); color: Tui.dim }
    OptionsPage {
        id: list
        y: title.y + Tui.ch * 2
        width: root.width
        height: Math.max(0, root.height - y)
        visible: root.changed.length > 0
        host: root.host
        sections: root.changed
    }
}
