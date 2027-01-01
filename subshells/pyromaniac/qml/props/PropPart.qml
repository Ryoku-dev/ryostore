/* SPDX-License-Identifier: GPL-3.0-only */
import QtQuick
import QtQuick3D
import QtQuick3D.Helpers

// One flat-shaded low-poly part: `mesh` is a filled Lowpoly.Builder drawn with
// the shared PS2 material, plus a screen-space inverted-hull ink outline.
Node {
    id: part

    property var mesh: null
    property Material material: null
    property Material inkMaterial: null
    property bool outlined: true

    Model {
        geometry: ProceduralMesh {
            positions: part.mesh ? part.mesh.positions() : []
            normals: part.mesh ? part.mesh.normals() : []
            colors: part.mesh ? part.mesh.colors() : []
        }
        materials: part.material ? [part.material] : []
    }

    Model {
        visible: part.outlined && part.inkMaterial !== null
        geometry: ProceduralMesh {
            positions: part.mesh ? part.mesh.positions() : []
            normals: part.mesh ? part.mesh.smoothNormals() : []
        }
        materials: part.inkMaterial ? [part.inkMaterial] : []
    }
}
