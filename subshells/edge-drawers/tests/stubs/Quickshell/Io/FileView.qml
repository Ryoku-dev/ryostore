import QtQuick
QtObject {
    id: view
    property string path
    property bool watchChanges
    property bool atomicWrites
    property bool printErrors
    property bool preload
    property bool blockLoading
    property bool blockWrites
    signal saved()
    function waitForJob() {}
    signal loaded()
    signal loadFailed(int error)
    signal saveFailed(int error)
    signal fileChanged()
    function text() { return Fake.files[view.path] || ""; }
    function data() { return null; }
    function reload() {
        if (view.path in Fake.files) view.loaded();
        else if (view.path !== "") view.loadFailed(Object.keys(Fake.files).some(f => f.startsWith(view.path + "/")) ? FileViewError.NotAFile : FileViewError.FileNotFound);
    }
    onPathChanged: view.reload()
    function setText(t) { Fake.files[view.path] = t; }
    Component.onCompleted: Fake.views.push(view)
}
