pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Shapes as Vector
import Quickshell
import Quickshell.Wayland
import Ryoku.Ui.Singletons
import shell.services
import shell.barkit as Style

// Waage (German for scales): one centered bar in balance. Places on the left,
// time in the middle, state on the right. Colors, font and corners are Ryoku's.
PanelWindow {
    id: root

    required property var modelData
    readonly property string output: root.modelData ? root.modelData.name : ""

    readonly property color fg: Theme.onSurface
    readonly property color dim: Theme.onSurfaceVariant
    readonly property color line: Theme.outlineVariant
    readonly property color accent: Theme.primary
    function round(size) { return Theme.designRadius(size / 2, Theme.cuts.small); }
    function plate(alpha) {
        const c = Theme.surfaceContainer;
        return Qt.rgba(c.r, c.g, c.b, alpha);
    }

    // Five workspaces at a time: the group of five the current one is in.
    // Numbered workspaces that do not exist yet are shown as empty.
    readonly property bool viaWayfire: wayfire.running && Array.from(Wm.workspaces ?? []).length === 0
    readonly property var desktops: {
        const all = (root.viaWayfire ? wayfire.spaces : Array.from(Wm.workspaces ?? [])).filter(w => w && w.special !== true
            && (!w.output || root.output === "" || w.output === root.output));
        const at = all.findIndex(w => w.active === true);
        if (root.viaWayfire || Wm.workspaceModel === "dynamic") {
            const start = Math.floor(Math.max(0, at) / 5) * 5;
            return all.slice(start, start + 5);
        }
        const number = w => Number(w.name ?? w.id);
        const current = at >= 0 ? number(all[at]) : 1;
        if (!(current >= 1))
            return all.slice(0, 5);
        const first = Math.floor((current - 1) / 5) * 5 + 1;
        return [0, 1, 2, 3, 4].map(i => all.find(w => number(w) === first + i) ?? { id: first + i, active: false, windows: 0 });
    }
    function visit(desktop) {
        if (root.viaWayfire)
            wayfire.show(desktop.id);
        else
            Wm.focusWorkspace(String(desktop.id ?? desktop.name));
    }
    WayfireSpaces { id: wayfire }

    // the first AI tool with limits to show; no tool, no pill
    readonly property string aiId: AiUsage.present.find(id => AiUsage.tool(id).has7d || AiUsage.tool(id).has5h) ?? ""
    readonly property var ai: AiUsage.tool(root.aiId)
    readonly property int aiUsed: root.ai.has7d ? root.ai.pct7d : root.ai.pct5h
    readonly property var days: Array.from(root.ai.recent ?? []).slice(-7)
    readonly property real peak: Math.max(1, ...root.days.map(d => Number(d.tokens) || 0))

    // the card that is open: "ai", "cpu", "battery" or none
    property string open: ""
    property string shown: ""
    property real cardCenter: 0
    readonly property bool openable: root.open === "ai" ? root.aiId !== "" : root.open === "cpu" ? Sysinfo.hasTemp : Battery.present
    onOpenableChanged: if (!root.openable) root.open = ""
    onOpenChanged: if (root.open !== "") root.shown = root.open

    // the last readings of the CPU, one every 1.5 seconds
    property var temps: []
    Connections {
        target: Sysinfo.monitor
        function onSamplesChanged() {
            if (Sysinfo.hasTemp)
                root.temps = root.temps.concat(Sysinfo.tempC).slice(-48);
        }
    }

    // seconds the battery still lasts, or needs to be full; 0 when unknown
    readonly property real batteryTime: {
        if (Battery.hasTime)
            return Battery.charging ? Battery.timeToFull : Battery.timeToEmpty;
        const watts = Math.abs(Battery.rateW);
        if (watts < 0.5 || !(Battery.capacityWh > 0))
            return 0;
        return 3600 * Battery.capacityWh * (Battery.charging ? 1 - Battery.frac : Battery.frac) / watts;
    }
    function profileName(name) {
        return name === "power-saver" ? I18n.tr("Eco") : name === "balanced" ? I18n.tr("Balanced")
            : name === "performance" ? I18n.tr("Performance") : name;
    }
    function resetText(stamp, weekly) {
        return stamp > 0 ? "↻  " + new Date(stamp * 1000).toLocaleString(Qt.locale(), weekly ? "ddd HH:mm" : "HH:mm") : "";
    }

    screen: root.modelData
    color: "transparent"
    anchors { left: true; right: true; top: true }
    implicitHeight: 52
    exclusiveZone: 50
    WlrLayershell.layer: WlrLayer.Top
    WlrLayershell.namespace: "waage-bar"
    mask: Region { item: bar }

    Component.onCompleted: {
        Shells.activeBarEdge = "top";
        AiUsage.consumers += 1;
        Sysinfo.setActive(root, true);
    }
    Component.onDestruction: {
        AiUsage.consumers -= 1;
        Sysinfo.setActive(root, false);
    }

    SystemClock {
        id: clock
        precision: SystemClock.Minutes
    }

    component Txt: Text {
        color: root.fg
        textFormat: Text.PlainText
        font.family: Theme.fontPrimary
        font.pixelSize: 13
        font.weight: Font.Medium
    }
    component Divider: Rectangle {
        anchors.verticalCenter: parent.verticalCenter
        width: 1
        height: 18
        color: root.line
    }

    // one reading in the bar; a click opens its card
    component Reading: Style.StyleRect {
        id: reading
        required property string kind
        required property string label
        default property alias content: parts.data
        anchors.verticalCenter: parent?.verticalCenter
        width: parts.width + 16
        height: 30
        radius: root.round(height)
        color: Qt.rgba(root.accent.r, root.accent.g, root.accent.b, root.open === reading.kind || press.containsMouse ? 0.2 : 0)
        Accessible.role: Accessible.Button
        Accessible.name: reading.label
        Row {
            id: parts
            x: 8
            height: parent.height
            spacing: 6
        }
        MouseArea {
            id: press
            anchors.fill: parent
            hoverEnabled: true
            cursorShape: Qt.PointingHandCursor
            onClicked: {
                root.cardCenter = reading.mapToItem(null, reading.width / 2, 0).x;
                root.open = root.open === reading.kind ? "" : reading.kind;
            }
        }
    }
    // the number of a reading, the same in all of them
    component Value: Txt {
        anchors.verticalCenter: parent?.verticalCenter
        font.weight: Font.Bold
    }
    // a filled shape from points
    component Shape: Canvas {
        id: shape
        required property var points
        readonly property color ink: root.fg
        onInkChanged: requestPaint()
        onPaint: {
            const c = getContext("2d");
            c.reset();
            c.fillStyle = shape.ink;
            c.beginPath();
            shape.points.forEach(p => c.lineTo(p[0], p[1]));
            c.closePath();
            c.fill();
        }
    }

    Style.StyleRect {
        id: bar
        anchors.horizontalCenter: parent.horizontalCenter
        y: 8
        width: Math.min(1040, parent.width - 32)
        height: 42
        radius: root.round(height)
        color: root.plate(0.94)
        border.width: 1
        border.color: root.line

        // left: control center (right click: launcher) and workspaces
        Row {
            x: 5
            height: parent.height
            spacing: 12

            Style.StyleRect {
                anchors.verticalCenter: parent.verticalCenter
                width: 32; height: 32
                radius: root.round(height)
                color: root.accent
                scale: launch.containsMouse ? 1.07 : 1
                Behavior on scale { NumberAnimation { duration: Tokens.snap } }
                Accessible.role: Accessible.Button
                Accessible.name: I18n.tr("Quick settings")
                Text {
                    anchors.centerIn: parent
                    text: "力"
                    color: Theme.onPrimary
                    font.family: Theme.fontJp
                    font.pixelSize: 16
                }
                MouseArea {
                    id: launch
                    anchors.fill: parent
                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor
                    acceptedButtons: Qt.LeftButton | Qt.RightButton
                    onClicked: mouse => ShellState.requestSurface(
                        mouse.button === Qt.RightButton ? "launcher" : "sidebar-left", root.output)
                }
            }
            Row {
                visible: bar.width >= 420
                height: parent.height
                spacing: 3
                Repeater {
                    model: root.desktops
                    Item {
                        id: desk
                        required property var modelData
                        readonly property bool current: desk.modelData.active === true
                        width: desk.current ? 42 : 17
                        height: parent.height
                        Behavior on width { NumberAnimation { duration: Tokens.snap; easing.type: Easing.OutCubic } }
                        Style.StyleRect {
                            anchors.centerIn: parent
                            width: parent.width - 6
                            height: 11
                            radius: root.round(height)
                            color: desk.current ? root.accent : Qt.rgba(root.dim.r, root.dim.g, root.dim.b, Number(desk.modelData.windows) > 0 ? 0.6 : 0.25)
                            Behavior on color { ColorAnimation { duration: Tokens.snap } }
                        }
                        MouseArea {
                            anchors.fill: parent
                            cursorShape: Qt.PointingHandCursor
                            onClicked: root.visit(desk.modelData)
                        }
                    }
                }
            }
        }

        // middle: time and date
        Row {
            id: middle
            anchors.centerIn: parent
            height: parent.height
            spacing: 10
            Txt {
                anchors.verticalCenter: parent.verticalCenter
                text: Qt.formatTime(clock.date, "HH:mm")
                font.pixelSize: 19
                font.weight: Font.Bold
            }
            Divider { visible: bar.width >= 640 }
            Txt {
                visible: bar.width >= 640
                anchors.verticalCenter: parent.verticalCenter
                text: clock.date.toLocaleDateString(Qt.locale(), "ddd, d. MMM")
                color: root.dim
            }
        }

        // right: music, AI usage, CPU temperature, battery; on a narrow screen
        // the song, the date, AI usage, the workspaces and the temperature give way
        Row {
            anchors.right: parent.right
            anchors.rightMargin: 8
            height: parent.height
            spacing: 2

            Txt {
                id: song
                anchors.verticalCenter: parent.verticalCenter
                // what is left between the middle and the readings
                readonly property real room: (bar.width - middle.width) / 2 - readings.width - 40
                visible: Media.present && song.room >= 60
                text: (Media.playing ? "♫  " : "♪  ") + (Media.player?.trackTitle ?? "")
                width: Math.min(implicitWidth, 160, Math.max(0, song.room))
                elide: Text.ElideRight
                color: Media.playing ? root.accent : root.dim
                MouseArea {
                    anchors.fill: parent
                    cursorShape: Qt.PointingHandCursor
                    onClicked: Media.toggle()
                }
            }
            Divider { visible: song.visible && readings.width > 0 }

            Row {
                id: readings
                height: parent.height
                spacing: 2
                Reading {
                    id: usage
                    readonly property color tint: root.aiUsed > 85 ? Theme.error : root.fg
                    visible: root.aiId !== "" && bar.width >= 480
                    kind: "ai"
                    label: (AiUsage.labels[root.aiId] ?? "") + " " + root.aiUsed + "%"
                    // a circle that fills clockwise with the limit
                    Vector.Shape {
                        anchors.verticalCenter: parent.verticalCenter
                        width: 18; height: 18
                        preferredRendererType: Vector.Shape.CurveRenderer
                        Vector.ShapePath {
                            strokeColor: usage.tint
                            strokeWidth: 1.3
                            fillColor: "transparent"
                            PathAngleArc { centerX: 9; centerY: 9; radiusX: 8.2; radiusY: 8.2; startAngle: 0; sweepAngle: 360 }
                        }
                        Vector.ShapePath {
                            strokeColor: root.aiUsed > 0 ? (root.aiUsed > 85 ? Theme.error : root.accent) : "transparent"
                            strokeWidth: 2.8
                            capStyle: Vector.ShapePath.FlatCap
                            fillColor: "transparent"
                            PathAngleArc {
                                centerX: 9; centerY: 9
                                radiusX: 4.6; radiusY: 4.6
                                startAngle: -90
                                sweepAngle: 3.6 * Math.max(0, Math.min(100, root.aiUsed))
                            }
                        }
                    }
                    Value { text: root.aiUsed + "%"; color: usage.tint }
                }
                Reading {
                    id: heat
                    readonly property color tint: Sysinfo.tempC >= 90 ? Theme.error : root.fg
                    visible: Sysinfo.hasTemp && bar.width >= 400
                    kind: "cpu"
                    label: "CPU " + Math.round(Sysinfo.tempC) + "°"
                    // a small thermometer, its column rises with the temperature
                    Vector.Shape {
                        id: glass
                        readonly property real level: 11 - 7.5 * Math.max(0, Math.min(1, Sysinfo.tempC / 100))
                        anchors.verticalCenter: parent.verticalCenter
                        width: 11; height: 18
                        preferredRendererType: Vector.Shape.CurveRenderer
                        Vector.ShapePath {
                            strokeColor: heat.tint
                            strokeWidth: 1.3
                            fillColor: "transparent"
                            PathSvg { path: "M 2.8 9.65 V 3.4 A 2.7 2.7 0 0 1 8.2 3.4 V 9.65 A 4.3 4.3 0 1 1 2.8 9.65 Z" }
                        }
                        Vector.ShapePath {
                            strokeColor: "transparent"
                            fillColor: Sysinfo.tempC >= 90 ? Theme.error : root.accent
                            PathSvg { path: "M 3.1 13 A 2.4 2.4 0 1 0 7.9 13 A 2.4 2.4 0 1 0 3.1 13 Z" }
                        }
                        Vector.ShapePath {
                            strokeColor: Sysinfo.tempC >= 90 ? Theme.error : root.accent
                            strokeWidth: 2
                            capStyle: Vector.ShapePath.RoundCap
                            fillColor: "transparent"
                            startX: 5.5; startY: 13
                            PathLine { x: 5.5; y: glass.level }
                        }
                    }
                    Value { text: Math.round(Sysinfo.tempC) + "°"; color: heat.tint }
                }
                Reading {
                    id: cell
                    readonly property color tint: Battery.low ? Theme.error : root.fg
                    visible: Battery.present
                    kind: "battery"
                    label: I18n.tr("Battery") + " " + Battery.pct + "%"
                    // a small upright battery that fills from the bottom
                    Item {
                        anchors.verticalCenter: parent.verticalCenter
                        width: 11; height: 18
                        Rectangle {
                            x: 3.5
                            width: 4; height: 3
                            radius: 1
                            color: cell.tint
                        }
                        Rectangle {
                            y: 2
                            width: 11; height: 16
                            radius: 3
                            color: "transparent"
                            border.width: 1.3
                            border.color: cell.tint
                            Rectangle {
                                x: 2.5
                                y: 13.5 - height
                                width: 6
                                height: Math.max(1.5, 11 * Battery.frac)
                                radius: 1.2
                                color: Battery.low ? Theme.error : root.accent
                                opacity: Battery.charging ? 0.45 : 1
                                Behavior on height { NumberAnimation { duration: Tokens.snap } }
                            }
                            Shape {
                                anchors.centerIn: parent
                                visible: Battery.charging
                                width: 7; height: 10
                                points: [[4.4, 0], [0.5, 5.6], [3.1, 5.6], [2.5, 10], [6.5, 4.4], [3.9, 4.4]]
                            }
                        }
                    }
                    Value { text: Battery.pct + "%"; color: cell.tint }
                }
            }
        }
    }

    component Meter: Column {
        id: meter
        property string name
        property int used
        property string note
        width: parent.width
        spacing: 6
        Item {
            width: parent.width
            height: 18
            Txt { text: meter.name; font.weight: Font.Bold }
            Txt { anchors.right: parent.right; text: meter.used + " %" }
        }
        Style.StyleRect {
            width: parent.width
            height: 7
            radius: root.round(height)
            color: root.line
            Style.StyleRect {
                width: Math.max(parent.height, parent.width * Math.min(100, meter.used) / 100)
                height: parent.height
                visible: meter.used > 0
                radius: root.round(height)
                color: meter.used > 85 ? Theme.error : root.accent
            }
        }
        Txt {
            visible: text !== ""
            text: meter.note
            color: root.dim
            font.pixelSize: 11
        }
    }

    // a reading over the last minute, as a line
    component Graph: Column {
        id: graph
        property string name
        property string value
        property var readings: []
        property bool alert: false
        readonly property color ink: graph.alert ? Theme.error : root.accent
        width: parent.width
        spacing: 8
        Item {
            width: parent.width
            height: 18
            Txt { text: graph.name; font.weight: Font.Bold }
            Txt { anchors.right: parent.right; text: graph.value }
        }
        Canvas {
            id: plot
            width: parent.width
            height: 60
            readonly property var readings: graph.readings
            readonly property color ink: graph.ink
            readonly property color grid: root.line
            onReadingsChanged: requestPaint()
            onInkChanged: requestPaint()
            onGridChanged: requestPaint()
            onPaint: {
                const c = getContext("2d");
                c.reset();
                c.strokeStyle = plot.grid;
                c.lineWidth = 1;
                [0.5, height / 2, height - 0.5].forEach(y => {
                    c.beginPath();
                    c.moveTo(0, y);
                    c.lineTo(width, y);
                    c.stroke();
                });
                const all = Array.from(plot.readings ?? []);
                if (all.length < 2)
                    return;
                const step = width / 47;
                const left = width - (all.length - 1) * step;
                const top = v => height - 1.5 - (height - 3) * Math.max(0, Math.min(100, v)) / 100;
                c.beginPath();
                all.forEach((v, i) => c.lineTo(left + i * step, top(v)));
                c.strokeStyle = plot.ink;
                c.lineWidth = 2;
                c.lineJoin = "round";
                c.stroke();
                c.lineTo(width, height);
                c.lineTo(left, height);
                c.closePath();
                c.fillStyle = Qt.rgba(plot.ink.r, plot.ink.g, plot.ink.b, 0.18);
                c.fill();
            }
        }
    }

    // the card under the reading that was clicked; a click beside it closes it
    LazyLoader {
        active: root.shown !== ""

        PanelWindow {
            screen: root.screen
            color: "transparent"
            WlrLayershell.namespace: "waage-card"
            WlrLayershell.layer: WlrLayer.Overlay
            exclusionMode: ExclusionMode.Ignore
            anchors { left: true; right: true; top: true; bottom: true }

            MouseArea {
                anchors.fill: parent
                acceptedButtons: Qt.AllButtons
                onPressed: root.open = ""
            }

            Style.StyleRect {
                id: card
                property real reveal: 0
                Component.onCompleted: card.reveal = Qt.binding(() => root.open !== "" ? 1 : 0)
                Behavior on reveal {
                    NumberAnimation {
                        duration: Tokens.snap
                        easing.type: Tokens.ease
                        onRunningChanged: if (!running && root.open === "") root.shown = ""
                    }
                }
                x: Math.max(bar.x, Math.min(bar.x + bar.width, root.cardCenter + width / 2) - width)
                y: 46 + 12 * card.reveal
                opacity: card.reveal
                width: 320
                height: content.height + 36
                radius: Theme.designRadius(20, Theme.cuts.mid)
                color: root.plate(0.98)
                border.width: 1
                border.color: root.line

                // a click on the card does nothing
                MouseArea {
                    anchors.fill: parent
                    acceptedButtons: Qt.AllButtons
                }

                Column {
                    id: content
                    x: 18; y: 18
                    width: parent.width - 36
                    spacing: 14

                    Column {
                        id: aiCard
                        visible: root.shown === "ai"
                        width: parent.width
                        spacing: 14
                        Txt { text: AiUsage.labels[root.aiId] ?? ""; color: root.dim }
                        Meter {
                            visible: root.ai.has5h
                            name: "5h"
                            used: root.ai.pct5h
                            note: root.resetText(root.ai.reset5h, false)
                        }
                        Meter {
                            visible: root.ai.has7d
                            name: I18n.tr("Weekly")
                            used: root.ai.pct7d
                            note: root.resetText(root.ai.reset7d, true)
                        }
                        Rectangle {
                            visible: week.visible
                            width: parent.width
                            height: 1
                            color: root.line
                        }
                        // tokens of the last days, in millions
                        Row {
                            id: week
                            visible: root.days.length > 1
                            width: parent.width
                            Repeater {
                                model: root.days
                                Column {
                                    id: day
                                    required property var modelData
                                    required property int index
                                    readonly property real tokens: Number(day.modelData.tokens) || 0
                                    readonly property bool today: day.index === root.days.length - 1
                                    width: aiCard.width / root.days.length
                                    spacing: 4
                                    Txt {
                                        anchors.horizontalCenter: parent.horizontalCenter
                                        text: day.tokens > 0 ? (day.tokens / 1e6).toFixed(day.tokens < 1e7 ? 1 : 0) + "M" : "–"
                                        color: root.dim
                                        font.pixelSize: 10
                                    }
                                    Item {
                                        width: parent.width
                                        height: 56
                                        Style.StyleRect {
                                            anchors.bottom: parent.bottom
                                            anchors.horizontalCenter: parent.horizontalCenter
                                            width: 18
                                            height: Math.max(3, 56 * day.tokens / root.peak)
                                            radius: Math.min(height / 2, Theme.designRadius(4, 0))
                                            color: day.today ? root.accent : day.tokens > 0 ? root.dim : root.line
                                        }
                                    }
                                    Txt {
                                        anchors.horizontalCenter: parent.horizontalCenter
                                        text: new Date(day.modelData.date + "T12:00:00").toLocaleDateString(Qt.locale(), "ddd").replace(".", "")
                                        font.pixelSize: 11
                                        font.weight: day.today ? Font.Bold : Font.Normal
                                    }
                                }
                            }
                        }
                    }

                    Column {
                        visible: root.shown === "cpu"
                        width: parent.width
                        spacing: 16
                        Txt { text: "CPU"; color: root.dim }
                        Graph {
                            name: I18n.tr("CPU usage")
                            value: Math.round(Sysinfo.cpu * 100) + " %"
                            readings: Array.from(Sysinfo.cpuHistory ?? []).map(v => 100 * v)
                        }
                        Graph {
                            name: I18n.tr("Temperature")
                            value: Math.round(Sysinfo.tempC) + " °C"
                            readings: root.temps
                            alert: Sysinfo.tempC >= 90
                        }
                    }

                    Column {
                        visible: root.shown === "battery"
                        width: parent.width
                        spacing: 14
                        Item {
                            width: parent.width
                            height: 18
                            Txt { text: I18n.tr("Battery"); color: root.dim }
                            Txt { anchors.right: parent.right; text: Battery.pct + " %"; font.weight: Font.Bold }
                        }
                        Column {
                            width: parent.width
                            spacing: 3
                            Txt {
                                text: root.batteryTime > 0 ? Battery.fmt(root.batteryTime) : Battery.stateLabel
                                font.pixelSize: 26
                                font.weight: Font.Bold
                            }
                            Txt {
                                visible: root.batteryTime > 0
                                width: parent.width
                                elide: Text.ElideRight
                                color: root.dim
                                font.pixelSize: 12
                                text: [Battery.stateLabel,
                                    I18n.tr("until %1").arg(Qt.formatTime(new Date(clock.date.getTime() + 1000 * root.batteryTime), "HH:mm")),
                                    Math.abs(Battery.rateW).toFixed(1) + " W"].join("  ·  ")
                            }
                        }
                        Rectangle {
                            visible: modes.visible
                            width: parent.width
                            height: 1
                            color: root.line
                        }
                        Row {
                            id: modes
                            visible: PowerProfiles.available
                            width: parent.width
                            spacing: 6
                            Repeater {
                                model: PowerProfiles.profiles
                                Style.StyleRect {
                                    id: mode
                                    required property string modelData
                                    readonly property bool on: PowerProfiles.profile === mode.modelData
                                    width: (modes.width - 6 * (PowerProfiles.profiles.length - 1)) / PowerProfiles.profiles.length
                                    height: 34
                                    radius: Theme.designRadius(10, Theme.cuts.small)
                                    color: mode.on ? root.accent : Qt.rgba(root.accent.r, root.accent.g, root.accent.b, pick.containsMouse ? 0.32 : 0.18)
                                    Accessible.role: Accessible.RadioButton
                                    Accessible.name: root.profileName(mode.modelData)
                                    Accessible.checked: mode.on
                                    Txt {
                                        anchors.centerIn: parent
                                        text: root.profileName(mode.modelData)
                                        color: mode.on ? Theme.onPrimary : root.fg
                                        font.pixelSize: 12
                                        font.weight: Font.Bold
                                    }
                                    MouseArea {
                                        id: pick
                                        anchors.fill: parent
                                        hoverEnabled: true
                                        cursorShape: Qt.PointingHandCursor
                                        onClicked: PowerProfiles.setProfile(mode.modelData)
                                    }
                                }
                            }
                        }
                    }
                }
            }
        }
    }
}
