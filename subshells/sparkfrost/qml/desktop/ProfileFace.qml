import QtQuick
import QtQuick.Shapes
import QtQuick.Effects
import "../common"
import "../services"

// You, on the desktop: the banner and the portrait, nothing else. A press
// brings a drawer out from under them, as ice or ink, with your notes first;
// the buttons beside the portrait go to the news, GitHub and the sites you
// gave. Another press and it all draws back into the banner.
WidgetCard {
    id: root

    readonly property real face: 52
    readonly property real tallBanner: 196
    // The portrait stands on the edge the drawer comes out of.
    readonly property real over: root.face + 22
    // A dragon takes more room than a line does.
    readonly property bool rounded: root.design !== null && Frames.living.includes(root.design.style)
    readonly property real edge: root.rounded ? 36 : 22
    bare: root.rounded
    rim: root.edge + 2
    crown: root.flipped ? root.over : root.edge
    foot: root.flipped ? root.edge : root.over
    head: root.edge + root.tallBanner + root.over
    implicitWidth: 560 + 2 * root.rim
    tuck: root.over + root.gap - 20
    tall: 484
    seed: 0.29

    // It has words to type: the sheet may take the keyboard.
    readonly property bool types: root.page !== ""
    readonly property bool still: Notes.under || News.under
    readonly property var pages: ["notes", "news", "git", "sites"]
    // What the drawer shows on its way back.
    property string kept: "notes"
    onPageChanged: if (root.page !== "")
        root.kept = Settings.o.meLast = root.page
    function turn() {
        const first = Settings.o.meFirst === "last" ? Settings.o.meLast : Settings.o.meFirst;
        root.page = root.page !== "" ? "" : root.pages.includes(first) ? first : "notes";
    }
    onThereChanged: {
        News.hold(root, root.there);
        GitHub.hold(root, root.there);
    }
    Component.onDestruction: {
        News.hold(root, false);
        GitHub.hold(root, false);
    }

    readonly property var design: Frames.forCard(Settings.o.meFrame)
    inside: Component {
        ProfileDrawer {
            page: root.kept
            flipped: root.flipped
            face: root.face
            live: root.out
            onPicked: page => root.page = page
            onShut: root.page = ""
        }
    }

    dress: [
        Item {
            anchors.fill: parent
            ProfileBanner {
                anchors.fill: parent
                portraitUp: root.flipped
                fine: root.fine
                layer.enabled: GraphicsInfo.api !== GraphicsInfo.Software
                layer.textureSize: Qt.size(Math.ceil(width * root.fine), Math.ceil(height * root.fine))
                layer.effect: MultiEffect {
                    maskEnabled: true
                    maskSource: cutting
                    maskThresholdMin: 0.5
                    maskSpreadAtMin: 1.0
                }
            }
            Shape {
                id: cutting
                anchors.fill: parent
                visible: false
                layer.enabled: true
                layer.textureSize: Qt.size(Math.ceil(width * root.fine), Math.ceil(height * root.fine))
                preferredRendererType: Shape.CurveRenderer
                ShapePath {
                    strokeColor: "transparent"
                    fillColor: "white"
                    PathSvg {
                        path: root.rounded ? `M 22 0 H ${cutting.width - 22} A 22 22 0 0 1 ${cutting.width} 22 V ${cutting.height - 22} A 22 22 0 0 1 ${cutting.width - 22} ${cutting.height} H 22 A 22 22 0 0 1 0 ${cutting.height - 22} V 22 A 22 22 0 0 1 22 0 Z` : `M 14 0 H ${cutting.width} V ${cutting.height - 14} L ${cutting.width - 14} ${cutting.height} H 0 V 14 Z`
                    }
                }
            }
            MouseArea {
                id: press
                anchors.fill: parent
                cursorShape: Qt.PointingHandCursor
                Accessible.role: Accessible.Button
                Accessible.name: Profile.name
                onClicked: root.turn()
            }
            ProfileWords {
                anchors.fill: parent
                up: root.flipped
                away: root.page !== ""
                middle: 2 * root.face + 44
                onAsked: page => root.page = page
            }
        },
        CardPortrait {
            x: parent.width / 2 - root.face
            y: (root.flipped ? 0 : parent.height) - root.face
            width: 2 * root.face
            height: 2 * root.face
            design: root.design
            name: Profile.name
            source: Profile.avatarUrl
            placed: Profile.avatarFrame
            onClicked: root.turn()
        },
        CardFrame {
            x: -room
            y: -room
            card: Qt.size(parent.width, parent.height)
            at: Qt.point(parent.width / 2, root.flipped ? 0 : parent.height)
            radius: root.face
            rounded: root.rounded
            design: root.design
        }
    ]
}
