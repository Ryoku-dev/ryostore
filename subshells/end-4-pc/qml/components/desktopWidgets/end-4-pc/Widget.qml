pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import Quickshell.Io

// One end-4-PC desktop widget in Ryoku's widget slot. The roster names each
// widget's upstream face file; the face is built with the screen size the
// upstream widget layer gave it and scaled by the slot's size setting. Faces
// keep end-4-PC's own look (kind "canvas"), so the slot's colour controls do
// not apply to them.
Item {
    id: root

    property string faceId: ""
    property string kind: "canvas"
    property string prefix: ""
    property var screen: null
    property real hostX: 0
    property real hostY: 0
    property real scaleCfg: 1
    property real radiusCfg: -1
    property string sizeCfg: ""
    property string inkColorA: ""
    property bool ryokuStyle: true
    property var optionOverrides: ({})

    FileView {
        id: rosterFile
        path: Qt.resolvedUrl("roster.json")
        blockLoading: true
        printErrors: false
    }
    readonly property var record: {
        try {
            return JSON.parse(rosterFile.text()).find(r => r.id === root.faceId) ?? null;
        } catch (e) {
            return null;
        }
    }
    readonly property string faceUrl: root.record && root.record.face
        ? Qt.resolvedUrl("../../../end4pc/" + root.record.face) : ""

    readonly property int screenW: root.screen ? root.screen.width : 1920
    readonly property int screenH: root.screen ? root.screen.height : 1080
    // The canvas a face lays out against. Upstream's visualizer spans its
    // screen's whole bottom edge; in a slot it is one widget among the others,
    // so it lays out against a third of the screen's width.
    readonly property int canvasW: root.faceId === "visualizer" ? Math.round(root.screenW / 3) : root.screenW
    readonly property real s: root.scaleCfg > 0 ? root.scaleCfg : 1

    implicitWidth: (face.item ? face.item.implicitWidth || face.item.width : 240) * root.s
    implicitHeight: (face.item ? face.item.implicitHeight || face.item.height : 160) * root.s

    Loader {
        id: face
        transformOrigin: Item.TopLeft
        scale: root.s
        onFaceUrlChanged: load()
        readonly property string faceUrl: root.faceUrl
        function load() {
            if (faceUrl === "") {
                face.source = "";
                return;
            }
            face.setSource(faceUrl, {
                screenWidth: root.canvasW,
                screenHeight: root.screenH,
                scaledScreenWidth: root.canvasW,
                scaledScreenHeight: root.screenH,
                wallpaperScale: 1,
                wallpaperItem: null
            });
        }
        Component.onCompleted: load()
    }
    // Faces bind x/y to upstream's own canvas placement (the visualizer sits at
    // the screen's bottom edge, a centred clock at the screen's middle). The
    // slot places the widget, so the face stays at the slot's origin.
    Binding { target: face.item; property: "x"; value: 0; when: face.item !== null }
    Binding { target: face.item; property: "y"; value: 0; when: face.item !== null }
    // The screen arrives after the face is built; keep its canvas current.
    Binding { target: face.item; property: "screenWidth"; value: root.canvasW; when: face.item !== null }
    Binding { target: face.item; property: "scaledScreenWidth"; value: root.canvasW; when: face.item !== null }
    Binding { target: face.item; property: "screenHeight"; value: root.screenH; when: face.item !== null }
    Binding { target: face.item; property: "scaledScreenHeight"; value: root.screenH; when: face.item !== null }
}
