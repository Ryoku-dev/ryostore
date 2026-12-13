import QtQuick
import "../Singletons"
import "modules.js" as Modules

AppPage {
    id: page
    pageId: "pill"
    property string listMode: "idle"
    readonly property var selectedIds: listMode === "idle" ? Flags.idleModules : Flags.hoverModules
    readonly property var entries: (selectedIds || []).map(id => {
        const info = Modules.info(String(id));
        return {id: String(id), label: info.label, icon: info.icon || "", kanji: info.kanji || "", removable: true, expandable: listMode === "hover" && Modules.actionIds.indexOf(String(id)) >= 0};
    })
    readonly property var activityNames: ({timer: "Timer", recording: "Recording", message: "Notification", music: "Music"})
    readonly property var activityItems: (Flags.liveOrder || []).map(id => {
        if (!activityNames[id]) return {id: id, label: id + " (unavailable)"};
        return {id: id, label: activityNames[id], on: (Flags.liveOff || []).indexOf(id) < 0};
    })
    function reset() {
        Flags.pillHeight = 38; Flags.pillRounding = 18; Flags.idleWidth = 160;
        Flags.idleModules = ["glyph", "clock", "div", "live"];
        Flags.hoverModules = ["workspaces", "div", "clockdate", "div", "weather", "minimized", "tray", "dnd", "wifi", "bt", "battery", "inbox", "mixer", "sysmon", "recorder", "settings", "power"];
        Flags.liveOrder = ["timer", "recording", "message", "music"];
        Flags.hoverActions = ({});
        Flags.expandMode = "hover"; Flags.openDelay = 0; Flags.closeDelay = 300;
        Flags.liveOff = ["recording", "message", "music"];
    }
    function setModules(ids) {
        if (listMode === "idle") Flags.idleModules = ids;
        else Flags.hoverModules = ids;
    }
    function setAction(id, side, value) {
        const all = Object.assign({}, Flags.hoverActions || {});
        const current = Object.assign({}, all[id] || {});
        if (value === "default") delete current[side];
        else if (value === "cmd") current[side] = current[side] && current[side].indexOf("cmd:") === 0 ? current[side] : "cmd:";
        else current[side] = value;
        if (Object.keys(current).length === 0) delete all[id];
        else all[id] = current;
        Flags.hoverActions = all;
    }
    AppGroup {
        title: "Layout"
        AppRow {
            label: "Module list"
            sub: "Choose which state to edit"
            key: "pill.list"
            AppSeg {
                options: [{label: "Idle", value: "idle"}, {label: "Hover", value: "hover"}]
                value: page.listMode
                onPicked: value => page.listMode = value
            }
        }
        AppRow {
            key: "pill.modules"
            block: true
            Column {
                width: parent.width
                spacing: 8 * page.s
                AppSortableList {
                    objectName: "ricelin-module-order"
                    detail: Component { ActionDetail {} }
                    items: page.entries
                    onEdited: entries => page.setModules(entries.map(entry => entry.id))
                }
                Text {
                    text: "Add to the " + page.listMode + " pill"
                    color: Theme.textFaint
                    font.family: Theme.font
                    font.pixelSize: 11 * page.s
                }
                Flow {
                    width: parent.width
                    spacing: 6 * page.s
                    Repeater {
                        model: [{id: "div", label: "Divider"}].concat(Modules.modules.filter(m => (page.selectedIds || []).indexOf(m.id) < 0))
                        Rectangle {
                            id: chip
                            required property var modelData
                            width: label.implicitWidth + 20 * page.s
                            height: 27 * page.s
                            radius: 7 * page.s
                            color: chipMouse.containsMouse ? Theme.pressBg : Theme.frameBg
                            border.color: Theme.frameBorder
                            activeFocusOnTab: true
                            Keys.onReturnPressed: page.setModules((page.selectedIds || []).concat([modelData.id]))
                            Keys.onSpacePressed: page.setModules((page.selectedIds || []).concat([modelData.id]))
                            Text { id: label; anchors.centerIn: parent; text: "+ " + chip.modelData.label; color: Theme.cream; font.family: Theme.font; font.pixelSize: 12 * page.s }
                            MouseArea { id: chipMouse; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor; onClicked: page.setModules((page.selectedIds || []).concat([chip.modelData.id])) }
                        }
                    }
                }
            }
        }
    }
    AppGroup {
        title: "Live activity"
        hint: "The first active source in this order appears in the pill"
        AppRow {
            key: "pill.live"
            block: true
            AppSortableList {
                items: page.activityItems
                onEdited: entries => {
                    Flags.liveOrder = entries.map(entry => entry.id);
                    const oldOff = Flags.liveOff || [];
                    Flags.liveOff = entries.filter(entry => entry.on === false || (entry.on === undefined && oldOff.indexOf(entry.id) >= 0)).map(entry => entry.id);
                }
            }
        }
        AppRow {
            label: "Agent activity unavailable"
            sub: "No compositor-neutral agent activity source is connected."
        }
    }
    AppGroup {
        title: "Opening"
        AppRow { label: "Expand"; key: "pill.expand"
            AppSeg { options: [{label:"Hover",value:"hover"},{label:"Click",value:"click"}]; value: Flags.expandMode; onPicked: v => Flags.expandMode = v }
        }
        AppRow { label: "Open delay"; sub: "Wait before opening on hover"; key: "pill.openDelay"
            AppSlider { from: 0; to: 400; step: 10; unit: "ms"; value: Flags.openDelay; onCommitted: v => Flags.openDelay = Math.round(v) }
        }
        AppRow { label: "Close delay"; key: "pill.closeDelay"
            AppSlider { from: 100; to: 1000; step: 10; unit: "ms"; value: Flags.closeDelay; onCommitted: v => Flags.closeDelay = Math.round(v) }
        }
    }
    AppGroup {
        title: "Shape"
        AppRow { label: "Height"; sub: "Height of the resting pill"; key: "pill.height"
            AppSlider { from: 24; to: 64; step: 1; unit: "px"; value: Flags.pillHeight; onCommitted: v => Flags.pillHeight = v }
        }
        AppRow { label: "Corners"; sub: "Rounded up to half the pill's height"; key: "pill.rounding"
            AppSlider { from: 0; to: 32; step: 1; unit: "px"; value: Flags.pillRounding; onCommitted: v => Flags.pillRounding = v }
        }
        AppRow { label: "Idle width"; sub: "Minimum width when the pill is at rest"; key: "pill.width"
            AppSlider { from: 100; to: 400; step: 5; unit: "px"; value: Flags.idleWidth; onCommitted: v => Flags.idleWidth = v }
        }
    }
    component ActionDetail: Column {
        id: detail
        property var entry: ({})
        property int index: -1
        spacing: 8 * page.s
        ActionLine { moduleId: String(detail.entry.id || ""); side: "left"; label: "Left click" }
        ActionLine { moduleId: String(detail.entry.id || ""); side: "right"; label: "Right click" }
    }
    component ActionLine: Row {
        id: line
        property string moduleId: ""
        property string side: ""
        property string label: ""
        readonly property string raw: String(((Flags.hoverActions || {})[moduleId] || {})[side] || "")
        readonly property string choice: raw.length === 0 ? "default" : raw.indexOf("cmd:") === 0 ? "cmd" : raw
        spacing: 10 * page.s
        Text { anchors.verticalCenter: parent.verticalCenter; width: 76 * page.s; text: line.label; color: Theme.subtle; font.family: Theme.font; font.pixelSize: 12 * page.s }
        AppSelect { anchors.verticalCenter: parent.verticalCenter; options: Modules.actions; value: line.choice; onPicked: value => page.setAction(line.moduleId, line.side, value) }
        AppField {
            anchors.verticalCenter: parent.verticalCenter
            visible: line.choice === "cmd"
            placeholder: "Command"
            text: line.raw.indexOf("cmd:") === 0 ? line.raw.slice(4) : ""
            onAccepted: value => page.setAction(line.moduleId, line.side, "cmd:" + value.trim())
        }
    }
}
