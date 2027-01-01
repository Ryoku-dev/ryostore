pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Effects
import Quickshell
import shell.services as Ryoku
import "../../../hakuspace/services"

// Ryoku host, not upstream code. Upstream changes its wallpaper with awww's transitions, a random
// one each time, three seconds. Ryoku draws the wallpaper and hands a change to the item
// (Shells.wallpaperOverlay): the old picture lies over the new one and is taken away the same ways.
Scope {
    id: root

    Binding {
        target: Ryoku.Shells
        property: "wallpaperOverlay"
        value: change
        // `when`, not the loader: a destroyed Binding leaves its value behind
        when: ShellSettingsStore.wallpaperTransition !== "ryoku"
    }

    component Picture: Image {
        anchors.fill: parent
        fillMode: Image.PreserveAspectCrop
        asynchronous: true
        sourceSize: Qt.size(width, height)
    }

    function pick(chosen: string): string {
        const kinds = {fade: ["fade"], wipe: ["left", "right", "top", "bottom"], grow: ["center", "any", "outer"]};
        const list = kinds[chosen] ?? [].concat(kinds.fade, kinds.wipe, kinds.grow);
        return list[Math.floor(Math.random() * list.length)];
    }

    Component {
        id: change

        Item {
            id: view

            // the desktop's loader: from, to, fit and done()
            property Item host
            property string kind: "fade"
            property real progress: 0
            // where a circle starts, and how far it must reach to cover the screen from there
            property real cx: width / 2
            property real cy: height / 2
            readonly property real reach: Math.hypot(Math.max(cx, width - cx), Math.max(cy, height - cy))

            // videos and other fits are Ryoku's to change
            Component.onCompleted: {
                host = parent;
                const still = url => /\.(png|jpe?g|webp|bmp|svg)$/i.test(String(url).replace(/[?#].*$/, ""));
                if (host.fit !== "Cover" || !still(host.from) || !still(host.to)) {
                    Qt.callLater(host.done);
                    return;
                }
                kind = root.pick(ShellSettingsStore.wallpaperTransition);
                if (kind === "any") {
                    cx = Math.random() * width;
                    cy = Math.random() * height;
                }
            }

            Picture {
                id: next
                source: view.host?.to ?? ""
                // not before the old one is there to lie over it
                visible: old.status === Image.Ready
            }

            // the old picture from the first frame: Ryoku has already begun to change
            Picture {
                id: old
                source: view.host?.from ?? ""
                visible: false
            }

            MultiEffect {
                anchors.fill: parent
                source: old
                opacity: view.kind === "fade" ? 1 - view.progress : 1
                maskEnabled: view.kind !== "fade"
                maskSource: mask
                // the mask marks what the new picture has taken; "outer" marks what the old one keeps
                maskInverted: view.kind !== "outer"
                maskThresholdMin: 0.5
                maskSpreadAtMin: 1
            }

            Item {
                id: mask

                anchors.fill: parent
                layer.enabled: true
                visible: false

                Rectangle {
                    readonly property bool circle: ["center", "any", "outer"].includes(view.kind)
                    readonly property real across: view.kind === "outer" ? view.reach * (1 - view.progress) : view.reach * view.progress

                    width: circle ? across * 2 : view.kind === "left" || view.kind === "right" ? view.width * view.progress : view.width
                    height: circle ? across * 2 : view.kind === "top" || view.kind === "bottom" ? view.height * view.progress : view.height
                    x: circle ? view.cx - across : view.kind === "right" ? view.width - width : 0
                    y: circle ? view.cy - across : view.kind === "bottom" ? view.height - height : 0
                    radius: circle ? across : 0
                }
            }

            readonly property bool loaded: old.status === Image.Ready && next.status === Image.Ready

            NumberAnimation on progress {
                running: view.loaded
                to: 1
                duration: 3000
                easing.type: Easing.BezierSpline
                easing.bezierCurve: [0.54, 0, 0.34, 0.99, 1, 1]
                onFinished: Qt.callLater(view.host.done)
            }

            // a picture that does not load must not stay up
            Timer {
                running: !view.loaded
                interval: 8000
                onTriggered: view.host.done()
            }
        }
    }
}
