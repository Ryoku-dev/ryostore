pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import Quickshell.Wayland
import "../common"
import "../services"

// What stands on the desktop, under the windows, each only if turned on
// (Settings → On screen): the clock, GitHub, the news. Nothing here is made,
// read or asked for while it is off.
//
// They all stand on one sheet as large as the screen, which takes the pointer
// only where one of them is. A window for each would have to move, and a
// compositor that animates its layers (Hyprland) makes that a slide: moved
// inside a sheet that stays, a thing is simply where the pointer has it. A
// sheet costs nothing while nothing on it moves.
Scope {
    id: root

    WidgetSpot {
        id: clock
        on: Settings.o.wgClock && !ShellState.retired
        at: Settings.o.wgClockAt
        first: Qt.point(0.5, 0.14)
        onMoved: at => Settings.o.wgClockAt = at
        face: Component {
            ClockFace {}
        }
    }
    WidgetSpot {
        id: github
        on: Settings.o.wgGit && !ShellState.retired
        at: Settings.o.wgGitAt
        first: Qt.point(0.03, 0.9)
        onMoved: at => Settings.o.wgGitAt = at
        face: Component {
            GitHubFace {}
        }
    }
    WidgetSpot {
        id: news
        on: Settings.o.wgNews && !ShellState.retired
        at: Settings.o.wgNewsAt
        first: Qt.point(0.97, 0.9)
        onMoved: at => Settings.o.wgNewsAt = at
        face: Component {
            NewsFace {}
        }
    }
    WidgetSpot {
        id: me
        on: Settings.o.wgMe && !ShellState.retired
        at: Settings.o.wgMeAt
        first: Qt.point(0.5, 0.45)
        onMoved: at => Settings.o.wgMeAt = at
        face: Component {
            ProfileFace {}
        }
    }
    readonly property bool ready: clock.ready || github.ready || news.ready || me.ready

    Variants {
        model: Quickshell.screens

        LazyLoader {
            id: desk
            required property var modelData
            readonly property bool home: [clock, github, news, me].some(w => w.kept && w.screen === desk.modelData)
            active: desk.home || root.ready

            PanelWindow {
                id: win
                screen: desk.modelData
                anchors {
                    top: true
                    bottom: true
                    left: true
                    right: true
                }
                exclusionMode: ExclusionMode.Ignore
                color: "transparent"
                WlrLayershell.namespace: "sparkfrost-widgets"
                WlrLayershell.layer: WlrLayer.Bottom
                // Only while a note or an address can be typed, and never by force.
                WlrLayershell.keyboardFocus: four.types ? WlrKeyboardFocus.OnDemand : WlrKeyboardFocus.None

                component Touch: Region {
                    required property WidgetHold of
                    x: Math.round(of.touch.x)
                    y: Math.round(of.touch.y)
                    width: Math.round(of.touch.width)
                    height: Math.round(of.touch.height)
                }
                mask: Region {
                    Touch {
                        of: one
                    }
                    Touch {
                        of: two
                    }
                    Touch {
                        of: three
                    }
                    Touch {
                        of: four
                    }
                }
                WidgetHold {
                    id: one
                    spot: clock
                    screen: desk.modelData
                    dense: win.devicePixelRatio
                }
                WidgetHold {
                    id: two
                    spot: github
                    screen: desk.modelData
                    dense: win.devicePixelRatio
                }
                WidgetHold {
                    id: three
                    spot: news
                    screen: desk.modelData
                    dense: win.devicePixelRatio
                }
                WidgetHold {
                    id: four
                    spot: me
                    screen: desk.modelData
                    dense: win.devicePixelRatio
                }
            }
        }
    }
}
