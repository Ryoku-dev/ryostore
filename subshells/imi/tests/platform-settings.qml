import QtQuick
import Quickshell
import Quickshell.Io

FloatingWindow {
    id: test
    implicitWidth: 1000
    implicitHeight: 850
    visible: true
    property bool proceed: false

    Loader {
        id: editor
        anchors.fill: parent
        source: "file://" + Quickshell.env("IMI_CORE_ROOT") + "/ryoku/shell/quickshell/stage/modules/ii/editMode/EditDockAppearancePage.qml"
        onStatusChanged: if (status === Loader.Error) console.error("IMI_FAIL Core dock editor requires the optional Imi package")
    }
    Timer {
        interval: 2500
        running: true
        onTriggered: {
            if (editor.status !== Loader.Ready) console.error("IMI_FAIL Core dock settings failed to load");
            else console.log("IMI_READY");
        }
    }
    IpcHandler {
        target: "imi-test"
        function proceed(): void { console.log("IMI_DONE"); Qt.quit(); }
    }
}
