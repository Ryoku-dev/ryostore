import QtQuick
import Quickshell
import Quickshell.Io
import shell.services as R

Item {
    id: root
    property bool preview: false
    property bool night: false
    signal closeRequested()
    readonly property string settingsPath: (Quickshell.env("XDG_CONFIG_HOME") || Quickshell.env("HOME")+"/.config")+"/ryoku/subshells/arcane/settings.json"
    FileView {
        id: file
        blockLoading: true
        path: root.settingsPath
        watchChanges: true
        printErrors: false
        onFileChanged: reload()
        adapter: JsonAdapter {
            id: settings
            property bool darkPaper: false
            property bool motion: true
            property bool showMedia: true
            property bool showWeather: true
        }
    }
    FileView {
        id: historyFile
        blockLoading: true
        path: (Quickshell.env("XDG_CONFIG_HOME") || Quickshell.env("HOME")+"/.config")+"/ryoku/arcane-grimoire.json"
        watchChanges: true
        printErrors: false
        onFileChanged: reload()
        adapter: JsonAdapter {
            id: history
            property var grimoirePins: []
            property var grimoireRecent: []
        }
    }
    ArcanePalette { id: palette; night: root.preview ? root.night : settings.darkPaper }
    GrimoireBody {
        id: book
        anchors.fill: parent
        colors: palette
        preview: root.preview
        motion: settings.motion && !R.Perf.reduceMotion
        pinned: history.grimoirePins
        recent: history.grimoireRecent
        onCloseRequested: root.closeRequested()
        onPinRequested: id => {
            if (root.preview) return
            let next = Array.from(history.grimoirePins)
            let i = next.indexOf(id)
            if (i < 0) next.push(id); else next.splice(i,1)
            history.grimoirePins = next
            historyFile.writeAdapter()
        }
        onLaunchRequested: app => {
            if (root.preview) return
            const id = String(app.id)
            history.grimoireRecent = [id].concat(Array.from(history.grimoireRecent).filter(x => x !== id)).slice(0,30)
            historyFile.writeAdapter()
            R.AppLaunch.run(app)
            root.closeRequested()
        }
    }
    function focusSearch() { book.focusSearch() }
    Component.onCompleted: Qt.callLater(focusSearch)
}
