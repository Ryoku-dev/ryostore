pragma Singleton
pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import Quickshell.Io
import shell.services as Ryoku

// Who is using the microphone, the camera or the screen right now. Everything is read from Ryoku's PipeWire view
// (Ryoku.Audio's links and its node classifiers, the ones the shell's mixer uses), so this runs no command and
// reads no file:
//  - mic: an input device feeding an app's capture stream (Ryoku.Audio.isCaptureStream already leaves out the
//    shell's own meters and the visualisers);
//  - camera: a video device feeding an app's stream;
//  - screen: a compositor screencast node (niri's, xdg-desktop-portal-wlr's or -hyprland's) feeding an app.
// Upstream also scanned /proc for cameras opened straight through V4L2; that is system polling, so a V4L2-only
// camera (one that never goes through PipeWire) does not light the mark.
Singleton {
    id: root

    readonly property var links: Ryoku.Audio.liveLinks ?? []
    readonly property var _castPrefixes: ["niri-screen-cast", "xdpw", "xdph", "xdg-desktop-portal"]

    function nameOf(node): string {
        if (!node) return ""
        const props = node.properties ?? {}
        return String(props["application.name"] ?? "") || String(node.description ?? "") || String(node.name ?? "")
    }
    function unique(names): var {
        return names.filter((name, i) => name.length > 0 && names.indexOf(name) === i)
    }
    function _video(node): bool {
        return Ryoku.Audio.typeOf(node).indexOf("Video") >= 0
    }
    function _device(node): bool {
        return !!node && !node.isStream && !node.isSink
    }
    function _isCast(node): bool {
        const name = String(node?.name ?? "")
        return root._castPrefixes.some(prefix => name.startsWith(prefix))
    }

    readonly property var micLinks: root.links.filter(link => {
        const source = link?.source
        const target = link?.target
        return source && target && Ryoku.Audio.isInput(source) && Ryoku.Audio.isCaptureStream(target)
    })
    readonly property var cameraLinks: root.links.filter(link => {
        const source = link?.source
        const target = link?.target
        return root._device(source) && root._video(source) && !root._isCast(source)
            && target && target.isStream && !Ryoku.Audio.isShellFilter(target)
    })
    readonly property var castLinks: root.links.filter(link => {
        const source = link?.source
        return root._device(source) && root._video(source) && root._isCast(source) && link?.target
    })

    // `privacy simulate`: who pretends to use what, until the shell restarts (testing without a mic, camera or cast).
    property var simulated: ({ mic: [], camera: [], cast: [] })

    readonly property var micApps: root.unique(root.micLinks.map(link => root.nameOf(link.target)).concat(root.simulated.mic))
    readonly property bool micActive: root.micApps.length > 0

    readonly property var cameraApps: root.unique(root.cameraLinks.map(link => root.nameOf(link.target)).concat(root.simulated.camera))
    readonly property bool cameraActive: root.cameraApps.length > 0

    // One cast per screencast node, in upstream's shape: the node, who watches it and what it shows.
    readonly property var casts: {
        const seen = []
        const out = []
        for (const link of root.castLinks) {
            const id = link.source.id
            if (seen.includes(id)) continue
            seen.push(id)
            out.push({ stream_id: id, session_id: id, pw_node_id: id, kind: "PipeWire", is_active: true,
                target: { Output: { name: String(link.source.description ?? "") } } })
        }
        return out.concat(root.simulated.cast.map((name, i) => ({ stream_id: -1 - i, session_id: -1 - i, kind: "WlrScreencopy",
            target: { Output: { name: Quickshell.screens[0]?.name ?? "" } }, is_active: true, simulatedBy: name })))
    }
    readonly property bool screenSharing: root.casts.length > 0
    function castViewer(cast): string {
        if (cast?.simulatedBy) return cast.simulatedBy
        if (cast?.pw_node_id !== undefined && cast?.pw_node_id !== null) {
            const link = root.links.find(link => link?.source?.id === cast.pw_node_id && link?.target)
            if (link) return root.nameOf(link.target)
        }
        return ""
    }
    function castTarget(cast): string {
        return String(cast?.target?.Output?.name ?? "")
    }
    readonly property var castApps: root.unique(root.casts.map(cast => root.castViewer(cast)))

    readonly property bool anyActive: root.micActive || root.cameraActive || root.screenSharing

    function ipcStatus(): string {
        return JSON.stringify({ mic: root.micApps, camera: root.cameraApps, screen: root.castApps })
    }

    /// Who is using the microphone, the camera or the screen (from Ryoku's PipeWire view). `simulate` lets you see
    /// the marks without one.
    IpcHandler {
        target: "privacy"
        /// Print the apps using the mic and camera and every screencast with who watches it, as JSON
        function status(): string {
            return JSON.stringify({ mic: root.micApps, camera: root.cameraApps,
                screen: root.casts.map(cast => ({ by: root.castViewer(cast), target: root.castTarget(cast), kind: cast.kind })) })
        }
        /// Pretend an app uses something until the shell restarts: `"mic Discord"`, `"camera Zoom"`, `"cast OBS"`, or
        /// `off`. For testing
        function simulate(spec: string): string {
            const words = String(spec ?? "").trim().split(/\s+/)
            const kind = words[0] ?? ""
            const who = words.slice(1).join(" ") || "Test"
            if (kind === "off") root.simulated = { mic: [], camera: [], cast: [] }
            else if (["mic", "camera", "cast"].includes(kind)) {
                const next = Object.assign({}, root.simulated)
                next[kind] = next[kind].concat([who])
                root.simulated = next
            } else return "Use: mic|camera|cast [app], or off"
            return root.ipcStatus()
        }
    }
}
