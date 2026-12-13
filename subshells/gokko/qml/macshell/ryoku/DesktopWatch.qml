import QtQuick
import Qt.labs.folderlistmodel

// Desktop's rescan trigger: the folder model watches the Desktop folder (inotify
// through Qt), so the icons follow a file that appears, leaves or is renamed
// without MacShell's every-three-seconds `find`.
FolderListModel {
    id: watch

    property string path: ""
    property bool active: true
    signal changed

    folder: watch.active && watch.path !== "" ? "file://" + watch.path : ""
    showDirs: true
    showDotAndDotDot: false
    showHidden: false
    showOnlyReadable: false
    sortField: FolderListModel.Unsorted

    onCountChanged: watch.changed()
    onRowsInserted: watch.changed()
    onRowsRemoved: watch.changed()
    onDataChanged: watch.changed()
    onModelReset: watch.changed()
}
