import QtQuick
import Quickshell
import Quickshell.Wayland
import Ryoku.Ui.Singletons
import "../../../kit"

// The screen itself: the chosen app on the left, the wall of tiles on the right, typing always lands in search.
PanelWindow {
    id: win
    property bool open: false
    property alias query: field.text
    readonly property int count: apps.results.length
    signal closeAsked()
    color: "transparent"
    anchors { left: true; right: true; top: true; bottom: true }
    exclusionMode: ExclusionMode.Ignore
    WlrLayershell.layer: WlrLayer.Overlay
    WlrLayershell.namespace: "eridu-launcher"
    WlrLayershell.keyboardFocus: open ? WlrKeyboardFocus.Exclusive : WlrKeyboardFocus.None

    property int at: 0
    property string firing: ""           // the app that is flashing before it starts
    readonly property var current: verb ? null : apps.results[at] ?? null
    readonly property var group: apps.groupOf(current)
    readonly property real heroW: Math.round(Math.max(Look.px(440), Math.min(width * 0.4, Look.px(780))))
    readonly property string verb: {
        const q = query.trim();
        return apps.sum || q.startsWith("=") ? "sum" : q.startsWith(">") ? "shell" : q.startsWith("?") ? "web" : "";
    }
    readonly property var slotOf: {
        const m = {};
        apps.results.forEach((e, i) => m[e.id] = i);
        return m;
    }

    // ---- the chosen app's own colour: from its icon, else from its name
    ColorQuantizer { id: hues; depth: 3; rescaleSize: 48; source: win.current ? apps.icon(win.current) : "" }
    function hashHue(s) {
        let h = 7;
        for (let i = 0; i < s.length; i++) h = (h * 31 + s.charCodeAt(i)) % 360;
        return h / 360;
    }
    readonly property color field_: {
        let best = null, score = 0.12;
        for (const c of hues.colors) {
            const s = c.hsvSaturation * c.hsvValue;
            if (s > score) { score = s; best = c }
        }
        if (!current) return "#3A3A3A";
        const hue = best ? best.hsvHue : hashHue(current.id);
        return Qt.hsla(hue, 0.66, 0.34, 1);
    }

    function go(d) { if (apps.results.length) win.at = Math.max(0, Math.min(apps.results.length - 1, win.at + d)) }
    function turn(d) {
        const list = apps.tabs, i = Math.max(0, list.findIndex(g => g.key === apps.tab));
        apps.tab = list[(i + d + list.length) % list.length].key;
    }
    function launch(entry, action) {
        if (!entry || fire.running || !win.open) return;
        win.firing = entry.id;
        fire.entry = entry; fire.action = action ?? null;
        fire.start();
    }
    function act() {
        const q = query.trim();
        if (verb === "sum") { if (!apps.answer) return; Quickshell.clipboardText = apps.answer }
        else if (verb === "shell") { if (q.length < 2) return; Spawn.run(["sh", "-c", q.slice(1).trim()]) }
        else if (verb === "web") { if (q.length < 2) return; Spawn.run(["xdg-open", ({ google: "https://www.google.com/search?q=", brave: "https://search.brave.com/search?q=", startpage: "https://www.startpage.com/do/search?q=" }[Prefs.web] || "https://duckduckgo.com/?q=") + encodeURIComponent(q.slice(1).trim())]) }
        else { win.launch(win.current, null); return }
        win.closeAsked();
    }
    Timer {
        id: fire
        property var entry: null
        property var action: null
        interval: Look.ms(130) + 1
        onTriggered: { apps.run(entry, action); win.closeAsked() }
    }
    onOpenChanged: if (open) { win.firing = ""; field.text = ""; field.forceActiveFocus() }
    Component.onCompleted: { Look.beat(win, true); field.forceActiveFocus() }
    Component.onDestruction: Look.beat(win, false)

    Apps {
        id: apps
        query: field.text
        onResultsChanged: if (win.at >= results.length) win.at = 0
        onTabChanged: { win.at = 0; flick.contentY = 0 }
    }

    property real k: 0
    Binding on k { value: win.open ? 1 : 0 }
    Behavior on k { NumberAnimation { duration: win.open ? Look.ms(170) : Look.ms(150); easing.type: Easing.BezierSpline; easing.bezierCurve: win.open ? Look.enter : Look.leave } }

    // ---- the dimmed room
    Item {
        anchors.fill: parent
        opacity: win.k
        Rectangle { anchors.fill: parent; color: Look.alpha(Look.void_, 0.965) }
        Pattern { anchors.fill: parent; kind: "hatch"; strength: Look.dark ? 0.035 : 0.05 }
        Backdrop { anchors.fill: parent; word: "APP SELECT  NEW ERIDU"; rows: 4; size: 270; running: win.open; tone: Look.blend(Look.void_, Look.paper, 0.038) }
        MouseArea { anchors.fill: parent; onClicked: win.closeAsked() }
    }

    Hero {
        width: win.heroW; height: parent.height
        x: -(1 - win.k) * width * 0.55
        opacity: win.k
        entry: win.current
        icon: win.current ? apps.icon(win.current) : ""
        group: win.group
        field: win.field_
        live: win.open
        glyph: win.verb === "sum" ? "calculate" : win.verb === "shell" ? "terminal" : win.verb === "web" ? "language" : win.current ? "" : "search_off"
        word: win.verb === "sum" ? I18n.tr("Sum") : win.verb === "shell" ? I18n.tr("Run") : win.verb === "web" ? I18n.tr("Web") : I18n.tr("Empty")
        onOpenAsked: action => win.launch(win.current, action)
    }

    Item {
        id: right
        x: win.heroW + (1 - win.k) * Look.px(220)
        width: parent.width - win.heroW; height: parent.height
        opacity: win.k

        // ---- search
        Capsule {
            id: search
            anchors { right: spine.left; rightMargin: Look.px(28); top: parent.top; topMargin: Look.px(26) }
            width: Math.min(Look.px(560), right.width - spine.width - Look.px(56)); height: Look.px(56)
            rimColor: Look.volt
            dotted: true
            Icon { x: Look.px(18); anchors.verticalCenter: parent.verticalCenter; name: "search"; size: 25 }
            TextInput {
                id: field
                anchors { fill: parent; leftMargin: Look.px(56); rightMargin: Look.px(96) }
                verticalAlignment: TextInput.AlignVCenter
                clip: true
                color: Look.paper
                selectionColor: Look.voltA; selectedTextColor: Look.onVolt
                font.family: "Poppins"; font.weight: Font.ExtraBold; font.italic: true; font.pixelSize: Look.px(20)
                Accessible.role: Accessible.EditableText
                Accessible.name: I18n.tr("Search apps")
                cursorDelegate: Rectangle {
                    width: Look.px(3); color: Look.voltA
                    visible: field.cursorVisible
                }
                onTextChanged: { win.at = 0; flick.contentY = 0 }
                Keys.onPressed: e => {
                    const cols = grid.cols;
                    e.accepted = true;
                    if (e.key === Qt.Key_Escape) win.closeAsked();
                    else if (e.key === Qt.Key_Return || e.key === Qt.Key_Enter) win.act();
                    else if (e.key === Qt.Key_Left) win.go(-1);
                    else if (e.key === Qt.Key_Right) win.go(1);
                    else if (e.key === Qt.Key_Up) win.go(-cols);
                    else if (e.key === Qt.Key_Down) win.go(cols);
                    else if (e.key === Qt.Key_PageUp) win.go(-cols * 3);
                    else if (e.key === Qt.Key_PageDown) win.go(cols * 3);
                    else if (e.key === Qt.Key_Tab) win.turn(1);
                    else if (e.key === Qt.Key_Backtab) win.turn(-1);
                    else if ((e.modifiers & Qt.AltModifier) && e.key >= Qt.Key_1 && e.key <= Qt.Key_9) win.launch(apps.results[e.key - Qt.Key_1], null);
                    else e.accepted = false;
                }
                Say { visible: field.text === ""; anchors.fill: parent; size: 15; color: Look.mute; text: I18n.tr("Type a name, = a sum, > a command") }
            }
            Count {
                anchors { right: parent.right; rightMargin: Look.px(22); verticalCenter: parent.verticalCenter }
                value: apps.results.length; digits: 3; size: 20
            }
        }

        Tabs {
            id: tabs
            anchors { right: search.right; top: search.bottom; topMargin: Look.px(14) }
            width: Math.min(model.length * Look.px(128), right.width - spine.width - Look.px(56))
            size: width / Math.max(1, model.length) < Look.px(105) ? 13 : 16
            model: apps.tabs.map(g => g.label)
            index: Math.max(0, apps.tabs.findIndex(g => g.key === apps.tab))
            onChosen: i => apps.tab = apps.tabs[i].key
            opacity: field.text ? 0.35 : 1
        }

        // ---- the wall
        Item {
            anchors { left: parent.left; right: spine.left; top: tabs.bottom; bottom: parent.bottom; topMargin: Look.px(8) }
            clip: true
            visible: win.verb === ""
            Flickable {
                id: flick
                anchors.fill: parent
                contentHeight: Math.max(height, grid.y + grid.height + Look.px(110))
                boundsBehavior: Flickable.StopAtBounds
                Behavior on contentY { enabled: !flick.moving; NumberAnimation { duration: Look.quick; easing.type: Easing.OutCubic } }
                function show(i) {
                    const top = grid.y + Math.floor(i / grid.cols) * grid.stepY;
                    const low = top + grid.rowH * 1.5 + Look.px(40), high = top - Look.px(70);
                    if (high < contentY) contentY = Math.max(0, high);
                    else if (low > contentY + height) contentY = Math.min(contentHeight - height, low - height);
                }
                Connections { target: win; function onAtChanged() { flick.show(win.at) } }
                Item {
                    id: grid
                    readonly property real gap: Look.px(14)
                    readonly property int cols: Prefs.columns || Math.max(3, Math.min(6, Math.floor((flick.width - Look.px(100)) / Look.px(186))))
                    readonly property real cellW: Math.min(Look.px(236), (flick.width - Look.px(120) - gap * (cols - 1)) / cols)
                    readonly property real rowH: Math.round(cellW * 0.9)
                    readonly property real stepY: rowH + gap
                    width: cols * cellW + (cols - 1) * gap
                    height: Math.ceil(apps.results.length / cols) * stepY + rowH * 0.3
                    x: (flick.width - width) / 2
                    y: Look.px(64)
                    // the lean turns about what is on screen, so scrolling never walks the wall sideways
                    transform: Rotation { angle: Prefs.lean ? 5 : 0; origin.x: grid.width / 2; origin.y: flick.contentY + flick.height / 2 - grid.y }
                    Repeater {
                        model: apps.entries
                        Tile {
                            id: tile
                            required property var modelData
                            required property int index
                            readonly property var slot: win.slotOf[modelData.id]
                            property int spot: 0
                            property bool settled: false
                            property real come: 0
                            onSlotChanged: if (slot !== undefined) spot = slot
                            Component.onCompleted: { if (slot !== undefined) spot = slot; arrive.start() }
                            SequentialAnimation {
                                id: arrive
                                PauseAnimation { duration: Look.ms(40 + Math.min(tile.slot ?? 14, 14) * 16) }
                                NumberAnimation { target: tile; property: "come"; to: 1; duration: Look.ms(150); easing.type: Easing.BezierSpline; easing.bezierCurve: Look.enter }
                                ScriptAction { script: tile.settled = true }
                            }
                            visible: slot !== undefined
                            readonly property int col: spot % grid.cols
                            x: col * (grid.cellW + grid.gap)
                            y: Math.floor(spot / grid.cols) * grid.stepY + (col % 2 ? grid.rowH * 0.2 : 0) + (1 - come) * Look.px(60)
                            opacity: come
                            Behavior on x { enabled: tile.settled; NumberAnimation { duration: Look.quick; easing.type: Easing.OutCubic } }
                            Behavior on y { enabled: tile.settled; NumberAnimation { duration: Look.quick; easing.type: Easing.OutCubic } }
                            width: grid.cellW; height: grid.rowH
                            name: modelData.name
                            icon: apps.icon(modelData)
                            tone: apps.groupOf(modelData).tone
                            field: win.field_
                            chosen: slot === win.at
                            key: slot !== undefined && slot < 9 ? slot + 1 : 0
                            flash: win.firing === modelData.id ? 0.9 : 0
                            onPicked: win.at = tile.slot
                            onLaunched: { win.at = tile.slot; win.launch(tile.modelData, null) }
                        }
                    }
                }
            }
            Housing {
                visible: apps.results.length === 0
                anchors.horizontalCenter: parent.horizontalCenter; y: Look.px(70)
                width: Math.min(Look.px(620), parent.width - Look.px(60)); height: Look.px(230)
                Empty { anchors.fill: parent; anchors.margins: Look.px(12); size: 44; text: I18n.tr("EMPTY") }
                Say { anchors { horizontalCenter: parent.horizontalCenter; bottom: parent.bottom; bottomMargin: Look.px(34) } color: Look.steel; text: I18n.tr("Nothing by that name. Try fewer letters.") }
            }
        }

        // ---- a sum, a command or a web search
        Housing {
            visible: win.verb !== ""
            anchors { right: search.right; top: tabs.bottom; topMargin: Look.px(48) }
            width: tabs.width; height: Look.px(230)
            Say { x: Look.px(30); y: Look.px(22); voice: "micro"; size: 14; text: win.verb === "sum" ? I18n.tr("Sum") : win.verb === "shell" ? I18n.tr("Run a command") : I18n.tr("Search the web") }
            Say {
                x: Look.px(30); y: Look.px(52); width: parent.width - x * 2; height: Look.px(78)
                voice: "title"; size: 52; font.weight: Font.ExtraBold
                fontSizeMode: Text.HorizontalFit; minimumPixelSize: Look.px(18)
                text: win.verb === "sum" ? (apps.answer ? "= " + apps.answer : "…") : win.query.trim().slice(1).trim() || "…"
            }
            Act {
                x: Look.px(26); anchors.bottom: parent.bottom; anchors.bottomMargin: Look.px(26)
                primary: true
                icon: win.verb === "sum" ? "content_copy" : win.verb === "shell" ? "terminal" : "language"
                text: win.verb === "sum" ? I18n.tr("Copy") : win.verb === "shell" ? I18n.tr("Run") : I18n.tr("Search")
                onClicked: win.act()
            }
        }

        // ---- the spine
        Item {
            id: spine
            width: Look.px(64); height: parent.height; anchors.right: parent.right
            Rectangle { anchors.fill: parent; color: win.field_; Behavior on color { ColorAnimation { duration: Look.swift } } }
            Pattern { anchors.fill: parent; kind: "hatch"; strength: 0.10 }
            Rectangle { width: Look.px(5); height: parent.height; color: Look.hair }
            Say { anchors.centerIn: parent; rotation: 90; width: implicitWidth; voice: "anton"; size: 46; text: I18n.tr("SELECT"); color: "#ffffff" }
            Say { anchors { horizontalCenter: parent.horizontalCenter; bottom: parent.bottom; bottomMargin: Look.px(24) } voice: "stamp"; size: 26; text: String(apps.results.length ? win.at + 1 : 0).padStart(2, "0"); color: "#ffffff" }
        }
    }

    Closer { x: Look.px(26) - (1 - win.k) * Look.px(100); y: Look.px(24); opacity: win.k; onClicked: win.closeAsked() }
}
