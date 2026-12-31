pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import shell.services as Ryoku
import "../components/widgets"
import "../config"

// Upstream draws its wallpaper with its own transitions. Ryoku draws ours and hands a change to the
// item (Shells.wallpaperOverlay): the maker's transition (`background.wallpaperTransition`) plays over
// the picture and is unloaded after it. An older Ryoku has no hand-off and changes as it always did.
Scope {
    id: root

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

            // the old picture from the first frame: Ryoku has already begun to change under it
            Image {
                anchors.fill: parent
                source: view.host?.from ?? ""
                fillMode: Image.PreserveAspectCrop
                sourceSize: Qt.size(width, height)
            }

            WallpaperImpl {
                id: impl

                anchors.fill: parent
                source: view.from
                onReadyChanged: {
                    if (ready && source === view.from)
                        source = view.to;
                }
                onTransitionProgressChanged: {
                    if (transitionProgress === 1 && source === view.to)
                        view.end();
                }
            }

            // a picture that does not load must not stay up
            Timer {
                running: impl.transitionProgress === 1
                interval: 8000
                onTriggered: view.end()
            }
        }
    }
}
