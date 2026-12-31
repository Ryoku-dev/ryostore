pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import shell.services as Ryoku
import "../config"
import "core"
import "shaders"

// Upstream draws its wallpaper with its own transitions. Ryoku draws ours and hands a change to the
// item (Shells.wallpaperOverlay): the maker's transition (`background.wallpaperTransition`) plays over
// the picture and is unloaded after it. An older Ryoku has no hand-off and changes as it always did.
Scope {
    id: root

    // each layer is its picture as drawn (cropped), which is what the shader samples
    component Picture: Image {
        anchors.fill: parent
        fillMode: Image.PreserveAspectCrop
        asynchronous: true
        sourceSize: Qt.size(width, height)
        layer.enabled: true
    }

    function path(url: url): string {
        // the desktop's address carries a version query ("red.png?v=4"), which is no part of the file
        return decodeURIComponent(String(url).replace(/^file:\/\//, "").replace(/[?#].*$/, ""));
    }

    LazyLoader {
        active: Ryoku.Shells.wallpaperOverlay !== undefined

        // `when`, not the loader: a destroyed Binding leaves its value behind
        Binding {
            target: Ryoku.Shells
            property: "wallpaperOverlay"
            value: change
            when: GlobalConfig.background.wallpaperEnabled
        }
    }

    Component {
        id: change

        Item {
            id: view

            // the desktop's loader: from, to, fit and done()
            property Item host
            readonly property string from: host ? root.path(host.from) : ""
            readonly property string to: host ? root.path(host.to) : ""

            function end(): void {
                Qt.callLater(host.done);
            }

            // videos and other fits are Ryoku's to change
            Component.onCompleted: {
                host = parent;
                if (host.fit !== "Cover" || ![from, to].every(p => /\.(png|jpe?g|webp|bmp|svg)$/i.test(p)))
                    end();
            }

            // the maker's shader between the two
            Picture {
                id: next

                source: view.host?.to ?? ""
            }

            // the old picture from the first frame, over the new one: Ryoku has already begun to change
            Picture {
                id: old

                source: view.host?.from ?? ""
            }

            ShaderEffect {
                id: effect

                readonly property var shader: {
                    CUtils.dependency(Config.background.wallpaperTransition);
                    const name = CUtils.enumToString(Config.background, "wallpaperTransition") || "Crossfade";
                    return Shaders[name[0].toLowerCase() + name.slice(1)] ?? Shaders.crossfade;
                }
                property Item from: old
                property Item to: next
                property real progress: 0
                readonly property bool loaded: old.status === Image.Ready && next.status === Image.Ready

                anchors.fill: parent
                visible: progress > 0
                vertexShader: Shaders.passthrough
                fragmentShader: shader.url

                NumberAnimation on progress {
                    running: effect.loaded
                    to: 1
                    duration: effect.shader.duration * Tokens.anim.durations.scale
                    easing: effect.shader.easing
                    onFinished: view.end()
                }
            }

            // a picture that does not load must not stay up
            Timer {
                running: !effect.loaded
                interval: 8000
                onTriggered: view.end()
            }
        }
    }
}
