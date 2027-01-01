pragma ComponentBehavior: Bound

import QtQuick
import "../common"
import "../services"
import "../dock"

// A card on the desktop with a drawer under it: GitHub and the news. The
// drawer comes out as the dock does, as icicles that freeze together or as
// ink that wells up (DockFall), and goes back the same way; over the card
// when there is no room under it.
Item {
    id: root

    default property alias body: inner.data
    // Over the plate, from its corner: what may reach past its edges, into
    // the room kept for it on each side, above and below.
    property alias dress: dressed.data
    property real rim: 0
    // What is put on it covers it whole: no plate under that.
    property bool bare: false
    property real crown: 0
    property real foot: 0
    property real head: 200
    // How far the drawer reaches under the card's foot, and what it shows in
    // place of a list, `tall` px of it.
    property real tuck: 0
    property Component inside: null
    property real tall: 430
    property bool flipped: false
    // Pixels of the screen in one of its own.
    property real fine: 1
    property real seed: 0.4
    // The drawer: "" shut, else which page of it.
    property string page: ""
    property string heading: ""
    property string blank: ""
    // [{ icon, title, sub, meta, tint, url, mark, state, deeds }]
    property var rows: []
    signal picked(var row)
    // One of a row's own small buttons.
    signal done(var deed)

    readonly property real gap: 8
    // As tall as its list, up to a height; a longer one is scrolled.
    readonly property real most: root.inside ? root.tall : 318
    readonly property real drawerMost: root.gap + root.most - root.tuck
    property real drawerTall: 170
    readonly property real asks: root.inside ? root.tall : Math.min(root.most, root.rows.length === 0 ? 170 : 62 + root.rows.length * 52)
    // What went out goes back in at the size it had.
    Binding {
        when: root.out
        target: root
        property: "drawerTall"
        value: root.asks
        restoreMode: Binding.RestoreNone
    }
    Behavior on drawerTall {
        enabled: root.out && !way.moving && drawer.status === Loader.Ready
        NumberAnimation {
            duration: Theme.t300
            easing.type: Easing.OutCubic
        }
    }
    readonly property bool out: root.page !== ""
    readonly property bool there: root.out || way.moving
    readonly property real plateTop: root.flipped ? root.drawerMost : 0

    implicitWidth: 520
    implicitHeight: root.head + root.drawerMost

    function pull(page) {
        root.page = root.page === page ? "" : page;
    }

    // ── The card itself comes and goes as its drawer does.
    property bool laid: false
    property bool leaving: false
    QtObject {
        id: card
        property real come: 1
        property real go: 0
        property bool moving: false
        property real seed: 0
    }
    Component.onCompleted: if (!root.laid && way.can) {
        card.seed = Math.floor(Math.random() * 60);
        card.come = 0;
        card.moving = true;
        arrive.property = "come";
        arrive.duration = Math.round(900 * Theme.k);
        arrive.start();
    }
    onLaidChanged: if (root.laid && card.moving && !root.leaving) {
        arrive.stop();
        card.come = 1;
        card.moving = false;
    }
    onLeavingChanged: {
        arrive.stop();
        card.come = 1;
        card.go = 0;
        card.moving = false;
        if (!root.leaving || !way.can)
            return;
        root.page = "";
        card.moving = true;
        arrive.property = "go";
        arrive.duration = Math.round(660 * Theme.k);
        arrive.start();
    }
    NumberAnimation {
        id: arrive
        target: card
        to: 1
        // Gone, it stays gone until it is let go.
        onFinished: if (!root.leaving)
            card.moving = false
    }
    Loader {
        active: card.moving
        sourceComponent: DockFall {
            face: whole
            edge: root.crown > root.foot ? "top" : "bottom"
            gap: Math.max(root.crown, root.foot) + 8
            come: card.come
            go: card.go
            leaving: root.leaving ? 1 : 0
            seed: card.seed
            at: whole.width / 2
        }
    }
    Item {
        id: whole
        z: 1
        x: root.rim
        y: root.plateTop + root.crown
        width: root.width - 2 * root.rim
        height: root.head - root.crown - root.foot
        Crystal {
            id: plate
            visible: !root.bare
            anchors.fill: parent
            cut: 14
            tint: Theme.panel
            tintTop: Theme.panelTop
            scene: true
            constellation: false
            sceneSeed: root.seed

            Item {
                id: inner
                anchors.fill: parent
                anchors.leftMargin: 20
                anchors.rightMargin: 20
                anchors.topMargin: 16
                anchors.bottomMargin: 14
            }
        }

        Item {
            id: dressed
            anchors.fill: parent
        }
    }

    // ── The drawer
    QtObject {
        id: way
        readonly property bool can: Theme.k > 0 && GraphicsInfo.api !== GraphicsInfo.Software && !ShellState.quiet
        property real come: 0
        property real go: 0
        property bool leaving: false
        property bool moving: false
        property real seed: 0
    }
    onOutChanged: {
        if (!way.can) {
            way.moving = false;
            return;
        }
        if (!way.moving) {
            way.leaving = !root.out;
            way.seed = Math.floor(Math.random() * 60);
            way.come = way.leaving ? 1 : 0;
            way.go = 0;
            way.moving = true;
        }
        run.stop();
        // Turned back half way, it goes back the way it came.
        const to = way.leaving ? (root.out ? 0 : 1) : (root.out ? 1 : 0);
        run.property = way.leaving ? "go" : "come";
        run.to = to;
        run.duration = Math.max(1, Math.round((way.leaving ? 620 : 640) * Theme.k * Math.abs(to - (way.leaving ? way.go : way.come))));
        run.start();
    }
    NumberAnimation {
        id: run
        target: way
        onFinished: way.moving = false
    }
    Loader {
        active: way.moving
        sourceComponent: DockFall {
            face: drawer
            edge: root.flipped ? "bottom" : "top"
            gap: root.tuck > 0 ? root.gap + (root.flipped ? root.crown : root.foot) - root.tuck : root.gap
            come: way.come
            go: way.go
            leaving: way.leaving ? 1 : 0
            seed: way.seed
            at: root.width / 2
        }
    }
    Loader {
        id: drawer
        y: root.flipped ? root.most - root.drawerTall : root.head + root.gap - root.tuck
        x: root.rim
        width: root.width - 2 * root.rim
        height: root.drawerTall
        // Kept while it is on its way out, with what it showed.
        active: root.there
        sourceComponent: root.inside ? own : listed
    }
    Component {
        id: own
        Crystal {
            cut: 14
            tint: Theme.panel
            tintTop: Theme.panelTop
            scene: true
            constellation: false
            sceneSeed: root.seed + 0.21
            Loader {
                anchors.fill: parent
                sourceComponent: root.inside
            }
        }
    }
    Component {
        id: listed
        Crystal {
            cut: 14
            tint: Theme.panel
            tintTop: Theme.panelTop
            scene: true
            constellation: false
            sceneSeed: root.seed + 0.21

            // What it shows stays while it goes.
            property string title: ""
            property var list: []
            property string none: ""
            function take() {
                if (!root.out)
                    return;
                // Read again while the list is open: it stays where it was.
                const same = title === root.heading, at = rows.contentY;
                title = root.heading;
                none = root.blank;
                if (same && JSON.stringify(list) === JSON.stringify(root.rows))
                    return;
                list = root.rows;
                if (same)
                    rows.contentY = Math.max(0, Math.min(at, rows.contentHeight - rows.height));
                slide.settle();
            }
            Component.onCompleted: take()
            Connections {
                target: root
                function onRowsChanged() {
                    Qt.callLater(take);
                }
                function onHeadingChanged() {
                    Qt.callLater(take);
                }
                function onBlankChanged() {
                    Qt.callLater(take);
                }
            }

            Rectangle {
                x: 20
                width: Theme.ryoku ? 3 : 7
                height: Theme.ryoku ? 16 : 7
                anchors.verticalCenter: name_.verticalCenter
                rotation: Theme.ryoku ? 0 : 45
                antialiasing: true
                color: Theme.accent
            }
            Txt {
                id: name_
                x: 38
                y: 14
                text: parent.title
                font.pixelSize: 15
                weight: Font.DemiBold
            }
            GlyphBtn {
                anchors.right: parent.right
                anchors.rightMargin: 14
                y: 9
                icon: "x"
                iconSize: 15
                label: I18n.t("close")
                onClicked: root.page = ""
            }
            Txt {
                visible: parent.list.length === 0
                anchors.centerIn: parent
                width: parent.width - 80
                horizontalAlignment: Text.AlignHCenter
                wrapMode: Text.WordWrap
                text: parent.none
                color: Theme.text2
            }
            ListView {
                id: rows
                x: 12
                y: 48
                width: parent.width - 24 - (slide.useful ? 24 : 0)
                height: parent.height - 48 - 14
                clip: true
                boundsBehavior: Flickable.StopAtBounds
                model: parent.list
                delegate: WidgetRow {
                    required property var modelData
                    width: rows.width
                    row: modelData
                    onClicked: root.picked(modelData)
                    onDone: deed => root.done(deed)
                }
                WheelHandler {
                    acceptedDevices: PointerDevice.Mouse | PointerDevice.TouchPad
                    onWheel: w => slide.wheel(w)
                }
            }
            CardSlide {
                id: slide
                list: rows
                x: parent.width - width - 9
                y: rows.y
                height: rows.height
            }
        }
    }
}
