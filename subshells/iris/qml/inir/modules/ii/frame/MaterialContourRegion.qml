pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import "Contour.js" as Contour

// One native region update per contour; older runtimes keep the same raster and reuse children.
Region {
    id: root
    property Item contour: null
    property point origin: Qt.point(0,0)
    property int clipWidth: 0
    property int clipHeight: 0
    property bool enabled: false
    readonly property bool nativeRaster: typeof root.setOutsideContour === "function"
    readonly property var geometry: root.enabled && root.contour
        ? [root.contour.width, root.contour.height, root.contour.outline, origin.x, origin.y, clipWidth, clipHeight]
        : [0, 0, [], 0, 0, 0, 0]
    property var pool: []
    property Component rectangle: Component { Region {} }

    function sync(): void {
        const g = root.geometry
        if (root.nativeRaster) {
            root.setOutsideContour(g[2].map(p => Qt.point(p[0], p[1])),
                Qt.rect(g[3], g[4], g[0], g[1]), Qt.size(g[5], g[6]))
            return
        }
        const values = Contour.runs(...g)
        while (root.pool.length<values.length) {
            const item=root.rectangle.createObject(root)
            root.regions.push(item)
            root.pool.push(item)
        }
        for(let i=0;i<root.pool.length;i++) {
            const r=root.pool[i], v=values[i]
            r.x=v?.x ?? 0
            r.y=v?.y ?? 0
            r.width=v?.width ?? 0
            r.height=v?.height ?? 0
        }
    }
    onGeometryChanged: sync()
    Component.onCompleted: sync()
}
